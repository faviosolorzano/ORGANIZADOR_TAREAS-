class Tarea {
  const Tarea({
    this.id,
    required this.titulo,
    required this.curso,
    required this.descripcion,
    required this.fechaEntrega,
    this.prioridad = 'Media',
    this.completada = false,
  });

  final int? id;
  final String titulo;
  final String curso;
  final String descripcion;
  final DateTime fechaEntrega;
  final String prioridad;
  final bool completada;

  // SQLite guarda los booleanos como 0 o 1 y las fechas como texto.
  Map<String, Object?> aMapa() => {
    'titulo': titulo,
    'curso': curso,
    'descripcion': descripcion,
    'fecha_entrega': fechaEntrega.toIso8601String(),
    'prioridad': prioridad,
    'completada': completada ? 1 : 0,
  };

  factory Tarea.desdeMapa(Map<String, Object?> mapa) => Tarea(
    id: mapa['id'] as int,
    titulo: mapa['titulo'] as String,
    curso: mapa['curso'] as String,
    descripcion: mapa['descripcion'] as String,
    fechaEntrega: DateTime.parse(mapa['fecha_entrega'] as String),
    prioridad: mapa['prioridad'] as String,
    completada: mapa['completada'] == 1,
  );
}
