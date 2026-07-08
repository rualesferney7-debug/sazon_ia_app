import 'package:flutter/material.dart';
import '../services/database_service.dart';

class RegistroScreen extends StatelessWidget {
  const RegistroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Center(
        child: ElevatedButton(
          // Botón temporal para pruebas — la pantalla real la hace otro integrante
          onPressed: () async {
            await DatabaseService.instance.guardarUsuario('Angie');
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, '/home');
            }
          },
          child: const Text('Entrar (prueba)'),
        ),
      ),
    );
  }
}