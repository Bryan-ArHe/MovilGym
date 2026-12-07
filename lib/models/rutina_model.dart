class EjercicioResumen {
  final int id;
  final String nombre;
  final String grupoMuscular;
  final String mecanica;
  final String? equipoRequerido;
  final String? gifUrl;

  EjercicioResumen({
    required this.id,
    required this.nombre,
    required this.grupoMuscular,
    required this.mecanica,
    this.equipoRequerido,
    this.gifUrl,
  });

  factory EjercicioResumen.fromJson(Map<String, dynamic> json) {
    return EjercicioResumen(
      id: json['id'],
      nombre: json['nombre'],
      grupoMuscular: json['grupo_muscular'],
      mecanica: json['mecanica'],
      equipoRequerido: json['equipo_requerido'],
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
  final EjercicioResumen ejercicio;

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
  });

  factory RutinaEjercicioModel.fromJson(Map<String, dynamic> json) {
    return RutinaEjercicioModel(
      id: json['id'],
      diaNumero: json['dia_numero'],
      orden: json['orden'],
      seriesObjetivo: json['series_objetivo'],
      repsMin: json['reps_min'],
      repsMax: json['reps_max'],
      rirObjetivo: json['rir_objetivo'],
      tempo: json['tempo'],
      descansoSegundos: json['descanso_segundos'],
      notasTecnicas: json['notas_tecnicas'],
      ejercicio: EjercicioResumen.fromJson(json['ejercicio']),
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
      id: json['id'],
      usuarioId: json['usuario_id'],
      nombre: json['nombre'],
      splitTipo: json['split_tipo'],
      activa: json['activa'],
      ejercicios: (json['ejercicios'] as List)
          .map((e) => RutinaEjercicioModel.fromJson(e))
          .toList(),
    );
  }
}