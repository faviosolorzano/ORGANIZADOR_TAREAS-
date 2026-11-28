import '../widgets/estilo_cristal.dart';
import 'package:flutter/material.dart';
import '../datos/base_datos.dart';
import '../modelos/tarea.dart';
import '../utilidades/fechas.dart';
import 'formulario_tarea.dart';

class DetalleTarea extends StatelessWidget {
  const DetalleTarea({super.key, required this.baseDatos, required this.tarea});
  final BaseDatos baseDatos;
  final Tarea tarea;

  Future<void> _editar(BuildContext context) async {
    final guardada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioTarea(baseDatos: baseDatos, tarea: tarea),
      ),
    );
    // Regresa a la lista para mostrar los datos recién guardados.
    if (guardada == true && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => PantallaCristal(
    appBar: AppBar(title: const Text('Detalle de tarea')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(tarea.completada ? 'Completada' : 'Pendiente'),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                tarea.titulo,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              _dato('Curso', tarea.curso),
              _dato('Fecha de entrega', mostrarFecha(tarea.fechaEntrega)),
              _dato('Prioridad', tarea.prioridad),
              _dato(
                'Descripción',
                tarea.descripcion.isEmpty
                    ? 'Sin descripción.'
                    : tarea.descripcion,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _editar(context),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar tarea'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _dato(String etiqueta, String valor) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: SuperficieCristal(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 6),
          Text(valor, style: const TextStyle(fontSize: 17, height: 1.5)),
        ],
      ),
    ),
  );
}
