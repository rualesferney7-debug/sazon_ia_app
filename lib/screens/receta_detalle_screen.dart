import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/receta_model.dart';
import '../services/database_service.dart';
import '../widgets/ingrediente_chip.dart';

class RecetaDetalleScreen extends StatefulWidget {
  const RecetaDetalleScreen({super.key});

  @override
  State<RecetaDetalleScreen> createState() => _RecetaDetalleScreenState();
}

class _RecetaDetalleScreenState extends State<RecetaDetalleScreen> {
  static const Color _naranja = Color(0xFFFF8C42);
  static const Color _verde = Color(0xFF2D6A20);
  static const Color _blanco = Color(0xFFF5FBF0);

  bool _descargada = false;
  bool _guardando = false;
  Receta? _receta;

  // ── TTS ────────────────────────────────────────────────────────────────────
  final FlutterTts _tts = FlutterTts();
  bool _leyendo = false;

  @override
  void initState() {
    super.initState();
    _configurarTts();
  }

  Future<void> _configurarTts() async {
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _leyendo = false);
    });
    _tts.setErrorHandler((msg) {
      if (mounted) setState(() => _leyendo = false);
    });
  }

  Future<void> _toggleLectura(Receta receta) async {
    if (_leyendo) {
      await _tts.stop();
      setState(() => _leyendo = false);
    } else {
      final StringBuffer texto = StringBuffer();
      texto.writeln('Receta: ${receta.nombre}.');
      texto.writeln('Para ${receta.porciones} personas.');
      texto.writeln('Preparación:');
      for (int i = 0; i < receta.pasos.length; i++) {
        texto.writeln('Paso ${i + 1}: ${receta.pasos[i]}');
      }
      setState(() => _leyendo = true);
      await _tts.speak(texto.toString());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_receta == null) {
      final recetaArg = ModalRoute.of(context)!.settings.arguments as Receta;
      _guardarEnHistorial(recetaArg);
    }
  }

  Future<void> _guardarEnHistorial(Receta receta) async {
    await DatabaseService.instance.guardarReceta(receta);
    final historial = await DatabaseService.instance.obtenerHistorial();
    if (historial.isNotEmpty && mounted) {
      setState(() {
        _receta = historial.first;
        _descargada = _receta!.descargada;
      });
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final receta = _receta ??
        (ModalRoute.of(context)!.settings.arguments as Receta);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 119, 119, 218),
      body: SafeArea(
        child: Column(
          children: [

            // ── ENCABEZADO ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      _tts.stop();
                      Navigator.pop(context);
                    },
                    child: const Icon(Icons.arrow_back_ios, color: _blanco),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      receta.nombre,
                      style: const TextStyle(
                        color: _blanco,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // ── BOTÓN TTS ───────────────────────────────────────────
                  GestureDetector(
                    onTap: () => _toggleLectura(receta),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _leyendo ? _naranja : Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _leyendo ? Icons.stop_rounded : Icons.volume_up_outlined,
                        color: _blanco,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── CONTENIDO SCROLLEABLE ───────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        _etiquetaInfo(
                          _iconoTipoComida(receta.tipoComida),
                          receta.tipoComida[0].toUpperCase() +
                              receta.tipoComida.substring(1),
                        ),
                        const SizedBox(width: 10),
                        _etiquetaInfo('👥', '${receta.porciones} personas'),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── INGREDIENTES ────────────────────────────────────────
                    const Text(
                      'Ingredientes',
                      style: TextStyle(
                        color: _blanco,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: receta.ingredientes
                          .map((ing) => IngredienteChip(ingrediente: ing))
                          .toList(),
                    ),

                    const SizedBox(height: 28),

                    // ── PASOS ───────────────────────────────────────────────
                    Row(
                      children: [
                        const Text(
                          'Preparación',
                          style: TextStyle(
                            color: _blanco,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (_leyendo)
                          const Text(
                            '🔊 leyendo...',
                            style: TextStyle(color: _naranja, fontSize: 12),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ...receta.pasos.asMap().entries.map((entry) {
                      final numero = entry.key + 1;
                      final paso = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: _naranja,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '$numero',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                paso,
                                style: const TextStyle(
                                  color: _blanco,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 28),

                    // ── BOTÓN DESCARGAR ─────────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _descargada || _guardando
                            ? null
                            : () => _descargarReceta(receta),
                        icon: _guardando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                _descargada
                                    ? Icons.check_circle_outline
                                    : Icons.download_outlined,
                              ),
                        label: Text(
                          _guardando
                              ? 'Guardando...'
                              : _descargada
                                  ? 'Receta guardada'
                                  : 'Descargar receta',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _descargada ? _verde : _naranja,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              _descargada ? _verde : Colors.grey,
                          disabledForegroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _descargarReceta(Receta receta) async {
    if (receta.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar la receta'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _guardando = true);
    try {
      await DatabaseService.instance.marcarComoDescargada(receta.id!);
      setState(() {
        _descargada = true;
        _guardando = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Receta guardada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _guardando = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _etiquetaInfo(String emoji, String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(texto, style: const TextStyle(color: _blanco, fontSize: 13)),
        ],
      ),
    );
  }

  String _iconoTipoComida(String tipo) {
    switch (tipo) {
      case 'desayuno': return '🌅';
      case 'almuerzo': return '🍽️';
      case 'cena':     return '🌙';
      case 'postre':   return '🍰';
      default:         return '🍴';
    }
  }
}