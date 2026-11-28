import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_favio/main.dart';
import 'package:proyecto_favio/datos/base_datos.dart';
import 'package:proyecto_favio/modelos/tarea.dart';

// Sustituye SQLite solo en la prueba de pantallas; su persistencia se prueba aparte.
class BaseDatosDePrueba extends BaseDatos {
  final tareas = <Tarea>[];
  @override
  Future<List<Tarea>> listarTareas() async => List.of(tareas);
  @override
  Future<int> crearTarea(Tarea tarea) async {
    tareas.add(
      Tarea(
        id: 1,
        titulo: tarea.titulo,
        curso: tarea.curso,
        descripcion: tarea.descripcion,
        fechaEntrega: tarea.fechaEntrega,
        prioridad: tarea.prioridad,
        completada: tarea.completada,
      ),
    );
    return 1;
  }

  @override
  Future<int> eliminarTarea(int id) async {
    tareas.removeWhere((tarea) => tarea.id == id);
    return 1;
  }
}

void main() {
  testWidgets('Valida, crea, consulta, busca y confirma antes de eliminar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(AgendaApp(baseDatos: BaseDatosDePrueba()));
    await tester.pumpAndSettle();
    expect(find.text('Tu agenda empieza aquí'), findsOneWidget);
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Guardar tarea'));
    await tester.tap(find.text('Guardar tarea'));
    await tester.pumpAndSettle();
    expect(find.text('Este campo es obligatorio.'), findsNWidgets(2));
    final campos = find.byType(TextFormField);
    await tester.ensureVisible(campos.at(0));
    await tester.enterText(campos.at(0), 'Preparar exposición');
    await tester.enterText(campos.at(1), 'Flutter');
    await tester.ensureVisible(find.text('Guardar tarea'));
    await tester.tap(find.text('Guardar tarea'));
    await tester.pumpAndSettle();
    expect(find.text('Preparar exposición'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'otro curso');
    await tester.pumpAndSettle();
    expect(find.text('No hay coincidencias'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preparar exposición'));
    await tester.pumpAndSettle();
    expect(find.text('Detalle de tarea'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Opciones de tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Preparar exposición'), findsOneWidget);
    await tester.tap(find.byTooltip('Opciones de tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Tu agenda empieza aquí'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
