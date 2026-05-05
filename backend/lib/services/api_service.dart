import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

// Servicio que encapsula todas las llamadas a la API de Groq.
//
// Modelo 1 (Llama 4 Scout) → analiza imágenes y extrae ingredientes.
// Modelo 2 (Llama 3.3 70B) → genera la receta completa con contexto.
//
// Todos los métodos públicos incluyen reintentos automáticos con backoff
// exponencial. El usuario nunca ve errores transitorios de red o de Groq.
class ApiService {
  // Constantes
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static const String _imageModel = 'meta-llama/llama-4-scout-17b-16e-instruct';

  static const String _recipeModel = 'llama-3.3-70b-versatile';

  // Timeout por intento individual.
  static const Duration _timeout = Duration(seconds: 90);

  // Máximo de reintentos antes de mostrar error al usuario.
  static const int _maxRetries = 4;

  // Espera base para backoff exponencial (2s → 4s → 8s → 16s).
  static const Duration _baseBackoff = Duration(seconds: 2);

  final String _apiKey;
  ApiService._(this._apiKey);

  // Lee la API key desde [lib/assets/keys/key.txt].
  // El usuario nunca interactúa con este proceso.
  static Future<ApiService> create() async {
    final raw = await rootBundle.loadString('lib/assets/keys/key.txt');
    final key = raw.trim().replaceAll('\n', '').replaceAll('\r', '');
    if (key.isEmpty) {
      throw ApiException('API key no configurada.', permanent: true);
    }
    return ApiService._(key);
  }

  // Motor de reintentos

  // Ejecuta [call] reintentando automáticamente ante cualquier fallo
  // transitorio. Solo lanza al usuario si:
  //   - El error es permanente (clave inválida, petición malformada), O
  //   - Se agotan todos los reintentos.
  Future<T> _withRetry<T>(Future<T> Function() call) async {
    Object? lastError;

    for (int attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        return await call();
      } on ApiException catch (e) {
        // Error permanente (401, 400): no reintentar nunca
        if (e.permanent) rethrow;
        lastError = e;
      } catch (e) {
        // ClientException, SocketException, TimeoutException, etc.
        // Todos son transitorios: siempre reintentar
        lastError = e;
      }

      // Espera con backoff exponencial antes del siguiente intento
      if (attempt < _maxRetries - 1) {
        final wait = _baseBackoff * (1 << attempt); // 2s, 4s, 8s
        await Future.delayed(wait);
      }
    }

