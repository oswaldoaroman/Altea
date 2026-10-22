import 'package:flutter/material.dart';

import 'package:altea/core/theme/colors.dart';
import 'package:altea/core/widgets/app_card.dart';
import 'package:altea/core/widgets/responsive_body.dart';

import 'package:altea/features/loggin/screens/welcome_screen.dart';
import 'package:altea/features/loggin/service/auth_singleton.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _modoMedico = false;

  static const _opciones = [
    (Icons.notifications_rounded, 'Notificaciones'),
    (Icons.science_rounded, 'Historial de laboratorios'),
    (Icons.medical_services_rounded, 'Mi médico'),
  ];

  // ==========================================================
  // HELPERS
  // ==========================================================

  /// Calcula las iniciales a partir del nombre.
  ///
  /// "Abimael Roman" → "AR"
  /// "Isela"         → "I"
  /// null / ""       → "I" (invitado)
  String _iniciales(String? nombre) {
    if (nombre == null || nombre.trim().isEmpty) {
      return 'I';
    }

    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    if (partes.isEmpty) return 'I';

    if (partes.length == 1) {
      return partes.first[0].toUpperCase();
    }

    return (partes[0][0] + partes[1][0]).toUpperCase();
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final auth = AuthSingleton.instance;

    return SingleChildScrollView(
      child: ResponsiveBody(
        child: AnimatedBuilder(
          animation: auth,
          builder: (context, _) {
            final usuario = auth.usuario;
            final nombre = usuario?.nombre ?? 'Invitado';
            final iniciales = _iniciales(usuario?.nombre);
            final subtitulo = auth.logueado ? '$nombre · Paciente' : 'Invitado';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopTitle(title: 'Perfil', subtitle: subtitulo),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      // ==========================================
                      // CARD DEL USUARIO
                      // ==========================================
                      AppCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.navy,
                              child: Text(
                                iniciales,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nombre,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  Text(
                                    auth.logueado
                                        ? 'Monitoreo cardiovascular activo'
                                        : 'Sesión de invitado',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.slate,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ==========================================
                      // OPCIONES
                      // ==========================================
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 10,
                        ),
                        child: Column(
                          children: _opciones.map((o) {
                            final (icon, label) = o;
                            return ListTile(
                              leading: Icon(icon, color: AppColors.blue),
                              title: Text(
                                label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.slate,
                              ),
                              onTap: () {},
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ==========================================
                      // MODO MÉDICO
                      // ==========================================
                      AppCard(
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(
                            Icons.badge_rounded,
                            color: AppColors.blue,
                          ),
                          title: const Text(
                            'Cambiar a modo médico',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: const Text(
                            'Ver la app como personal de salud',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.slate,
                            ),
                          ),
                          value: _modoMedico,
                          activeColor: AppColors.teal,
                          onChanged: (v) => setState(() => _modoMedico = v),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==========================================
                      // BOTÓN CERRAR SESIÓN
                      // ==========================================
                      if (auth.logueado)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await auth.logout();
                              if (!context.mounted) return;

                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const WelcomeScreen(),
                                ),
                                (route) => false,
                              );
                            },
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text(
                              'Cerrar sesión',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.coral,
                              side: const BorderSide(
                                color: AppColors.coral,
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
