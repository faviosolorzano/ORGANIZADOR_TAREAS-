# Agenda Favio

CRUD de tareas académicas desarrollado con Flutter, Dart y SQLite para presentar en un celular Android conectado por USB.

## Estructura

```text
lib/
  main.dart                       Inicio de la app y tema visual
  modelos/
    tarea.dart                    Datos de una tarea y conversión a Map
  datos/
    base_datos.dart               Conexión, tabla y operaciones SQLite
  pantallas/
    lista_tareas.dart             Consulta, búsqueda, filtros y eliminación
    formulario_tarea.dart         Crear y editar con un solo formulario
    detalle_tarea.dart            Consultar todos los datos de una tarea
  widgets/
    tarjeta_tarea.dart            Presentación reutilizable de una tarea
  utilidades/
    fechas.dart                   Mostrar fechas como día/mes/año
```

## Cómo explicar el funcionamiento

1. `main.dart` inicia `AgendaApp` y muestra `ListaTareas`.
2. `BaseDatos` abre `agenda_favio.db` en la carpeta privada de la aplicación. La tabla se crea solo la primera vez.
3. `Tarea` representa un registro. `aMapa` prepara los datos para SQLite y `desdeMapa` convierte una fila en un objeto Dart.
4. Al guardar, el formulario valida título y curso. Si no hay id llama a `crearTarea`; si ya existe llama a `actualizarTarea`.
5. `await` espera a que SQLite termine antes de regresar. La lista vuelve a consultar los datos para mostrar los cambios.
6. El checkbox actualiza el estado. El menú de cada tarjeta permite editar o eliminar con confirmación.
7. Los métodos `update` y `delete` usan `where: 'id = ?'` y `whereArgs` para actuar sobre un solo registro.
8. `setState` actualiza lo que se ve en pantalla. `mounted` evita actualizar una pantalla que ya se cerró.

No se usan paquetes de gestión de estado ni capas adicionales. Los textos y variables de la aplicación están en español. Las pantallas manejan carga, errores y validación. La descripción es opcional.

## CRUD en SQLite

| Operación | Método |
| --- | --- |
| Crear | `crearTarea` |
| Leer | `listarTareas` |
| Actualizar | `actualizarTarea` y `cambiarEstado` |
| Eliminar | `eliminarTarea` |

Los datos permanecen al cerrar la aplicación. Desinstalarla o borrar sus datos elimina su base local. La búsqueda y los filtros trabajan sobre la lista consultada; no cambian los registros. La app empieza vacía para que puedas demostrar la creación de tus propias tareas.

## Ejecutar en el celular

Activa la depuración USB, conecta el teléfono con un cable de datos y acepta la autorización. Desde la carpeta del proyecto:

```powershell
flutter pub get
flutter devices
flutter run -d ID_DEL_CELULAR
```

Reemplaza `ID_DEL_CELULAR` por el identificador que muestra `flutter devices`. Si Flutter no está en el PATH, usa `C:\flutter\flutter\bin\flutter.bat` en lugar de `flutter`.

En la terminal, `r` aplica hot reload y `R` reinicia la app. También puedes seleccionar el celular como dispositivo en Android Studio o VS Code. Para demostrar persistencia, cierra completamente la app y ábrela otra vez. No presentar en Chrome: este desarrollo usa SQLite para móvil.

## Comprobar el proyecto

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

Las pruebas de base de datos usan SQLite real en una carpeta temporal y verifican crear, leer, editar, cambiar estado, eliminar y volver a abrir el archivo. La prueba de pantallas usa una base de prueba para verificar validación, navegación, búsqueda y confirmación de borrado. `sqflite_common_ffi` se utiliza solo para pruebas de desarrollo; el celular usa `sqflite`.

## Recorrido para la exposición

Crear una tarea → consultar sus detalles → editarla → marcarla como completada → filtrar y buscar → cerrar y abrir la app → eliminar con confirmación.

## Referencias

- Material de clase: Semana13.docx, adaptando el ejemplo de notas a tareas académicas.
- Flutter: https://docs.flutter.dev/cookbook/persistence/sqlite
- sqflite: https://pub.dev/packages/sqflite

## Estado de la verificación en este equipo

- `flutter analyze`: sin problemas.
- `flutter test`: tres pruebas aprobadas.
- Compilación Android debug completada. Se reparó el NDK 27.0.12077973 y se instalaron las herramientas de Android necesarias.
- App instalada y abierta en Samsung Galaxy A36 (SM-A366E) mediante USB y Flutter en modo debug. Se comprobó la pantalla real; el recorrido completo del CRUD en el teléfono queda disponible para la demostración.

## Diseño de vidrio

`lib/widgets/estilo_cristal.dart` contiene el estilo inspirado en Liquid Glass:

- `PantallaCristal`: fondo degradado, luces suaves y barra superior translúcida.
- `SuperficieCristal`: tarjeta con transparencia, borde luminoso y desenfoque de lo que está detrás.
- `BackdropFilter` aplica el desenfoque; `ClipRRect` limita el efecto al borde redondeado.

Las pantallas reutilizan esos componentes. Los formularios y filtros reciben sus colores desde el tema en `main.dart`. El diseño está hecho con Flutter, sin paquetes visuales adicionales ni cambios en la tabla SQLite.

El archivo android/build.gradle.kts consulta mavenLocal() antes de los repositorios remotos. Esto permite reutilizar el motor oficial de Flutter disponible en la laptop y evitar repetir una descarga lenta. El archivo usado se reconstruyó desde el SDK instalado y se verificó que coincide exactamente con el MD5 publicado por Google. En otro equipo se usan los repositorios remotos si esa dependencia no está disponible localmente.
