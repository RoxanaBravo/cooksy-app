import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';

//Usamos SQLite.

// Servicio singleton que gestiona toda la interacción con la base de datos SQLite.

// Tablas:
//  - users          → credenciales y datos del usuario
//  - user_allergies → alergias por usuario
//  - user_appliances→ electrodomésticos por usuario
//  - last_recipes   → última receta generada por usuario
class DatabaseService {
  // Singleton
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;

  // Devuelve la instancia de la base de datos, creándola si no existe.
  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  // Inicialización

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'recetas_app.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  // Crea todas las tablas al primer arranque.
  Future<void> _createTables(Database db, int version) async {
    // Usuarios: credenciales y datos básicos
    await db.execute('''
      CREATE TABLE users (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        username   TEXT    UNIQUE NOT NULL,
        email      TEXT    UNIQUE NOT NULL,
        password   TEXT    NOT NULL,
        created_at TEXT    NOT NULL
      )
    ''');

    // Alergias del usuario (relación 1→N)
    await db.execute('''
      CREATE TABLE user_allergies (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id      INTEGER NOT NULL,
        allergy_name TEXT    NOT NULL
      )
    ''');

    // Electrodomésticos del usuario (relación 1→N)
    await db.execute('''
      CREATE TABLE user_appliances (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id        INTEGER NOT NULL,
        appliance_name TEXT    NOT NULL
      )
    ''');

    // Última receta generada por usuario (se sobreescribe cada vez)
    await db.execute('''
      CREATE TABLE last_recipes (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id        INTEGER NOT NULL,
        raw_text       TEXT    NOT NULL,
        title          TEXT    NOT NULL,
        meal_type      TEXT    NOT NULL,
        time_available TEXT    NOT NULL,
        created_at     TEXT    NOT NULL
      )
    ''');
  }

  // Utilidades de seguridad

  //Genera un hash SHA-256 de la contraseña antes de guardarla.
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // USUARIOS 

  // Registra un nuevo usuario. Devuelve el id generado, o null si ya existe.
  Future<int?> registerUser({
    required String username,
    required String email,
    required String password,
  }) async {
    final db = await database;
    try {
      return await db.insert('users', {
        'username': username.trim(),
        'email': email.trim().toLowerCase(),
        'password': _hashPassword(password),
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      // Violación de UNIQUE (username o email duplicado)
      return null;
    }
  }

  // Autentica al usuario. Devuelve el mapa de la fila o null si falla.
  Future<Map<String, dynamic>?> loginUser({
    required String username,
    required String password,
  }) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username.trim(), _hashPassword(password)],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  // Cambia la contraseña tras verificar la actual.
  // Devuelve true si el cambio fue exitoso.
  Future<bool> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ? AND password = ?',
      whereArgs: [userId, _hashPassword(currentPassword)],
      limit: 1,
    );
    if (rows.isEmpty) return false;

    await db.update(
      'users',
      {'password': _hashPassword(newPassword)},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return true;
  }

  // Obtiene los datos del usuario por id.
  Future<Map<String, dynamic>?> getUser(int userId) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  // ALERGIAS

  // Reemplaza todas las alergias del usuario con la lista proporcionada.
  Future<void> saveUserAllergies(int userId, List<String> allergies) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('user_allergies', where: 'user_id = ?', whereArgs: [userId]);
      for (final name in allergies) {
        await txn.insert('user_allergies', {
          'user_id': userId,
          'allergy_name': name,
        });
      }
    });
  }

  // Devuelve la lista de nombres de alergias del usuario.
  Future<List<String>> getUserAllergies(int userId) async {
    final db = await database;
    final rows = await db.query(
      'user_allergies',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((r) => r['allergy_name'] as String).toList();
  }

  // ELECTRODOMÉSTICOS

  // Reemplaza todos los electrodomésticos del usuario con la lista dada.
  Future<void> saveUserAppliances(int userId, List<String> appliances) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('user_appliances', where: 'user_id = ?', whereArgs: [userId]);
      for (final name in appliances) {
        await txn.insert('user_appliances', {
          'user_id': userId,
          'appliance_name': name,
        });
      }
    });
  }

  // Devuelve la lista de nombres de electrodomésticos del usuario.
  Future<List<String>> getUserAppliances(int userId) async {
    final db = await database;
    final rows = await db.query(
      'user_appliances',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((r) => r['appliance_name'] as String).toList();
  }

  // ÚLTIMA RECETA

  // Guarda (o sobreescribe) la última receta generada para el usuario.
  Future<void> saveLastRecipe({
    required int userId,
    required String rawText,
    required String title,
    required String mealType,
    required String timeAvailable,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      // Solo guardamos una receta por usuario (la más reciente)
      await txn.delete('last_recipes', where: 'user_id = ?', whereArgs: [userId]);
      await txn.insert('last_recipes', {
        'user_id': userId,
        'raw_text': rawText,
        'title': title,
        'meal_type': mealType,
        'time_available': timeAvailable,
        'created_at': DateTime.now().toIso8601String(),
      });
    });
  }

  // Devuelve la última receta del usuario, o null si no hay ninguna.
  Future<Map<String, dynamic>?> getLastRecipe(int userId) async {
    final db = await database;
    final rows = await db.query(
      'last_recipes',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }
}
