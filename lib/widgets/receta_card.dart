import 'package:flutter/material.dart';
import '../models/receta_model.dart';

class RecetaCard extends StatelessWidget {
  // La receta que va a mostrar esta card
  final Receta receta;

  // Función que se ejecuta cuando el usuario toca la card
  final VoidCallback onTap;

  const RecetaCard({
    super.key,
    required this.receta,
    required this.onTap,
  });

  static const Color _naranja = Color(0xFFFF8C42);
  static const Color _verde = Color(0xFF2D6A20);
  static const Color _blanco = Color(0xFFF5FBF0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            // Ícono de tipo de comida
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _naranja.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  _iconoTipoComida(receta.tipoComida),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),

            const SizedBox(width: 14),

            // Nombre y datos de la receta
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receta.nombre,
                    style: const TextStyle(
                      color: _blanco,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Porciones
                      _etiqueta(
                        '${receta.porciones} personas',
                        Icons.people_outline,
                      ),
                      const SizedBox(width: 10),
                      // Cantidad de ingredientes
                      _etiqueta(
                        '${receta.ingredientes.length} ingredientes',
                        Icons.kitchen_outlined,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Flecha indicadora
            const Icon(
              Icons.arrow_forward_ios,
              color: _verde,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // Etiqueta pequeña con ícono
  Widget _etiqueta(String texto, IconData icono) {
    return Row(
      children: [
        Icon(icono, color: Colors.white38, size: 13),
        const SizedBox(width: 4),
        Text(
          texto,
          style: const TextStyle(color: Colors.white38, fontSize: 12),
        ),
      ],
    );
  }

  // Devuelve un emoji según el tipo de comida
  String _iconoTipoComida(String tipo) {
    switch (tipo) {
      case 'desayuno':
        return '🌅';
      case 'almuerzo':
        return '🍽️';
      case 'cena':
        return '🌙';
      case 'postre':
        return '🍰';
      default:
        return '🍴';
    }
  }
}