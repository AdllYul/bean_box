import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bean_box/blocs/auth/auth_cubit.dart';
import 'package:bean_box/blocs/cart/cart_bloc.dart';
import 'package:bean_box/rewards/rewards_cubit.dart';
import 'package:bean_box/diary/services/diary_storage.dart';
import 'package:bean_box/main.dart';
import 'package:bean_box/providers/settings_provider.dart';
import 'package:bean_box/vault/services/vault_storage.dart';
import 'package:bean_box/widgets/bean_loader.dart';
import 'package:bean_box/widgets/catalog_grid_card.dart';

const loginDelay = Duration(milliseconds: 100);

Future<Widget> buildApp() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final storage = VaultStorage(prefs);
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AuthCubit(delay: loginDelay)),
      BlocProvider(create: (_) => CartBloc()),
      BlocProvider(create: (_) => RewardsCubit()),
    ],
    child: MultiProvider(
      providers: [
        Provider<VaultStorage>.value(value: storage),
        Provider<DiaryStorage>.value(value: DiaryStorage(prefs)),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
      ],
      child: const MyApp(),
    ),
  );
}

Finder badgeText(String text) =>
    find.descendant(of: find.byType(Badge), matching: find.text(text));

Future<void> logIn(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byKey(const ValueKey('login-email')), email);
  await tester.enterText(find.byKey(const ValueKey('login-password')), password);
  await tester.tap(find.byKey(const ValueKey('login-button')));
  await tester.pump(); // AuthLoading
}

void main() {
  testWidgets('wrong password: spinner, then red SnackBar, stay on login',
      (tester) async {
    await tester.pumpWidget(await buildApp());
    await logIn(tester, 'student@narxoz.kz', 'wrong');

    // builder: button replaced by spinner while loading
    expect(find.byType(BeanLoader), findsOneWidget);
    expect(find.byKey(const ValueKey('login-button')), findsNothing);

    await tester.pump(loginDelay); // AuthError
    await tester.pump();

    // listener: SnackBar shown, still on the login screen
    expect(find.text('Invalid email or password'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-button')), findsOneWidget);
  });

  testWidgets('login, then cart changes sync between Catalog and Cart',
      (tester) async {
    await tester.pumpWidget(await buildApp());
    await logIn(tester, 'student@narxoz.kz', '123456');
    await tester.pump(loginDelay); // AuthSuccess -> listener navigates
    await tester.pumpAndSettle();
    expect(find.text('BeanBox Menu'), findsOneWidget);

    const toggleKey = ValueKey('cart-toggle-1'); // Espresso

    // Catalog: AddProductEvent -> toggle + badge
    await tester.tap(find.byKey(toggleKey));
    await tester.pump();
    expect(
      find.descendant(of: find.byKey(toggleKey), matching: find.text('In Cart')),
      findsOneWidget,
    );
    expect(badgeText('1'), findsOneWidget);

    // Cart screen
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();
    expect(find.text('Cart (1)'), findsOneWidget);

    // RemoveProductEvent
    await tester.tap(find.byKey(const ValueKey('cart-remove-1')));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);

    // Back to Catalog: already in sync
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: find.byKey(toggleKey), matching: find.text('Add to Cart')),
      findsOneWidget,
    );
    expect(badgeText('1'), findsNothing);
  });

  testWidgets('Feed switches between list and grid', (tester) async {
    await tester.pumpWidget(await buildApp());
    await logIn(tester, 'student@narxoz.kz', '123456');
    await tester.pump(loginDelay);
    await tester.pumpAndSettle();

    expect(find.byType(CatalogGridCard), findsNothing);
    await tester.tap(find.byKey(const ValueKey('feed-view-toggle')));
    await tester.pumpAndSettle();
    expect(find.byType(CatalogGridCard), findsWidgets);

    // the compact cart button in the grid still updates the badge
    await tester.tap(find.byKey(const ValueKey('cart-toggle-1')));
    await tester.pump();
    expect(badgeText('1'), findsOneWidget);
  });
}
