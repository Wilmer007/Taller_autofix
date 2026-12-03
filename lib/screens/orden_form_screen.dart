import 'package:flutter/material.dart';
import '../models/cita.dart';
import '../models/orden_trabajo.dart';
import '../services/cita_service.dart';
import '../services/orden_service.dart';
import '../utils/estados.dart';
import '../widgets/campo_selector.dart';
import '../widgets/campo_texto.dart';
import '../widgets/selector_cliente_vehiculo.dart';

class OrdenFormScreen extends StatefulWidget {
  final OrdenTrabajo? orden; // null = crear
  final Cita? cita; // si la orden se crea desde una cita
  const OrdenFormScreen({super.key, this.orden, this.cita});

  @override
  State<OrdenFormScreen> createState() => _OrdenFormScreenState();
}

class _OrdenFormScreenState extends State<OrdenFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = OrdenService();
  late String? _clienteId = widget.orden?.clienteId ?? widget.cita?.clienteId;
  late String? _vehiculoId =
      widget.orden?.vehiculoId ?? widget.cita?.vehiculoId;
  late String _nombreCliente =
      widget.orden?.nombreCliente ?? widget.cita?.nombreCliente ?? '';
  late String _placa = widget.orden?.placa ?? widget.cita?.placa ?? '';
  late final _descripcion = TextEditingController(
      text: widget.orden?.descripcion ?? widget.cita?.motivo);
  late final _diagnostico =
      TextEditingController(text: widget.orden?.diagnostico);
  late final _costoEstimado = TextEditingController(
      text: widget.orden == null ? '' : widget.orden!.costoEstimado.toString());
  late final _costoFinal = TextEditingController(
      text: widget.orden == null ? '' : widget.orden!.costoFinal.toString());
  late String _estado = widget.orden?.estado ?? 'pendiente';
  bool _guardando = false;

  @override
  void dispose() {
    _descripcion.dispose();
    _diagnostico.dispose();
    _costoEstimado.dispose();
    _costoFinal.dispose();
    super.dispose();
  }

  String? _numeroOpcional(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim());
    return (n == null || n < 0) ? 'Número no válido' : null;
  }

  double _numero(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_clienteId == null || _vehiculoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un cliente y un vehículo')),
      );
      return;
    }
    if (estadosPostAprobacion.contains(_estado) &&
        !(widget.orden?.aprobadaPorCliente ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('El cliente debe aprobar el trabajo antes de pasar a ese estado')),
      );
      return;
    }
    setState(() => _guardando = true);
    final o = OrdenTrabajo(
      id: widget.orden?.id ?? '',
      clienteId: _clienteId!,
      vehiculoId: _vehiculoId!,
      citaId: widget.orden?.citaId ?? widget.cita?.id ?? '',
      nombreCliente: _nombreCliente,
      placa: _placa,
      descripcion: _descripcion.text.trim(),
      diagnostico: _diagnostico.text.trim(),
      costoEstimado: _numero(_costoEstimado),
      costoFinal: _numero(_costoFinal),
      estado: _estado,
    );
    try {
      if (widget.orden == null) {
        await _service.crear(o);
        // Si viene de una cita, la cita pasa a "completada"
        if (widget.cita != null) {
          await CitaService().cambiarEstado(widget.cita!.id, 'completada');
        }
      } else {
        await _service.actualizar(o);
      }
      if (mounted) Navigator.pop(context, true);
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
    final editando = widget.orden != null;
    return Scaffold(
      appBar: AppBar(
          title: Text(editando ? 'Editar orden de trabajo' : 'Nueva orden de trabajo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SelectorClienteVehiculo(
                clienteIdInicial: _clienteId,
                vehiculoIdInicial: _vehiculoId,
                bloqueado: editando || widget.cita != null,
                onChanged: (c, v) {
                  if (c != null) {
                    _clienteId = c.id;
                    _nombreCliente = c.nombre;
                  }
                  _vehiculoId = v?.id;
                  _placa = v?.placa ?? '';
                },
              ),
              CampoTexto(
                controller: _descripcion,
                etiqueta: 'Descripción del trabajo',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              CampoTexto(controller: _diagnostico, etiqueta: 'Diagnóstico'),
              CampoTexto(
                controller: _costoEstimado,
                etiqueta: 'Costo estimado',
                tipo: const TextInputType.numberWithOptions(decimal: true),
                validator: _numeroOpcional,
              ),
              if (editando)
                CampoTexto(
                  controller: _costoFinal,
                  etiqueta: 'Costo final',
                  tipo: const TextInputType.numberWithOptions(decimal: true),
                  validator: _numeroOpcional,
                ),
              if (editando)
                CampoSelector<String>(
                  etiqueta: 'Estado',
                  valor: _estado,
                  items: estadosOrden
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
                      : Text(editando ? 'Guardar cambios' : 'Crear orden'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}