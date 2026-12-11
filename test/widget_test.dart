import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merchant_order_insights/core/theme/app_theme.dart';
import 'package:merchant_order_insights/features/auth/presentation/login_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:merchant_order_insights/features/auth/data/auth_repository.dart';
import 'package:merchant_order_insights/features/auth/presentation/auth_bloc.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSession> login(String email, String password) async {
    return AuthSession(token: 'token', name: 'Store', email: email);
  }

  @override
  Future<void> forgotPassword(String email) async {}

  @override
  Future<AuthSession?> restore() async => null;

  @override
  Future<void> persist(AuthSession session, {required bool remember}) async {}

  @override
  Future<void> logout() async {}
}

void main() {
  testWidgets('login screen shows merchant fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider(
          create: (_) => AuthBloc(_FakeAuthRepository()),
          child: const LoginPage(),
        ),
      ),
    );

    expect(find.text('LOGO'), findsOneWidget);
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });
}
