import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'recipe_result_screen.dart';

class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key});

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  String selectedTime = 'Poco tiempo';
  String selectedMealType = 'Comida';
  int adults = 1;
  int children = 0;

  final TextEditingController ingredientsController = TextEditingController();
  final TextEditingController preferencesController = TextEditingController();
  final TextEditingController discardFoodController = TextEditingController();
  final TextEditingController lastRecipeController = TextEditingController();

  @override
  void dispose() {
    ingredientsController.dispose();
    preferencesController.dispose();
    discardFoodController.dispose();
    lastRecipeController.dispose();
    super.dispose();
  }

  Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryDark,
      ),
    );
  }

  Widget buildInputBox({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 15,
          ),
          prefixIcon: Icon(
            icon,
            color: AppColors.primaryDark,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget buildChoiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.primaryDark,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget buildCounter({
    required String label,
    required int value,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: onMinus,
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: AppColors.primaryDark,
                  ),
                ),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                IconButton(
                  onPressed: onPlus,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F1F1),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Crear receta',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cuestionario previo',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Completa esta información para generar una receta adaptada a tus ingredientes y necesidades.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black.withOpacity(0.65),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 28),

                buildSectionTitle('Importar imagen'),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.photo_library_outlined,
                        size: 42,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Añade una imagen desde la galería',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: 170,
                        height: 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Importación de imagen próximamente'),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: AppColors.primaryDark,
                              ),
                            );
                          },
                          icon: const Icon(Icons.upload_outlined),
                          label: const Text('Importar imagen'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                buildSectionTitle('Tiempo disponible'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    buildChoiceChip(
                      label: 'Poco tiempo',
                      selected: selectedTime == 'Poco tiempo',
                      onTap: () {
                        setState(() {
                          selectedTime = 'Poco tiempo';
                        });
                      },
                    ),
                    buildChoiceChip(
                      label: 'Tiempo medio',
                      selected: selectedTime == 'Tiempo medio',
                      onTap: () {
                        setState(() {
                          selectedTime = 'Tiempo medio';
                        });
                      },
                    ),
                    buildChoiceChip(
                      label: 'Algo especial',
                      selected: selectedTime == 'Algo especial',
                      onTap: () {
                        setState(() {
                          selectedTime = 'Algo especial';
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                buildSectionTitle('Número de personas'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    buildCounter(
                      label: 'Adultos',
                      value: adults,
                      onMinus: () {
                        if (adults > 0) {
                          setState(() {
                            adults--;
                          });
                        }
                      },
                      onPlus: () {
                        setState(() {
                          adults++;
                        });
                      },
                    ),
                    const SizedBox(width: 12),
                    buildCounter(
                      label: 'Niños',
                      value: children,
                      onMinus: () {
                        if (children > 0) {
                          setState(() {
                            children--;
                          });
                        }
                      },
                      onPlus: () {
                        setState(() {
                          children++;
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                buildSectionTitle('Tipo de comida'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    buildChoiceChip(
                      label: 'Desayuno',
                      selected: selectedMealType == 'Desayuno',
                      onTap: () {
                        setState(() {
                          selectedMealType = 'Desayuno';
                        });
                      },
                    ),
                    buildChoiceChip(
                      label: 'Comida',
                      selected: selectedMealType == 'Comida',
                      onTap: () {
                        setState(() {
                          selectedMealType = 'Comida';
                        });
                      },
                    ),
                    buildChoiceChip(
                      label: 'Merienda',
                      selected: selectedMealType == 'Merienda',
                      onTap: () {
                        setState(() {
                          selectedMealType = 'Merienda';
                        });
                      },
                    ),
                    buildChoiceChip(
                      label: 'Cena',
                      selected: selectedMealType == 'Cena',
                      onTap: () {
                        setState(() {
                          selectedMealType = 'Cena';
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                buildSectionTitle('Ingredientes disponibles'),
                const SizedBox(height: 10),
                buildInputBox(
                  hint: 'Ej: pollo, arroz, tomate, cebolla...',
                  icon: Icons.shopping_basket_outlined,
                  controller: ingredientsController,
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                buildSectionTitle('Preferencias'),
                const SizedBox(height: 10),
                buildInputBox(
                  hint: 'Ej: priorizar caducidad, algo ligero, comida saludable...',
                  icon: Icons.tune_outlined,
                  controller: preferencesController,
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                buildSectionTitle('Comida a descartar'),
                const SizedBox(height: 10),
                buildInputBox(
                  hint: 'Ej: queso, leche, pescado...',
                  icon: Icons.block_outlined,
                  controller: discardFoodController,
                  maxLines: 2,
                ),

                const SizedBox(height: 24),

                buildSectionTitle('Última receta'),
                const SizedBox(height: 10),
                buildInputBox(
                  hint: 'Ej: pasta carbonara',
                  icon: Icons.history_outlined,
                  controller: lastRecipeController,
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 6,
                      shadowColor: AppColors.primary.withOpacity(0.25),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      final Map<String, dynamic> recipeRequest = {
                        'timeAvailable': selectedTime,
                        'mealType': selectedMealType,
                        'adults': adults,
                        'children': children,
                        'ingredients': ingredientsController.text,
                        'preferences': preferencesController.text,
                        'discardFood': discardFoodController.text,
                        'lastRecipe': lastRecipeController.text,
                      };

                      //  Aquí se conectará la API.
                      // ejemplo: final response = await recipeService.generateRecipe(recipeRequest);

                      debugPrint('Payload listo para API: $recipeRequest');

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Pendiente datos para generar receta'),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: AppColors.primaryDark,
                        ),
                      );
                    },
                    child: const Text(
                      'Generar receta',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}