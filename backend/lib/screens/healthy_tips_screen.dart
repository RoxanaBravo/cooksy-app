import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

// Pantalla de consejos saludables.
// Muestra tarjetas con tips de nutrición y bienestar.
class HealthyTipsScreen extends StatelessWidget {
  const HealthyTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const tips = [
      (
        icon: Icons.water_drop_outlined,
        title: 'Bebe suficiente agua',
        description:
            'Mantente hidratado durante el día para mejorar tu energía, '
            'concentración y salud en general. Lo ideal son 8 vasos al día.',
      ),
      (
        icon: Icons.eco_outlined,
        title: 'Incluye verduras en cada comida',
        description:
            'Las verduras aportan vitaminas esenciales, fibra y antioxidantes. '
            'Trata de que la mitad de tu plato sean verduras coloridas.',
      ),
      (
        icon: Icons.no_food_outlined,
        title: 'Reduce el consumo de azúcar',
        description:
            'Evita bebidas azucaradas y ultraprocesados. Sustituye los dulces '
            'por fruta fresca para mantener niveles de energía estables.',
      ),
      (
        icon: Icons.timer_outlined,
        title: 'Come despacio y sin distracciones',
        description:
            'Masticar bien los alimentos mejora la digestión y permite al cerebro '
            'registrar la saciedad, evitando comer en exceso.',
      ),
      (
        icon: Icons.calendar_today_outlined,
        title: 'Planifica tus comidas',
        description:
            'Organizar el menú semanal ayuda a comer más sano, '
            'ahorrar dinero y reducir el desperdicio alimentario.',
      ),
      (
        icon: Icons.restaurant_outlined,
        title: 'Desayuna bien',
        description:
            'Un desayuno equilibrado con proteína, fibra y carbohidratos complejos '
            'mejora el rendimiento mental y físico durante la mañana.',
      ),
      (
        icon: Icons.fitness_center_outlined,
        title: 'Combina dieta y ejercicio',
        description:
            'Una alimentación equilibrada junto con actividad física regular '
            'es la combinación más efectiva para mantener una buena salud.',
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'lib/assets/images/login_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withAlpha(224)),
          ),
          Column(
            children: [
              // Cabecera
              SafeArea(
                bottom: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  color: AppColors.primary,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Center(
                        child: Text(
                          'Consejos saludables',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new,
                              color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Lista de consejos 
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  itemCount: tips.length,
                  itemBuilder: (ctx, i) {
                    final tip = tips[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _TipCard(
                        icon: tip.icon,
                        title: tip.title,
                        description: tip.description,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Tarjeta de consejo

class _TipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _TipCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icono
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F0DF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryDark, size: 26),
          ),

          const SizedBox(width: 14),

          // Texto
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black.withAlpha(179),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
