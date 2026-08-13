abstract class BaseApiService {
  Future<dynamic> get(String url, {Map<String, dynamic>? query});

  Future<dynamic> post(String url, {dynamic body});

  Future<dynamic> put(String url, {dynamic body});

  Future<dynamic> patch(String url, {dynamic body});

  Future<dynamic> delete(String url, {dynamic body});
}