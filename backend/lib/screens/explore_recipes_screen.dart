import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'recipe_detail_screen.dart';

// Pantalla de exploración de recetas predefinidas.
// Permite filtrar por categoría (Vegano, Vegetariano, etc.).
class ExploreRecipesScreen extends StatefulWidget {
  const ExploreRecipesScreen({super.key});

  @override
  State<ExploreRecipesScreen> createState() => _ExploreRecipesScreenState();
}

class _ExploreRecipesScreenState extends State<ExploreRecipesScreen> {
  String _selectedCategory = 'Todo';

  final List<String> _categories = ['Todo', 'Vegano', 'Vegetariano', 'Alto en proteínas'];

  // Catálogo estático de recetas
  final List<Map<String, dynamic>> _recipes = [
    {
      'title': 'Ensalada de quinoa',
      'time': '20 min',
      'tag': 'Vegetariano',
      'image': 'lib/assets/images/recipe_1.png',
      'ingredients': [
        '1 taza de quinoa',
        '1 aguacate maduro',
        '150 g de tomates cherry',
        '½ pepino',
        '2 cucharadas de aceite de oliva virgen extra',
        'Zumo de ½ limón',
        'Sal y pimienta al gusto',
      ],
      'steps': [
        'Enjuaga la quinoa con agua fría y cuécela en agua con sal (proporción 1:2) durante 15 minutos.',
        'Retira del fuego y deja enfriar 5 minutos destapado.',
        'Pela y corta el aguacate en dados; parte los tomates cherry por la mitad y lamina el pepino.',
        'En un bol grande, mezcla la quinoa con las verduras.',
        'Aliña con aceite de oliva, zumo de limón, sal y pimienta. Sirve.',
      ],
      'notes': 'Puedes añadir maíz o garbanzos cocidos para más proteína. '
          'Se conserva en la nevera hasta 2 días (sin el aguacate).',
    },
    {
      'title': 'Tacos de garbanzos',
      'time': '25 min',
      'tag': 'Vegano',
      'image': 'lib/assets/images/recipe_2.png',
      'ingredients': [
        '1 bote de garbanzos cocidos (400 g)',
        '6 tortillas de maíz',
        '½ lechuga iceberg',
        '2 tomates',
        '1 cucharadita de comino',
        '1 cucharadita de pimentón ahumado',
        'Aceite de oliva, sal y pimienta',
      ],
      'steps': [
        'Escurre y seca los garbanzos con papel de cocina.',
        'Saltéalos en una sartén con aceite, comino, pimentón, sal y pimienta hasta que estén dorados (~8 min).',
        'Calienta las tortillas 30 segundos por lado en una sartén seca.',
        'Monta los tacos: coloca lechuga, tomate y garbanzos especiados.',
        'Sirve inmediatamente con salsa picante opcional.',
      ],
      'notes': 'Sustituye la lechuga por col lombarda para más color. '
          'Añade aguacate o salsa de yogur vegana para cremosidad.',
    },
    {
      'title': 'Pollo con verduras al wok',
      'time': '25 min',
      'tag': 'Alto en proteínas',
      'image': 'lib/assets/images/recipe_3.png',
      'ingredients': [
        '2 pechugas de pollo (unos 400 g)',
        '1 calabacín',
        '1 pimiento rojo',
        '2 zanahorias',
        '3 cucharadas de salsa de soja',
        '1 diente de ajo',
        'Aceite de oliva, sal y pimienta',
      ],
      'steps': [
        'Corta el pollo en tiras de 2 cm y sazónalo con sal y pimienta.',
        'Lava y corta las verduras en juliana fina.',
        'Calienta aceite en un wok o sartén grande a fuego alto; saltea el ajo laminado 30 segundos.',
        'Añade el pollo y cocina 5-6 min removiendo hasta que esté dorado.',
        'Incorpora las verduras y saltea 5 min más. Añade la salsa de soja y mezcla bien.',
        'Sirve caliente, acompañado de arroz blanco o fideos si se desea.',
      ],
      'notes': 'Puedes añadir jengibre fresco rallado para más sabor. '
          'Sustituye el pollo por tofu firme para una versión vegana.',
    },
    {
      'title': 'Pasta con verduras al pesto',
      'time': '30 min',
      'tag': 'Vegetariano',
      'image': 'lib/assets/images/recipe_4.png',
      'ingredients': [
        '320 g de pasta (penne o fusilli)',
        '1 calabacín',
        '1 pimiento verde',
        '1 cebolla pequeña',
        '3 cucharadas de pesto genovés',
        'Aceite de oliva, sal y pimienta',
        'Queso parmesano para servir (opcional)',
      ],
      'steps': [
        'Cuece la pasta en agua abundante con sal siguiendo el tiempo del paquete.',
        'Mientras, corta las verduras en trozos pequeños y saltéalas en sartén con aceite ~8 min.',
        'Escurre la pasta reservando medio vaso del agua de cocción.',
        'Mezcla la pasta con las verduras y el pesto; añade un poco de agua de cocción si queda seca.',
        'Sirve caliente con queso rallado al gusto.',
      ],
      'notes': 'El pesto casero mejora mucho el resultado. '
          'Puedes sustituirlo por salsa de tomate para variación.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedCategory == 'Todo'
        ? _recipes
        : _recipes.where((r) => r['tag'] == _selectedCategory).toList();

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
                          'Explorar recetas',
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

              // Contenido 
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filtros de categoría
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.map((cat) {
                            final isSelected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedCategory = cat),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 10),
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
                                    cat,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.primaryDark,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Lista de recetas filtradas
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Center(
                            child: Text(
                              'No hay recetas en esta categoría',
                              style: TextStyle(
                                color: AppColors.subtitle,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        )
                      else
                        ...filtered.map((recipe) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _RecipeCard(
                                title: recipe['title'] as String,
                                time: recipe['time'] as String,
                                tag: recipe['tag'] as String,
                                imagePath: recipe['image'] as String,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RecipeDetailScreen(
                                        title: recipe['title'] as String,
                                        time: recipe['time'] as String,
                                        tag: recipe['tag'] as String,
                                        imagePath: recipe['image'] as String,
                                        ingredients: List<String>.from(
                                            recipe['ingredients'] as List),
                                        steps: List<String>.from(
                                            recipe['steps'] as List),
                                        notes: recipe['notes'] as String,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            )),
                    ],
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

// Tarjeta de receta

class _RecipeCard extends StatelessWidget {
  final String title;
  final String time;
  final String tag;
  final String imagePath;
  final VoidCallback onTap;

  const _RecipeCard({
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
      shadowColor: Colors.black.withAlpha(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          height: 130,
          child: Row(
            children: [
              // Foto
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
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.primaryLight,
                      child: const Icon(Icons.restaurant_menu,
                          size: 40, color: AppColors.primaryDark),
                    ),
                  ),
                ),
              ),
              // Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.schedule_outlined,
                              size: 16, color: AppColors.primaryDark),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F0DF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 12,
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
