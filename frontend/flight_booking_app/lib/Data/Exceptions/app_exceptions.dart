/// Base class — har custom exception isi se extend hogi.
class AppException implements Exception {
  final String message;
  final String prefix;

  AppException([this.message = 'Something went wrong', this.prefix = '']);

  @override
  String toString() => message;
}

/// Internet nahi hai / server reachable nahi
class NetworkException extends AppException {
  NetworkException([String message = 'No internet connection'])
      : super(message, 'Network Error: ');
}

/// Request timeout
class TimeoutException extends AppException {
  TimeoutException([String message = 'Request timed out. Please try again'])
      : super(message, 'Timeout: ');
}

/// 400 / 422 — galat data bheja gaya
class BadRequestException extends AppException {
  BadRequestException([String message = 'Invalid request'])
      : super(message, 'Bad Request: ');
}

/// 401 / 403 — token invalid ya expire
class UnauthorisedException extends AppException {
  UnauthorisedException([String message = 'Session expired. Please login again'])
      : super(message, 'Unauthorised: ');
}

/// 404
class NotFoundException extends AppException {
  NotFoundException([String message = 'Requested data not found'])
      : super(message, 'Not Found: ');
}

/// 500+
class ServerException extends AppException {
  ServerException([String message = 'Server error. Please try later'])
      : super(message, 'Server Error: ');
}

/// JSON parsing fail
class DataFormatException extends AppException {
  DataFormatException([String message = 'Unable to process server response'])
      : super(message, 'Format Error: ');
}

/// User ne request cancel kar di
class RequestCancelledException extends AppException {
  RequestCancelledException([String message = 'Request cancelled'])
      : super(message, 'Cancelled: ');
}

/// Cache / local storage
class CacheException extends AppException {
  CacheException([String message = 'Local storage error'])
      : super(message, 'Cache Error: ');
}