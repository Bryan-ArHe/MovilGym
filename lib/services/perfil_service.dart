import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/perfil_model.dart';

class PreferenciasUpdateResult {
  final String mensaje;
  final int diasSemana;
  final int minutosPorSesion;
  final bool requiereRegenerar;
  final int? nuevaRutinaId;

  PreferenciasUpdateResult({
    required this.mensaje,
    required this.diasSemana,
    required this.minutosPorSesion,
    required this.requiereRegenerar,
    this.nuevaRutinaId,
  });

  factory PreferenciasUpdateResult.fromJson(Map<String, dynamic> json) {
    return PreferenciasUpdateResult(
      mensaje: json['mensaje'] ?? 'Preferencias actualizadas',
      diasSemana: json['dias_semana'] ?? 3,
      minutosPorSesion: json['minutos_por_sesion'] ?? 60,
      requiereRegenerar: json['requiere_regenerar'] ?? false,
      nuevaRutinaId: json['nueva_rutina_id'],
    );
  }
}

class PerfilService {
  final ApiClient _client = ApiClient();

  Future<PerfilModel> obtenerPerfil() async {
    try {
      final response = await _client.dio.get(ApiConstants.perfilMe);
      return PerfilModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Error al cargar el perfil');
    }
  }

  Future<PerfilModel> actualizarPerfil({
    String? nombres,
    String? apellidos,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (nombres != null) data['nombres'] = nombres.trim();
      if (apellidos != null) data['apellidos'] = apellidos.trim();

      final response = await _client.dio.patch(
        ApiConstants.perfilMe,
        data: data,
      );
      return PerfilModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['detail'] ?? 'Error al actualizar el perfil',
      );
    }
  }

  Future<String> cambiarPassword({
    required String passwordActual,
    required String passwordNueva,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.perfilPassword,
        data: {
          'password_actual': passwordActual,
          'password_nueva': passwordNueva,
        },
      );
      return response.data['mensaje'] ?? 'Contraseña actualizada correctamente';
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['detail'] ?? 'Error al cambiar la contraseña',
      );
    }
  }

  Future<PreferenciasUpdateResult> actualizarPreferencias({
    int? diasSemana,
    int? minutosPorSesion,
    bool regenerarRutina = false,
  }) async {
    try {
      final data = <String, dynamic>{
        'regenerar_rutina': regenerarRutina,
      };
      if (diasSemana != null) data['dias_semana'] = diasSemana;
      if (minutosPorSesion != null) data['minutos_por_sesion'] = minutosPorSesion;

      final response = await _client.dio.patch(
        ApiConstants.perfilPreferencias,
        data: data,
      );
      return PreferenciasUpdateResult.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['detail'] ?? 'Error al actualizar preferencias',
      );
    }
  }
}