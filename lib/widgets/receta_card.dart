import 'package:flutter/material.dart';
import '../models/receta_model.dart'; // Asegúrate de importar tu modelo de Receta

class RecetaCard extends StatelessWidget {
  final Receta receta;

  const RecetaCard({super.key, required this.receta});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: const Color(0xFF5A61B8),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8C42),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.restaurant_menu, color: Colors.white),
          ),
          title: Text(
            receta.nombre,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
          ),
          subtitle: Text(
            '${receta.tipoComida} • ${receta.porciones} personas',
            style: const TextStyle(color: Colors.white70),
          ),
          onTap: () {
            Navigator.pushNamed(
              context,
              '/receta_detalle',
              arguments: receta,
            );
          },
        ),
      ),
    );
  }
}