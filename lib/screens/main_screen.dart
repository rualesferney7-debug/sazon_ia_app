import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'historial_screen.dart';
import 'descargadas_screen.dart';

// Esta pantalla es el contenedor principal con el menú inferior
// Envuelve al home, historial y descargadas
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Tab activo por defecto: Inicio (índice 0)
  int _tabActual = 0;

  static const Color _naranja = Color(0xFFFF8C42);
  static const Color _blanco = Color(0xFFF5FBF0);

  // Las tres pantallas del menú inferior
  final List<Widget> _pantallas = [
    const HomeScreen(),
    const HistorialScreen(),
    const DescargadasScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Muestra la pantalla activa según el tab seleccionado
      body: _pantallas[_tabActual],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabActual,
        onTap: (index) => setState(() => _tabActual = index),
        backgroundColor: const Color(0xFF1E1E2E),
        selectedItemColor: _naranja,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.download_outlined),
            activeIcon: Icon(Icons.download),
            label: 'Descargadas',
          ),
        ],
      ),
    );
  }
}