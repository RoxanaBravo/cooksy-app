import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'settings_screen.dart';
import 'create_recipe_screen.dart';
import 'last_recipe_screen.dart';
import 'explore_recipes_screen.dart';
import 'healthy_tips_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          //  Fondo
          Positioned.fill(
            child: Image.asset(
              'lib/assets/images/login_bg.png',
              fit: BoxFit.cover,
            ),
          ),

          //  Overlay
          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.88),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                //  HEADER
                Container(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                        child: IconButton(
                          icon: const Icon(
                            Icons.settings,
                            color: Colors.green,
                            size: 30,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                       ),
                      ),
                    ],
                  ),
                ),

                //  CONTENIDO
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //  SALUDO
                        const Text(
                          '¡Hola!',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          '¿Qué quieres hacer hoy?',
                          style: TextStyle(
                            fontSize: 17,
                            color: Colors.black.withOpacity(0.75),
                          ),
                        ),

                        const SizedBox(height: 32),

                        //  TARJETAS
                        HomeActionCard(
                          icon: Icons.restaurant_menu_outlined,
                          title: 'Crear receta',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CreateRecipeScreen(),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        HomeActionCard(
                          icon: Icons.bolt_outlined,
                          title: 'Última receta',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Última receta próximamente'),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        HomeActionCard(
                          icon: Icons.menu_book_outlined,
                          title: 'Explora recetas',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ExploreRecipesScreen(),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        HomeActionCard(
                          icon: Icons.eco_outlined,
                          title: 'Consejos saludables',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HealthyTipsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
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

class HomeActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const HomeActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3F3F3),
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F0DF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColors.primaryDark,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.primaryDark,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}