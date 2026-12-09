class EjercicioModel {
  final int id;
  final String nombre;
  final String grupoMuscular;
  final String patronMovimiento;
  final String mecanica;
  final String? equipoRequerido;
  final List<String> musculosSecundarios;
  final String? biomecanica;
  final List<String> instrucciones;
  final List<String> erroresComunes;
  final String? gifUrl;

  EjercicioModel({
    required this.id,
    required this.nombre,
    required this.grupoMuscular,
    this.patronMovimiento = 'general',
    required this.mecanica,
    this.equipoRequerido,
    this.musculosSecundarios = const [],
    this.biomecanica,
    this.instrucciones = const [],
    this.erroresComunes = const [],
    this.gifUrl,
  });

  factory EjercicioModel.fromJson(Map<String, dynamic> json) {
    return EjercicioModel(
      id: json['id'] as int,
      nombre: json['nombre'] ?? '',
      grupoMuscular: json['grupo_muscular'] ?? '',
      patronMovimiento: json['patron_movimiento'] ?? 'general',
      mecanica: json['mecanica'] ?? 'multiarticular',
      equipoRequerido: json['equipo_requerido'],
      musculosSecundarios: List<String>.from(json['musculos_secundarios'] ?? []),
      biomecanica: json['biomecanica'],
      instrucciones: List<String>.from(json['instrucciones'] ?? []),
      erroresComunes: List<String>.from(json['errores_comunes'] ?? []),
      gifUrl: json['gif_url'],
    );
  }
}

class RutinaEjercicioModel {
  final int id;
  final int diaNumero;
  final int orden;
  final int seriesObjetivo;
  final int repsMin;
  final int repsMax;
  final int rirObjetivo;
  final String? tempo;
  final int descansoSegundos;
  final String? notasTecnicas;
  final EjercicioModel ejercicio;
  final List<EjercicioModel> alternativas;

  RutinaEjercicioModel({
    required this.id,
    required this.diaNumero,
    required this.orden,
    required this.seriesObjetivo,
    required this.repsMin,
    required this.repsMax,
    required this.rirObjetivo,
    this.tempo,
    required this.descansoSegundos,
    this.notasTecnicas,
    required this.ejercicio,
    this.alternativas = const [],
  });

  factory RutinaEjercicioModel.fromJson(Map<String, dynamic> json) {
    return RutinaEjercicioModel(
      id: json['id'] as int,
      diaNumero: json['dia_numero'] as int,
      orden: json['orden'] as int,
      seriesObjetivo: json['series_objetivo'] as int,
      repsMin: json['reps_min'] as int,
      repsMax: json['reps_max'] as int,
      rirObjetivo: json['rir_objetivo'] as int,
      tempo: json['tempo'],
      descansoSegundos: json['descanso_segundos'] as int,
      notasTecnicas: json['notas_tecnicas'],
      ejercicio: EjercicioModel.fromJson(json['ejercicio'] as Map<String, dynamic>),
      alternativas: (json['alternativas'] as List<dynamic>? ?? [])
          .map((e) => EjercicioModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class RutinaModel {
  final int id;
  final String usuarioId;
  final String nombre;
  final String splitTipo;
  final bool activa;
  final List<RutinaEjercicioModel> ejercicios;

  RutinaModel({
    required this.id,
    required this.usuarioId,
    required this.nombre,
    required this.splitTipo,
    required this.activa,
    required this.ejercicios,
  });

  factory RutinaModel.fromJson(Map<String, dynamic> json) {
    return RutinaModel(
      id: json['id'] as int,
      usuarioId: json['usuario_id'].toString(),
      nombre: json['nombre'] ?? '',
      splitTipo: json['split_tipo'] ?? '',
      activa: json['activa'] ?? true,
      ejercicios: (json['ejercicios'] as List<dynamic>? ?? [])
          .map((e) => RutinaEjercicioModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}