import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Data/Network/base_api_service.dart';
import '../../Data/Network/dio_client.dart';
import '../../Data/Network/network_api_service.dart';
import '../../Repository/Auth/auth_repository.dart';
import '../../Repository/Auth/auth_repository_impl.dart';
import '../../Repository/Booking/booking_repository.dart';
import '../../Repository/Booking/booking_repository_impl.dart';
import '../../Repository/Flights/flight_repository.dart';
import '../../Repository/Flights/flight_repository_impl.dart';
import '../../Repository/Home/home_repository.dart';
import '../../Repository/Home/home_repository_impl.dart';
import '../../Repository/Notification/notification_repository.dart';
import '../../Repository/Notification/notification_repository_impl.dart';
import '../../Repository/Profile/profile_repository.dart';
import '../../Repository/Profile/profile_repository_impl.dart';
import '../../Services/Splash/splash_service.dart';
import '../../Services/Storage/storage_service.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  // ---------- External ----------
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());

  // ---------- Services ----------
  getIt.registerLazySingleton<StorageService>(
        () => StorageService(prefs: getIt<SharedPreferences>()),
  );

  // ---------- Network ----------
  getIt.registerLazySingleton<DioClient>(
        () => DioClient(storage: getIt<StorageService>()),
  );

  getIt.registerLazySingleton<BaseApiService>(
        () => NetworkApiService(
      client: getIt<DioClient>(),
      connectivity: getIt<Connectivity>(),
    ),
  );
  getIt.registerLazySingleton<SplashService>(
        () => SplashService(
      storage: getIt<StorageService>(),
      api: getIt<BaseApiService>(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
      api: getIt<BaseApiService>(),
      storage: getIt<StorageService>(),
    ),
  );
  getIt.registerLazySingleton<BookingRepository>(
        () => BookingRepositoryImpl(
      api: getIt<BaseApiService>(),
      storage: getIt<StorageService>(),
    ),
  );

  getIt.registerLazySingleton<FlightRepository>(
        () => FlightRepositoryImpl(api: getIt<BaseApiService>()),
  );

  getIt.registerLazySingleton<HomeRepository>(
        () => HomeRepositoryImpl(
      api: getIt<BaseApiService>(),
      storage: getIt<StorageService>(),
    ),
  );

  getIt.registerLazySingleton<NotificationRepository>(
        () => NotificationRepositoryImpl(api: getIt<BaseApiService>()),
  );

  getIt.registerLazySingleton<ProfileRepository>(
        () => ProfileRepositoryImpl(
      api: getIt<BaseApiService>(),
      storage: getIt<StorageService>(),
    ),
  );

  // ---------- Repositories (Step 3+ me add honge) ----------
  // getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(...));
}