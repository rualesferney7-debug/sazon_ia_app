import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../models/receta_model.dart';
// ¡IMPORTANTE! Asegúrate de importar la pantalla de destino
import 'lista_recetas_screen.dart'; 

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generarYNavegar();
    });
  }

  Future<void> _generarYNavegar() async {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final ingredientes = args['ingredientes'] as List<String>;
    final tipoComida = args['tipoComida'] as String;
    final porciones = args['porciones'] as int;

    try {
      final List<Receta> recetas = await GeminiService.instance.generarRecetas(
        ingredientes: ingredientes,
        tipoComida: tipoComida,
        porciones: porciones,
      );

      // CORRECCIÓN AQUÍ: Navegación directa pasando las recetas
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ListaRecetasScreen(recetas: recetas),
          ),
        );
      }
    } catch (e) {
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
                  Navigator.pop(context);
                  Navigator.pop(context);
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
                color: Colors.white.withAlpha(128), // Ajustado para evitar error de versión
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}