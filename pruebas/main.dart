import 'dart:convert';
import 'dart:io';

void printUtf8(String text) {
  stdout.add(utf8.encode('$text\n'));
}

String encodeImage(String imagePath) {
  final bytes = File(imagePath).readAsBytesSync();
  return base64Encode(bytes);
}

Future<String?> apiGroq(String imagen) async {
  final scriptDir = File(Platform.script.toFilePath()).parent.path;
  final keyPath = '$scriptDir/key.txt';

  if (!File(keyPath).existsSync()) {
    printUtf8("Error: No se encontró el archivo 'key.txt' en $scriptDir");
    exit(1);
  }

  final apiKey = File(keyPath).readAsStringSync().trim();

  if (apiKey.isEmpty) {
    printUtf8("Error: El archivo key.txt está vacío.");
    exit(1);
  }

  final imagePath = '$scriptDir/$imagen';

  if (!File(imagePath).existsSync()) {
    printUtf8("Error: No se encontró la imagen en: $imagePath");
    return null;
  }

  printUtf8("Procesando: $imagen...");
  final base64Image = encodeImage(imagePath);

  try {
    final client = HttpClient();
    final request = await client.postUrl(
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
    );

    request.headers.set('Authorization', 'Bearer $apiKey');
    request.headers.set('Content-Type', 'application/json');

    final body = jsonEncode({
      "model": "meta-llama/llama-4-scout-17b-16e-instruct",
      "messages": [
        {
          // EL SYSTEM PROMPT: Define la personalidad y reglas estrictas
          "role": "system",
          "content": "Eres un experto en gastronomía. Tu única función es identificar alimentos e ingredientes. "
              "Debes responder EXCLUSIVAMENTE con una lista de Python que contenga los ingredientes, "
              "sin texto adicional, sin explicaciones y sin formato Markdown (sin ```). "
              "Ejemplo de salida: [ingrediente1, ingrediente2]"
        },
        {
          // EL USER PROMPT: La instrucción específica sobre la imagen
          "role": "user",
          "content": [
            {
              "type": "text",
              "text": "Analiza esta imagen, identifica la comida y extrae sus ingredientes principales"
            },
            {
              "type": "image_url",
              "image_url": {
                "url": "data:image/jpeg;base64,$base64Image",
              }
            }
          ]
        }
      ],
    });

    request.write(body);
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    client.close();

    final data = jsonDecode(responseBody);
    final content = data['choices'][0]['message']['content'];
    printUtf8("INGREDIENTES DE $imagen:");
    printUtf8(content);
    printUtf8("-" * 30);
    printUtf8("");
    return content;

  } catch (e) {
    printUtf8("Error al llamar a la API: $e");
    return null;
  }
}

Future<List<String?>> listaAlimentosDisponibles(List<String> listaFotos) async {
  // lista = ["imagen1.jpg", "imagen2.jpg", "imagen3.jpg"]...etc
  final listaFinal = <String?>[];
  for (final i in listaFotos) {
    listaFinal.add(await apiGroq(i));
  }
  return listaFinal;
}

Future<String?> receta(
  List<String> listaFotos,
  String tiempoDisponible,
  String numeroDeComenales,
  String tipoDeComidia,
  String preferenciasYCaducidad,
  String noMeApetece,
  String alergias,
  String electrodomesticos,
) async {
  final alimentos = await listaAlimentosDisponibles(listaFotos);
  final ordenReceta = "Crea recetas de cocina, no añadas nada más, solo da las recetas con este formato: Estructura las recetas en este orden estricto: 1. Título y Ficha Técnica (tiempo, porciones, dificultad); "
      "2. Ingredientes y Utensilios (con medidas precisas y estado del ingrediente); "
      "3. Preparación Paso a Paso (numerado, iniciando con preliminares como precalentado y usando señales visuales de cocción); "
      "4. Notas Finales (presentación, sustituciones y conservación)."
      "Importante: haz recetas reales, hazme saber claramente si te parecen pocos ingredientes pero no me des de receta comerme un tomate y un pepino o cosas sin sentido"
      "No hagas recetas raras ni demasiado imaginativas, es valido comidas ligeras como pan con atún etc, si se pide algo rapido o sencillo";

  final scriptDir = File(Platform.script.toFilePath()).parent.path;
  final keyPath = '$scriptDir/key.txt';

  if (!File(keyPath).existsSync()) {
    printUtf8("Error: No se encontró el archivo 'key.txt' en $scriptDir");
    exit(1);
  }

  final apiKey = File(keyPath).readAsStringSync().trim();

  try {
    final client = HttpClient();
    final request = await client.postUrl(
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
    );

    request.headers.set('Authorization', 'Bearer $apiKey');
    request.headers.set('Content-Type', 'application/json');

    final body = jsonEncode({
      "model": "llama-3.3-70b-versatile",
      "messages": [
        {
          // Aqui ponemos instrucciones de formato, alergias, preferencias_y_caducidad y no_me_apetece porque son más vitales y el modelo lo tendrá más en cuenta
          "role": "system",
          "content": "Imprime la receta de cocina con este formato: $ordenReceta, Cocina preferentemente: $preferenciasYCaducidad, Importante: NO AÑADAS NINGUNO DE ESTOS: $noMeApetece, Muy Importante: SOY ALERGICO A ESTOS ALIMENTOS: $alergias"
        },
        {
          "role": "user",
          "content": [
            {
              "type": "text",
              "text": "Teniendo en cuenta estos alimentos: $alimentos, dispongo de estos minutos: $tiempoDisponible, para este número de personas: $numeroDeComenales, es para hacer(de entre: desayuno, comida, merienda, cena): $tipoDeComidia, dispongo de estos electrodomesticos: $electrodomesticos"
            }
          ]
        }
      ],
    });

    request.write(body);
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    client.close();

    final data = jsonDecode(responseBody);
    final content = data['choices'][0]['message']['content'];
    printUtf8(content);
    return content;

  } catch (e) {
    printUtf8(e.toString());
    return null;
  }
}

void main() async {
  // Ejemplo de uso:
  final listaFotos = ["imagen1.jpg", "imagen2.jpg", "imagen3.jpg", "imagen4.jpg"];
  final tiempoDisponible = "30"; // En minutos
  final numeroDeComenales = "3";
  final tipoDeComidia = "Cena"; // Posibles: "Desayuno, comida, merienda, cena"
  // Importante estas listas son en realidad un string, la lista es para facilitar la comprension al modelo y para que nosotros agrupemos listas para luego hacerlas un str.
  final preferenciasYCaducidad = "[lechuga, carne picada, algo no muy complicado de cocinar]";
  final noMeApetece = "[pepinillo, cebolla]";
  final alergias = "[tomate, queso]";
  final electrodomesticos = "[placa de induccion, air fryer, microondas, batidora, cafetera, exprimidor de naranjas]";

  await receta(listaFotos, tiempoDisponible, numeroDeComenales, tipoDeComidia,
      preferenciasYCaducidad, noMeApetece, alergias, electrodomesticos);
}