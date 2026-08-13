class AppUrls {
  AppUrls._();

  // Android emulator ke liye 10.0.2.2, real device pe apna PC ka LAN IP
  static const String baseUrl = 'http://localhost:5000/api';

  // Auth
  static const String register = '$baseUrl/auth/register';
  static const String login = '$baseUrl/auth/login';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String profile = '$baseUrl/auth/profile';

  // Flights
  static const String flights = '$baseUrl/flights';
  static const String searchFlights = '$baseUrl/flights/search';
  static String flightDetails(String id) => '$baseUrl/flights/$id';

  // Bookings
  static const String bookings = '$baseUrl/bookings';
  static String cancelBooking(String id) => '$baseUrl/bookings/$id/cancel';

  // Notifications
  static const String notifications = '$baseUrl/notifications';
  static String readNotification(String id) => '$baseUrl/notifications/$id/read';

  static const String verifyToken = '$baseUrl/auth/verify-token';
  static const String resetPassword = '$baseUrl/auth/reset-password';
  static const String logout = '$baseUrl/auth/logout';
  static const String changePassword = '$baseUrl/auth/change-password';
  static const String popularDestinations = '$baseUrl/flights/popular';
  static const String recommendedFlights = '$baseUrl/flights/recommended';
  static const String airports = '$baseUrl/flights/airports';
  static const String filterMeta = '$baseUrl/flights/filter-meta';
  static const String bookingQuote = '$baseUrl/bookings/quote';
  static String bookingDetails(String id) => '$baseUrl/bookings/$id';
  static const String bookingStats = '$baseUrl/bookings/stats';
  static const String readAllNotifications = '$baseUrl/notifications/read-all';
  static const String clearNotifications = '$baseUrl/notifications/clear-all';
  static String deleteNotification(String id) => '$baseUrl/notifications/$id';
}