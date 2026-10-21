import '../controllers/auth_controller.dart';

/// Instancia global del `AuthController`.
///
/// Se usa desde cualquier pantalla:
///
/// ```dart
/// final auth = AuthSingleton.instance;
/// await auth.login(correo: ..., password: ...);
/// ```
///
/// NO es reactivo por sí mismo. Para escuchar cambios, usar
/// `AnimatedBuilder(animation: AuthSingleton.instance, ...)`.
class AuthSingleton {
  AuthSingleton._();

  static final AuthController instance = AuthController();
}
