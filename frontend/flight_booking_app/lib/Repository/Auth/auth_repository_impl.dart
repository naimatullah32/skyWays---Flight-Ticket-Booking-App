import '../../Data/Network/base_api_service.dart';
import '../../Data/Response/auth_response.dart';
import '../../Models/user_model/user_model.dart';
import '../../Services/Storage/storage_service.dart';
import '../../Utils/AppUrls/app_urls.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final BaseApiService _api;
  final StorageService _storage;

  AuthRepositoryImpl({
    required BaseApiService api,
    required StorageService storage,
  })  : _api = api,
        _storage = storage;

  /// Session save karna dono jagah (login/register) same hai
  Future<AuthResponse> _persist(Map<String, dynamic> json) async {
    final auth = AuthResponse.fromJson(json);
    await _storage.saveToken(auth.token);
    await _storage.saveUser(auth.user.toJson());
    return auth;
  }

  @override
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await _api.post(AppUrls.register, body: {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'password': password,
    });
    return _persist(response as Map<String, dynamic>);
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(AppUrls.login, body: {
      'email': email.trim().toLowerCase(),
      'password': password,
    });
    return _persist(response as Map<String, dynamic>);
  }

  @override
  Future<String> forgotPassword({required String email}) async {
    final response = await _api.post(AppUrls.forgotPassword, body: {
      'email': email.trim().toLowerCase(),
    });
    return response['message']?.toString() ?? 'Reset code sent';
  }

  @override
  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final response = await _api.post(AppUrls.resetPassword, body: {
      'email': email.trim().toLowerCase(),
      'otp': otp.trim(),
      'newPassword': newPassword,
    });
    return response['message']?.toString() ?? 'Password reset successfully';
  }

  @override
  Future<UserModel> getProfile() async {
    final response = await _api.get(AppUrls.profile);
    final user = UserModel.fromJson(response['data']['user']);
    await _storage.saveUser(user.toJson());
    return user;
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post(AppUrls.logout);
    } catch (_) {
      // Server fail ho to bhi local session clear karo
    }
    await _storage.clearSession();
  }

  @override
  Future<UserModel?> getCachedUser() async {
    final json = _storage.getUser();
    return json == null ? null : UserModel.fromJson(json);
  }

  @override
  Future<bool> isLoggedIn() => _storage.isLoggedIn;
}