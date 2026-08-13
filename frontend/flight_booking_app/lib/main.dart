import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'Bloc/AuthBloc/auth_bloc.dart';
import 'Bloc/AuthBloc/auth_event.dart';
import 'Bloc/ThemeBloc/theme_bloc.dart';
import 'Bloc/ThemeBloc/theme_event.dart';
import 'Bloc/ThemeBloc/theme_state.dart';
import 'Config/AppConstants/app_constants.dart';
import 'Config/AppRoutes/app_routes.dart';
import 'Config/AppRoutes/routes_name.dart';
import 'Config/AppThemes/app_themes.dart';
import 'Repository/Auth/auth_repository.dart';
import 'Services/Storage/storage_service.dart';
import 'Utils/Helpers/app_bloc_observer.dart';
import 'Utils/Helpers/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();

  await setupLocator();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(
          create: (_) => ThemeBloc(storage: getIt<StorageService>())
            ..add(const ThemeLoaded()),
        ),
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(repository: getIt<AuthRepository>())
            ..add(const AuthUserLoaded()),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppThemes.lightTheme,
            darkTheme: AppThemes.darkTheme,
            themeMode: themeState.themeMode,
            initialRoute: RoutesName.splash,
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }
}