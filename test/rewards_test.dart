import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bean_box/blocs/cart/cart_bloc.dart';
import 'package:bean_box/blocs/cart/cart_event.dart';
import 'package:bean_box/blocs/cart/cart_storage.dart';
import 'package:bean_box/models/product.dart';
import 'package:bean_box/rewards/rewards_cubit.dart';
import 'package:bean_box/rewards/rewards_state.dart';
import 'package:bean_box/rewards/rewards_storage.dart';
import 'package:bean_box/screens/cart_screens.dart';

void main() {
  group('Cart persistence', () {
    test('cart survives a "restart" (new bloc, same disk)', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final bloc = CartBloc(storage: CartStorage(prefs));
      bloc
        ..add(AddProductEvent(products[0]))
        ..add(AddProductEvent(products[2]));
      await Future<void>.delayed(Duration.zero);
      await bloc.close();

      // "Kill & Restart": a brand-new bloc reads the cart from disk
      final restarted = CartBloc(storage: CartStorage(prefs));
      expect(restarted.state.count, 2);
      expect(restarted.state.items.map((p) => p.name), ['Espresso', 'Latte']);
      expect(restarted.state.totalPrice, 2.5 + 3.8);
      await restarted.close();
    });

    test('Product toJson -> fromJson round trip', () {
      final copy = Product.fromJson(products[1].toJson());
      expect(copy.name, 'Cappuccino');
      expect(copy.price, 3.5);
      expect(copy.tags, products[1].tags);
    });
  });

  group('Rewards', () {
    test('levels by total spent', () {
      expect(const RewardsState(totalSpent: 0).level, RewardLevel.bronze);
      expect(const RewardsState(totalSpent: 30).level, RewardLevel.silver);
      expect(const RewardsState(totalSpent: 150).level, RewardLevel.gold);
      expect(const RewardsState(totalSpent: 10).amountToNextLevel, 20);
      expect(const RewardsState(totalSpent: 15).progress, 0.5);
      expect(const RewardsState(totalSpent: 150).nextLevel, isNull);
    });

    test('checkout earns cashback and counts the order', () {
      final cubit = RewardsCubit();
      final result = cubit.checkout(total: 10, itemCount: 2);

      expect(result.paid, 10);
      expect(result.earned, 0.3); // 3 % at Bronze
      expect(cubit.state.balance, 0.3);
      expect(cubit.state.totalSpent, 10);
      expect(cubit.state.orders, 1);
      expect(cubit.state.items, 2);
    });

    test('paying with cashback reduces the price', () {
      final cubit = RewardsCubit();
      cubit.checkout(total: 10, itemCount: 1); // balance 0.30
      final result = cubit.checkout(total: 5, itemCount: 1, useBalance: true);

      expect(result.discount, 0.3);
      expect(result.paid, 4.7);
      expect(result.earned, 0.14); // 3 % of 4.70 = 0.141 -> 0.14
      expect(cubit.state.balance, 0.14);
    });

    test('reaching Silver is reported as a new level', () {
      final cubit = RewardsCubit();
      final result = cubit.checkout(total: 35, itemCount: 5);
      expect(result.newLevel, RewardLevel.silver);
      expect(cubit.state.level, RewardLevel.silver);
    });

    test('rewards are saved to disk', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      RewardsCubit(storage: RewardsStorage(prefs))
          .checkout(total: 20, itemCount: 3);

      final restored = RewardsStorage(prefs).load();
      expect(restored.orders, 1);
      expect(restored.balance, 0.6);
    });
  });

  testWidgets('checkout from the cart: pay -> cashback -> cart emptied',
      (tester) async {
    final cartBloc = CartBloc()..add(AddProductEvent(products[0]));
    final rewards = RewardsCubit();
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider.value(value: cartBloc),
        BlocProvider.value(value: rewards),
      ],
      child: const MaterialApp(home: CartScreen()),
    ));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('cart-checkout')));
    await tester.pumpAndSettle();
    expect(find.text('Checkout'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('checkout-pay')));
    await tester.pumpAndSettle();

    expect(find.text('Order placed!'), findsOneWidget);
    expect(find.text('+\$0.08 cashback'), findsOneWidget); // 3 % of 2.50
    expect(rewards.state.orders, 1);
    expect(cartBloc.state.isEmpty, isTrue);
  });
}
