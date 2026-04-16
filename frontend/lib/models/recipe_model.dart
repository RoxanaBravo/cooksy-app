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
      title: json['title'] ?? '',
      time: json['time'] ?? '',
      tag: json['tag'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      ingredients: List<String>.from(json['ingredients'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      notes: json['notes'] ?? '',
    );
  }
}