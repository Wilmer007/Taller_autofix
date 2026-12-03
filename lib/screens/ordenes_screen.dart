import 'package:flutter/material.dart';
import '../models/orden_trabajo.dart';
import '../services/orden_service.dart';
import '../utils/estados.dart';
import 'orden_form_screen.dart';
import 'orden_detalle_screen.dart';

class OrdenesScreen extends StatefulWidget {
  const OrdenesScreen({super.key});

  @override
  State<OrdenesScreen> createState() => _OrdenesScreenState();
}

class _OrdenesScreenState extends State<OrdenesScreen> {
  final _service = OrdenService();
  String? _filtro; // null = todas

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Órdenes de trabajo')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OrdenFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Orden'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: _filtro == null,
                  onSelected: (_) => setState(() => _filtro = null),
                ),
                for (final e in estadosOrden)
                  ChoiceChip(
                    label: Text(etiquetaEstado(e)),
                    selected: _filtro == e,
                    onSelected: (_) => setState(() => _filtro = e),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<OrdenTrabajo>>(
              stream: _service.ordenes(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text('Error al cargar órdenes'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final lista = snap.data!
                    .where((o) => _filtro == null || o.estado == _filtro)
                    .toList();
                if (lista.isEmpty) {
                  return const Center(child: Text('No hay órdenes de trabajo'));
                }
                return ListView.builder(
                  itemCount: lista.length,
                  itemBuilder: (context, i) {
                    final o = lista[i];
                    final costo =
                        o.costoFinal > 0 ? o.costoFinal : o.costoEstimado;
                    return ListTile(
                      leading: const Icon(Icons.build),
                      title: Text('${o.placa} · ${o.nombreCliente}'),
                      subtitle: Text(
                        '${o.descripcion}\nCosto: ${costo.toStringAsFixed(2)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: Chip(label: Text(etiquetaEstado(o.estado))),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrdenDetalleScreen(
                              ordenId: o.id, esEmpleado: true),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}