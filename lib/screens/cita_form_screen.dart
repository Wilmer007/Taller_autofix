import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cita.dart';
import '../services/cita_service.dart';
import '../utils/estados.dart';
import '../widgets/campo_selector.dart';
import '../widgets/campo_texto.dart';
import '../widgets/selector_cliente_vehiculo.dart';
import 'orden_form_screen.dart';

class CitaFormScreen extends StatefulWidget {
  final Cita? cita; // null = crear
  const CitaFormScreen({super.key, this.cita});

  @override
  State<CitaFormScreen> createState() => _CitaFormScreenState();
}

class _CitaFormScreenState extends State<CitaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = CitaService();
  late final _motivo = TextEditingController(text: widget.cita?.motivo);
  late String? _clienteId = widget.cita?.clienteId;
  late String? _vehiculoId = widget.cita?.vehiculoId;
  late String _nombreCliente = widget.cita?.nombreCliente ?? '';
  late String _placa = widget.cita?.placa ?? '';
  late DateTime _fecha =
      widget.cita?.fecha ?? DateTime.now().add(const Duration(days: 1));
  late String _estado = widget.cita?.estado ?? 'programada';
  bool _guardando = false;

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final f = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (f == null) return;
    setState(() =>
        _fecha = DateTime(f.year, f.month, f.day, _fecha.hour, _fecha.minute));
  }

  Future<void> _elegirHora() async {
    final h = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fecha),
    );
    if (h == null) return;
    setState(() => _fecha =
        DateTime(_fecha.year, _fecha.month, _fecha.day, h.hour, h.minute));
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_clienteId == null || _vehiculoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un cliente y un vehículo')),
      );
      return;
    }
    setState(() => _guardando = true);
    final c = Cita(
      id: widget.cita?.id ?? '',
      clienteId: _clienteId!,
      vehiculoId: _vehiculoId!,
      nombreCliente: _nombreCliente,
      placa: _placa,
      fecha: _fecha,
      motivo: _motivo.text.trim(),
      estado: _estado,
    );
    try {
      if (widget.cita == null) {
        await _service.crear(c);
      } else {
        await _service.actualizar(c);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar. Inténtalo de nuevo')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.cita != null;
    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar cita' : 'Nueva cita')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SelectorClienteVehiculo(
                clienteIdInicial: widget.cita?.clienteId,
                vehiculoIdInicial: widget.cita?.vehiculoId,
                onChanged: (c, v) {
                  if (c != null) {
                    _clienteId = c.id;
                    _nombreCliente = c.nombre;
                  }
                  _vehiculoId = v?.id;
                  _placa = v?.placa ?? '';
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _elegirFecha,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(DateFormat('dd/MM/yyyy').format(_fecha)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _elegirHora,
                      icon: const Icon(Icons.access_time),
                      label: Text(DateFormat('HH:mm').format(_fecha)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CampoTexto(
                controller: _motivo,
                etiqueta: 'Motivo de la cita',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              if (editando)
                CampoSelector<String>(
                  etiqueta: 'Estado',
                  valor: _estado,
                  items: estadosCita
                      .map((e) => DropdownMenuItem(
                          value: e, child: Text(etiquetaEstado(e))))
                      .toList(),
                  onChanged: (e) => setState(() => _estado = e ?? _estado),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _guardando ? null : _guardar,
                  child: _guardando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(editando ? 'Guardar cambios' : 'Agendar cita'),
                ),
              ),
              if (editando && widget.cita!.estado != 'cancelada') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.build),
                    label: const Text('Crear orden de trabajo'),
                    onPressed: () async {
                      final creada = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                OrdenFormScreen(cita: widget.cita)),
                      );
                      if (creada == true && context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}