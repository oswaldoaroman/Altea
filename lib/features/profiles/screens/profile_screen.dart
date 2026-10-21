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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TopTitle(title: 'Perfil', subtitle: 'Isela · Paciente'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  AppCard(
                    child: Row(
                      children: const [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.navy,
                          child: Text(
                            'IC',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Isela',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                              Text(
                                'Monitoreo cardiovascular activo',
                                style: TextStyle(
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
                  // En algún lugar del build del ProfileScreen:
                  AnimatedBuilder(
                    animation: AuthSingleton.instance,
                    builder: (context, _) {
                      final auth = AuthSingleton.instance;

                      if (!auth.logueado) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 20,
                        ),
                        child: SizedBox(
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
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
