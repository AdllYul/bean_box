import 'package:flutter_test/flutter_test.dart';

import 'package:bean_box/blocs/auth/auth_cubit.dart';
import 'package:bean_box/blocs/auth/auth_state.dart';
import 'package:bean_box/blocs/cart/cart_bloc.dart';
import 'package:bean_box/blocs/cart/cart_event.dart';
import 'package:bean_box/blocs/cart/cart_state.dart';
import 'package:bean_box/models/product.dart';

void main() {
  group('Equatable', () {
    test('states with the same data are equal', () {
      expect(const AuthError('x'), const AuthError('x'));
      expect(const AuthError('x'), isNot(const AuthError('y')));
      expect(
        const AuthSuccess(username: 'a', email: 'a@b'),
        const AuthSuccess(username: 'a', email: 'a@b'),
      );
    });
  });

  group('AuthCubit', () {
    test('starts in AuthInitial', () {
      expect(AuthCubit().state, const AuthInitial());
    });

    test('valid credentials: Loading -> Success', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          const AuthLoading(),
          const AuthSuccess(username: 'student', email: 'student@narxoz.kz'),
        ]),
      );
      await cubit.login(' Student@Narxoz.kz ', '123456');
      await states;
      await cubit.close();
    });

    test('wrong password: Loading -> Error', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          const AuthLoading(),
          const AuthError('Invalid email or password'),
        ]),
      );
      await cubit.login('student@narxoz.kz', '000000');
      await states;
      await cubit.close();
    });

    test('logout returns to AuthInitial', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      await cubit.login('student@narxoz.kz', '123456');
      cubit.logout();
      expect(cubit.state, const AuthInitial());
      await cubit.close();
    });
  });

  group('CartBloc', () {
    test('add, ignore duplicate, remove, clear', () async {
      final bloc = CartBloc();
      final espresso = products[0]; // 2.5
      final cappuccino = products[1]; // 3.5

      bloc
        ..add(AddProductEvent(espresso))
        ..add(AddProductEvent(cappuccino))
        ..add(AddProductEvent(espresso)); // duplicate -> no new state
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.count, 2);
      expect(bloc.state.totalPrice, 6.0);

      bloc.add(RemoveProductEvent(espresso.id));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.count, 1);
      expect(bloc.state.totalPrice, 3.5);
      expect(bloc.state.contains(espresso.id), isFalse);

      bloc.add(const ClearCartEvent());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, const CartState());
      await bloc.close();
    });
  });
}
