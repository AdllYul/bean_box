import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the login session in ENCRYPTED storage:
/// iOS -> Keychain, Android -> KeyStore-encrypted preferences.
///
/// Unlike SharedPreferences (plain text), this is the right place
/// for tokens and other secrets.
class AuthStorage {
  static const String _emailKey = 'auth_email';
  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  AuthStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<void> saveSession({required String email, required String token}) async {
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Email of the saved session, or null if the user is not logged in.
  Future<String?> readSessionEmail() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return null;
    return _storage.read(key: _emailKey);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _emailKey);
  }
}
