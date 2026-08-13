import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/Exceptions/app_exceptions.dart';
import '../../Repository/Auth/auth_repository.dart';
import '../../Utils/Enums/enums.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc({required AuthRepository repository})
      : _repository = repository,
        super(const AuthState()) {
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthForgotPasswordRequested>(_onForgotPassword);
    on<AuthResetPasswordRequested>(_onResetPassword);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthUserLoaded>(_onUserLoaded);
    on<AuthPasswordVisibilityToggled>(_onToggleVisibility);
    on<AuthStatusReset>(_onStatusReset);
  }

  Future<void> _onLogin(
      AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: Status.loading, action: AuthAction.login));
    try {
      final auth = await _repository.login(
        email: event.email,
        password: event.password,
      );
      emit(state.copyWith(
        status: Status.success,
        action: AuthAction.login,
        user: auth.user,
        message: 'Welcome back, ${auth.user.name.split(' ').first}!',
      ));
    } on AppException catch (e) {
      emit(state.copyWith(
        status: Status.failure,
        action: AuthAction.login,
        message: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: Status.failure,
        action: AuthAction.login,
        message: 'Something went wrong. Please try again.',
      ));
    }
  }

  Future<void> _onRegister(
      AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: Status.loading, action: AuthAction.register));
    try {
      final auth = await _repository.register(
        name: event.name,
        email: event.email,
        phone: event.phone,
        password: event.password,
      );
      emit(state.copyWith(
        status: Status.success,
        action: AuthAction.register,
        user: auth.user,
        message: 'Account created successfully!',
      ));
    } on AppException catch (e) {
      emit(state.copyWith(
        status: Status.failure,
        action: AuthAction.register,
        message: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: Status.failure,
        action: AuthAction.register,
        message: 'Something went wrong. Please try again.',
      ));
    }
  }

  Future<void> _onForgotPassword(
      AuthForgotPasswordRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(
        status: Status.loading, action: AuthAction.forgotPassword));
    try {
      final message = await _repository.forgotPassword(email: event.email);
      emit(state.copyWith(
        status: Status.success,
        action: AuthAction.forgotPassword,
        message: message,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(
        status: Status.failure,
        action: AuthAction.forgotPassword,
        message: e.message,
      ));
    }
  }

  Future<void> _onResetPassword(
      AuthResetPasswordRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(
        status: Status.loading, action: AuthAction.resetPassword));
    try {
      final message = await _repository.resetPassword(
        email: event.email,
        otp: event.otp,
        newPassword: event.newPassword,
      );
      emit(state.copyWith(
        status: Status.success,
        action: AuthAction.resetPassword,
        message: message,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(
        status: Status.failure,
        action: AuthAction.resetPassword,
        message: e.message,
      ));
    }
  }

  Future<void> _onLogout(
      AuthLogoutRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: Status.loading, action: AuthAction.logout));
    await _repository.logout();
    emit(state.cleared().copyWith(
      status: Status.success,
      action: AuthAction.logout,
      message: 'Logged out successfully',
    ));
  }

  Future<void> _onUserLoaded(
      AuthUserLoaded event, Emitter<AuthState> emit) async {
    final user = await _repository.getCachedUser();
    if (user != null) {
      emit(state.copyWith(user: user, status: Status.success));
    }
  }

  void _onToggleVisibility(
      AuthPasswordVisibilityToggled event, Emitter<AuthState> emit) {
    if (event.isConfirmField) {
      emit(state.copyWith(
          obscureConfirmPassword: !state.obscureConfirmPassword));
    } else {
      emit(state.copyWith(obscurePassword: !state.obscurePassword));
    }
  }

  void _onStatusReset(AuthStatusReset event, Emitter<AuthState> emit) {
    emit(state.copyWith(status: Status.initial, message: ''));
  }
}