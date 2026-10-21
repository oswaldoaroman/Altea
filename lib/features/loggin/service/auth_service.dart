import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:altea/core/service/backend_url.dart';

import '../models/usuario.dart';

// ==========================================================
// EXCEPCIONES
// ==========================================================

class AuthException implements Exception {
  final String mensaje;
  final String? codigo;

  AuthException(this.mensaje, {this.codigo});

  @override
  String toString() => mensaje;
}

// ==========================================================
// RESULTADO DE LOGIN / REGISTRO
// ==========================================================

class AuthResult {
  final String token;
  final Usuario usuario;

  const AuthResult({required this.token, required this.usuario});
}

// ==========================================================
// SERVICIO
// ==========================================================

/// Servicio de autenticación.
///
/// - Llama al backend (`/usuarios/registro`, `/usuarios/login`, `/usuarios/me`).
/// - Guarda el token y el usuario en `shared_preferences`.
class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _usuarioKey = 'auth_usuario';

  final http.Client _client;

  AuthService({http.Client? client}) : _client = client ?? http.Client();

  // ==========================================================
  // REGISTRO
  // ==========================================================

  Future<AuthResult> registrar({
    required String nombre,
    required String correo,
    required String password,
    required DateTime fechaNacimiento,
    required String genero,
  }) async {
    final url = Uri.parse('${defaultApiUrl()}/usuarios/registro');

    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': nombre,
        'correo': correo,
        'password': password,
        'fecha_nacimiento': _fechaAFormato(fechaNacimiento),
        'genero': genero,
      }),
    );

    return _procesarRespuestaAuth(response);
  }

  // ==========================================================
  // LOGIN
  // ==========================================================

  Future<AuthResult> login({
    required String correo,
    required String password,
  }) async {
    final url = Uri.parse('${defaultApiUrl()}/usuarios/login');

    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'password': password}),
    );

    return _procesarRespuestaAuth(response);
  }

  // ==========================================================
  // ME
  // ==========================================================

  Future<Usuario> me(String token) async {
    final url = Uri.parse('${defaultApiUrl()}/usuarios/me');

    final response = await _client.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 401) {
      throw AuthException('Sesión expirada', codigo: 'unauthorized');
    }

    if (response.statusCode != 200) {
      throw AuthException('Error al obtener usuario', codigo: 'server_error');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return Usuario.fromJson(json);
  }

  // ==========================================================
  // STORAGE
  // ==========================================================

  Future<void> guardarSesion(AuthResult result) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, result.token);
    await prefs.setString(_usuarioKey, jsonEncode(result.usuario.toJson()));
  }

  Future<AuthResult?> cargarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final usuarioJson = prefs.getString(_usuarioKey);

    if (token == null || usuarioJson == null) {
      return null;
    }

    try {
      final usuarioMap = jsonDecode(usuarioJson) as Map<String, dynamic>;
      return AuthResult(token: token, usuario: Usuario.fromJson(usuarioMap));
    } catch (_) {
      return null;
    }
  }

  Future<void> borrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_usuarioKey);
  }

  // ==========================================================
  // HELPERS
  // ==========================================================

  AuthResult _procesarRespuestaAuth(http.Response response) {
    Map<String, dynamic>? json;

    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw AuthException(
        'Respuesta inválida del servidor',
        codigo: 'invalid_response',
      );
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      final token = json['access_token'] as String;
      final usuarioJson = json['usuario'] as Map<String, dynamic>;

      return AuthResult(token: token, usuario: Usuario.fromJson(usuarioJson));
    }

    // Errores específicos.
    final detail = json['detail'];

    if (response.statusCode == 401) {
      throw AuthException(
        detail?.toString() ?? 'Credenciales incorrectas',
        codigo: 'unauthorized',
      );
    }

    if (response.statusCode == 409) {
      throw AuthException(
        detail?.toString() ?? 'El correo ya está registrado',
        codigo: 'conflict',
      );
    }

    if (response.statusCode == 422) {
      throw AuthException('Datos inválidos', codigo: 'validation_error');
    }

    throw AuthException(
      detail?.toString() ?? 'Error del servidor',
      codigo: 'server_error',
    );
  }

  String _fechaAFormato(DateTime fecha) {
    // Formato YYYY-MM-DD.
    final y = fecha.year.toString().padLeft(4, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final d = fecha.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
