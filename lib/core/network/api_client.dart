import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';

/// Thin HTTP client around the merchant mock API.
class ApiClient {
  ApiClient({Dio? dio, String? baseUrl})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                headers: {'Content-Type': 'application/json'},
              ),
            );

  final Dio _dio;
  String? token;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) {
    return _send(() => _dio.get(path, queryParameters: query, options: _options()));
  }

  Future<dynamic> post(String path, {Object? body}) {
    return _send(() => _dio.post(path, data: body, options: _options()));
  }

  Options _options() {
    return Options(
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      final data = response.data;
      if (data is Map && data['success'] == false) {
        throw ApiException(
          data['message']?.toString() ?? 'Request failed',
          statusCode: response.statusCode,
        );
      }
      if (data is Map && data.containsKey('data')) return data['data'];
      return data;
    } on DioException catch (error) {
      final payload = error.response?.data;
      if (payload is Map && payload['message'] != null) {
        throw ApiException(
          payload['message'].toString(),
          statusCode: error.response?.statusCode,
        );
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        throw ApiException(
          'Cannot reach the mock server. Start it with: dart run tool/mock_server.dart',
        );
      }
      throw ApiException('Something went wrong. Please try again.');
    }
  }
}
