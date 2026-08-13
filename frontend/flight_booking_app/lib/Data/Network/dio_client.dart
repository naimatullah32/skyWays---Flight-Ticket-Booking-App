import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../Services/Storage/storage_service.dart';
import '../../Utils/AppUrls/app_urls.dart';
import '../Exceptions/app_exceptions.dart';

class DioClient {
  final StorageService _storage;
  late final Dio dio;

  /// Token expire hone par app ko batane ke liye callback (Step 5 me use hoga)
  final VoidCallback? onUnauthorised;

  DioClient({required StorageService storage, this.onUnauthorised})
      : _storage = storage {
    dio = Dio(
      BaseOptions(
        baseUrl: AppUrls.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        // 4xx/5xx par bhi exception throw karo — hum khud handle karenge
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            onUnauthorised?.call();
          }
          handler.next(error);
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          compact: true,
          maxWidth: 100,
        ),
      );
    }
  }

  /// DioException ko humari readable AppException me convert karta hai
  static AppException handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:   // 👈 naya
        return TimeoutException();

      case DioExceptionType.cancel:
        return RequestCancelledException();

      case DioExceptionType.connectionError:
        return NetworkException(
          'Unable to reach server. Check your connection.',
        );

      case DioExceptionType.badCertificate:
        return NetworkException('Invalid server certificate');

      case DioExceptionType.badResponse:
        return _fromStatusCode(
          e.response?.statusCode,
          _extractMessage(e.response?.data),
        );

      default:   // 👈 unknown + koi bhi future type
        return NetworkException(
          'Unable to reach server. Check your connection.',
        );
    }
  }

  static AppException _fromStatusCode(int? code, String? serverMessage) {
    if (code == null) {
      return AppException(serverMessage ?? 'Something went wrong');
    }

    return switch (code) {
      400 || 422 => BadRequestException(serverMessage ?? 'Invalid request'),
      401 || 403 => UnauthorisedException(
          serverMessage ?? 'Session expired. Please login again'),
      404 => NotFoundException(serverMessage ?? 'Requested data not found'),
      409 => BadRequestException(serverMessage ?? 'Data already exists'),
      >= 500 => ServerException(serverMessage ?? 'Server error. Try later'),
      _ => AppException(serverMessage ?? 'Something went wrong'),
    };
  }

  /// Backend `{ "success": false, "message": "..." }` bhejta hai
  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error'];
      if (msg is String && msg.trim().isNotEmpty) return msg;
      if (msg is List && msg.isNotEmpty) return msg.first.toString();
    }
    if (data is String && data.trim().isNotEmpty && data.length < 200) {
      return data;
    }
    return null;
  }
}