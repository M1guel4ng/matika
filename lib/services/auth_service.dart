import 'package:dio/dio.dart';
import 'package:matika/models/auth_models.dart';
import 'package:matika/services/api_client.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Servicio de autenticación conectado a `/api/v1/auth/*` usando Dio.
class AuthService {
  AuthService(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.dio
          .post<Map<String, dynamic>>(
            '/auth/login',
            data: <String, dynamic>{
              'correo': email.trim(),
              'password': password,
            },
          );
      final AuthSession session = AuthSession.fromJson(response.data!);
      _apiClient.setAuthToken(session.accessToken);
      return session;
    } on DioException catch (e) {
      throw AuthException(_extractErrorMessage(e));
    }
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String nivelPartida,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.dio
          .post<Map<String, dynamic>>(
            '/auth/register',
            data: <String, dynamic>{
              'nombre': name.trim(),
              'correo': email.trim(),
              'password': password,
              'nivel_partida': nivelPartida,
            },
          );
      final AuthSession session = AuthSession.fromJson(response.data!);
      _apiClient.setAuthToken(session.accessToken);
      return session;
    } on DioException catch (e) {
      throw AuthException(_extractErrorMessage(e));
    }
  }

  Future<AuthUser> getCurrentUser() async {
    try {
      final Response<Map<String, dynamic>> response = await _apiClient.dio
          .get<Map<String, dynamic>>('/auth/me');
      return AuthUser.fromJson(response.data!);
    } on DioException catch (e) {
      throw AuthException(_extractErrorMessage(e));
    }
  }

  void clearToken() {
    _apiClient.setAuthToken(null);
  }

  String _extractErrorMessage(DioException error) {
    final dynamic data = error.response?.data;
    if (data is Map<String, dynamic> && data['detail'] is String) {
      return data['detail'] as String;
    }
    if (error.response?.statusCode == 422) {
      return 'Verifica que el correo sea válido y la contraseña tenga al menos 8 caracteres.';
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'No se pudo conectar con el servidor (${_apiClient.dio.options.baseUrl}).';
    }
    return 'Ocurrió un error al autenticar. Intenta de nuevo.';
  }
}
