import 'package:flutter/material.dart';
import '../models/orden_trabajo.dart';
import '../services/orden_service.dart';
import '../utils/estados.dart';
import '../widgets/campo_selector.dart';
import '../widgets/campo_texto.dart';

class EvaluacionFormScreen extends StatefulWidget {
  final OrdenTrabajo orden;
  const EvaluacionFormScreen({super.key, required this.orden});

  @override
  State<EvaluacionFormScreen> createState() => _EvaluacionFormScreenState();
}

class _EvaluacionFormScreenState extends State<EvaluacionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, dynamic> _ev = widget.orden.evaluacion ?? {};
  late final _km =
      TextEditingController(text: _ev['kilometrajeIngreso']?.toString());
  late final _obs = TextEditingController(text: _ev['observaciones']);
  late String _combustible = _ev['nivelCombustible'] ?? '1/2';
  late final Map<String, String> _items = {
    for (final k in revisionesVehiculo.keys)
      k: (_ev['items']?[k] ?? 'bueno') as String,
  };
  bool _guardando = false;

  @override
  void dispose() {
    _km.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      await OrdenService().guardarEvaluacion(widget.orden.id, {
        'kilometrajeIngreso': int.tryParse(_km.text.trim()) ?? 0,
        'nivelCombustible': _combustible,
        'items': _items,
        'observaciones': _obs.text.trim(),
      });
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
    return Scaffold(
      appBar: AppBar(title: Text('Evaluación · ${widget.orden.placa}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CampoTexto(
                controller: _km,
                etiqueta: 'Kilometraje de ingreso',
                tipo: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = int.tryParse(v.trim());
                  return (n == null || n < 0) ? 'Número no válido' : null;
                },
              ),
              CampoSelector<String>(
                etiqueta: 'Nivel de combustible',
                valor: _combustible,
                items: nivelesCombustible
                    .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                    .toList(),
                onChanged: (n) => setState(() => _combustible = n ?? _combustible),
              ),
              for (final e in revisionesVehiculo.entries) ...[
                Text(e.value, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'bueno', label: Text('Bueno')),
                      ButtonSegment(value: 'regular', label: Text('Regular')),
                      ButtonSegment(value: 'malo', label: Text('Malo')),
                    ],
                    selected: {_items[e.key]!},
                    onSelectionChanged: (s) =>
                        setState(() => _items[e.key] = s.first),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 4),
              CampoTexto(
                  controller: _obs, etiqueta: 'Observaciones', lineas: 3),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _guardando ? null : _guardar,
                  child: _guardando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Guardar evaluación'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}