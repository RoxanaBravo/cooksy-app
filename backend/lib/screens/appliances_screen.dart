import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/session_service.dart';
import '../utils/app_colors.dart';

// Pantalla para gestionar los electrodomésticos disponibles del usuario.
// Los cambios se persisten en SQLite al pulsar "Guardar".
class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({super.key});

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  bool _isLoading = true;
  bool _isSaving = false;

  // Mapa de electrodomésticos con su estado
  final Map<String, bool> _appliances = {
    'Horno': false,
    'Microondas': false,
    'Freidora de aire': false,
    'Batidora': false,
    'Robot de cocina': false,
    'Vitrocerámica': false,
    'Nevera': false,
    'Congelador': false,
  };

  @override
  void initState() {
    super.initState();
    _loadAppliances();
  }

  // Icono por electrodoméstico

  IconData _iconFor(String name) {
    return switch (name) {
      'Horno' => Icons.local_fire_department_outlined,
      'Microondas' => Icons.microwave_outlined,
      'Freidora de aire' => Icons.kitchen_outlined,
      'Batidora' => Icons.blender_outlined,
      'Robot de cocina' => Icons.precision_manufacturing_outlined,
      'Vitrocerámica' => Icons.soup_kitchen_outlined,
      'Nevera' => Icons.kitchen,
      'Congelador' => Icons.ac_unit,
      _ => Icons.devices_other_outlined,
    };
  }

  //Carga de dato

  Future<void> _loadAppliances() async {
    final userId = await SessionService().getUserId();
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    final saved = await DatabaseService().getUserAppliances(userId);
    if (!mounted) return;

    setState(() {
      for (final ap in saved) {
        if (_appliances.containsKey(ap)) _appliances[ap] = true;
      }
      _isLoading = false;
    });
  }

  //  Guardar

  Future<void> _save() async {
    setState(() => _isSaving = true);

    try {
      final userId = await SessionService().getUserId();
      if (userId == null) return;

      final selected = _appliances.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      await DatabaseService().saveUserAppliances(userId, selected);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Electrodomésticos guardados con éxito'),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al guardar. Inténtalo de nuevo.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  //  UI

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
          'Electrodomésticos',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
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
                        'Tus electrodomésticos',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Marca los electrodomésticos disponibles para que las recetas se adapten a tu cocina.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black.withAlpha(166),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Lista de electrodomésticos
                      ..._appliances.entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _appliances[e.key] = !e.value),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                              decoration: BoxDecoration(
                                color: e.value
                                    ? const Color(0xFFE8F0DF)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: e.value
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: e.value ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Icono del electrodoméstico
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: e.value
                                          ? Colors.white.withAlpha(217)
                                          : const Color(0xFFF3F3F3),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _iconFor(e.key),
                                      color: AppColors.primaryDark,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      e.key,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: e.value
                                            ? AppColors.primaryDark
                                            : const Color(0xFF2F2F2F),
                                        fontWeight: e.value
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    e.value
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                    color: e.value
                                        ? AppColors.primary
                                        : Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Botón guardar
                      SizedBox(
                        width: double.infinity,
                        height: 52,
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
                          onPressed: _isSaving ? null : _save,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Guardar cambios',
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
