import 'package:equatable/equatable.dart';

/// All possible states of the login process.
/// `sealed`: no other subclasses can exist, so a `switch` over
/// AuthState must handle all four cases.
sealed class AuthState extends Equatable {
  const AuthState();

  /// Equatable compares states by these fields instead of by identity.
  @override
  List<Object?> get props => [];
}

/// App just opened, nothing happened yet.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Request is "in progress" (spinner on the button).
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Logged in.
class AuthSuccess extends AuthState {
  final String username;
  final String email;

  const AuthSuccess({required this.username, required this.email});

  @override
  List<Object?> get props => [username, email];
}

/// Wrong credentials.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
