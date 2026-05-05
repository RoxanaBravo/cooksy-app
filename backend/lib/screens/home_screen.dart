import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/session_service.dart';
import '../utils/app_colors.dart';
import 'settings_screen.dart';
import 'create_recipe_screen.dart';
import 'last_recipe_screen.dart';
import 'explore_recipes_screen.dart';
import 'healthy_tips_screen.dart';

// Pantalla principal de la aplicación.
// Muestra el saludo personalizado con el nombre de usuario y las cuatro
// acciones principales del diagrama de flujo.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = '';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  // Carga el nombre de usuario desde la sesión activa.
  Future<void> _loadUsername() async {
    final name = await SessionService().getUsername();
    if (mounted && name != null) {
      setState(() => _username = name);
    }
  }

  // Navega a la última receta generada, o muestra un aviso si no hay ninguna.
  Future<void> _openLastRecipe() async {
    final userId = await SessionService().getUserId();
    if (userId == null) return;

    final recipe = await DatabaseService().getLastRecipe(userId);

    if (!mounted) return;

    if (recipe == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Todavía no has generado ninguna receta. ¡Crea una!'),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LastRecipeScreen(recipeData: recipe),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fondo decorativo
          Positioned.fill(
            child: Image.asset(
              'lib/assets/images/login_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          // Overlay semitransparente para legibilidad
          Positioned.fill(
            child: Container(color: Colors.white.withAlpha(224)),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header con botón de ajustes
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: AppColors.primaryDark,
                          size: 28,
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
                    ],
                  ),
                ),

                //Contenido principal
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Saludo personalizado
                        Text(
                          _username.isNotEmpty ? '¡Hola, $_username!' : '¡Hola!',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '¿Qué quieres hacer hoy?',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black.withAlpha(191),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Tarjeta: Crear receta (destacada)
                        _HomeActionCard(
                          icon: Icons.restaurant_menu_outlined,
                          title: 'Crear receta',
                          subtitle: 'Genera una receta con tus ingredientes',
                          highlighted: true,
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

                        // Tarjeta: Última receta 
                        _HomeActionCard(
                          icon: Icons.bolt_outlined,
                          title: 'Última receta',
                          subtitle: 'Consulta tu receta más reciente',
                          onTap: _openLastRecipe,
                        ),

                        const SizedBox(height: 12),

                        // Tarjeta: Explorar recetas 
                        _HomeActionCard(
                          icon: Icons.menu_book_outlined,
                          title: 'Explorar recetas',
                          subtitle: 'Recetas veganas, vegetarianas y más',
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

                        //  Tarjeta: Consejos saludables 
                        _HomeActionCard(
                          icon: Icons.eco_outlined,
                          title: 'Consejos saludables',
                          subtitle: 'Tips para mejorar tu alimentación',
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

// Tarjeta de acción del Home 

class _HomeActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  const _HomeActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.primary : const Color(0xFFF3F3F3),
      borderRadius: BorderRadius.circular(18),
      elevation: highlighted ? 4 : 2,
      shadowColor: Colors.black.withAlpha(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              // Icono en círculo
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: highlighted
                      ? Colors.white.withAlpha(51)
                      : const Color(0xFFE8F0DF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: highlighted ? Colors.white : AppColors.primaryDark,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              // Título y subtítulo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: highlighted ? Colors.white : AppColors.primaryDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: highlighted
                            ? Colors.white.withAlpha(204)
                            : AppColors.subtitle,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: highlighted ? Colors.white : AppColors.primaryDark,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
