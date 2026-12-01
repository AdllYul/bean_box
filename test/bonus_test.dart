import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:bean_box/blocs/auth/auth_cubit.dart';
import 'package:bean_box/blocs/cart/cart_bloc.dart';
import 'package:bean_box/services/auth_storage.dart';
import 'package:bean_box/services/deep_link_service.dart';
import 'package:bean_box/store/screens/store_screen.dart';
import 'package:bean_box/store/services/product_api.dart';

const products = [
  {'id': 1, 'title': 'Backpack', 'price': 109.95, 'category': "men's clothing",
   'image': '', 'rating': {'rate': 3.9, 'count': 120}},
  {'id': 9, 'title': 'WD 2TB Hard Drive', 'price': 64, 'category': 'electronics',
   'image': '', 'rating': {'rate': 3.3, 'count': 203}},
];

void main() {
  group('Deep link parsing', () {
    test('valid product link', () {
      expect(DeepLinkService.parseProductId(
          Uri.parse('narxoz://store/product/5')), 5);
    });

    test('other links are ignored', () {
      for (final link in [
        'https://store/product/5',
        'narxoz://shop/product/5',
        'narxoz://store/item/5',
        'narxoz://store/product/abc',
        'narxoz://store/product',
      ]) {
        expect(DeepLinkService.parseProductId(Uri.parse(link)), isNull,
            reason: link);
      }
    });
  });

  group('Secure storage session', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('login saves the session, logout clears it', () async {
      final storage = AuthStorage();
      final cubit = AuthCubit(delay: Duration.zero, storage: storage);

      expect(await storage.readSessionEmail(), isNull);

      await cubit.login('student@narxoz.kz', '123456');
      expect(await storage.readSessionEmail(), 'student@narxoz.kz');

      await cubit.logout();
      expect(await storage.readSessionEmail(), isNull);
      await cubit.close();
    });

    test('wrong password saves nothing', () async {
      final storage = AuthStorage();
      final cubit = AuthCubit(delay: Duration.zero, storage: storage);
      await cubit.login('student@narxoz.kz', 'nope');
      expect(await storage.readSessionEmail(), isNull);
      await cubit.close();
    });
  });

  test('fetchProduct: found and not found', () async {
    final api = ProductApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/1')) {
          return http.Response(jsonEncode(products[0]), 200);
        }
        return http.Response('', 200); // fakestoreapi: unknown id -> empty
      }),
    );
    expect((await api.fetchProduct(1)).title, 'Backpack');
    expect(api.fetchProduct(999), throwsA(isA<ApiException>()));
  });

  testWidgets('search filters only after the 400 ms debounce', (tester) async {
    final api = ProductApi(
      client: MockClient(
          (request) async => http.Response(jsonEncode(products), 200)),
    );
    await tester.pumpWidget(BlocProvider(
      create: (_) => CartBloc(),
      child: MaterialApp(home: StoreScreen(api: api)),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.text('Backpack'), findsOneWidget);
    expect(find.text('WD 2TB Hard Drive'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('store-search')), 'electro');

    // 200 ms later: still the full list (user may still be typing)
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Backpack'), findsOneWidget);

    // after 400 ms: filtered by category
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Backpack'), findsNothing);
    expect(find.text('WD 2TB Hard Drive'), findsOneWidget);
  });
}
