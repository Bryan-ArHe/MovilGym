import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../core/storage/token_storage.dart';
import '../models/usuario_model.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  Future<bool> login(String email, String password) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.login,
        data: {'username': email, 'password': password},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final token = response.data['access_token'];
      if (token != null) {
        await TokenStorage.saveToken(token);
        return true;
      }
      return false;
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Error al iniciar sesión');
    }
  }

  Future<UsuarioModel> register({
    required String nombres,
    required String apellidos,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.register,
        data: {
          'nombres': nombres,
          'apellidos': apellidos,
          'email': email,
          'password': password,
        },
      );
      return UsuarioModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Error al registrar usuario');
    }
  }

  Future<UsuarioModel> getMe() async {
    final response = await _client.dio.get(ApiConstants.me);
    return UsuarioModel.fromJson(response.data);
  }

  Future<bool> tieneAnamnesis() async {
    try {
      await _client.dio.get(ApiConstants.anamnesisMe);
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return false;
      rethrow;
    }
  }

  Future<void> logout() async {
    await TokenStorage.deleteToken();
  }
}