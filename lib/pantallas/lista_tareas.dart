import '../widgets/estilo_cristal.dart';
import 'package:flutter/material.dart';
import '../datos/base_datos.dart';
import '../modelos/tarea.dart';
import '../widgets/tarjeta_tarea.dart';
import 'formulario_tarea.dart';
import 'detalle_tarea.dart';

class ListaTareas extends StatefulWidget {
  const ListaTareas({super.key, required this.baseDatos});
  final BaseDatos baseDatos;
  @override
  State<ListaTareas> createState() => _ListaTareasState();
}

class _ListaTareasState extends State<ListaTareas> {
  List<Tarea> _tareas = [];
  String _busqueda = '';
  String _filtro = 'Todas';
  bool _cargando = true;
  bool _procesando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarTareas();
  }

  Future<void> _cargarTareas() async {
    try {
      final tareasGuardadas = await widget.baseDatos.listarTareas();
      if (!mounted) return;
      setState(() {
        _tareas = tareasGuardadas;
        _error = null;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudieron cargar las tareas.';
        _cargando = false;
      });
    }
  }

  // Espera el regreso del formulario y vuelve a consultar SQLite.
  Future<void> _abrirFormulario([Tarea? tarea]) async {
    final guardada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            FormularioTarea(baseDatos: widget.baseDatos, tarea: tarea),
      ),
    );
    if (guardada == true && mounted) {
      await _cargarTareas();
      if (mounted) _mostrarMensaje('Tarea guardada.');
    }
  }

  Future<void> _verDetalle(Tarea tarea) async {
    final modificada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleTarea(baseDatos: widget.baseDatos, tarea: tarea),
      ),
    );
    if (modificada == true && mounted) await _cargarTareas();
  }

  Future<void> _cambiarEstado(Tarea tarea) async {
    if (_procesando) return;
    setState(() => _procesando = true);
    try {
      final filas = await widget.baseDatos.cambiarEstado(
        tarea.id!,
        !tarea.completada,
      );
      if (filas != 1) throw StateError('Tarea no encontrada');
      if (mounted) await _cargarTareas();
    } catch (_) {
      if (mounted) _mostrarMensaje('No se pudo cambiar el estado.');
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  Future<void> _eliminarTarea(Tarea tarea) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text(
          '¿Eliminar “${tarea.titulo}”? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted || _procesando) return;
    setState(() => _procesando = true);
    try {
      final filas = await widget.baseDatos.eliminarTarea(tarea.id!);
      if (filas != 1) throw StateError('Tarea no encontrada');
      if (!mounted) return;
      await _cargarTareas();
      if (mounted) _mostrarMensaje('Tarea eliminada.');
    } catch (_) {
      if (mounted) _mostrarMensaje('No se pudo eliminar la tarea.');
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  List<Tarea> get _tareasFiltradas => _tareas.where((tarea) {
    final texto = '${tarea.titulo} ${tarea.curso}'.toLowerCase();
    final coincideBusqueda = texto.contains(_busqueda.toLowerCase().trim());
    final coincideEstado =
        _filtro == 'Todas' ||
        (_filtro == 'Completadas' ? tarea.completada : !tarea.completada);
    return coincideBusqueda && coincideEstado;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final tareasVisibles = _tareasFiltradas;
    final pendientes = _tareas.where((tarea) => !tarea.completada).length;
    return PantallaCristal(
      appBar: AppBar(
        title: const Text(
          'Agenda Favio',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: _cargando || _procesando ? null : _cargarTareas,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _procesando ? null : () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Organiza tu siguiente logro.',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SuperficieCristal(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$pendientes tareas pendientes',
                              style: const TextStyle(
                                color: Color(0xFF473377),
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${_tareas.length} en total · ${_tareas.length - pendientes} completadas',
                              style: const TextStyle(
                                color: Color(0xFF473377),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'Buscar tarea o curso',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (texto) => setState(() => _busqueda = texto),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: ['Todas', 'Pendientes', 'Completadas']
                            .map(
                              (estado) => ChoiceChip(
                                label: Text(estado),
                                selected: _filtro == estado,
                                onSelected: (_) =>
                                    setState(() => _filtro = estado),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                if (_procesando) const LinearProgressIndicator(),
                Expanded(
                  child: _cargando
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_error!),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: _cargarTareas,
                                  child: const Text('Reintentar'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _cargarTareas,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                            children: [
                              if (tareasVisibles.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 35,
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.event_note_rounded,
                                        size: 58,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        _tareas.isEmpty
                                            ? 'Tu agenda empieza aquí'
                                            : 'No hay coincidencias',
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _tareas.isEmpty
                                            ? 'Pulsa Nueva tarea para agregar la primera.'
                                            : 'Prueba otra búsqueda o cambia el filtro.',
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ...tareasVisibles.map(
                                (tarea) => TarjetaTarea(
                                  tarea: tarea,
                                  alAbrir: () => _verDetalle(tarea),
                                  alEditar: () => _abrirFormulario(tarea),
                                  alEliminar: () => _eliminarTarea(tarea),
                                  alCambiarEstado: () => _cambiarEstado(tarea),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
