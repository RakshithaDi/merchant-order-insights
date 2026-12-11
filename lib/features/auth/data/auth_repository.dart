import '../../../core/network/api_client.dart';
import '../../../core/storage/session_store.dart';

class AuthSession {
  AuthSession({required this.token, required this.name, required this.email});

  final String token;
  final String name;
  final String email;
}

abstract class AuthRepository {
  Future<AuthSession> login(String email, String password);
  Future<void> forgotPassword(String email);
  Future<AuthSession?> restore();
  Future<void> persist(AuthSession session, {required bool remember});
  Future<void> logout();
}

class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._client, this._store);

  final ApiClient _client;
  final SessionStore _store;
  AuthSession? _session;

  @override
  Future<AuthSession> login(String email, String password) async {
    final data = await _client.post('/auth/login', body: {
      'email': email.trim(),
      'password': password,
    }) as Map<String, dynamic>;
    final session = AuthSession(
      token: data['token'].toString(),
      name: data['merchant']['name'].toString(),
      email: data['merchant']['email'].toString(),
    );
    _session = session;
    _client.token = session.token;
    return session;
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _client.post('/auth/forgot-password', body: {'email': email.trim()});
  }

  @override
  Future<AuthSession?> restore() async {
    final token = await _store.readToken();
    if (token == null || token.isEmpty) return null;
    _client.token = token;
    _session = AuthSession(
      token: token,
      name: 'Merchant',
      email: 'merchant@curfox.lk',
    );
    return _session;
  }

  @override
  Future<void> persist(AuthSession session, {required bool remember}) async {
    if (remember) {
      await _store.saveToken(session.token);
    } else {
      await _store.clear();
    }
  }

  @override
  Future<void> logout() async {
    _session = null;
    _client.token = null;
    await _store.clear();
  }
}
