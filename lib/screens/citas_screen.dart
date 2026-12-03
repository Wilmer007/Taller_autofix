import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cita.dart';
import '../services/cita_service.dart';
import '../utils/estados.dart';
import 'cita_form_screen.dart';

class CitasScreen extends StatefulWidget {
  const CitasScreen({super.key});

  @override
  State<CitasScreen> createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen> {
  final _service = CitaService();
  String? _filtro; // null = todas

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Citas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CitaFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Cita'),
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
                for (final e in estadosCita)
                  ChoiceChip(
                    label: Text(etiquetaEstado(e)),
                    selected: _filtro == e,
                    onSelected: (_) => setState(() => _filtro = e),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Cita>>(
              stream: _service.citas(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text('Error al cargar citas'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final lista = snap.data!
                    .where((c) => _filtro == null || c.estado == _filtro)
                    .toList();
                if (lista.isEmpty) {
                  return const Center(child: Text('No hay citas'));
                }
                return ListView.builder(
                  itemCount: lista.length,
                  itemBuilder: (context, i) {
                    final c = lista[i];
                    return ListTile(
                      leading: const Icon(Icons.event),
                      title: Text('${c.nombreCliente} · ${c.placa}'),
                      subtitle: Text(
                          '${DateFormat('dd/MM/yyyy HH:mm').format(c.fecha)}\n${c.motivo}'),
                      isThreeLine: true,
                      trailing: Chip(label: Text(etiquetaEstado(c.estado))),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CitaFormScreen(cita: c)),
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