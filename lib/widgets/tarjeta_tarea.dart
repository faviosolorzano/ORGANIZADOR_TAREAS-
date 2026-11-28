import 'estilo_cristal.dart';
import 'package:flutter/material.dart';
import '../modelos/tarea.dart';
import '../utilidades/fechas.dart';

class TarjetaTarea extends StatelessWidget {
  const TarjetaTarea({
    super.key,
    required this.tarea,
    required this.alAbrir,
    required this.alCambiarEstado,
    required this.alEliminar,
    required this.alEditar,
  });
  final Tarea tarea;
  final VoidCallback alAbrir, alCambiarEstado, alEliminar, alEditar;

  @override
  Widget build(BuildContext context) {
    final colorPrioridad = switch (tarea.prioridad) {
      'Alta' => Colors.deepOrange.shade700,
      'Baja' => Colors.teal.shade700,
      _ => Colors.indigo.shade600,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SuperficieCristal(
        child: InkWell(
          onTap: alAbrir,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 10, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: tarea.completada,
                  onChanged: (_) => alCambiarEstado(),
                  semanticLabel: 'Cambiar estado de ${tarea.titulo}',
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarea.curso,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        tarea.titulo,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          decoration: tarea.completada
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          Text(
                            mostrarFecha(tarea.fechaEntrega),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            tarea.prioridad,
                            style: TextStyle(
                              color: colorPrioridad,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            tarea.completada ? 'Completada' : 'Pendiente',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Opciones de tarea',
                  onSelected: (opcion) {
                    if (opcion == 'editar') alEditar();
                    if (opcion == 'eliminar') alEliminar();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'editar', child: Text('Editar')),
                    PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
