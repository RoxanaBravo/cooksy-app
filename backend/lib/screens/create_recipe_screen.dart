import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../services/session_service.dart'; // solo para userId/allergies/appliances
import '../utils/app_colors.dart';
import 'recipe_result_screen.dart';

// Pantalla principal de creación de recetas.
//
// Flujo:
// 1. El usuario importa imágenes de ingredientes (opcional)
// 2. Rellena los campos del formulario (tiempo, comensales, tipo, etc.)
// 3. Pulsa "Generar receta" → el Modelo 1 analiza las imágenes
//    y el Modelo 2 genera la receta completa.
class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key});

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  // Opciones seleccionadas
  String _selectedTime = 'Poco tiempo'; // 20 min
  String _selectedMealType = 'Comida';
  int _adults = 1;
  int _children = 0;

  //  Imágenes importadas
  final List<XFile> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  // Controllers de texto 
  final TextEditingController _ingredientsCtrl = TextEditingController();
  final TextEditingController _preferencesCtrl = TextEditingController();
  final TextEditingController _discardCtrl = TextEditingController();
  final TextEditingController _lastRecipeCtrl = TextEditingController();

  // Estado 
  bool _isGenerating = false;
  String _generationStep = '';

  @override
  void dispose() {
    _ingredientsCtrl.dispose();
    _preferencesCtrl.dispose();
    _discardCtrl.dispose();
    _lastRecipeCtrl.dispose();
    super.dispose();
  }

  // Selección de imágenes

  Future<void> _pickImages() async {
    try {
      final images = await _picker.pickMultiImage(imageQuality: 80);
      if (images.isNotEmpty && mounted) {
        setState(() {
          // Limitamos a 6 imágenes para no saturar la API
          final toAdd = images.take(6 - _selectedImages.length).toList();
          _selectedImages.addAll(toAdd);
        });
      }
    } catch (e) {
      if (mounted) _showError('No se pudo acceder a la galería: $e');
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  // Generación de receta

  Future<void> _generateRecipe() async {
    // Verificar que hay al menos ingredientes (imagen o texto)
    if (_selectedImages.isEmpty && _ingredientsCtrl.text.trim().isEmpty) {
      _showError('Añade al menos una imagen o escribe algunos ingredientes.');
      return;
    }

    final userId = await SessionService().getUserId();
    if (userId == null) return;

    // Cargar alergias y electrodomésticos del usuario desde la base de datos
    final db = DatabaseService();
    final allergies = await db.getUserAllergies(userId);
    final appliances = await db.getUserAppliances(userId);

    if (!mounted) return;

    setState(() {
      _isGenerating = true;
      _generationStep = '';
    });

    try {
      final api = await ApiService.create();

      // Paso 1: Analizar imágenes (si hay)
      String detectedIngredients = '';
      if (_selectedImages.isNotEmpty) {
        setState(() => _generationStep = 'Analizando imágenes de ingredientes...');
        detectedIngredients = await api.analyzeMultipleImages(
          _selectedImages.map((x) => x.path).toList(),
        );
      }

      // Paso 2: Generar receta 
      if (!mounted) return;
      setState(() => _generationStep = 'Generando tu receta personalizada...');

      // Mapear las opciones de tiempo a minutos
      final timeMap = {
        'Poco tiempo': '20 minutos',
        'Tiempo medio': '45 minutos',
        'Algo especial': '90 minutos',
      };

      final recipeText = await api.generateRecipe(
        detectedIngredients: detectedIngredients,
        manualIngredients: _ingredientsCtrl.text.trim(),
        timeAvailable: timeMap[_selectedTime] ?? '30 minutos',
        numberOfPeople:
            '${_adults + _children} personas (${_adults} adulto${_adults != 1 ? 's' : ''}'
            '${_children > 0 ? ', ${_children} niño${_children != 1 ? 's' : ''}' : ''})',
        mealType: _selectedMealType,
        preferences: _preferencesCtrl.text.trim(),
        discardFood: _discardCtrl.text.trim(),
        allergies: allergies.join(', '),
        appliances: appliances.join(', '),
        lastRecipe: _lastRecipeCtrl.text.trim(),
      );

      // Paso 3: Extraer título y guardar en base de datos 
      final title = _extractTitle(recipeText);

      if (!mounted) return;
      setState(() => _generationStep = 'Guardando receta...');

      await db.saveLastRecipe(
        userId: userId,
        rawText: recipeText,
        title: title,
        mealType: _selectedMealType,
        timeAvailable: _selectedTime,
      );

      if (!mounted) return;

      // Paso 4: Navegar al resultado 
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RecipeResultScreen(
            recipeText: recipeText,
            title: title,
            mealType: _selectedMealType,
            timeLabel: timeMap[_selectedTime] ?? _selectedTime,
            people: _adults + _children,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) _showError(e.message);
    } catch (e) {
      if (mounted) _showError('Error inesperado: $e');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  // Extrae el título de la receta del texto generado.
  // Busca la primera línea no vacía.
  String _extractTitle(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) return 'Receta generada';

    // Limpiar numeración y caracteres markdown del título
    String title = lines.first
        .replaceAll(RegExp(r'^#+\s*'), '')
        .replaceAll(RegExp(r'^\d+\.\s*'), '')
        .replaceAll('**', '')
        .trim();

    // Si el primer párrafo parece una sección (TÍTULO Y FICHA...), buscar la siguiente
    if (title.toUpperCase().contains('TÍTULO') ||
        title.toUpperCase().contains('FICHA')) {
      title = lines.length > 1 ? lines[1].replaceAll('**', '').trim() : title;
    }

    return title.length > 60 ? '${title.substring(0, 60)}…' : title;
  }

  // Diálogos y mensajes 

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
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
          'Crear receta',
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      body: Stack(
        children: [
          // Formulario principal 
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(13),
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
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Completa la información para generar una receta '
                      'adaptada a tus ingredientes y necesidades.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black.withAlpha(166),
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // 1. IMPORTAR IMÁGENES 
                    _sectionTitle('Importar imágenes de ingredientes'),
                    const SizedBox(height: 10),
                    _buildImageSection(),

                    const SizedBox(height: 24),

                    // 2. TIEMPO DISPONIBLE 
                    _sectionTitle('Tiempo disponible'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _chip('Poco tiempo', '~20 min'),
                        _chip('Tiempo medio', '~45 min'),
                        _chip('Algo especial', '~90 min'),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // 3. NÚMERO DE PERSONAS
                    _sectionTitle('Número de comensales'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _counter(
                          label: 'Adultos',
                          value: _adults,
                          onMinus: () {
                            if (_adults > 0) setState(() => _adults--);
                          },
                          onPlus: () => setState(() => _adults++),
                        ),
                        const SizedBox(width: 12),
                        _counter(
                          label: 'Niños',
                          value: _children,
                          onMinus: () {
                            if (_children > 0) setState(() => _children--);
                          },
                          onPlus: () => setState(() => _children++),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // 4. TIPO DE COMIDA 
                    _sectionTitle('Tipo de comida'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: ['Desayuno', 'Comida', 'Merienda', 'Cena']
                          .map((t) => _mealChip(t))
                          .toList(),
                    ),

                    const SizedBox(height: 24),

                    // 5. INGREDIENTES MANUALES 
                    _sectionTitle('Preferentes o pronta caducidad:'),
                    const SizedBox(height: 10),
                    _inputBox(
                      hint: 'Ej: pollo, arroz, carne, tomate, cebolla...',
                      icon: Icons.shopping_basket_outlined,
                      controller: _ingredientsCtrl,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 24),

                    // 6. OPCIONES 
                    _sectionTitle('Opciones y deseos particulares:'),
                    const SizedBox(height: 10),
                    _inputBox(
                      hint: 'Ej: algo ligero, solo dulce, vegetariano...',
                      icon: Icons.tune_outlined,
                      controller: _preferencesCtrl,
                      maxLines: 2,
                    ),

                    const SizedBox(height: 24),

                    // 7. COMIDA A DESCARTAR
                    _sectionTitle('Descartar o reservar para otra ocasión:'),
                    const SizedBox(height: 10),
                    _inputBox(
                      hint: 'Ej: salmón, pepinillo, cebolla, mariscos...',
                      icon: Icons.block_outlined,
                      controller: _discardCtrl,
                      maxLines: 2,
                    ),

                    const SizedBox(height: 24),

                    // 8. ÚLTIMA RECETA 
                    _sectionTitle('Última receta cocinada (opcional)'),
                    const SizedBox(height: 10),
                    _inputBox(
                      hint: 'Ej: pasta carbonara',
                      icon: Icons.history_outlined,
                      controller: _lastRecipeCtrl,
                    ),

                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ),

          // Botón flotante Generar receta 
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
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
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 6,
                    shadowColor: AppColors.primary.withAlpha(64),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isGenerating ? null : _generateRecipe,
                  child: _isGenerating
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _generationStep.isNotEmpty
                                  ? _generationStep
                                  : 'Generando...',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'Generar receta ✨',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Sección de imágenes

  Widget _buildImageSection() {
    return Column(
      children: [
        if (_selectedImages.isNotEmpty) ...[
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length,
              itemBuilder: (ctx, i) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_selectedImages[i].path),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeImage(i),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _selectedImages.isNotEmpty
                  ? AppColors.primary
                  : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.photo_library_outlined,
                size: 38,
                color: _selectedImages.isNotEmpty
                    ? AppColors.primary
                    : AppColors.primaryDark,
              ),
              const SizedBox(height: 8),
              Text(
                _selectedImages.isEmpty
                    ? 'Añade fotos de tus ingredientes (max. 6)'
                    : '${_selectedImages.length} imagen${_selectedImages.length != 1 ? 'es' : ''} seleccionada${_selectedImages.length != 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _selectedImages.isNotEmpty
                      ? AppColors.primary
                      : AppColors.primaryDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _selectedImages.length < 6 ? _pickImages : null,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
                  label: const Text('Seleccionar fotos'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widgets de formulario

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryDark,
      ),
    );
  }

  Widget _chip(String label, String sublabel) {
    final selected = _selectedTime == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedTime = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.primaryDark,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              sublabel,
              style: TextStyle(
                color: selected ? Colors.white70 : AppColors.subtitle,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mealChip(String label) {
    final selected = _selectedMealType == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedMealType = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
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
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _counter({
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
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: onMinus,
                  icon: const Icon(Icons.remove_circle_outline,
                      color: AppColors.primaryDark),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                IconButton(
                  onPressed: onPlus,
                  icon: const Icon(Icons.add_circle_outline,
                      color: AppColors.primaryDark),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputBox({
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
          hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          prefixIcon: Icon(icon, color: AppColors.primaryDark),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}
