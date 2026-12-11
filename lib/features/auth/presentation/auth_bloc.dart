import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../domain/auth_validators.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {}

class AuthLoginSubmitted extends AuthEvent {
  AuthLoginSubmitted({
    required this.email,
    required this.password,
    required this.rememberMe,
  });

  final String email;
  final String password;
  final bool rememberMe;

  @override
  List<Object?> get props => [email, password, rememberMe];
}

class AuthForgotSubmitted extends AuthEvent {
  AuthForgotSubmitted(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}

class AuthLogoutRequested extends AuthEvent {}

enum AuthStatus { unknown, loading, authenticated, unauthenticated, failure }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.session,
    this.message,
  });

  final AuthStatus status;
  final AuthSession? session;
  final String? message;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    String? message,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: session ?? this.session,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, session?.token, message];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginSubmitted>(_onLogin);
    on<AuthForgotSubmitted>(_onForgot);
    on<AuthLogoutRequested>(_onLogout);
  }

  final AuthRepository _repository;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final session = await _repository.restore();
      if (session == null) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
      } else {
        emit(AuthState(status: AuthStatus.authenticated, session: session));
      }
    } catch (_) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onLogin(AuthLoginSubmitted event, Emitter<AuthState> emit) async {
    final emailError = AuthValidators.email(event.email);
    final passwordError = AuthValidators.password(event.password);
    if (emailError != null || passwordError != null) {
      emit(AuthState(
        status: AuthStatus.failure,
        message: emailError ?? passwordError,
      ));
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, message: null));
    try {
      final session = await _repository.login(event.email, event.password);
      await _repository.persist(session, remember: event.rememberMe);
      emit(AuthState(status: AuthStatus.authenticated, session: session));
    } on ApiException catch (error) {
      emit(AuthState(status: AuthStatus.failure, message: error.message));
    } catch (_) {
      emit(const AuthState(
        status: AuthStatus.failure,
        message: 'Unable to log in. Please try again.',
      ));
    }
  }

  Future<void> _onForgot(AuthForgotSubmitted event, Emitter<AuthState> emit) async {
    final emailError = AuthValidators.email(event.email);
    if (emailError != null) {
      emit(state.copyWith(status: AuthStatus.failure, message: emailError));
      return;
    }
    try {
      await _repository.forgotPassword(event.email);
      emit(state.copyWith(
        status: state.status == AuthStatus.authenticated
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated,
        message: 'Reset instructions sent to your email.',
      ));
    } on ApiException catch (error) {
      emit(state.copyWith(status: AuthStatus.failure, message: error.message));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _repository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
