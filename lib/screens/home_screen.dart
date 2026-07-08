import 'package:flutter/material.dart';
import '../services/database_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _nombreUsuario = '';
  String _tipoComida = 'almuerzo';
  int _porciones = 2;
  final List<String> _ingredientes = [];
  final TextEditingController _ingredienteController = TextEditingController();

  static const Color _naranja = Color(0xFFFF8C42);
  static const Color _verde = Color(0xFF2D6A20);
  static const Color _blanco = Color(0xFFF5FBF0);

  static const int _maxPorciones = 20;
  static const int _maxIngredientes = 15;
  static const int _maxCaracteresIngrediente = 30;
  static const int _minIngredientes = 3;

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final usuario = await DatabaseService.instance.obtenerUsuario();
    if (usuario != null) {
      setState(() {
        _nombreUsuario = usuario.nombre;
      });
    }
  }

  // ── NUEVO: normaliza singular/plural para detectar duplicados ──────────────
  // Quita la "s" final si la palabra termina en vocal + "s"
  // Ejemplos: "naranjas" → "naranja", "tomates" → "tomate", "limones" NO cambia
  String _normalizarIngrediente(String texto) {
    String t = texto.toLowerCase().trim();
    const vocales = 'aeiouáéíóú';
    if (t.endsWith('s') && t.length > 3) {
      final penultima = t[t.length - 2];
      if (vocales.contains(penultima)) {
        t = t.substring(0, t.length - 1);
      }
    }
    return t;
  }

  void _agregarIngrediente() {
    final texto = _ingredienteController.text.trim();

    if (texto.isEmpty) return;

     // Solo permite letras, o letras combinadas con números (ej. "5 bananas")
    // No permite números solos ni símbolos
    final RegExp formatoValido = RegExp(
      r'^(\d+\s+)?[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ][a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]*$',
    );
    if (!formatoValido.hasMatch(texto)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Solo letras o letras con números (ej. 5 bananas)',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (texto.length > _maxCaracteresIngrediente) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Máximo $_maxCaracteresIngrediente caracteres por ingrediente',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ── ACTUALIZADO: compara normalizado para detectar singular/plural ──────
    final yaExiste = _ingredientes.any(
      (i) => _normalizarIngrediente(i) == _normalizarIngrediente(texto),
    );
    if (yaExiste) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ese ingrediente ya está en la lista'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_ingredientes.length >= _maxIngredientes) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Máximo $_maxIngredientes ingredientes permitidos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _ingredientes.add(texto);
      _ingredienteController.clear();
    });
  }

  void _eliminarIngrediente(int index) {
    setState(() {
      _ingredientes.removeAt(index);
    });
  }

  Future<void> _generarReceta() async {
    if (_ingredientes.length < _minIngredientes) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Agrega al menos $_minIngredientes ingredientes para generar una receta',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pushNamed(context, '/loading', arguments: {
      'ingredientes': List<String>.from(_ingredientes),
      'tipoComida': _tipoComida,
      'porciones': _porciones,
    });
  }

  @override
  void dispose() {
    _ingredienteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 119, 119, 218),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                _nombreUsuario.isEmpty
                    ? 'Hola! 👋'
                    : 'Hola, $_nombreUsuario 👋',
                style: const TextStyle(
                  color: _blanco,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Text(
                '¿Qué cocinamos hoy?',
                style: TextStyle(color: Colors.white54, fontSize: 15),
              ),

              const SizedBox(height: 28),

              const Text(
                'Tipo de comida',
                style: TextStyle(
                  color: _blanco,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: ['desayuno', 'almuerzo', 'cena', 'postre']
                    .map((tipo) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: GestureDetector(
                              onTap: () => setState(() => _tipoComida = tipo),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _tipoComida == tipo
                                      ? _naranja
                                      : Colors.white12,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  tipo[0].toUpperCase() + tipo.substring(1),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _tipoComida == tipo
                                        ? Colors.white
                                        : Colors.white54,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),

              const SizedBox(height: 24),

              const Text(
                'Porciones',
                style: TextStyle(
                  color: _blanco,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_porciones > 1) setState(() => _porciones--);
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.remove, color: _blanco),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '$_porciones',
                      style: const TextStyle(
                        color: _blanco,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (_porciones < _maxPorciones) {
                        setState(() => _porciones++);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Máximo $_maxPorciones porciones'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _naranja,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'personas',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  const Text(
                    'Ingredientes disponibles',
                    style: TextStyle(
                      color: _blanco,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_ingredientes.length}/$_maxIngredientes',
                    style: TextStyle(
                      color: _ingredientes.length >= _maxIngredientes
                          ? Colors.red
                          : Colors.white38,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ingredienteController,
                      style: const TextStyle(color: _blanco),
                      decoration: InputDecoration(
                        hintText: '¿Qué ingrediente tienes hoy?',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white12,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onSubmitted: (_) => _agregarIngrediente(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _agregarIngrediente,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _verde,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              if (_ingredientes.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _ingredientes
                      .asMap()
                      .entries
                      .map(
                        (entry) => Chip(
                          label: Text(
                            entry.value,
                            style: const TextStyle(color: _blanco),
                          ),
                          backgroundColor: _verde,
                          deleteIcon: const Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.white70,
                          ),
                          onDeleted: () => _eliminarIngrediente(entry.key),
                          side: BorderSide.none,
                        ),
                      )
                      .toList(),
                ),

              if (_ingredientes.isNotEmpty &&
                  _ingredientes.length < _minIngredientes)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Faltan ${_minIngredientes - _ingredientes.length} ingrediente(s) más para generar',
                    style: const TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _generarReceta,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _naranja,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Generar receta ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}