import 'package:flutter/material.dart';
import '../models/receta_model.dart';
import '../widgets/receta_card.dart';

class ListaRecetasScreen extends StatelessWidget {
  const ListaRecetasScreen({super.key});

  static const Color _naranja = Color(0xFFFF8C42);
  static const Color _blanco = Color(0xFFF5FBF0);

  @override
  Widget build(BuildContext context) {
    // Recibe la lista de recetas que mandó loading_screen
    final recetas =
        ModalRoute.of(context)!.settings.arguments as List<Receta>;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 119, 119, 218),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Botón de regresar al home
              GestureDetector(
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home',
                  (route) => false,
                ),
                child: const Icon(Icons.arrow_back_ios, color: _blanco),
              ),

              const SizedBox(height: 20),

              // Título
              const Text(
                '¿Qué cocinamos? 🍳',
                style: TextStyle(
                  color: _blanco,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                '${recetas.length} recetas generadas para ti',
                style: TextStyle(
                  color: Colors.white..withValues(alpha: 0.5),
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 24),

              // Lista de recetas
              Expanded(
                child: recetas.isEmpty
                    ? const Center(
                        child: Text(
                          'No se generaron recetas.\nIntenta con otros ingredientes.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.builder(
                        itemCount: recetas.length,
                        itemBuilder: (context, index) {
                          final receta = recetas[index];
                          return RecetaCard(
                            receta: receta,
                            onTap: () {
                              // Navega al detalle pasando la receta seleccionada
                              Navigator.pushNamed(
                                context,
                                '/receta_detalle',
                                arguments: receta,
                              );
                            },
                          );
                        },
                      ),
              ),

              // Botón para generar de nuevo
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _naranja,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Generar otra receta',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}