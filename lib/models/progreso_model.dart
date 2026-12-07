class EvaluacionCreateModel {
  final double pesoKg;
  final double? cinturaCm;
  final double? caderaCm;
  final double? brazoCm;
  final double? musloCm;
  final String? notas;

  EvaluacionCreateModel({
    required this.pesoKg,
    this.cinturaCm,
    this.caderaCm,
    this.brazoCm,
    this.musloCm,
    this.notas,
  });

  Map<String, dynamic> toJson() {
    return {
      'peso_kg': pesoKg,
      if (cinturaCm != null) 'cintura_cm': cinturaCm,
      if (caderaCm != null) 'cadera_cm': caderaCm,
      if (brazoCm != null) 'brazo_cm': brazoCm,
      if (musloCm != null) 'muslo_cm': musloCm,
      if (notas != null && notas!.isNotEmpty) 'notas': notas,
    };
  }
}

class EvaluacionItemModel {
  final int id;
  final String fecha;
  final double pesoKg;
  final double? cinturaCm;
  final double? caderaCm;
  final double? brazoCm;
  final double? musloCm;
  final String? notas;

  EvaluacionItemModel({
    required this.id,
    required this.fecha,
    required this.pesoKg,
    this.cinturaCm,
    this.caderaCm,
    this.brazoCm,
    this.musloCm,
    this.notas,
  });

  factory EvaluacionItemModel.fromJson(Map<String, dynamic> json) {
    return EvaluacionItemModel(
      id: json['id'] ?? 0,
      fecha: (json['fecha_medicion'] ?? '').toString(),
      pesoKg: (json['peso_kg'] as num).toDouble(),
      cinturaCm: json['cintura_cm'] != null
          ? (json['cintura_cm'] as num).toDouble()
          : null,
      caderaCm: json['cadera_cm'] != null
          ? (json['cadera_cm'] as num).toDouble()
          : null,
      brazoCm: json['brazo_cm'] != null
          ? (json['brazo_cm'] as num).toDouble()
          : null,
      musloCm: json['muslo_cm'] != null
          ? (json['muslo_cm'] as num).toDouble()
          : null,
      notas: json['notas'],
    );
  }
}

class ProgresoResumenModel {
  final int totalSesiones;
  final double volumenTotalKg;
  final double? pesoInicialKg;
  final double? pesoActualKg;
  final double? cambioPesoKg;
  final List<EvaluacionItemModel> historialEvaluaciones;

  ProgresoResumenModel({
    required this.totalSesiones,
    required this.volumenTotalKg,
    this.pesoInicialKg,
    this.pesoActualKg,
    this.cambioPesoKg,
    required this.historialEvaluaciones,
  });

  factory ProgresoResumenModel.fromJson(Map<String, dynamic> json) {
    final listaRaw = (json['evaluaciones'] ?? []) as List;
    return ProgresoResumenModel(
      totalSesiones: json['total_sesiones_completadas'] ?? 0,
      volumenTotalKg: (json['tonelaje_total_kg'] ?? 0).toDouble(),
      pesoInicialKg: json['peso_inicial_kg'] != null
          ? (json['peso_inicial_kg'] as num).toDouble()
          : null,
      pesoActualKg: json['peso_actual_kg'] != null
          ? (json['peso_actual_kg'] as num).toDouble()
          : null,
      cambioPesoKg: json['diferencia_peso_kg'] != null
          ? (json['diferencia_peso_kg'] as num).toDouble()
          : null,
      historialEvaluaciones: listaRaw
          .map((e) => EvaluacionItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}