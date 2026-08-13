import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../Exceptions/app_exceptions.dart';
import 'base_api_service.dart';
import 'dio_client.dart';

class NetworkApiService implements BaseApiService {
  final DioClient _client;
  final Connectivity _connectivity;

  NetworkApiService({
    required DioClient client,
    Connectivity? connectivity,
  })  : _client = client,
        _connectivity = connectivity ?? Connectivity();

  Future<void> _checkConnection() async {
    final result = await _connectivity.checkConnectivity();
    final offline = result.isEmpty || result.contains(ConnectivityResult.none);
    if (offline) {
      throw NetworkException('No internet connection');
    }
  }

  Future<dynamic> _request(Future<Response> Function() call) async {
    await _checkConnection();
    try {
      final response = await call();
      return response.data;
    } on DioException catch (e) {
      throw DioClient.handleDioError(e);
    } on FormatException {
      throw DataFormatException();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(e.toString());
    }
  }

  @override
  Future<dynamic> get(String url, {Map<String, dynamic>? query}) =>
      _request(() => _client.dio.get(url, queryParameters: query));

  @override
  Future<dynamic> post(String url, {dynamic body}) =>
      _request(() => _client.dio.post(url, data: body));

  @override
  Future<dynamic> put(String url, {dynamic body}) =>
      _request(() => _client.dio.put(url, data: body));

  @override
  Future<dynamic> patch(String url, {dynamic body}) =>
      _request(() => _client.dio.patch(url, data: body));

  @override
  Future<dynamic> delete(String url, {dynamic body}) =>
      _request(() => _client.dio.delete(url, data: body));
}