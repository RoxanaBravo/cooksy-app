import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class HealthyTipsScreen extends StatelessWidget {
  const HealthyTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> tips = [
      {
        'title': 'Bebe suficiente agua',
        'description':
        'Mantente hidratado durante el día para mejorar tu salud y energía.',
      },
      {
        'title': 'Incluye verduras en cada comida',
        'description':
        'Las verduras aportan vitaminas esenciales y mejoran tu digestión.',
      },
      {
        'title': 'Reduce el consumo de azúcar',
        'description':
        'Evita bebidas azucaradas y dulces para mantener una dieta equilibrada.',
      },
      {
        'title': 'Come despacio',
        'description':
        'Masticar bien los alimentos mejora la digestión y evita excesos.',
      },
      {
        'title': 'Planifica tus comidas',
        'description':
        'Organizar tus comidas ayuda a mantener hábitos saludables.',
      },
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
                child: Container(
                  color: Colors.white.withOpacity(0.88),
                  ),
                ),
                Column(
                children: [
              // HEADER
              Container(
                width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                      vertical: 18,
                      ),
                      color: AppColors.primary,
                    child: Stack(
                  alignment: Alignment.center,
                children: [
              const Center(
              child: Text(
              'Consejos saludables',
              style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
                 ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                  child: IconButton(
                   icon: const Icon(
                  Icons.arrow_back_ios_new,
                color: Colors.white,
              ),
              onPressed: () {
              Navigator.pop(context);
                  },
                ),
               ),
              ],
             ),
            ),

                // CONTENIDO
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    itemCount: tips.length,
                    itemBuilder: (context, index) {
                      final tip = tips[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: HealthyTipCard(
                          title: tip['title']!,
                          description: tip['description']!,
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

class HealthyTipCard extends StatelessWidget {
  final String title;
  final String description;

  const HealthyTipCard({
    super.key,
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
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          //  ICONO
          Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F0DF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco_outlined,
              color: AppColors.primaryDark,
              size: 26,
            ),
          ),

          const SizedBox(width: 14),

          //  TEXTO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black.withOpacity(0.7),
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