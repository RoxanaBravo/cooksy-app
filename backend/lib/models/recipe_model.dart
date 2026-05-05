// Modelo para recetas de la sección "Explorar recetas" (datos estáticos).
class RecipeModel {
  final String title;
  final String time;
  final String tag;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> steps;
  final String notes;

  const RecipeModel({
    required this.title,
    required this.time,
    required this.tag,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
    required this.notes,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      title: json['title'] as String? ?? '',
      time: json['time'] as String? ?? '',
      tag: json['tag'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      ingredients: List<String>.from(json['ingredients'] as List? ?? []),
      steps: List<String>.from(json['steps'] as List? ?? []),
      notes: json['notes'] as String? ?? '',
    );
  }
}

// Modelo para recetas generadas por la IA y almacenadas en SQLite.
class GeneratedRecipeModel {
  final int? id;
  final int userId;
  final String rawText;
  final String title;
  final String mealType;
  final String timeAvailable;
  final String createdAt;

  const GeneratedRecipeModel({
    this.id,
    required this.userId,
    required this.rawText,
    required this.title,
    required this.mealType,
    required this.timeAvailable,
    required this.createdAt,
  });

  factory GeneratedRecipeModel.fromMap(Map<String, dynamic> map) {
    return GeneratedRecipeModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      rawText: map['raw_text'] as String,
      title: map['title'] as String,
      mealType: map['meal_type'] as String,
      timeAvailable: map['time_available'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
