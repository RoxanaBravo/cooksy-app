import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({super.key});

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  final Map<String, bool> appliances = {
    'Horno': false,
    'Microondas': false,
    'Freidora de aire': false,
    'Batidora': false,
    'Robot de cocina': false,
    'Vitrocerámica': false,
    'Nevera': false,
    'Congelador': false,
  };

  IconData getApplianceIcon(String appliance) {
    switch (appliance) {
      case 'Horno':
        return Icons.local_fire_department_outlined;
      case 'Microondas':
        return Icons.microwave_outlined;
      case 'Freidora de aire':
        return Icons.kitchen_outlined;
      case 'Batidora':
        return Icons.blender_outlined;
      case 'Robot de cocina':
        return Icons.precision_manufacturing_outlined;
      case 'Vitrocerámica':
        return Icons.soup_kitchen_outlined;
      case 'Nevera':
        return Icons.kitchen;
      case 'Congelador':
        return Icons.ac_unit;
      default:
        return Icons.devices_other_outlined;
    }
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
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: value ? Colors.white.withOpacity(0.85) : const Color(0xFFF3F3F3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                getApplianceIcon(label),
                color: AppColors.primaryDark,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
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
            Icon(
              value ? Icons.check_circle : Icons.circle_outlined,
              color: value ? AppColors.primary : Colors.grey,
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
          'Electrodomésticos',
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
                  'Selecciona tus electrodomésticos',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Marca los electrodomésticos que tienes disponibles para adaptar mejor las recetas.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black.withOpacity(0.65),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),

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
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Electrodomésticos guardados con éxito'),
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