import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/auth_storage.dart';
import 'auth_state.dart';

/// Login state machine:
/// AuthInitial -> AuthLoading -> AuthSuccess | AuthError
class AuthCubit extends Cubit<AuthState> {
  static const String validEmail = 'student@narxoz.kz';
  static const String validPassword = '123456';

  /// Simulated server delay (shorter in tests).
  final Duration delay;

  /// Encrypted session storage ("remember me"). Null in tests.
  final AuthStorage? storage;

  AuthCubit({
    this.delay = const Duration(milliseconds: 1500),
    this.storage,
    AuthState initialState = const AuthInitial(),
  }) : super(initialState);

  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();

    emit(const AuthLoading());
    await Future<void>.delayed(delay); // pretend we call a server

    if (isClosed) return; // the cubit was disposed while waiting

    if (cleanEmail == validEmail && password == validPassword) {
      // A real server would return a token; we create a fake one.
      await _saveSession(cleanEmail);
      if (isClosed) return;
      emit(AuthSuccess(
        username: usernameFrom(cleanEmail),
        email: cleanEmail,
      ));
    } else {
      emit(const AuthError('Invalid email or password'));
    }
  }

  Future<void> logout() async {
    emit(const AuthInitial());
    try {
      await storage?.clearSession();
    } catch (_) {
      // storage unavailable: the user is logged out in memory anyway
    }
  }

  Future<void> _saveSession(String email) async {
    try {
      await storage?.saveSession(
        email: email,
        token: 'demo-token-${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (_) {
      // "remember me" is optional: login still works without it
    }
  }

  static String usernameFrom(String email) => email.split('@').first;
}
