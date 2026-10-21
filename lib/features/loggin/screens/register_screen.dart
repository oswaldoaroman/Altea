import 'package:flutter/material.dart';

import 'package:altea/core/theme/colors.dart';
import 'package:altea/core/widgets/app_card.dart';
import 'package:altea/main.dart';

import '../service/auth_singleton.dart';
import '../widget/auth_text_field.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmarController = TextEditingController();

  DateTime? _fechaNacimiento;
  String _genero = 'Masculino';

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  // ==========================================================
  // VALIDADORES
  // ==========================================================

  String? _validarNombre(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa tu nombre';
    }
    return null;
  }

  String? _validarCorreo(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa tu correo';
    }
    final v = value.trim();
    if (!v.contains('@') || !v.contains('.')) {
      return 'Correo inválido';
    }
    return null;
  }

  String? _validarPassword(String? value) {
    if (value == null || value.length < 8) {
      return 'Mínimo 8 caracteres';
    }
    return null;
  }

  String? _validarConfirmar(String? value) {
    if (value != _passwordController.text) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  // ==========================================================
  // DATE PICKER
  // ==========================================================

  Future<void> _seleccionarFecha() async {
    final ahora = DateTime.now();
    final inicial = DateTime(ahora.year - 20, ahora.month, ahora.day);

    final fecha = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(1900),
      lastDate: ahora,
    );

    if (fecha != null) {
      setState(() => _fechaNacimiento = fecha);
    }
  }

  // ==========================================================
  // REGISTRO
  // ==========================================================

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_fechaNacimiento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona tu fecha de nacimiento'),
          backgroundColor: AppColors.coral,
        ),
      );
      return;
    }

    final auth = AuthSingleton.instance;
    final ok = await auth.registrar(
      nombre: _nombreController.text.trim(),
      correo: _correoController.text.trim(),
      password: _passwordController.text,
      fechaNacimiento: _fechaNacimiento!,
      genero: _genero,
    );

    if (!mounted) return;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'No se pudo registrar.'),
          backgroundColor: AppColors.coral,
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RootShell()),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sky,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RoundIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Crea tu cuenta',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Empieza a cuidar tu corazón hoy',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.slate,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 28),

                AuthTextField(
                  label: 'Nombre completo',
                  hint: 'Tu nombre',
                  controller: _nombreController,
                  validator: _validarNombre,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Correo electrónico',
                  hint: 'tucorreo@ejemplo.com',
                  keyboardType: TextInputType.emailAddress,
                  controller: _correoController,
                  validator: _validarCorreo,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Contraseña',
                  hint: 'Crea una contraseña',
                  esPassword: true,
                  controller: _passwordController,
                  validator: _validarPassword,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Confirmar contraseña',
                  hint: 'Repite tu contraseña',
                  esPassword: true,
                  controller: _confirmarController,
                  validator: _validarConfirmar,
                ),
                const SizedBox(height: 16),

                // FECHA DE NACIMIENTO
                _buildFechaNacimiento(),

                const SizedBox(height: 16),

                // GÉNERO
                _buildGenero(),

                const SizedBox(height: 26),

                AnimatedBuilder(
                  animation: AuthSingleton.instance,
                  builder: (context, _) {
                    final cargando = AuthSingleton.instance.cargando;

                    return PillButton(
                      label: cargando ? 'Registrando...' : 'Registrarme',
                      color: AppColors.teal,
                      onPressed: cargando ? () {} : _registrar,
                    );
                  },
                ),
                const SizedBox(height: 24),

                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '¿Ya tienes cuenta? ',
                        style: TextStyle(
                          color: AppColors.slate,
                          fontSize: 12.5,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        child: const Text(
                          'Inicia sesión',
                          style: TextStyle(
                            color: AppColors.blue,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // WIDGETS AUXILIARES
  // ==========================================================

  Widget _buildFechaNacimiento() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fecha de nacimiento',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _seleccionarFecha,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line, width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: AppColors.slate,
                ),
                const SizedBox(width: 10),
                Text(
                  _fechaNacimiento == null
                      ? 'Selecciona tu fecha'
                      : _formatearFecha(_fechaNacimiento!),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _fechaNacimiento == null
                        ? AppColors.slate
                        : AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Género',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line, width: 1.2),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _genero,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'Masculino', child: Text('Masculino')),
                DropdownMenuItem(value: 'Femenino', child: Text('Femenino')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _genero = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  String _formatearFecha(DateTime fecha) {
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    final y = fecha.year;
    return '$d/$m/$y';
  }
}
