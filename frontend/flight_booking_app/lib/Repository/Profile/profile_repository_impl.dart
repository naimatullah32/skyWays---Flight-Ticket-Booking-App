import '../../Data/Network/base_api_service.dart';
import '../../Models/user_model/user_model.dart';
import '../../Services/Storage/storage_service.dart';
import '../../Utils/AppUrls/app_urls.dart';
import 'profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final BaseApiService _api;
  final StorageService _storage;

  ProfileRepositoryImpl({
    required BaseApiService api,
    required StorageService storage,
  })  : _api = api,
        _storage = storage;

  @override
  Future<UserModel> getProfile() async {
    final response = await _api.get(AppUrls.profile);
    final user = UserModel.fromJson(
        Map<String, dynamic>.from(response['data']['user']));
    await _storage.saveUser(user.toJson());
    return user;
  }

  @override
  Future<UserModel> updateProfile({String? name, String? phone}) async {
    final response = await _api.put(AppUrls.profile, body: {
      if (name != null) 'name': name.trim(),
      if (phone != null) 'phone': phone.trim(),
    });
    final user = UserModel.fromJson(
        Map<String, dynamic>.from(response['data']['user']));
    await _storage.saveUser(user.toJson());
    return user;
  }

  @override
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _api.put(AppUrls.changePassword, body: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    return response['message']?.toString() ?? 'Password changed';
  }
}