import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/session_service.dart';
import '../utils/app_colors.dart';

// Pantalla para gestionar las alergias del usuario.
// Los cambios se persisten en SQLite al pulsar "Guardar".
class AllergiesScreen extends StatefulWidget {
  const AllergiesScreen({super.key});

  @override
  State<AllergiesScreen> createState() => _AllergiesScreenState();
}

class _AllergiesScreenState extends State<AllergiesScreen> {
  final TextEditingController _otherCtrl = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;

  // Mapa de alergias predefinidas con su estado (activa/inactiva)
  final Map<String, bool> _allergies = {
    'Gluten': false,
    'Lactosa': false,
    'Frutos secos': false,
    'Huevo': false,
    'Marisco': false,
    'Pescado': false,
    'Soja': false,
  };

  @override
  void initState() {
    super.initState();
    _loadAllergies();
  }

  @override
  void dispose() {
    _otherCtrl.dispose();
    super.dispose();
  }

  // Carga de datos

  Future<void> _loadAllergies() async {
    final userId = await SessionService().getUserId();
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    final saved = await DatabaseService().getUserAllergies(userId);
    if (!mounted) return;

    setState(() {
      for (final a in saved) {
        if (_allergies.containsKey(a)) {
          _allergies[a] = true;
        } else {
          // Alergia personalizada
          if (_otherCtrl.text.isEmpty) _otherCtrl.text = a;
        }
      }
      _isLoading = false;
    });
  }

  // Guardar

  Future<void> _save() async {
    setState(() => _isSaving = true);

    try {
      final userId = await SessionService().getUserId();
      if (userId == null) return;

      final selected = _allergies.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      final other = _otherCtrl.text.trim();
      if (other.isNotEmpty) selected.add(other);

      await DatabaseService().saveUserAllergies(userId, selected);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Alergias guardadas con éxito'),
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
          'Alergias',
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
                        'Gestiona tus alergias',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Selecciona las alergias alimentarias para adaptar mejor las recetas.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black.withAlpha(166),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Lista de alergias
                      ..._allergies.entries.map(
                        (e) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: e.value
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: CheckboxListTile(
                            value: e.value,
                            onChanged: (v) =>
                                setState(() => _allergies[e.key] = v ?? false),
                            activeColor: AppColors.primary,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.trailing,
                            title: Text(
                              e.key,
                              style: TextStyle(
                                fontSize: 16,
                                color: e.value
                                    ? AppColors.primaryDark
                                    : const Color(0xFF2F2F2F),
                                fontWeight: e.value
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Campo alergia personalizada
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextField(
                          controller: _otherCtrl,
                          decoration: InputDecoration(
                            hintText: 'Otra alergia (opcional)',
                            hintStyle: TextStyle(
                                color: Colors.grey.shade600, fontSize: 15),
                            prefixIcon: const Icon(Icons.edit_note,
                                color: AppColors.primaryDark),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 18),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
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
