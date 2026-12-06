import 'package:flutter/material.dart';
import 'package:altea/features/evaluation/widgets/slider_with_input.dart';
import 'package:altea/core/widgets/app_card.dart';

/// Tarjeta de peso, estatura y edad.
class MeasurementsCard extends StatelessWidget {
  final double peso;
  final double estatura;
  final ValueChanged<double> onPesoChanged;
  final ValueChanged<double> onEstaturaChanged;

  /// Edad actual.
  final int edad;
  final ValueChanged<int> onEdadChanged;

  /// ¿Mostrar el campo de edad?
  ///
  /// `false` si el usuario está logueado (la edad se toma de su perfil).
  /// `true` si es invitado (hay que pedirla).
  final bool mostrarEdad;

  const MeasurementsCard({
    super.key,
    required this.peso,
    required this.estatura,
    required this.onPesoChanged,
    required this.onEstaturaChanged,
    required this.edad,
    required this.onEdadChanged,
    this.mostrarEdad = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mostrarEdad) ...[
            SliderWithInput(
              label: 'Edad',
              value: edad.toDouble(),
              min: 15,
              max: 100,
              suffix: 'años',
              onChanged: (v) => onEdadChanged(v.round()),
            ),
            const SizedBox(height: 10),
          ],

          SliderWithInput(
            label: 'Peso',
            value: peso,
            min: 40,
            max: 150,
            suffix: 'kg',
            onChanged: onPesoChanged,
          ),
          const SizedBox(height: 10),
          SliderWithInput(
            label: 'Estatura',
            value: estatura,
            min: 130,
            max: 210,
            suffix: 'cm',
            onChanged: onEstaturaChanged,
          ),
        ],
      ),
    );
  }
}
