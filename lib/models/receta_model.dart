// Modelo de Receta para SQLite
import 'ingrediente_model.dart';

class Receta {
  // Identificador único, lo maneja SQLite automáticamente (autoincrement)
  final int? id;

  // Nombre de la receta, ej. "Arroz con pollo"
  final String nombre;

  // Tipo de comida: "desayuno", "almuerzo", "cena" o "postre"
  final String tipoComida;

  // Para cuántas personas es la receta
  final int porciones;

  // Lista de ingredientes como lista de objetos Ingrediente
  final List<Ingrediente> ingredientes;

  // Lista de pasos de preparación, cada string es un paso completo
  final List<String> pasos;

  // Link de imagen de Unsplash (puede ser null si no hay imagen)
  final String? urlImagen;

  // Fecha en que se generó/guardó la receta
  final DateTime fechaCreacion;

  // true si el usuario la descargó para ver offline
  final bool descargada;

  // Constructor de la clase
  Receta({
    this.id,
    required this.nombre,
    required this.tipoComida,
    required this.porciones,
    required this.ingredientes,
    required this.pasos,
    this.urlImagen,
    required this.fechaCreacion,
    this.descargada = false,
  });

  // Convierte el objeto Receta a un Map para guardar en SQLite
  // Los ingredientes y pasos se guardan como texto JSON
  // porque SQLite no soporta listas directamente
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'tipoComida': tipoComida,
      'porciones': porciones,
      // Convierte la lista de ingredientes a JSON string para guardar en SQLite
      'ingredientes': ingredientes.map((i) => i.toMap()).toList().toString(),
      // Convierte la lista de pasos a JSON string
      'pasos': pasos.join('||'),
      'urlImagen': urlImagen,
      // Guarda la fecha como número (milliseconds) para facilitar ordenamiento
      'fechaCreacion': fechaCreacion.millisecondsSinceEpoch,
      // SQLite no tiene boolean, usa 1/0
      'descargada': descargada ? 1 : 0,
    };
  }
}