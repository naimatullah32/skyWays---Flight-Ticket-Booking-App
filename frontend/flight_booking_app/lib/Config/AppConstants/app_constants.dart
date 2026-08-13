class AppConstants {
  AppConstants._();

  static const String appName = 'SkyWays';
  static const String appTagline = 'Fly Smarter. Book Faster.';

  // Spacing scale
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;

  // Radius scale
  static const double radiusSm = 8.0;
  static const double radiusMd = 14.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 28.0;

  // Sizes
  static const double buttonHeight = 54.0;
  static const double fieldHeight = 56.0;

  // Durations
  static const Duration shortAnim = Duration(milliseconds: 250);
  static const Duration mediumAnim = Duration(milliseconds: 500);
  static const Duration splashDelay = Duration(seconds: 3);

  // Storage keys
  static const String keyToken = 'AUTH_TOKEN';
  static const String keyUser = 'USER_DATA';
  static const String keyOnboarding = 'ONBOARDING_DONE';
  static const String keyThemeMode = 'THEME_MODE';
  static const String keyRecentSearches = 'RECENT_SEARCHES';
  static const String keySavedPassenger = 'SAVED_PASSENGER';

  // Assets
  static const String imagePath = 'assets/images';
  static const String iconPath = 'assets/icons';
  static const String lottiePath = 'assets/lottie';
}