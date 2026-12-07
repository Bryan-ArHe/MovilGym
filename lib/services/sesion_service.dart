import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/sesion_model.dart';

class SesionService {
  final ApiClient _client = ApiClient();

  Future<dynamic> registrarSesion(SesionCreateModel sesion) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.sesiones,
        data: sesion.toJson(),
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['detail'] ?? 'Error al guardar la sesión de entrenamiento',
      );
    }
  }
}