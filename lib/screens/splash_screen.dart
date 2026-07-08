// Importa Flutter para usar widgets visuales
import 'package:flutter/material.dart';

// Importa el servicio de base de datos para verificar si ya hay usuario registrado
import '../services/database_service.dart';

// Pantalla de splash: aparece cada vez que se abre la app (2-3 segundos)
// y luego navega automáticamente a Home o a Registro según corresponda
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Cuando se carga la pantalla, espera 3 segundos y navega
    _navegarSiguientePantalla();
  }

  Future<void> _navegarSiguientePantalla() async {
    // Espera 3 segundos mostrando el logo
    await Future.delayed(const Duration(seconds: 3));

    // Verifica si ya hay un usuario registrado en la base de datos
    final usuario = await DatabaseService.instance.obtenerUsuario();

    // Si no hay widget montado, no navegar (evita errores si el usuario
    // cierra la app durante el splash)
    if (!mounted) return;

    if (usuario == null) {
      // Primera vez: va a la pantalla de registro
      Navigator.pushReplacementNamed(context, '/registro');
    } else {
      // Ya tiene nombre guardado: va directo a Home
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fondo negro tecnológico
      backgroundColor: const Color(0xFF1A1A1A),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo de la app
            Image.asset(
              'assets/images/logo_SazonIA_robot.png',
              width: 280,
              height: 280,
              fit: BoxFit.contain,
            ),

            // Espacio entre logo y nombre
            const SizedBox(height: 24),

            
          ],
        ),
      ),
    );
  }
}