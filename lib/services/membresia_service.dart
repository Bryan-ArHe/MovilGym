import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/membresia_model.dart';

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

  Future<MembresiaModel> activarPase({int diasTotales = 30}) async {
    final res = await _client.dio.post(
      ApiConstants.membresiaAsignar,
      data: {
        'gimnasio_nombre': 'Elevation Gym',
        'gimnasio_direccion': '4° y 5° anillo Colorada · C/ Cunumisita',
        'dias_totales': diasTotales,
        'atiende_domingos': false,
      },
    );
    return MembresiaModel.fromJson(res.data as Map<String, dynamic>);
  }
}