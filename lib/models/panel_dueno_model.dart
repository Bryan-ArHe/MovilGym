class AlumnoAdminItem {
  final String usuarioId;
  final String nombreCompleto;
  final String email;
  final String estado;
  final int ingresosConsumidos;
  final int ingresosRestantes;
  final int diasTotales;
  final String? fechaVencimiento;
  final String? metodoPago;

  AlumnoAdminItem({
    required this.usuarioId,
    required this.nombreCompleto,
    required this.email,
    required this.estado,
    required this.ingresosConsumidos,
    required this.ingresosRestantes,
    required this.diasTotales,
    this.fechaVencimiento,
    this.metodoPago,
  });

  factory AlumnoAdminItem.fromJson(Map<String, dynamic> json) {
    return AlumnoAdminItem(
      usuarioId: json['usuario_id'].toString(),
      nombreCompleto: json['nombre_completo'] ?? '',
      email: json['email'] ?? '',
      estado: json['estado'] ?? 'sin_membresia',
      ingresosConsumidos: json['ingresos_consumidos'] ?? 0,
      ingresosRestantes: json['ingresos_restantes'] ?? 0,
      diasTotales: json['dias_totales'] ?? 30,
      fechaVencimiento: json['fecha_vencimiento'],
      metodoPago: json['metodo_pago'],
    );
  }
}

class PanelDuenoModel {
  final int totalActivos;
  final int totalPorVencer;
  final int totalSinMembresia;
  final int ingresosHoy;
  final List<AlumnoAdminItem> alumnos;

  PanelDuenoModel({
    required this.totalActivos,
    required this.totalPorVencer,
    required this.totalSinMembresia,
    required this.ingresosHoy,
    required this.alumnos,
  });

  factory PanelDuenoModel.fromJson(Map<String, dynamic> json) {
    return PanelDuenoModel(
      totalActivos: json['total_activos'] ?? 0,
      totalPorVencer: json['total_por_vencer'] ?? 0,
      totalSinMembresia: json['total_sin_membresia'] ?? 0,
      ingresosHoy: json['ingresos_hoy'] ?? 0,
      alumnos: (json['alumnos'] as List? ?? [])
          .map((e) => AlumnoAdminItem.fromJson(e))
          .toList(),
    );
  }
}