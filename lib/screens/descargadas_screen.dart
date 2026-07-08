import 'package:flutter/material.dart';

import '../models/receta_model.dart';
import '../services/database_service.dart';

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
    // ¡MAGIA ACTIVADA! 
    // Aquí le decimos que vaya a la base de datos y traiga las recetas guardadas
    _futureRecetas = DatabaseService.instance.obtenerDescargadas(); 
  }

  void _actualizarLista() {
    setState(() {
      _futureRecetas = DatabaseService.instance.obtenerDescargadas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Usamos el mismo fondo morado de tu app
      backgroundColor: const Color(0xFF6B72CB), 
      appBar: AppBar(
        title: const Text(
          'Recetas Descargadas',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _actualizarLista,
          ),
        ],
      ),
      body: FutureBuilder<List<Receta>>(
        future: _futureRecetas,
        builder: (context, snapshot) {
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar: ${snapshot.error}', style: const TextStyle(color: Colors.white)),
            );
          }

          final recetas = snapshot.data ?? [];

          // CASO 1: Cuando la base de datos de verdad está vacía
          if (recetas.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_for_offline, size: 80, color: Colors.white70),
                    SizedBox(height: 16),
                    Text(
                      'No tienes recetas guardadas',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Aparecerán aquí las recetas que descargues para verlas sin conexión a internet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                  ],
                ),
              ),
            );
          }

          // CASO 2: Cuando sí hay recetas descargadas (Las mostramos)
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: recetas.length,
            itemBuilder: (context, index) {
              final receta = recetas[index];
              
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
            },
          );
        },
      ),
    );
  }
}