class SerieRegistroModel {
  final int ejercicioId;
  final int numeroSerie;
  final double pesoKg;
  final int repeticionesLogradas;
  final int rirReal;
  final bool completada;

  SerieRegistroModel({
    required this.ejercicioId,
    required this.numeroSerie,
    required this.pesoKg,
    required this.repeticionesLogradas,
    required this.rirReal,
    this.completada = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'ejercicio_id': ejercicioId,
      'numero_serie': numeroSerie,
      'peso_kg': pesoKg,
      'repeticiones_reales': repeticionesLogradas,
      'rir_real': rirReal,
      'completada': completada,
    };
  }
}

class SesionCreateModel {
  final int rutinaId;
  final int diaNumero;
  final int duracionMinutos;
  final int? fatigaPercibida;
  final String? notas;
  final List<SerieRegistroModel> series;

  SesionCreateModel({
    required this.rutinaId,
    required this.diaNumero,
    required this.duracionMinutos,
    this.fatigaPercibida,
    this.notas,
    required this.series,
  });

  Map<String, dynamic> toJson() {
    return {
      'rutina_id': rutinaId,
      'dia_numero': diaNumero,
      'duracion_minutos': duracionMinutos,
      'fatiga_percibida': fatigaPercibida,
      'notas': notas,
      'series': series.map((s) => s.toJson()).toList(),
    };
  }
}