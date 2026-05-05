// Modelo de datos para el usuario de la aplicación.
class UserModel {
  final int id;
  final String username;
  final String email;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.createdAt,
  });

  // Construye un [UserModel] desde un mapa devuelto por SQLite.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int,
      username: map['username'] as String,
      email: map['email'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