    // Si llegamos aquí, todos los reintentos fallaron
    throw ApiException(
      'No se pudo conectar con el servidor tras $_maxRetries intentos. '
      'Comprueba tu conexión e inténtalo de nuevo.',
    );
  }

  // HTTP helper compartido 

  // Realiza el POST a Groq y extrae el campo [content].
  //
  // Convierte CUALQUIER excepción (red, timeout, JSON malformado, respuesta
  // vacía, error HTTP) en [ApiException] etiquetada como transitoria o
  // permanente para que [_withRetry] decida si reintentar.
  Future<String> _postAndExtract(String body) async {
    http.Response response;

    try {
      response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Content-Type': 'application/json',
            },
            body: body,
          )
          .timeout(_timeout);
    } on TimeoutException {
      // El servidor no respondió a tiempo → transitorio
      throw ApiException('La solicitud tardó demasiado (reintentando...)');
    } catch (e) {
      // SocketException, ClientException, etc.
      // NO incluimos e.toString() para no mostrar la URL al usuario
      throw ApiException('Error de conexión (reintentando...)');
    }

    final status = response.statusCode;

    // Éxito
    if (status == 200) {
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        // Cuerpo no es JSON válido → raro pero transitorio
        throw ApiException('Respuesta inesperada del servidor (reintentando...)');
      }

      final content =
          data['choices']?[0]?['message']?['content'] as String?;

      // Groq devuelve 200 con content vacío en picos de carga → transitorio
      if (content == null || content.trim().isEmpty) {
        throw ApiException('Respuesta vacía del servidor (reintentando...)');
      }

      return content.trim();
    }

    // Errores HTTP

    // 401 Unauthorized: clave incorrecta → PERMANENTE, no reintentar
    if (status == 401) {
      throw ApiException(
        'Clave de API no válida. Contacta con el desarrollador.',
        permanent: true,
      );
    }

    // 400 Bad Request: petición malformada → PERMANENTE
    if (status == 400) {
      throw ApiException(
        'Solicitud inválida (error 400). Contacta con el desarrollador.',
        permanent: true,
      );
    }

    // 429 Rate limit, 503/502 servidor caído → TRANSITORIO, reintentar
    throw ApiException('Servidor ocupado (código $status, reintentando...)');
  }

  // Modelo 1: Análisis de imagen

  // Analiza una imagen y devuelve la lista de ingredientes detectados.
  // Reintenta automáticamente hasta [_maxRetries] veces.
  // Devuelve null si el archivo no existe en disco.
  Future<String?> analyzeImage(String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync()) return null;

    final bytes = await file.readAsBytes();
    final base64Image = base64Encode(bytes);

    final ext = imagePath.split('.').last.toLowerCase();
    final mimeType = switch (ext) {
      'png'  => 'image/png',
      'webp' => 'image/webp',
      'gif'  => 'image/gif',
      _      => 'image/jpeg',
    };

    final body = jsonEncode({
      'model': _imageModel,
      'max_tokens': 512,
      'messages': [
        {
          'role': 'system',
          'content': 'Eres un experto en gastronomía. Tu única función es identificar '
              'alimentos e ingredientes en imágenes. Debes responder EXCLUSIVAMENTE '
              'con una lista Python que contenga los ingredientes, sin texto adicional, '
              'sin explicaciones y sin formato Markdown (sin ```). '
              'Ejemplo de salida válida: [pollo, arroz, tomate, cebolla]',
        },
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': 'Analiza esta imagen, identifica todos los alimentos visibles '
                  'y extrae sus ingredientes principales.',
            },
            {
              'type': 'image_url',
              'image_url': {'url': 'data:$mimeType;base64,$base64Image'},
            },
          ],
        },
      ],
    });

    return _withRetry(() => _postAndExtract(body));
  }

  // Analiza varias imágenes en serie y combina los ingredientes detectados.
  Future<String> analyzeMultipleImages(List<String> imagePaths) async {
    if (imagePaths.isEmpty) return '';
    final results = <String>[];
    for (final path in imagePaths) {
      final result = await analyzeImage(path);
      if (result != null && result.isNotEmpty) results.add(result);
    }
    return results.join(', ');
  }

  // Modelo 2: Generación de receta

  // Genera una receta completa. Reintenta automáticamente ante fallos
  // transitorios. El usuario solo ve error si todos los intentos fallan.
  Future<String> generateRecipe({
    required String detectedIngredients,
    required String manualIngredients,
    required String timeAvailable,
    required String numberOfPeople,
    required String mealType,
    required String preferences,
    required String discardFood,
    required String allergies,
    required String appliances,
    required String lastRecipe,
  }) async {
    final ingredientParts = <String>[];
    if (detectedIngredients.isNotEmpty) ingredientParts.add(detectedIngredients);
    if (manualIngredients.isNotEmpty) ingredientParts.add(manualIngredients);
    final allIngredients = ingredientParts.join(', ');

    final formatInstruction =
        'Crea recetas de cocina. No añadas nada más, solo da las recetas '
        'con este formato estricto:\n\n'
        '1. TÍTULO Y FICHA TÉCNICA (nombre del plato, tiempo total, número de porciones, nivel de dificultad)\n'
        '2. INGREDIENTES Y UTENSILIOS (con medidas precisas y estado del ingrediente: troceado, rallado, etc.)\n'
        '3. PREPARACIÓN PASO A PASO (numerado, comenzando por los pasos previos como precalentar el horno, con señales visuales de cocción)\n'
        '4. NOTAS FINALES (presentación, posibles sustituciones de ingredientes y cómo conservar)\n\n'
        'Reglas importantes:\n'
        '- En español de españa.\n'
        '- Haz recetas reales y prácticas. Si los ingredientes son escasos, dímelo, pero no propongas comer un tomate crudo.\n'
        '- Son válidas comidas ligeras (pan con atún, tortilla, pasta, etc.).\n'
        '- Si se pide algo rápido, adáptate al tiempo indicado.\n'
        '${lastRecipe.isNotEmpty ? '- La última receta fue "$lastRecipe". Varía y NO la repitas.' : ''}';

    final systemPrompt = [
      formatInstruction,
      if (preferences.isNotEmpty) 'Preferencias del usuario: $preferences',
      if (discardFood.isNotEmpty)
        'IMPORTANTE — NO uses ninguno de estos ingredientes: $discardFood',
      if (allergies.isNotEmpty)
        'MUY IMPORTANTE — EL USUARIO ES ALÉRGICO A: $allergies. Nunca los incluyas.',
    ].join('\n\n');

    final userContent = [
      'Ingredientes disponibles: [$allIngredients]',
      'Tiempo disponible: $timeAvailable',
      'Número de personas: $numberOfPeople',
      'Tipo de comida: $mealType',
      if (appliances.isNotEmpty) 'Electrodomésticos disponibles: [$appliances]',
    ].join('\n');

    final body = jsonEncode({
      'model': _recipeModel,
      'max_tokens': 2048,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': userContent},
      ],
    });

    return _withRetry(() => _postAndExtract(body));
  }
}

// Excepción de la API de Groq.
//
// [permanent] = true  → no reintentar (clave inválida, petición malformada).
// [permanent] = false → transitorio, [_withRetry] reintentará automáticamente.
class ApiException implements Exception {
  final String message;
  final bool permanent;

  const ApiException(this.message, {this.permanent = false});

  @override
  String toString() => message;
}