import '../../Models/user_model/user_model.dart';

abstract class ProfileRepository {
  Future<UserModel> getProfile();

  Future<UserModel> updateProfile({
    String? name,
    String? phone,
  });

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}