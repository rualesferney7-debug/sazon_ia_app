import 'package:firebase_ai/firebase_ai.dart';
import '../models/receta_model.dart';
import '../models/ingrediente_model.dart';
import 'dart:convert';

class GeminiService {
  GeminiService._();
  static final GeminiService instance = GeminiService._();
  late GenerativeModel _model;

  void init() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
    );
  }

  Future<List<Receta>> generarRecetas({
    required List<String> ingredientes,
    required String tipoComida,
    required int porciones,
  }) async {
    final prompt = '''
Genera entre 3 y 6 ideas de recetas de tipo "$tipoComida" para $porciones personas,
usando estos ingredientes disponibles: ${ingredientes.join(", ")}.

Responde ÚNICAMENTE con un JSON válido, sin texto adicional, con este formato exacto:

[
  {
    "nombre": "string",
    "ingredientes": [
      {"nombre": "string", "cantidad": numero, "unidad": "g, ml o unidad"}
    ],
    "pasos": ["string", "string"]
  }
]
''';

    final respuesta = await _model.generateContent([Content.text(prompt)]);
    String textoJson = respuesta.text ?? '[]';

// Limpia los bloques ```json ``` que Gemini a veces agrega
textoJson = textoJson
    .replaceAll('```json', '')
    .replaceAll('```', '')
    .trim();

final List<dynamic> datos = jsonDecode(textoJson);

    // Ahora usamos el constructor con parámetros nombrados
    // porque los modelos son inmutables (final)
    return datos.map((item) {
      final ingredientesLista = (item['ingredientes'] as List).map((ing) =>
        Ingrediente(
          nombre: ing['nombre'],
          cantidad: (ing['cantidad'] as num).toDouble(),
          unidad: ing['unidad'],
        )
      ).toList();

      return Receta(
        nombre: item['nombre'],
        tipoComida: tipoComida,
        porciones: porciones,
        ingredientes: ingredientesLista,
        pasos: List<String>.from(item['pasos']),
        fechaCreacion: DateTime.now(),
      );
    }).toList();
  }
}