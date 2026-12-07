import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/anamnesis_model.dart';

class AnamnesisService {
  final ApiClient _client = ApiClient();

  Future<void> guardarAnamnesis(AnamnesisModel datos) async {
    try {
      await _client.dio.post(
        ApiConstants.anamnesis,
        data: datos.toJson(),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Error al guardar anamnesis');
    }
  }
}