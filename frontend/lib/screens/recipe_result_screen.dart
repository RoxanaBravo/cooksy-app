import 'package:flutter/material.dart';

class RecipeResultScreen extends StatelessWidget {
  const RecipeResultScreen({super.key});

  Widget infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.green),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget contentCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            offset: Offset(0, 4),
            color: Color.fromARGB(18, 0, 0, 0),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget bulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15.5),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receta generada'),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  image: const DecorationImage(
                    image: AssetImage('assets/bg_login.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Pollo salteado con arroz y verduras',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  infoChip(Icons.schedule, '30 min'),
                  infoChip(Icons.people, '2 adultos'),
                  infoChip(Icons.restaurant, 'Comida'),
                ],
              ),
              const SizedBox(height: 26),

              sectionTitle('Ingredientes'),
              contentCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bulletItem('2 pechugas de pollo'),
                    bulletItem('1 taza de arroz'),
                    bulletItem('1 tomate'),
                    bulletItem('1 cebolla'),
                    bulletItem('Aceite de oliva'),
                    bulletItem('Sal y especias al gusto'),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              sectionTitle('Preparación'),
              contentCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bulletItem('Cuece el arroz en una olla con agua y una pizca de sal.'),
                    bulletItem('Corta el pollo en tiras y saltea en una sartén con aceite de oliva.'),
                    bulletItem('Añade la cebolla y el tomate picados y cocina durante unos minutos.'),
                    bulletItem('Mezcla el arroz cocido con el pollo y las verduras.'),
                    bulletItem('Sirve caliente y ajusta la sal o especias al gusto.'),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              sectionTitle('Observaciones'),
              contentCard(
                child: const Text(
                  'Esta receta prioriza ingredientes disponibles y un tiempo de preparación corto. Es una opción equilibrada y fácil de preparar.',
                  style: TextStyle(fontSize: 15.5),
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text(
                    'Volver al inicio',
                    style: TextStyle(
                      fontSize: 17,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}