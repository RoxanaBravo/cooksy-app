import 'package:shared_preferences/shared_preferences.dart';

// Gestiona la sesión del usuario usando SharedPreferences.
//
// Se encarga de persistir entre reinicios de la app:
//  - El id y nombre de usuario autenticado
//  - Si se completó el setup inicial por usuario
//  - La clave de API de Groq
class SessionService {
  // Singleton
  static final SessionService _instance = SessionService._internal();
  factory SessionService() => _instance;
  SessionService._internal();

  // Claves de almacenamiento
  static const String _keyUserId = 'user_id';
  static const String _keyUsername = 'username';
  static const String _keyApiKey = 'groq_api_key';
  static const String _prefixSetupDone = 'setup_done_';

  // Sesión

  // Guarda el id y nombre de usuario en la sesión activa.
  Future<void> saveSession(int userId, String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, userId);
    await prefs.setString(_keyUsername, username);
  }

  // Elimina la sesión activa (logout).
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUsername);
  }

  // Devuelve el id del usuario en sesión, o null si no hay sesión.
  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }

  // Devuelve el nombre de usuario en sesión, o null si no hay sesión.
  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  // Indica si hay un usuario autenticado actualmente.
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyUserId);
  }

  // Setup inicial

  // Indica si el usuario ya completó la pantalla de configuración inicial.
  Future<bool> isSetupDone(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_prefixSetupDone$userId') ?? false;
  }

  // Marca que el usuario completó la configuración inicial.
  Future<void> markSetupDone(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_prefixSetupDone$userId', true);
  }
}