import 'package:flutter/material.dart';
import '../models/ingrediente_model.dart';

class IngredienteChip extends StatelessWidget {
  final Ingrediente ingrediente;

  const IngredienteChip({super.key, required this.ingrediente});

  static const Color _verde = Color(0xFF2D6A20);
  static const Color _blanco = Color(0xFFF5FBF0);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _verde.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _verde, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.kitchen_outlined, color: _verde, size: 14),
          const SizedBox(width: 6),
          Text(
            '${ingrediente.cantidad % 1 == 0 ? ingrediente.cantidad.toInt() : ingrediente.cantidad} ${ingrediente.unidad} de ${ingrediente.nombre}',
            style: const TextStyle(
              color: _blanco,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}