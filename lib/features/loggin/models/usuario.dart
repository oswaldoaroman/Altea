/// Modelo del usuario autenticado.
///
/// Contrato con el backend:
/// `GET /usuarios/me` y `POST /usuarios/login` devuelven este shape.
class Usuario {
  final int id;
  final String nombre;
  final String correo;
  final DateTime fechaNacimiento;
  final String genero;
  final DateTime fechaRegistro;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.fechaNacimiento,
    required this.genero,
    required this.fechaRegistro,
  });

  // ==========================================================
  // JSON
  // ==========================================================

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: (json['id_usuario'] as num).toInt(),
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      fechaNacimiento: DateTime.parse(json['fecha_nacimiento'] as String),
      genero: json['genero'] as String,
      fechaRegistro: DateTime.parse(json['fecha_registro'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_usuario': id,
      'nombre': nombre,
      'correo': correo,
      'fecha_nacimiento': fechaNacimiento.toIso8601String(),
      'genero': genero,
      'fecha_registro': fechaRegistro.toIso8601String(),
    };
  }

  // ==========================================================
  // DEBUG
  // ==========================================================

  @override
  String toString() => 'Usuario(id: $id, nombre: $nombre, correo: $correo)';
}
