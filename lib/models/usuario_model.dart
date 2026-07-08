// Modelo de Usuario para SQLite
// Solo guarda el nombre del usuario (se usa una sola vez al registrarse)
class Usuario {
  // Identificador único, lo maneja SQLite automáticamente
  final int? id;

  // Nombre que el usuario escribió en la pantalla de registro
  final String nombre;

  // Constructor
  Usuario({
    this.id,
    required this.nombre,
  });

  // Convierte el objeto a Map para guardar en SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
    };
  }

  // Crea un Usuario desde un Map (cuando leemos de la base de datos)
  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'],
      nombre: map['nombre'],
    );
  }
}