import 'package:flutter/material.dart';
import '../models/receta_model.dart';
import '../widgets/receta_card.dart'; // ¡ESTO ES LO QUE TE FALTABA!

class ListaRecetasScreen extends StatelessWidget {
  final List<Receta> recetas;

  const ListaRecetasScreen({super.key, required this.recetas});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6B72CB),
      appBar: AppBar(
        title: const Text(
          "Lista de Recetas",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF6B72CB),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: recetas.length,
        itemBuilder: (context, index) {
          return RecetaCard(receta: recetas[index]);
        },
      ),
    );
  }
}