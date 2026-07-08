// Modelo de Ingrediente para SQLite
// Es una clase simple sin anotaciones de base de datos
class Ingrediente {
  // Nombre del ingrediente, ej. "harina", "tomate"
  final String nombre;

  // Cantidad numérica, ej. 250.0, 2.0, 0.5
  final double cantidad;

  // Unidad de medida que devuelve Gemini: "g", "ml" o "unidad"
  // Esta es la que después convertiremos a cucharadas/tazas
  final String unidad;

  // Constructor
  Ingrediente({
    required this.nombre,
    required this.cantidad,
    required this.unidad,
  });

  // Convierte el objeto a Map para poder serializarlo como JSON
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'cantidad': cantidad,
      'unidad': unidad,
    };
  }

  // Crea un Ingrediente desde un Map (cuando leemos de la base de datos)
  factory Ingrediente.fromMap(Map<String, dynamic> map) {
    return Ingrediente(
      nombre: map['nombre'],
      cantidad: (map['cantidad'] as num).toDouble(),
      unidad: map['unidad'],
    );
  }
}