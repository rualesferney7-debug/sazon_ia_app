import 'package:flutter/material.dart';

// TODO: Pantalla de historial de recetas vistas
// Debe obtener las recetas guardadas con:
// await DatabaseService.instance.obtenerHistorial()
// Y mostrarlas usando el widget RecetaCard
class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key});

  static const Color _blanco = Color(0xFFF5FBF0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 119, 119, 218),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Historial 📋',
                style: TextStyle(
                  color: _blanco,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Recetas que has visto anteriormente',
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
              const SizedBox(height: 24),
              // TODO: Reemplazar este placeholder con ListView de RecetaCard
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.white24,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Aquí aparecerán las recetas\nque hayas visto',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}