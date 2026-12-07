class UsuarioModel {
  final String id;
  final String nombres;
  final String apellidos;
  final String email;
  final bool activo;
  final String rolNombre;

  UsuarioModel({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.email,
    required this.activo,
    required this.rolNombre,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      id: json['id'],
      nombres: json['nombres'],
      apellidos: json['apellidos'],
      email: json['email'],
      activo: json['activo'],
      rolNombre: json['rol_nombre'],
    );
  }
}