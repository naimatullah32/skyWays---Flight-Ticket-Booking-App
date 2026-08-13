import 'package:equatable/equatable.dart';

import '../../Models/user_model/user_model.dart';
import '../../Utils/Enums/enums.dart';

/// Kaunsa kaam hua — UI ko sahi navigation decide karne me madad
enum AuthAction { none, login, register, forgotPassword, resetPassword, logout }

class AuthState extends Equatable {
  final Status status;
  final AuthAction action;
  final UserModel? user;
  final String message;
  final bool obscurePassword;
  final bool obscureConfirmPassword;

  const AuthState({
    this.status = Status.initial,
    this.action = AuthAction.none,
    this.user,
    this.message = '',
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
  });

  bool get isLoading => status == Status.loading;
  bool get isAuthenticated => user != null && user!.isEmpty == false;

  AuthState copyWith({
    Status? status,
    AuthAction? action,
    UserModel? user,
    String? message,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
  }) {
    return AuthState(
      status: status ?? this.status,
      action: action ?? this.action,
      user: user ?? this.user,
      message: message ?? this.message,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword:
      obscureConfirmPassword ?? this.obscureConfirmPassword,
    );
  }

  /// Logout ke baad user null karna hota hai — copyWith se nahi hota
  AuthState cleared() => AuthState(
    obscurePassword: obscurePassword,
    obscureConfirmPassword: obscureConfirmPassword,
  );

  @override
  List<Object?> get props => [
    status, action, user, message,
    obscurePassword, obscureConfirmPassword,
  ];
}