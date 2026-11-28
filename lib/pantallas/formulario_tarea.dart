import '../widgets/estilo_cristal.dart';
import 'package:flutter/material.dart';
import '../datos/base_datos.dart';
import '../modelos/tarea.dart';
import '../utilidades/fechas.dart';

class FormularioTarea extends StatefulWidget {
  const FormularioTarea({super.key, required this.baseDatos, this.tarea});
  final BaseDatos baseDatos;
  final Tarea? tarea;
  @override
  State<FormularioTarea> createState() => _FormularioTareaState();
}

class _FormularioTareaState extends State<FormularioTarea> {
  final _formulario = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _curso = TextEditingController();
  final _descripcion = TextEditingController();
  late DateTime _fechaEntrega;
  String _prioridad = 'Media';
  bool _completada = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final tarea = widget.tarea;
    _titulo.text = tarea?.titulo ?? '';
    _curso.text = tarea?.curso ?? '';
    _descripcion.text = tarea?.descripcion ?? '';
    _fechaEntrega = tarea?.fechaEntrega ?? DateUtils.dateOnly(DateTime.now());
    _prioridad = tarea?.prioridad ?? 'Media';
    _completada = tarea?.completada ?? false;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _curso.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaEntrega,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Fecha de entrega',
      cancelText: 'Cancelar',
      confirmText: 'Elegir',
    );
    if (fecha != null && mounted) setState(() => _fechaEntrega = fecha);
  }

  String? _validarCampo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Este campo es obligatorio.';
    }
    return null;
  }

  Future<void> _guardarTarea() async {
    if (_guardando || !_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _guardando = true);
    final tarea = Tarea(
      id: widget.tarea?.id,
      titulo: _titulo.text.trim(),
      curso: _curso.text.trim(),
      descripcion: _descripcion.text.trim(),
      fechaEntrega: _fechaEntrega,
      prioridad: _prioridad,
      completada: _completada,
    );
    try {
      // El mismo formulario sirve para crear y editar.
      if (tarea.id == null) {
        await widget.baseDatos.crearTarea(tarea);
      } else {
        final filas = await widget.baseDatos.actualizarTarea(tarea);
        if (filas != 1) throw StateError('Tarea no encontrada');
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo guardar. Inténtalo nuevamente.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_guardando,
    child: PantallaCristal(
      appBar: AppBar(
        title: Text(widget.tarea == null ? 'Nueva tarea' : 'Editar tarea'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Form(
              key: _formulario,
              child: ListView(
                padding: const EdgeInsets.all(20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  const Text(
                    'Un paso más cerca.',
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text('Completa los datos de tu actividad académica.'),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _titulo,
                    enabled: !_guardando,
                    decoration: const InputDecoration(
                      labelText: 'Título',
                      prefixIcon: Icon(Icons.edit_note),
                    ),
                    validator: _validarCampo,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _curso,
                    enabled: !_guardando,
                    decoration: const InputDecoration(
                      labelText: 'Curso',
                      prefixIcon: Icon(Icons.school_outlined),
                    ),
                    validator: _validarCampo,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descripcion,
                    enabled: !_guardando,
                    decoration: const InputDecoration(
                      labelText: 'Descripción (opcional)',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 14),
                  SuperficieCristal(
                    child: ListTile(
                      enabled: !_guardando,
                      leading: const Icon(Icons.calendar_month_outlined),
                      title: const Text('Fecha de entrega'),
                      subtitle: Text(mostrarFecha(_fechaEntrega)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _elegirFecha,
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    initialValue: _prioridad,
                    decoration: const InputDecoration(labelText: 'Prioridad'),
                    items: ['Baja', 'Media', 'Alta']
                        .map(
                          (valor) => DropdownMenuItem(
                            value: valor,
                            child: Text(valor),
                          ),
                        )
                        .toList(),
                    onChanged: _guardando
                        ? null
                        : (valor) => setState(() => _prioridad = valor!),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tarea completada'),
                    value: _completada,
                    onChanged: _guardando
                        ? null
                        : (valor) => setState(() => _completada = valor),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _guardando ? null : _guardarTarea,
                    icon: _guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(_guardando ? 'Guardando…' : 'Guardar tarea'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.all(18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
