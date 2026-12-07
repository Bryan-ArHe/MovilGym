class AnamnesisModel {
  final String fechaNacimiento; // Formato YYYY-MM-DD
  final String sexoBiologico; // 'M' o 'F'
  final double pesoInicialKg;
  final double estaturaCm;
  final String actividadLaboral;
  final bool parqApto;
  final List<String> zonasLesion;
  final bool experienciaPreviaFuerza;
  final String nivelId;
  final String objetivoPrincipal;
  final int diasSemana;
  final int minutosPorSesion;
  final String equipamientoDisponible;

  AnamnesisModel({
    required this.fechaNacimiento,
    required this.sexoBiologico,
    required this.pesoInicialKg,
    required this.estaturaCm,
    required this.actividadLaboral,
    required this.parqApto,
    required this.zonasLesion,
    required this.experienciaPreviaFuerza,
    required this.nivelId,
    required this.objetivoPrincipal,
    required this.diasSemana,
    required this.minutosPorSesion,
    required this.equipamientoDisponible,
  });

  Map<String, dynamic> toJson() {
    return {
      'fecha_nacimiento': fechaNacimiento,
      'sexo_biologico': sexoBiologico,
      'peso_inicial_kg': pesoInicialKg,
      'estatura_cm': estaturaCm,
      'actividad_laboral': actividadLaboral,
      'parq_apto': parqApto,
      'zonas_lesion': zonasLesion,
      'experiencia_previa_fuerza': experienciaPreviaFuerza,
      'nivel_id': nivelId,
      'objetivo_principal': objetivoPrincipal,
      'dias_semana': diasSemana,
      'minutos_por_sesion': minutosPorSesion,
      'equipamiento_disponible': equipamientoDisponible,
    };
  }
}