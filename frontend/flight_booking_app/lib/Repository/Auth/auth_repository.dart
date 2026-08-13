import '../../Data/Response/auth_response.dart';
import '../../Models/user_model/user_model.dart';

abstract class AuthRepository {
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<AuthResponse> login({
    required String email,
    required String password,
  });

  Future<String> forgotPassword({required String email});

  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  Future<UserModel> getProfile();

  Future<void> logout();

  Future<UserModel?> getCachedUser();

  Future<bool> isLoggedIn();
}