import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

/// Login state machine:
/// AuthInitial -> AuthLoading -> AuthSuccess | AuthError
class AuthCubit extends Cubit<AuthState> {
  static const String validEmail = 'student@narxoz.kz';
  static const String validPassword = '123456';

  /// Simulated server delay (shorter in tests).
  final Duration delay;

  AuthCubit({this.delay = const Duration(milliseconds: 1500)})
      : super(const AuthInitial());

  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();

    emit(const AuthLoading());
    await Future<void>.delayed(delay); // pretend we call a server

    if (isClosed) return; // the cubit was disposed while waiting

    if (cleanEmail == validEmail && password == validPassword) {
      emit(AuthSuccess(
        username: cleanEmail.split('@').first,
        email: cleanEmail,
      ));
    } else {
      emit(const AuthError('Invalid email or password'));
    }
  }

  void logout() => emit(const AuthInitial());
}
