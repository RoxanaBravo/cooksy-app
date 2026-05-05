import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/session_service.dart';
import '../utils/app_colors.dart';
import 'home_screen.dart';

// Pantalla de configuración inicial (primera vez) o edición de preferencias.
//
// Se muestra al usuario al registrarse por primera vez y le permite
// seleccionar sus alergias y electrodomésticos disponibles.
// Los datos se persisten en SQLite.
class SetupScreen extends StatefulWidget {
  // Si es true, es la primera vez que el usuario configura la app.
  final bool isFirstTime;

  const SetupScreen({super.key, this.isFirstTime = false});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  // Controllers
  final TextEditingController _otherAllergyCtrl = TextEditingController();

  // Estado
  bool _isLoading = true;
  bool _isSaving = false;

  final Map<String, bool> _allergies = {
    'Gluten': false,
    'Lactosa': false,
    'Frutos secos': false,
    'Huevo': false,
    'Marisco': false,
    'Pescado': false,
    'Soja': false,
  };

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
    _loadExistingData();
  }

  @override
  void dispose() {
    _otherAllergyCtrl.dispose();
    super.dispose();
  }

  // Carga de datos existentes

  Future<void> _loadExistingData() async {
    // Si es la primera vez, no hay datos que cargar
    if (widget.isFirstTime) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userId = await SessionService().getUserId();
      if (userId == null) {
        setState(() => _isLoading = false);
        return;
      }

      final db = DatabaseService();
      final savedAllergies = await db.getUserAllergies(userId);
      final savedAppliances = await db.getUserAppliances(userId);

      if (!mounted) return;
      setState(() {
        // Marcar las alergias conocidas como activas
        for (final a in savedAllergies) {
          if (_allergies.containsKey(a)) {
            _allergies[a] = true;
          } else {
            // Alergia personalizada → mostrar en campo de texto
            if (_otherAllergyCtrl.text.isEmpty) {
              _otherAllergyCtrl.text = a;
            }
          }
        }
        // Marcar los electrodomésticos como activos
        for (final ap in savedAppliances) {
          if (_appliances.containsKey(ap)) _appliances[ap] = true;
        }
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Guardar

  Future<void> _save() async {
    setState(() => _isSaving = true);

    try {
      final userId = await SessionService().getUserId();
      if (userId == null) return;

      final db = DatabaseService();

      // Construir lista de alergias seleccionadas
      final selectedAllergies = _allergies.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      // Incluir alergia personalizada si se escribió
      final other = _otherAllergyCtrl.text.trim();
      if (other.isNotEmpty) selectedAllergies.add(other);

      // Construir lista de electrodomésticos seleccionados
      final selectedAppliances = _appliances.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      await db.saveUserAllergies(userId, selectedAllergies);
      await db.saveUserAppliances(userId, selectedAppliances);

      // Marcar setup como completado (primera vez)
      if (widget.isFirstTime) {
        await SessionService().markSetupDone(userId);
      }

      if (!mounted) return;

      if (widget.isFirstTime) {
        // Primera vez → ir al home
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        // Edición → volver y mostrar confirmación
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Preferencias guardadas con éxito'),
            backgroundColor: AppColors.primaryDark,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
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
        // En primera vez no mostramos botón de atrás
        automaticallyImplyLeading: !widget.isFirstTime,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.isFirstTime ? 'Configuración inicial' : 'Editar preferencias',
          style: const TextStyle(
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
                child: _buildCard(),
              ),
            ),
    );
  }

  Widget _buildCard() {
    return Container(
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
          Text(
            widget.isFirstTime
                ? 'Preferencias iniciales'
                : 'Actualiza tus preferencias',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Selecciona tus alergias y electrodomésticos disponibles '
            'para que las recetas se adapten a ti.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withAlpha(166),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 28),

          // ALERGIAS
          _sectionTitle('Alergias alimentarias'),
          const SizedBox(height: 12),

          ..._allergies.entries.map(
            (e) => _allergyItem(e.key, e.value),
          ),

          const SizedBox(height: 10),

          // Campo alergia personalizada
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _otherAllergyCtrl,
              decoration: InputDecoration(
                hintText: 'Otra alergia (opcional)',
                hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                prefixIcon: const Icon(Icons.edit_note, color: AppColors.primaryDark),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ELECTRODOMÉSTICOS
          _sectionTitle('Electrodomésticos disponibles'),
          const SizedBox(height: 12),

          ..._appliances.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _applianceItem(e.key, e.value),
            ),
          ),

          const SizedBox(height: 30),

          // Botón continuar / guardar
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
                  : Text(
                      widget.isFirstTime ? 'Continuar' : 'Guardar cambios',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryDark,
      ),
    );
  }

  Widget _allergyItem(String label, bool value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: (v) => setState(() => _allergies[label] = v ?? false),
        activeColor: AppColors.primary,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.trailing,
        title: Text(
          label,
          style: const TextStyle(fontSize: 16, color: Color(0xFF2F2F2F)),
        ),
      ),
    );
  }

  Widget _applianceItem(String label, bool value) {
    return GestureDetector(
      onTap: () => setState(() => _appliances[label] = !value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: value ? const Color(0xFFE8F0DF) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              value ? Icons.check_circle : Icons.circle_outlined,
              color: value ? AppColors.primaryDark : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: value ? AppColors.primaryDark : const Color(0xFF2F2F2F),
                  fontWeight: value ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
