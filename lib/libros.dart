// Clase modelo que representa un libro en la aplicación y en la base de datos
class Libro {
  int? id;              // Identificador único del libro (puede ser nulo porque SQLite lo genera automáticamente)
  String tituloLibro;   // Título del libro (campo obligatorio)

  // Constructor de la clase Libro
  Libro({this.id, required this.tituloLibro});

  // Convierte un objeto Libro a un mapa (clave-valor) para guardar en SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,                   // clave 'id' con valor de la propiedad id
      'tituloLibro': tituloLibro, // clave 'tituloLibro' con el título del libro
    };
  }

  // Convierte un mapa (de SQLite) a un objeto Libro (constructor alternativo)
  factory Libro.fromMap(Map<String, dynamic> map) {
    return Libro(
      id: map['id'],                     // asigna el id del mapa
      tituloLibro: map['tituloLibro'],   // asigna el título del mapa
    );
  }
}
