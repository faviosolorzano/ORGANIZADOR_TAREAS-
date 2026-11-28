import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:proyecto_favio/datos/base_datos.dart';
import 'package:proyecto_favio/modelos/tarea.dart';

void main() {
  late Directory carpetaTemporal;
  late BaseDatos base;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    carpetaTemporal = await Directory.systemTemp.createTemp('agenda_prueba_');
    await databaseFactory.setDatabasesPath(carpetaTemporal.path);
    base = BaseDatos();
  });

  tearDown(() async {
    await base.cerrar();
    await carpetaTemporal.delete(recursive: true);
  });

  Tarea ejemplo({int? id, String titulo = 'Entregar laboratorio'}) => Tarea(
    id: id,
    titulo: titulo,
    curso: 'Flutter',
    descripcion: 'CRUD con SQLite',
    fechaEntrega: DateTime(2026, 12, 5),
    prioridad: 'Alta',
  );

  test('CRUD real y persistencia después de cerrar la conexión', () async {
    final id = await base.crearTarea(ejemplo());
    final otroId = await base.crearTarea(ejemplo(titulo: 'Estudiar'));
    await base.cerrar();
    base = BaseDatos();
    final tareas = await base.listarTareas();
    expect(tareas.length, 2);
    expect(tareas.any((tarea) => tarea.id == id), isTrue);
    expect(
      await base.actualizarTarea(ejemplo(id: id, titulo: 'Laboratorio listo')),
      1,
    );
    expect(await base.cambiarEstado(id, true), 1);
    final editada = (await base.listarTareas()).firstWhere(
      (tarea) => tarea.id == id,
    );
    expect(editada.titulo, 'Laboratorio listo');
    expect(editada.completada, isTrue);
    expect(editada.fechaEntrega, DateTime(2026, 12, 5));
    expect(await base.eliminarTarea(id), 1);
    expect((await base.listarTareas()).single.id, otroId);
  });

  test('SQLite rechaza títulos vacíos y no modifica otros registros', () async {
    await expectLater(
      base.crearTarea(ejemplo(titulo: '   ')),
      throwsA(isA<DatabaseException>()),
    );
    final id = await base.crearTarea(ejemplo());
    expect(await base.eliminarTarea(id + 1), 0);
    expect((await base.listarTareas()).length, 1);
  });
}
