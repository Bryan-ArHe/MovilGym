class PerfilResumenAnamnesis {
  final String? objetivoPrincipal;
  final String? nivelId;
  final int? diasSemana;
  final int? minutosPorSesion;
  final String? equipamientoDisponible;
  final List<String> zonasLesion;

  PerfilResumenAnamnesis({
    this.objetivoPrincipal,
    this.nivelId,
    this.diasSemana,
    this.minutosPorSesion,
    this.equipamientoDisponible,
    this.zonasLesion = const [],
  });

  factory PerfilResumenAnamnesis.fromJson(Map<String, dynamic> json) {
    return PerfilResumenAnamnesis(
      objetivoPrincipal: json['objetivo_principal'],
      nivelId: json['nivel_id'],
      diasSemana: json['dias_semana'],
      minutosPorSesion: json['minutos_por_sesion'],
      equipamientoDisponible: json['equipamiento_disponible'],
      zonasLesion: (json['zonas_lesion'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

class PerfilResumenMembresia {
  final String gimnasioNombre;
  final bool activa;
  final int diasTotales;
  final int diasUsados;
  final int diasRestantes;
  final DateTime fechaInicio;
  final DateTime fechaVencimiento;
  final String metodoPago;
  final int monto;

  PerfilResumenMembresia({
    required this.gimnasioNombre,
    required this.activa,
    required this.diasTotales,
    required this.diasUsados,
    required this.diasRestantes,
    required this.fechaInicio,
    required this.fechaVencimiento,
    required this.metodoPago,
    required this.monto,
  });

  factory PerfilResumenMembresia.fromJson(Map<String, dynamic> json) {
    return PerfilResumenMembresia(
      gimnasioNombre: json['gimnasio_nombre'] ?? '',
      activa: json['activa'] ?? false,
      diasTotales: json['dias_totales'] ?? 0,
      diasUsados: json['dias_usados'] ?? 0,
      diasRestantes: json['dias_restantes'] ?? 0,
      fechaInicio: DateTime.parse(json['fecha_inicio']),
      fechaVencimiento: DateTime.parse(json['fecha_vencimiento']),
      metodoPago: json['metodo_pago'] ?? 'efectivo',
      monto: json['monto'] ?? 0,
    );
  }
}

class PerfilModel {
  final String id;
  final String nombres;
  final String apellidos;
  final String email;
  final String rol;
  final bool activo;
  final DateTime fechaCreacion;
  final PerfilResumenAnamnesis? anamnesis;
  final bool tieneRutinaActiva;
  final String? nombreRutinaActiva;
  final PerfilResumenMembresia? membresia;

  PerfilModel({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.email,
    required this.rol,
    required this.activo,
    required this.fechaCreacion,
    this.anamnesis,
    this.tieneRutinaActiva = false,
    this.nombreRutinaActiva,
    this.membresia,
  });

  String get nombreCompleto => '$nombres $apellidos'.trim();

  factory PerfilModel.fromJson(Map<String, dynamic> json) {
    return PerfilModel(
      id: json['id'].toString(),
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      email: json['email'] ?? '',
      rol: json['rol'] ?? 'cliente',
      activo: json['activo'] ?? true,
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      anamnesis: json['anamnesis'] != null
          ? PerfilResumenAnamnesis.fromJson(json['anamnesis'])
          : null,
      tieneRutinaActiva: json['tiene_rutina_activa'] ?? false,
      nombreRutinaActiva: json['nombre_rutina_activa'],
      membresia: json['membresia'] != null
          ? PerfilResumenMembresia.fromJson(json['membresia'])
          : null,
    );
  }
}