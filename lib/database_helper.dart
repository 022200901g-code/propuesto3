// Importa la clase Libro (modelo de datos)
import 'package:propuesto3/libros.dart';
// Importa la librería sqflite para manejar bases de datos SQLite en Flutter
import 'package:sqflite/sqflite.dart';
// Importa path para construir rutas de archivo en el sistema
import 'package:path/path.dart';

// Clase encargada de manejar la base de datos SQLite
class DatabaseHelper {
  // Implementación Singleton (una sola instancia en toda la app)
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  // Objeto de la base de datos (puede ser null hasta que se inicialice)
  static Database? _database;

  // Constructor privado para el patrón Singleton
  DatabaseHelper._internal();

  // Getter para obtener la base de datos, inicializa si aún no existe
  Future<Database> get database async {
    if (_database != null) return _database!; // Si ya está creada, la devuelve
    _database = await _initDatabase();        // Si no, la inicializa
    return _database!;
  }

  // Inicializa la base de datos (crea archivo bdlibros.db en el dispositivo)
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'bdlibros.db');
    return await openDatabase(
      path,
      onCreate: (db, version) {
        // Se ejecuta solo la primera vez: crea la tabla 'libros'
        return db.execute(
          "CREATE TABLE libros (id INTEGER PRIMARY KEY AUTOINCREMENT, tituloLibro TEXT)",
        );
      },
      version: 1, // Versión de la base de datos
    );
  }

  // Inserta un libro en la base de datos
  Future<void> insertLibro(Libro item) async {
    final db = await database;   // Obtiene la base de datos
    await db.insert(
      'libros',                  // Nombre de la tabla
      item.toMap(),              // Convierte el objeto Libro a mapa
      conflictAlgorithm: ConflictAlgorithm.replace, // Reemplaza si existe duplicado
    );
  }

  // Obtiene todos los libros almacenados
  Future<List<Libro>> getItems() async {
    final db = await database;                 // Obtiene la base de datos
    final List<Map<String, dynamic>> maps =    // Consulta la tabla libros
        await db.query('libros');

    // Convierte la lista de mapas en lista de objetos Libro
    return List.generate(maps.length, (i) {
      return Libro(
        id: maps[i]['id'],
        tituloLibro: maps[i]['tituloLibro'],
      );
    });
  }

  // Elimina registros de la tabla según condición
  Future<int> eliminar(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await _initDatabase();
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  // Actualiza registros en la tabla según condición
  Future<int> actualizar(
    String table,
    Map<String, dynamic> values, { // Nuevos valores en formato mapa
    String? where,                 // Condición (ejemplo: id = ?)
    List<Object?>? whereArgs,      // Argumentos de la condición
  }) async {
    final db = await _initDatabase();
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }
}
