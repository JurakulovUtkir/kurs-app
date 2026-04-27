import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiClient {
  static const String baseUrl = 'https://kurs-api.genix.uz';

  final Dio dio;

  ApiClient() : dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Content-Type': 'application/json'},
        )) {
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        request: false,
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: false,
        error: true,
      ));
    }
  }

  /// Returns the `data` field from the wrapped response.
  /// Backend wraps everything as: { message, statusCode, data, error }
  static dynamic unwrap(Response<dynamic> resp) {
    final body = resp.data;
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }
}
