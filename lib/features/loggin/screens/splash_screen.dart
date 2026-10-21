import 'package:flutter/material.dart';

import 'package:altea/core/theme/colors.dart';
import 'package:altea/main.dart';

import '../service/auth_singleton.dart';
import 'welcome_screen.dart';

/// Pantalla de arranque.
///
/// Mientras se muestra, verifica si hay una sesión guardada.
/// Luego navega a `RootShell` (si hay sesión) o `WelcomeScreen`
/// (si no).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decidir();
  }

  Future<void> _decidir() async {
    // Inicializar el AuthController (carga sesión guardada si existe).
    await AuthSingleton.instance.inicializar();

    if (!mounted) return;

    final destino = AuthSingleton.instance.logueado
        ? const RootShell()
        : const WelcomeScreen();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destino),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sky,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/altea_logo.png',
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: AppColors.blue),
          ],
        ),
      ),
    );
  }
}
