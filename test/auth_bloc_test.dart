import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_order_insights/core/network/api_exception.dart';
import 'package:merchant_order_insights/features/auth/data/auth_repository.dart';
import 'package:merchant_order_insights/features/auth/presentation/auth_bloc.dart';

class FakeAuthRepository implements AuthRepository {
  bool remembered = false;

  @override
  Future<AuthSession> login(String email, String password) async {
    if (email != 'merchant@curfox.lk' || password != 'Password123') {
      throw ApiException('Invalid email or password');
    }
    return AuthSession(token: 'token', name: 'Store', email: email);
  }

  @override
  Future<void> forgotPassword(String email) async {}

  @override
  Future<AuthSession?> restore() async => null;

  @override
  Future<void> persist(AuthSession session, {required bool remember}) async {
    remembered = remember;
  }

  @override
  Future<void> logout() async {}
}

void main() {
  test('login succeeds for the demo merchant and stores remember-me', () async {
    final repository = FakeAuthRepository();
    final bloc = AuthBloc(repository);
    final states = <AuthStatus>[];
    final sub = bloc.stream.listen((state) => states.add(state.status));

    bloc.add(AuthLoginSubmitted(
      email: 'merchant@curfox.lk',
      password: 'Password123',
      rememberMe: true,
    ));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(states, contains(AuthStatus.authenticated));
    expect(repository.remembered, isTrue);
    await sub.cancel();
    await bloc.close();
  });

  test('login fails when the password is wrong', () async {
    final bloc = AuthBloc(FakeAuthRepository());
    bloc.add(AuthLoginSubmitted(
      email: 'merchant@curfox.lk',
      password: 'wrong-password',
      rememberMe: false,
    ));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.status, AuthStatus.failure);
    expect(bloc.state.message, 'Invalid email or password');
    await bloc.close();
  });
}
