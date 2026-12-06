import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import '../service/auth_service.dart';

// ==========================================================
// CONTROLLER
// ==========================================================

/// Estado global de autenticación.
///
/// Accesible desde cualquier pantalla vía `AuthSingleton.instance`.
///
/// Ciclo de vida:
/// - Al arrancar la app: `inicializar()` lee el token guardado.
/// - Si hay token: intenta verificar con `/me`. Si falla por 401 → logout.
/// - Si no hay token: queda en estado "no logueado".
class AuthController extends ChangeNotifier {
  final AuthService _service;

  Usuario? _usuario;
  String? _token;
  bool _cargando = false;
  String? _error;

  AuthController({AuthService? service}) : _service = service ?? AuthService();

  // ==========================================================
  // GETTERS
  // ==========================================================

  Usuario? get usuario => _usuario;
  bool get cargando => _cargando;
  String? get error => _error;
  bool get logueado => _token != null && _usuario != null;
  String? get token => _token;

  // ==========================================================
  // EDAD CALCULADA DESDE FECHA DE NACIMIENTO
  // ==========================================================

  /// Devuelve la edad del usuario logueado, o `null` si no hay sesión.
  ///
  /// Cálculo:
  /// - Toma `fechaNacimiento` del usuario.
  /// - Compara con la fecha actual.
  /// - Resta 1 si aún no ha cumplido años este año.
  int? get edadUsuario {
    final fechaNacimiento = _usuario?.fechaNacimiento;
    if (fechaNacimiento == null) return null;

    final hoy = DateTime.now();

    int edad = hoy.year - fechaNacimiento.year;

    // Ajustar si aún no ha sido su cumpleaños este año.
    final cumpleEsteAno = DateTime(
      hoy.year,
      fechaNacimiento.month,
      fechaNacimiento.day,
    );

    if (hoy.isBefore(cumpleEsteAno)) {
      edad -= 1;
    }

    return edad;
  }

  // ==========================================================
  // INICIALIZACIÓN
  // ==========================================================

  Future<void> inicializar() async {
    final sesion = await _service.cargarSesion();

    if (sesion == null) {
      return;
    }

    // Sesión guardada: la usamos directamente.
    _token = sesion.token;
    _usuario = sesion.usuario;
    notifyListeners();

    // Verificar en background.
    try {
      final usuarioFresco = await _service.me(sesion.token);
      _usuario = usuarioFresco;
      notifyListeners();
    } on AuthException catch (e) {
      if (e.codigo == 'unauthorized') {
        // Token expirado: cerrar sesión.
        await logout();
      }
      // Si es error de red, mantener sesión.
    }
  }

  // ==========================================================
  // LOGIN
  // ==========================================================

  Future<bool> login({required String correo, required String password}) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.login(correo: correo, password: password);

      _token = result.token;
      _usuario = result.usuario;
      await _service.guardarSesion(result);

      _cargando = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.mensaje;
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'No se pudo conectar con el servidor.';
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  // ==========================================================
  // REGISTRO
  // ==========================================================

  Future<bool> registrar({
    required String nombre,
    required String correo,
    required String password,
    required DateTime fechaNacimiento,
    required String genero,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.registrar(
        nombre: nombre,
        correo: correo,
        password: password,
        fechaNacimiento: fechaNacimiento,
        genero: genero,
      );

      _token = result.token;
      _usuario = result.usuario;
      await _service.guardarSesion(result);

      _cargando = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.mensaje;
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'No se pudo conectar con el servidor.';
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  // ==========================================================
  // LOGOUT
  // ==========================================================

  Future<void> logout() async {
    _token = null;
    _usuario = null;
    _error = null;
    await _service.borrarSesion();
    notifyListeners();
  }

  // ==========================================================
  // LIMPIAR ERROR
  // ==========================================================

  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}
