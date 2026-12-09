import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/membresia_model.dart';
import '../models/panel_dueno_model.dart';

class MembresiaService {
  final _client = ApiClient();

  Future<MembresiaModel?> obtenerActiva() async {
    try {
      final res = await _client.dio.get(ApiConstants.membresiaActiva);
      return MembresiaModel.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<MembresiaModel> registrarCheckIn() async {
    final res = await _client.dio.post(ApiConstants.membresiaCheckIn);
    return MembresiaModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<PanelDuenoModel> obtenerPanelDueno() async {
    final res = await _client.dio.get(ApiConstants.membresiaPanelAdmin);
    return PanelDuenoModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<MembresiaModel> activarPaseParaAlumno({
    required String usuarioId,
    required String metodoPago, // 'efectivo' | 'qr'
    int diasTotales = 30,
    int monto = 0,
  }) async {
    final res = await _client.dio.post(
      ApiConstants.membresiaAsignar,
      data: {
        'usuario_id': usuarioId,
        'dias_totales': diasTotales,
        'atiende_domingos': false,
        'metodo_pago': metodoPago,
        'monto': monto,
      },
    );
    return MembresiaModel.fromJson(res.data as Map<String, dynamic>);
  }
}