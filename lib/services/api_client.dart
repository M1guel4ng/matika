import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

/// Resuelve la URL base del backend según la plataforma en ejecución.
String resolveApiBaseUrl() {
  const String defined = String.fromEnvironment('API_BASE_URL');
  if (defined.isNotEmpty) {
    return defined;
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000/api/v1';
  }
  return 'http://127.0.0.1:8000/api/v1';
}

/// Cliente HTTP Dio centralizado con interceptor para adjuntar el token JWT.
class ApiClient {
  ApiClient({String? baseUrl})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? resolveApiBaseUrl(),
            connectTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 8),
            headers: const <String, String>{
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          final String? token = _token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
  String? _token;

  void setAuthToken(String? token) {
    _token = token;
  }
}
