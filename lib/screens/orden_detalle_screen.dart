import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/orden_trabajo.dart';
import '../models/resultado.dart';
import '../services/orden_service.dart';
import '../services/resultado_service.dart';
import '../utils/estados.dart';
import 'evaluacion_form_screen.dart';
import 'orden_form_screen.dart';
import 'resultado_form_screen.dart';

class OrdenDetalleScreen extends StatelessWidget {
  final String ordenId;
  final bool esEmpleado;
  const OrdenDetalleScreen(
      {super.key, required this.ordenId, required this.esEmpleado});

  void _aviso(BuildContext context, String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _solicitar(BuildContext context, OrdenTrabajo o) async {
    if (o.diagnostico.isEmpty || o.costoEstimado <= 0) {
      _aviso(context,
          'Agrega diagnóstico y costo estimado antes de solicitar la aprobación');
      return;
    }
    await OrdenService().solicitarAprobacion(o.id);
  }

  Future<void> _responder(
      BuildContext context, OrdenTrabajo o, bool aprobada) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(aprobada ? 'Aprobar trabajo' : 'Rechazar trabajo'),
        content: Text(aprobada
            ? 'Autorizas al taller a proceder con un costo estimado de ${o.costoEstimado.toStringAsFixed(2)}.'
            : '¿Seguro que quieres rechazar este trabajo?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(aprobada ? 'Aprobar' : 'Rechazar')),
        ],
      ),
    );
    if (ok == true) {
      await OrdenService().responderAprobacion(o.id, aprobada: aprobada);
    }
  }

  Widget _bloqueAprobacion(BuildContext context, OrdenTrabajo o) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    final fecha =
        o.fechaAprobacion == null ? '' : ' el ${fmt.format(o.fechaAprobacion!)}';
    final aprobada = o.decisionCliente == 'aprobada';
    final rechazada = o.decisionCliente == 'rechazada';
    final esperando =
        o.estado == 'esperando_aprobacion' && o.decisionCliente.isEmpty;
    final avanzada = estadosPostAprobacion.contains(o.estado);

    return _Seccion(titulo: 'Aprobación del cliente', hijos: [
      if (aprobada)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.check_circle, color: Colors.green),
          title: Text('Aprobada$fecha'),
        ),
      if (rechazada)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.cancel, color: Theme.of(context).colorScheme.error),
          title: Text('Rechazada$fecha'),
        ),
      if (esperando)
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.hourglass_top),
          title: Text('Esperando respuesta del cliente'),
        ),
      if (!aprobada && !rechazada && !esperando)
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.info_outline),
          title: Text('Aún no se ha solicitado la aprobación'),
        ),
      if (esEmpleado && !aprobada && !esperando && !avanzada)
        FilledButton.icon(
          onPressed: () => _solicitar(context, o),
          icon: const Icon(Icons.send),
          label: Text(rechazada
              ? 'Solicitar aprobación de nuevo'
              : 'Solicitar aprobación al cliente'),
        ),
      if (!esEmpleado && esperando)
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _responder(context, o, false),
                child: const Text('Rechazar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _responder(context, o, true),
                child: const Text('Aprobar'),
              ),
            ),
          ],
        ),
    ]);
  }

  Widget _bloqueEvaluacion(BuildContext context, OrdenTrabajo o) {
    final ev = o.evaluacion;
    final items = (ev?['items'] as Map?) ?? {};
    return _Seccion(titulo: 'Evaluación del vehículo', hijos: [
      if (ev == null)
        const Text('Aún no se ha registrado la evaluación')
      else ...[
        _Fila('Km de ingreso', '${ev['kilometrajeIngreso'] ?? 0}'),
        _Fila('Combustible', '${ev['nivelCombustible'] ?? '-'}'),
        for (final e in revisionesVehiculo.entries)
          _Fila(e.value, etiquetaEstado('${items[e.key] ?? 'bueno'}')),
        if ('${ev['observaciones'] ?? ''}'.isNotEmpty)
          _Fila('Observaciones', '${ev['observaciones']}'),
      ],
      if (esEmpleado)
        TextButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EvaluacionFormScreen(orden: o)),
          ),
          icon: const Icon(Icons.fact_check),
          label: Text(ev == null ? 'Registrar evaluación' : 'Editar evaluación'),
        ),
    ]);
  }

  Widget _bloqueResultados(BuildContext context, OrdenTrabajo o) {
    return StreamBuilder<Resultado?>(
      stream: ResultadoService().porOrden(o.id),
      builder: (context, snap) {
        final r = snap.data;
        return _Seccion(titulo: 'Resultados y recomendaciones', hijos: [
          if (r == null)
            const Text('Aún no hay resultados registrados')
          else ...[
            _Fila('Diagnóstico final', r.diagnosticoFinal),
            if (r.observaciones.isNotEmpty)
              _Fila('Observaciones', r.observaciones),
            if (r.recomendaciones.isNotEmpty)
              _Fila('Recomendaciones', r.recomendaciones),
          ],
          if (esEmpleado)
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ResultadoFormScreen(ordenId: o.id, resultado: r),
                ),
              ),
              icon: const Icon(Icons.assignment),
              label: Text(r == null ? 'Registrar resultados' : 'Editar resultados'),
            ),
        ]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<OrdenTrabajo?>(
      stream: OrdenService().porId(ordenId),
      builder: (context, snap) {
        final o = snap.data;
        if (o == null) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text('Orden · ${o.placa}'),
            actions: [
              if (esEmpleado)
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => OrdenFormScreen(orden: o)),
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Seccion(titulo: 'Trabajo', hijos: [
                _Fila('Cliente', o.nombreCliente),
                _Fila('Vehículo', o.placa),
                _Fila('Descripción', o.descripcion),
                _Fila('Estado', etiquetaEstado(o.estado)),
                if (o.diagnostico.isNotEmpty) _Fila('Diagnóstico', o.diagnostico),
                _Fila('Costo estimado', o.costoEstimado.toStringAsFixed(2)),
                if (o.costoFinal > 0)
                  _Fila('Costo final', o.costoFinal.toStringAsFixed(2)),
              ]),
              _bloqueAprobacion(context, o),
              _bloqueEvaluacion(context, o),
              _bloqueResultados(context, o),
            ],
          ),
        );
      },
    );
  }
}

class _Seccion extends StatelessWidget {
  final String titulo;
  final List<Widget> hijos;
  const _Seccion({required this.titulo, required this.hijos});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...hijos,
          ],
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  final String etiqueta;
  final String valor;
  const _Fila(this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(etiqueta,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}