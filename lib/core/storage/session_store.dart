import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the merchant session when Remember Me is enabled.
abstract class SessionStore {
  Future<void> saveToken(String token);
  Future<String?> readToken();
  Future<void> clear();
}

class SecureSessionStore implements SessionStore {
  SecureSessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _key = 'merchant_token';

  @override
  Future<void> saveToken(String token) => _storage.write(key: _key, value: token);

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class MemorySessionStore implements SessionStore {
  String? _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async => _token = null;
}
