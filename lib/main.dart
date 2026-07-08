import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sazon_ia/screens/descargadas_screen.dart';
import 'firebase_options.dart';
import 'services/database_service.dart';
import 'services/gemini_service.dart';

// Pantallas
import 'screens/splash_screen.dart';
import 'screens/registro_screen.dart';
import 'screens/home_screen.dart';
import 'screens/main_screen.dart';
import 'screens/loading_screen.dart';
import 'screens/lista_recetas_screen.dart';
import 'screens/receta_detalle_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await DatabaseService.instance.init();
  GeminiService.instance.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sazon IA',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF8C42)),
        useMaterial3: true,
      ),

      // Pantalla inicial: siempre el splash
      home: SplashScreen(),

      routes: {
        '/splash':          (context) => const SplashScreen(),
        '/registro':        (context) => const RegistroScreen(),
        '/home':            (context) => const MainScreen(),
        '/loading':         (context) => const LoadingScreen(),
        '/lista_recetas':   (context) => const ListaRecetasScreen(recetas: [],),
        '/receta_detalle':  (context) => const RecetaDetalleScreen(),
      },
    );
  }
}