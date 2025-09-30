// Importaciones necesarias
import 'package:flutter/material.dart';            // Widgets de Flutter (UI)
import 'package:propuesto3/database_helper.dart'; // Clase para manejar la base de datos
import 'libros.dart';                             // Modelo de datos (Libro)

// Función principal de Flutter
void main() {
  runApp(const MainApp()); // Ejecuta la aplicación
}

// Clase principal sin estado (configuración general)
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter demo Crud',    // Título de la app
      theme: ThemeData(              // Tema visual de la app
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),      // Pantalla inicial
    );
  }
}

// Pantalla principal (con estado, porque la lista de libros puede cambiar)
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

// Estado de la pantalla principal
class _MyHomePageState extends State<MyHomePage> {
  final DatabaseHelper _dbhelper = DatabaseHelper();          // Acceso a la BD
  final TextEditingController _EditTituloLibro = TextEditingController(); // Controlador para input de título
  List<Libro> _items = [];                                    // Lista de libros en memoria

  @override
  void initState() {
    super.initState();
    _cargarListaLibros(); // Cargar datos al iniciar la app
  }

  // Cargar todos los libros desde la base de datos
  Future<void> _cargarListaLibros() async {
    final items = await _dbhelper.getItems();
    setState(() {
      _items = items; // Actualiza el estado con los libros obtenidos
    });
  }

  // Agregar un nuevo libro a la BD
  void _agregarNuevoLibro(String tituloLibro) async {
    final nuevoLibro = Libro(tituloLibro: tituloLibro);
    await _dbhelper.insertLibro(nuevoLibro); // Inserta en BD
    print("SE AGREGO EL NUEVO LIBRO");
    _cargarListaLibros(); // Refresca la lista
  }

  // Ventana modal para agregar libros (bottom sheet)
  void _mostrarVentanaAgregar() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // 🔹 Permite que el teclado no tape el campo
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, // Ajusta al teclado
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Ajusta el tamaño al contenido
            children: [
              Text(
                "Agregar título",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _EditTituloLibro,
                decoration: const InputDecoration(
                  labelText: "Título del libro",
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  if (_EditTituloLibro.text.isNotEmpty) {
                    _agregarNuevoLibro(_EditTituloLibro.text.toString());
                    _EditTituloLibro.clear(); // Limpiar input
                    Navigator.of(context).pop(); // Cierra el modal
                  }
                },
                child: const Text("Guardar"),
              ),
            ],
          ),
        );
      },
    );
  }

  // Eliminar libro de la BD
  void _eliminarLibro(int id) async {
    await _dbhelper.eliminar('libros', where: 'id = ?', whereArgs: [id]);
    _cargarListaLibros(); // Refrescar lista
  }

  // Confirmar eliminación con un diálogo
  void _mostrarMensajeModificar(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmar eliminacion"),
          content: const Text("¿Estas seguro de que quieres eliminar este libro?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cancela
              },
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                _eliminarLibro(id); // Elimina el libro
                Navigator.of(context).pop(); // Cierra el diálogo
              },
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }

  // Actualizar título de un libro
  void _actualizarLibro(int id, String nuevoTitulo) async {
    await _dbhelper.actualizar(
      'libros',
      {'tituloLibro': nuevoTitulo}, // Campo a actualizar
      where: 'id = ?',
      whereArgs: [id],
    );
    _cargarListaLibros(); // Refresca la lista
  }

  // Ventana de edición de libro
  void _ventanaEditar(int id, String tituloActual) {
    TextEditingController tituloController = TextEditingController(
      text: tituloActual, // Valor actual como predeterminado
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Codificar Titulo del Libro"),
          content: TextField(
            controller: tituloController,
            decoration: const InputDecoration(
              hintText: "Escribe el nuevo titulo",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cancela
              },
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                if (tituloController.text.isNotEmpty) {
                  _actualizarLibro(id, tituloController.text.toString());
                }
                Navigator.of(context).pop(); // Cierra ventana
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  // Construcción de la interfaz principal
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SqlLite Flutter"),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: ListView.separated(
        itemCount: _items.length, // Número de libros
        separatorBuilder: (context, index) => const Divider(), // Separador
        itemBuilder: (context, index) {
          final libro = _items[index];
          return ListTile(
            title: Text(libro.tituloLibro),     // Muestra el título
            subtitle: Text('Id: ${libro.id}'),  // Muestra el id
            trailing: IconButton(               // Botón para eliminar
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () {
                _mostrarMensajeModificar(int.parse(libro.id.toString()));
              },
            ),
            onTap: () {
              _ventanaEditar(int.parse(libro.id.toString()), libro.tituloLibro);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarVentanaAgregar, // Abre modal para agregar
        child: const Icon(Icons.add),
      ),
    );
  }
}
