import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/progreso_model.dart';

class ProgresoService {
  final ApiClient _client = ApiClient();

  Future<ProgresoResumenModel> obtenerResumen() async {
    try {
      final response = await _client.dio.get(ApiConstants.resumenProgreso);
      return ProgresoResumenModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['detail'] ?? 'No se pudo cargar el resumen de progreso',
      );
    }
  }

  Future<void> registrarEvaluacion(EvaluacionCreateModel datos) async {
    try {
      await _client.dio.post(
        ApiConstants.evaluaciones,
        data: datos.toJson(),
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['detail'] ?? 'Error al guardar la evaluación corporal',
      );
    }
  }
}