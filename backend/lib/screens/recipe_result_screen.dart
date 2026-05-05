import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_colors.dart';
import 'home_screen.dart';

// Pantalla que muestra la receta generada por la IA en formato legible.
//
// Recibe el texto en bruto del modelo y lo presenta con secciones visuales,
// chips de información y un botón para volver al inicio.
class RecipeResultScreen extends StatelessWidget {
  final String recipeText;
  final String title;
  final String mealType;
  final String timeLabel;
  final int people;

  const RecipeResultScreen({
    super.key,
    required this.recipeText,
    required this.title,
    required this.mealType,
    required this.timeLabel,
    required this.people,
  });

  // Copiar al portapapeles

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: recipeText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Receta copiada al portapapeles'),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // UI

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
          'Receta generada',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          // Botón para copiar el texto completo
          IconButton(
            icon: const Icon(Icons.copy_outlined, color: Colors.white),
            tooltip: 'Copiar receta',
            onPressed: () => _copyToClipboard(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner de éxito 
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
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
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
                    ),

                    const SizedBox(height: 16),

                    // Chips de información 
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _InfoChip(icon: Icons.schedule_outlined, text: timeLabel),
                        _InfoChip(
                          icon: Icons.people_outline,
                          text: '$people persona${people != 1 ? 's' : ''}',
                        ),
                        _InfoChip(
                          icon: Icons.restaurant_outlined,
                          text: mealType,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Texto de la receta (con formato) 
                    _RecipeTextView(text: recipeText),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Botones inferiores 
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Copiar
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _copyToClipboard(context),
                      icon: const Icon(Icons.copy_outlined, size: 20),
                      label: const Text(
                        'Copiar',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Volver al inicio
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                          (route) => false,
                        );
                      },
                      icon: const Icon(Icons.home_outlined, size: 20),
                      label: const Text(
                        'Volver al inicio',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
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

// Widget de texto de receta con formato

// Renderiza el texto de la receta coloreando las cabeceras de sección.
class _RecipeTextView extends StatelessWidget {
  final String text;
  const _RecipeTextView({required this.text});

  @override
  Widget build(BuildContext context) {
    final paragraphs = text.split('\n');

    return Container(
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
        children: paragraphs.map((line) => _buildLine(line)).toList(),
      ),
    );
  }

  Widget _buildLine(String line) {
    final trimmed = line.trim();

    if (trimmed.isEmpty) {
      return const SizedBox(height: 10);
    }

    // Detectar encabezados: líneas que empiezan con # o con números como 1. 2. 3. 4.
    final isHeading = trimmed.startsWith('#') ||
        RegExp(r'^\d+\.\s+[A-ZÁÉÍÓÚÑ]').hasMatch(trimmed) ||
        (trimmed.toUpperCase() == trimmed && trimmed.length > 4);

    // Detectar si es texto en negrita con ** **
    final isBold = trimmed.startsWith('**') && trimmed.endsWith('**');

    final cleanText = trimmed
        .replaceAll(RegExp(r'^#+\s*'), '')
        .replaceAll('**', '')
        .trim();

    if (cleanText.isEmpty) return const SizedBox(height: 6);

    return Padding(
      padding: EdgeInsets.only(bottom: isHeading ? 8 : 4),
      child: Text(
        cleanText,
        style: TextStyle(
          fontSize: isHeading ? 16 : 15,
          fontWeight:
              (isHeading || isBold) ? FontWeight.bold : FontWeight.normal,
          color: isHeading ? AppColors.primaryDark : const Color(0xFF2F2F2F),
          height: 1.45,
        ),
      ),
    );
  }
}

// Chip de información

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip({required this.icon, required this.text});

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
