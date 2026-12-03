import 'package:flutter/material.dart';
import '../models/resultado.dart';
import '../services/resultado_service.dart';
import '../widgets/campo_texto.dart';

class ResultadoFormScreen extends StatefulWidget {
  final String ordenId;
  final Resultado? resultado; // null = crear
  const ResultadoFormScreen({super.key, required this.ordenId, this.resultado});

  @override
  State<ResultadoFormScreen> createState() => _ResultadoFormScreenState();
}

class _ResultadoFormScreenState extends State<ResultadoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _observaciones =
      TextEditingController(text: widget.resultado?.observaciones);
  late final _diagnostico =
      TextEditingController(text: widget.resultado?.diagnosticoFinal);
  late final _recomendaciones =
      TextEditingController(text: widget.resultado?.recomendaciones);
  bool _guardando = false;

  @override
  void dispose() {
    _observaciones.dispose();
    _diagnostico.dispose();
    _recomendaciones.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      await ResultadoService().guardar(Resultado(
        ordenId: widget.ordenId,
        observaciones: _observaciones.text.trim(),
        diagnosticoFinal: _diagnostico.text.trim(),
        recomendaciones: _recomendaciones.text.trim(),
      ));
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
      appBar: AppBar(title: const Text('Resultados y recomendaciones')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CampoTexto(
                controller: _diagnostico,
                etiqueta: 'Diagnóstico final',
                lineas: 3,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              CampoTexto(
                  controller: _observaciones,
                  etiqueta: 'Observaciones',
                  lineas: 3),
              CampoTexto(
                  controller: _recomendaciones,
                  etiqueta: 'Recomendaciones',
                  lineas: 3),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _guardando ? null : _guardar,
                  child: _guardando
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}