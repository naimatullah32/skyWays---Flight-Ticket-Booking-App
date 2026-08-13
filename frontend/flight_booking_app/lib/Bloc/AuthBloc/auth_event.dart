import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  final String password;
  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });
  @override
  List<Object?> get props => [name, email, phone, password];
}

class AuthForgotPasswordRequested extends AuthEvent {
  final String email;
  const AuthForgotPasswordRequested(this.email);
  @override
  List<Object?> get props => [email];
}

class AuthResetPasswordRequested extends AuthEvent {
  final String email;
  final String otp;
  final String newPassword;
  const AuthResetPasswordRequested({
    required this.email,
    required this.otp,
    required this.newPassword,
  });
  @override
  List<Object?> get props => [email, otp, newPassword];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthUserLoaded extends AuthEvent {
  const AuthUserLoaded();
}

/// Password ki aankh wala icon — UI state bhi Bloc ke through
class AuthPasswordVisibilityToggled extends AuthEvent {
  final bool isConfirmField;
  const AuthPasswordVisibilityToggled({this.isConfirmField = false});
  @override
  List<Object?> get props => [isConfirmField];
}

/// Error dikhane ke baad clear karne ke liye
class AuthStatusReset extends AuthEvent {
  const AuthStatusReset();
}