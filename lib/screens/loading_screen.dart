import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../models/receta_model.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  static const Color _naranja = Color(0xFFFF8C42);
  static const Color _blanco = Color(0xFFF5FBF0);

  @override
  void initState() {
    super.initState();
    // Se ejecuta después de que el widget ya está en pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generarYNavegar();
    });
  }

  Future<void> _generarYNavegar() async {
    // Recibe los argumentos que mandó el home con Navigator.pushNamed
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final ingredientes = args['ingredientes'] as List<String>;
    final tipoComida = args['tipoComida'] as String;
    final porciones = args['porciones'] as int;

    try {
      // 1️⃣ Llama a Gemini para generar las recetas
      final List<Receta> recetas = await GeminiService.instance.generarRecetas(
        ingredientes: ingredientes,
        tipoComida: tipoComida,
        porciones: porciones,
      );

      // 2️⃣ Navega a la lista de recetas pasando la lista generada
      // (el guardado en sqflite ocurre solo cuando el usuario abre el detalle)
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/lista_recetas',
          arguments: recetas,
        );
      }
    } catch (e) {
      // Si algo falla (sin internet, error de Gemini, etc.)
      // muestra un diálogo y regresa al home
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text('Ocurrió un error'),
            content: Text('No se pudo generar la receta.\n\nDetalle: $e'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // cierra el diálogo
                  Navigator.pop(context); // regresa al home
                },
                child: const Text('Volver'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 119, 119, 218),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Indicador de carga
            const CircularProgressIndicator(
              color: _naranja,
              strokeWidth: 3,
            ),
            const SizedBox(height: 28),
            const Text(
              '✨ Generando tu receta...',
              style: TextStyle(
                color: _blanco,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Esto puede tardar unos segundos',
              style: TextStyle(
                color: Colors.white..withValues(alpha: 0.5),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}