import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import 'home_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final TextEditingController otherAllergyController = TextEditingController();

  final Map<String, bool> allergies = {
    'Gluten': false,
    'Lactosa': false,
    'Frutos secos': false,
    'Huevo': false,
    'Marisco': false,
    'Soja': false,
  };

  final Map<String, bool> appliances = {
    'Horno': false,
    'Microondas': false,
    'Freidora de aire': false,
    'Batidora': false,
    'Vitrocerámica': false,
    'Robot de cocina': false,
  };

  @override
  void dispose() {
    otherAllergyController.dispose();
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

  Widget buildAllergyItem(String label, bool value) {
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
        onChanged: (newValue) {
          setState(() {
            allergies[label] = newValue ?? false;
          });
        },
        activeColor: AppColors.primary,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.trailing,
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF2F2F2F),
          ),
        ),
      ),
    );
  }

  Widget buildApplianceItem(String label, bool value) {
    return GestureDetector(
      onTap: () {
        setState(() {
          appliances[label] = !value;
        });
      },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F1F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1F1F1),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.primaryDark),
        title: const Text(
          'Configuración inicial',
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                  'Preferencias iniciales',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selecciona tus alergias y los electrodomésticos disponibles para personalizar tu experiencia.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black.withOpacity(0.65),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 28),

                // ALERGIAS
                buildSectionTitle('Alergias'),
                const SizedBox(height: 12),

                ...allergies.entries.map(
                      (entry) => buildAllergyItem(entry.key, entry.value),
                ),

                const SizedBox(height: 8),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: otherAllergyController,
                    decoration: InputDecoration(
                      hintText: 'Otra alergia',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 15,
                      ),
                      prefixIcon: const Icon(
                        Icons.edit_note,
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
                ),

                const SizedBox(height: 28),

                // ELECTRODOMÉSTICOS
                buildSectionTitle('Electrodomésticos disponibles'),
                const SizedBox(height: 12),

                ...appliances.entries.map(
                      (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: buildApplianceItem(entry.key, entry.value),
                  ),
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
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HomeScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Continuar',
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