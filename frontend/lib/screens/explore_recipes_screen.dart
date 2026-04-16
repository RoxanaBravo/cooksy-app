import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'recipe_detail_screen.dart';

class ExploreRecipesScreen extends StatefulWidget {
  const ExploreRecipesScreen({super.key});

  @override
  State<ExploreRecipesScreen> createState() => _ExploreRecipesScreenState();
}

class _ExploreRecipesScreenState extends State<ExploreRecipesScreen> {
  String selectedCategory = 'Todo';

  final List<String> categories = [
    'Todo',
    'Vegano',
    'Vegetariano',
  ];

  final List<Map<String, dynamic>> recipes = [
    {
      'title': 'Ensalada de quinoa',
      'time': '20 min',
      'tag': 'Vegetariano',
      'image': 'lib/assets/images/recipe_1.png',
      'ingredients': [
        '1 taza de quinoa',
        '1 aguacate',
        'Tomates cherry',
        'Pepino',
        'Aceite de oliva',
      ],
      'steps': [
        'Cuece la quinoa y déjala enfriar.',
        'Corta el aguacate, el pepino y los tomates.',
        'Mezcla todos los ingredientes en un bol.',
        'Aliña con aceite de oliva y sirve.',
      ],
    },
    {
      'title': 'Tacos de garbanzos',
      'time': '25 min',
      'tag': 'Vegano',
      'image': 'lib/assets/images/recipe_2.png',
      'ingredients': [
        'Garbanzos cocidos',
        'Tortillas',
        'Lechuga',
        'Tomate',
        'Especias al gusto',
      ],
      'steps': [
        'Saltea los garbanzos con especias.',
        'Calienta las tortillas.',
        'Añade lechuga, tomate y garbanzos.',
        'Sirve inmediatamente.',
      ],
    },
    {
      'title': 'Pollo con verduras',
      'time': '25 min',
      'tag': 'Alta en proteínas',
      'image': 'lib/assets/images/recipe_3.png',
      'ingredients': [
        '1 pechuga de pollo',
        '1 calabacín',
        '1 pimiento rojo',
        '1 zanahoria',
        'Aceite de oliva',
        'Sal y pimienta',
      ],
      'steps': [
        'Corta el pollo en trozos pequeños.',
        'Lava y corta las verduras en tiras.',
        'Saltea el pollo en una sartén con aceite.',
        'Añade las verduras y cocina durante 10-15 minutos.',
        'Salpimenta al gusto y sirve caliente.',
      ],
    },
    {
      'title': 'Pasta con verduras',
      'time': '30 min',
      'tag': 'Vegetariano',
      'image': 'lib/assets/images/recipe_4.png',
      'ingredients': [
        'Pasta',
        'Calabacín',
        'Pimiento',
        'Cebolla',
        'Aceite de oliva',
      ],
      'steps': [
        'Cuece la pasta.',
        'Saltea las verduras en una sartén.',
        'Mezcla la pasta con las verduras.',
        'Sirve caliente.',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> filteredRecipes = selectedCategory == 'Todo'
        ? recipes
        : recipes.where((recipe) => recipe['tag'] == selectedCategory).toList();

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
                        'Explorar recetas',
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
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // FILTROS
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: categories.map((category) {
                              final bool isSelected = selectedCategory == category;

                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedCategory = category;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : const Color(0xFFF3F3F3),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      category,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.primaryDark,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // RECETAS
                        ...filteredRecipes.map((recipe) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: ExploreRecipeCard(
                              title: recipe['title'],
                              time: recipe['time'],
                              tag: recipe['tag'],
                              imagePath: recipe['image'],
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RecipeDetailScreen(
                                      title: recipe['title'],
                                      time: recipe['time'],
                                      tag: recipe['tag'],
                                      imagePath: recipe['image'],
                                      ingredients: List<String>.from(
                                        recipe['ingredients'],
                                      ),
                                      steps: List<String>.from(
                                        recipe['steps'],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ExploreRecipeCard extends StatelessWidget {
  final String title;
  final String time;
  final String tag;
  final String imagePath;
  final VoidCallback onTap;

  const ExploreRecipeCard({
    super.key,
    required this.title,
    required this.time,
    required this.tag,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3F3F3),
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          height: 130,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              // FOTO
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                child: SizedBox(
                  width: 120,
                  height: double.infinity,
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // INFO
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_outlined,
                            size: 18,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            time,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F0DF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}