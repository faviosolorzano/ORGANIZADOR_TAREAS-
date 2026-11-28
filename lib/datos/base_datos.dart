import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../modelos/tarea.dart';

class BaseDatos {
  BaseDatos();
  // Permite usar una base de prueba sin cambiar el código del CRUD.
  BaseDatos.conConexion(Database conexion) : _conexion = conexion;

  static final BaseDatos instancia = BaseDatos();
  Database? _conexion;
  Future<Database>? _apertura;

  Future<Database> get conexion async {
    if (_conexion != null) return _conexion!;
    // Comparte la apertura si dos pantallas solicitan la base al mismo tiempo.
    _apertura ??= _abrir();
    try {
      _conexion = await _apertura!;
      return _conexion!;
    } finally {
      _apertura = null;
    }
  }

  Future<Database> _abrir() async {
    final carpeta = await getDatabasesPath();
    return openDatabase(
      join(carpeta, 'agenda_favio.db'),
      version: 1,
      onCreate: (base, version) async {
        await base.execute('''
          CREATE TABLE tareas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL CHECK(length(trim(titulo)) > 0),
            curso TEXT NOT NULL CHECK(length(trim(curso)) > 0),
            descripcion TEXT NOT NULL,
            fecha_entrega TEXT NOT NULL,
            prioridad TEXT NOT NULL CHECK(prioridad IN ('Baja', 'Media', 'Alta')),
            completada INTEGER NOT NULL DEFAULT 0 CHECK(completada IN (0, 1))
          )
        ''');
      },
    );
  }

  // CREATE: devuelve el identificador asignado por SQLite.
  Future<int> crearTarea(Tarea tarea) async {
    final base = await conexion;
    return base.insert('tareas', tarea.aMapa());
  }

  // READ: primero las pendientes, ordenadas por fecha de entrega.
  Future<List<Tarea>> listarTareas() async {
    final base = await conexion;
    final filas = await base.query(
      'tareas',
      orderBy: 'completada ASC, fecha_entrega ASC, id DESC',
    );
    return filas.map(Tarea.desdeMapa).toList();
  }

  // UPDATE: whereArgs envía el identificador sin concatenarlo al SQL.
  Future<int> actualizarTarea(Tarea tarea) async {
    if (tarea.id == null) throw ArgumentError('La tarea debe tener un id.');
    final base = await conexion;
    return base.update(
      'tareas',
      tarea.aMapa(),
      where: 'id = ?',
      whereArgs: [tarea.id],
    );
  }

  Future<int> cambiarEstado(int id, bool completada) async {
    final base = await conexion;
    return base.update(
      'tareas',
      {'completada': completada ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE: elimina únicamente la tarea seleccionada.
  Future<int> eliminarTarea(int id) async {
    final base = await conexion;
    return base.delete('tareas', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> cerrar() async {
    final base = _conexion;
    if (base != null) await base.close();
    _conexion = null;
  }
}
