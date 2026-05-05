import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_colors.dart';

// Pantalla que muestra la última receta generada, recuperada desde SQLite.
//
// Recibe directamente el mapa de la base de datos para no repetir queries.
class LastRecipeScreen extends StatelessWidget {
  // Mapa de la fila devuelto por [DatabaseService.getLastRecipe].
  final Map<String, dynamic> recipeData;

  const LastRecipeScreen({super.key, required this.recipeData});

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: recipeData['raw_text'] as String));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Receta copiada al portapapeles'),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rawText = recipeData['raw_text'] as String;
    final title = recipeData['title'] as String;
    final mealType = recipeData['meal_type'] as String;
    final timeAvailable = recipeData['time_available'] as String;
    final createdAt = recipeData['created_at'] as String;

    // Formatear fecha legible desde ISO 8601
    final dateTime = DateTime.tryParse(createdAt);
    final dateLabel = dateTime != null
        ? '${dateTime.day}/${dateTime.month}/${dateTime.year} '
            '${dateTime.hour.toString().padLeft(2, '0')}:'
            '${dateTime.minute.toString().padLeft(2, '0')}'
        : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F1F1),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Última receta',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_outlined, color: Colors.white),
            onPressed: () => _copyToClipboard(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera con metadatos 
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (dateLabel.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Generada el $dateLabel',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Chips 
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _Chip(icon: Icons.restaurant_outlined, text: mealType),
                  _Chip(icon: Icons.schedule_outlined, text: timeAvailable),
                ],
              ),

              const SizedBox(height: 20),

              // Texto completo de la receta 
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: rawText.split('\n').map((line) {
                    final trimmed = line.trim();
                    if (trimmed.isEmpty) return const SizedBox(height: 10);

                    final isHeading = trimmed.startsWith('#') ||
                        RegExp(r'^\d+\.\s+[A-ZÁÉÍÓÚÑ]').hasMatch(trimmed) ||
                        (trimmed.toUpperCase() == trimmed && trimmed.length > 4);

                    final clean = trimmed
                        .replaceAll(RegExp(r'^#+\s*'), '')
                        .replaceAll('**', '')
                        .trim();

                    return Padding(
                      padding: EdgeInsets.only(bottom: isHeading ? 8 : 4),
                      child: Text(
                        clean,
                        style: TextStyle(
                          fontSize: isHeading ? 16 : 15,
                          fontWeight: isHeading ? FontWeight.bold : FontWeight.normal,
                          color: isHeading
                              ? AppColors.primaryDark
                              : const Color(0xFF2F2F2F),
                          height: 1.45,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // Botón copiar 
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _copyToClipboard(context),
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text(
                    'Copiar receta',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Chip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryDark),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
