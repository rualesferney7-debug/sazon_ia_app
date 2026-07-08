import 'package:flutter/material.dart';
import '../models/receta_model.dart';
import '../services/database_service.dart';
import '../widgets/receta_card.dart';

class DescargadasScreen extends StatefulWidget {
  const DescargadasScreen({super.key});

  @override
  State<DescargadasScreen> createState() => _DescargadasScreenState();
}

class _DescargadasScreenState extends State<DescargadasScreen> {
  late Future<List<Receta>> _futureRecetas;

  @override
  void initState() {
    super.initState();
    _futureRecetas = DatabaseService.instance.obtenerDescargadas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6B72CB),
      appBar: AppBar(
        title: const Text('Recetas Guardadas', style: TextStyle(color: Color.fromARGB(255, 36, 32, 32))),
      ),
      body: FutureBuilder<List<Receta>>(
        future: _futureRecetas,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No tienes recetas guardadas aún.\n¡Genera una y guárdala!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black, fontSize: 18),
              ),
            );
          }

          final recetas = snapshot.data!;
          return ListView.builder(
            itemCount: recetas.length,
            itemBuilder: (context, index) {
              return RecetaCard(receta: recetas[index]);
            },
          );
        },
      ),
    );
  }
} // <--- ESTA LLAVE CIERRA LA CLASE _DescargadasScreenState