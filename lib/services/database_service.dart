// Paquete de SQLite para Flutter
import 'package:sqflite/sqflite.dart';

// Para encontrar la carpeta donde guardar la base de datos en el dispositivo
import 'package:path/path.dart';

// Importa los modelos
import '../models/receta_model.dart';
import '../models/ingrediente_model.dart';
import '../models/usuario_model.dart';

// Para convertir JSON (ingredientes se guardan como JSON string en SQLite)
import 'dart:convert';

// Esta clase reemplaza a IsarService
// Mismo patrón Singleton: una sola instancia compartida en toda la app
class DatabaseService {
  // Constructor privado
  DatabaseService._();

  // La única instancia que va a existir
  static final DatabaseService instance = DatabaseService._();

  // Aquí se guarda la conexión abierta a la base de datos
  late Database _db;

  // Abre (o crea) la base de datos. Se llama UNA VEZ al iniciar la app
  Future<void> init() async {
    // Obtiene la ruta donde SQLite guarda la base de datos en el dispositivo
    final dbPath = await getDatabasesPath();

    // Construye la ruta completa al archivo de la base de datos
    final path = join(dbPath, 'sazon_ia.db');

    // Abre la base de datos (la crea si no existe)
    _db = await openDatabase(
      path,
      // Versión de la base de datos (útil para migraciones futuras)
      version: 1,
      // Se ejecuta solo la primera vez que se crea la base de datos
      // equivalente a los CREATE TABLE de SQL que ya conoces
      onCreate: (db, version) async {
        // Tabla de usuarios (normalmente solo tendrá un registro)
        await db.execute('''
          CREATE TABLE usuarios (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL
          )
        ''');

        // Tabla de recetas
        // ingredientes y pasos se guardan como texto JSON
        // porque SQLite no soporta listas directamente
        await db.execute('''
          CREATE TABLE recetas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            tipoComida TEXT NOT NULL,
            porciones INTEGER NOT NULL,
            ingredientes TEXT NOT NULL,
            pasos TEXT NOT NULL,
            urlImagen TEXT,
            fechaCreacion INTEGER NOT NULL,
            descargada INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // Guarda el nombre del usuario (solo se usa una vez, en el registro)
  Future<void> guardarUsuario(String nombre) async {
    await _db.insert(
      'usuarios',
      {'nombre': nombre},
      // Si ya existe un usuario, lo reemplaza
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Revisa si ya existe un usuario guardado
  // Retorna null si no hay ninguno (primera vez que se abre la app)
  Future<Usuario?> obtenerUsuario() async {
    final List<Map<String, dynamic>> maps = await _db.query('usuarios');
    if (maps.isEmpty) return null;
    return Usuario.fromMap(maps.first);
  }

  // Guarda una receta en la base de datos
  Future<void> guardarReceta(Receta receta) async {
    // Convierte los ingredientes a JSON string para poder guardarlos
    final ingredientesJson = jsonEncode(
      receta.ingredientes.map((i) => i.toMap()).toList(),
    );

    // Convierte los pasos a string separado por "||"
    final pasosStr = receta.pasos.join('||');

    await _db.insert(
      'recetas',
      {
        'nombre': receta.nombre,
        'tipoComida': receta.tipoComida,
        'porciones': receta.porciones,
        'ingredientes': ingredientesJson,
        'pasos': pasosStr,
        'urlImagen': receta.urlImagen,
        // Guarda la fecha como número para poder ordenar por fecha
        'fechaCreacion': receta.fechaCreacion.millisecondsSinceEpoch,
        // SQLite no tiene boolean, usa 1/0
        'descargada': receta.descargada ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Convierte un Map de SQLite en un objeto Receta
  // (función auxiliar usada por los métodos de lectura)
  Receta _mapToReceta(Map<String, dynamic> map) {
    // Decodifica el JSON string de ingredientes de vuelta a lista de objetos
    final ingredientesRaw = jsonDecode(map['ingredientes']) as List;
    final ingredientes = ingredientesRaw
        .map((i) => Ingrediente.fromMap(i as Map<String, dynamic>))
        .toList();

    // Decodifica los pasos separados por "||" de vuelta a lista de strings
    final pasos = (map['pasos'] as String).split('||');

    return Receta(
      id: map['id'],
      nombre: map['nombre'],
      tipoComida: map['tipoComida'],
      porciones: map['porciones'],
      ingredientes: ingredientes,
      pasos: pasos,
      urlImagen: map['urlImagen'],
      // Convierte el número de vuelta a DateTime
      fechaCreacion: DateTime.fromMillisecondsSinceEpoch(map['fechaCreacion']),
      // Convierte 1/0 de vuelta a boolean
      descargada: map['descargada'] == 1,
    );
  }

  // Obtiene todas las recetas guardadas, ordenadas por fecha más reciente
  Future<List<Receta>> obtenerHistorial() async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'recetas',
      // Ordena por fechaCreacion de mayor a menor (más reciente primero)
      orderBy: 'fechaCreacion DESC',
    );
    return maps.map(_mapToReceta).toList();
  }

  // Obtiene solo las recetas que el usuario marcó como descargadas
  Future<List<Receta>> obtenerDescargadas() async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'recetas',
      // Filtra solo las que tienen descargada = 1
      where: 'descargada = ?',
      whereArgs: [1],
    );
    return maps.map(_mapToReceta).toList();
  }

  // Marca una receta como descargada (para verla offline)
  Future<void> marcarComoDescargada(int id) async {
    await _db.update(
      'recetas',
      {'descargada': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}