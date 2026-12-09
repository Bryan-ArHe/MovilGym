class MembresiaModel {
  final int id;
  final String usuarioId;
  final String gimnasioNombre;
  final String gimnasioDireccion;
  final int diasTotales;
  final int ingresosConsumidos;
  final int ingresosRestantes;
  final String fechaInicio;
  final String fechaVencimiento;
  final List<String> ingresosRegistrados;
  final bool atiendeDomingos;
  final String estado;
  final bool puedeIngresarHoy;
  final String? motivoBloqueo;

  MembresiaModel({
    required this.id,
    required this.usuarioId,
    required this.gimnasioNombre,
    required this.gimnasioDireccion,
    required this.diasTotales,
    required this.ingresosConsumidos,
    required this.ingresosRestantes,
    required this.fechaInicio,
    required this.fechaVencimiento,
    required this.ingresosRegistrados,
    required this.atiendeDomingos,
    required this.estado,
    required this.puedeIngresarHoy,
    this.motivoBloqueo,
  });

  factory MembresiaModel.fromJson(Map<String, dynamic> json) {
    return MembresiaModel(
      id: json['id'] as int,
      usuarioId: json['usuario_id'].toString(),
      gimnasioNombre: json['gimnasio_nombre'] ?? 'Elevation Gym',
      gimnasioDireccion: json['gimnasio_direccion'] ?? '4° y 5° anillo Colorada · C/ Cunumisita',
      diasTotales: json['dias_totales'] ?? 30,
      ingresosConsumidos: json['ingresos_consumidos'] ?? 0,
      ingresosRestantes: json['ingresos_restantes'] ?? 30,
      fechaInicio: json['fecha_inicio'] ?? '',
      fechaVencimiento: json['fecha_vencimiento'] ?? '',
      ingresosRegistrados: List<String>.from(json['ingresos_registrados'] ?? []),
      atiendeDomingos: json['atiende_domingos'] ?? false,
      estado: json['estado'] ?? 'activa',
      puedeIngresarHoy: json['puede_ingresar_hoy'] ?? false,
      motivoBloqueo: json['motivo_bloqueo'],
    );
  }
}