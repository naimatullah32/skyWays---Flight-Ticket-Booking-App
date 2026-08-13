import '../../Data/Network/base_api_service.dart';
import '../../Models/user_model/user_model.dart';
import '../../Utils/AppUrls/app_urls.dart';
import '../Storage/storage_service.dart';

/// Splash pe user ka rasta decide karta hai
enum SplashDestination { onboarding, login, home }

class SplashResult {
  final SplashDestination destination;
  final UserModel? user;

  const SplashResult(this.destination, {this.user});
}

class SplashService {
  final StorageService _storage;
  final BaseApiService _api;

  SplashService({
    required StorageService storage,
    required BaseApiService api,
  })  : _storage = storage,
        _api = api;

  Future<SplashResult> resolveDestination() async {
    // 1. Onboarding dekha hai?
    if (!_storage.isOnboardingDone) {
      return const SplashResult(SplashDestination.onboarding);
    }

    // 2. Token hai?
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) {
      return const SplashResult(SplashDestination.login);
    }

    // 3. Token abhi valid hai? (server se confirm)
    try {
      final response = await _api.get(AppUrls.verifyToken);
      final user = UserModel.fromJson(response['data']['user']);
      await _storage.saveUser(user.toJson());
      return SplashResult(SplashDestination.home, user: user);
    } catch (_) {
      // Token expire / server down → cached user se offline chalao
      final cached = _storage.getUser();
      if (cached != null) {
        return SplashResult(
          SplashDestination.home,
          user: UserModel.fromJson(cached),
        );
      }
      await _storage.clearSession();
      return const SplashResult(SplashDestination.login);
    }
  }
}