import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/orden_trabajo.dart';
import '../models/vehiculo.dart';
import '../services/orden_service.dart';
import '../utils/estados.dart';
import 'orden_detalle_screen.dart';

class HistorialVehiculoScreen extends StatelessWidget {
  final Vehiculo vehiculo;
  final bool esEmpleado;
  const HistorialVehiculoScreen(
      {super.key, required this.vehiculo, required this.esEmpleado});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Historial · ${vehiculo.placa}')),
      body: StreamBuilder<List<OrdenTrabajo>>(
        stream: OrdenService().deVehiculo(vehiculo.clienteId, vehiculo.id),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Error al cargar el historial'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final ordenes = snap.data!;
          final entregadas =
              ordenes.where((o) => o.estado == 'entregado').toList();
          final total = entregadas.fold<double>(
              0,
              (suma, o) =>
                  suma + (o.costoFinal > 0 ? o.costoFinal : o.costoEstimado));

          return Column(
            children: [
              ListTile(
                leading: const Icon(Icons.directions_car),
                title: Text(
                    '${vehiculo.marca} ${vehiculo.modelo} ${vehiculo.anio}'),
                subtitle: Text(
                    '${ordenes.length} órdenes · ${entregadas.length} entregadas\nTotal de trabajos entregados: ${total.toStringAsFixed(2)}'),
                isThreeLine: true,
              ),
              const Divider(height: 1),
              Expanded(
                child: ordenes.isEmpty
                    ? const Center(
                        child: Text('Este vehículo aún no tiene reparaciones'))
                    : ListView.builder(
                        itemCount: ordenes.length,
                        itemBuilder: (context, i) {
                          final o = ordenes[i];
                          final fecha = o.creadaEn == null
                              ? ''
                              : DateFormat('dd/MM/yyyy').format(o.creadaEn!);
                          return ListTile(
                            leading: const Icon(Icons.build),
                            title: Text(o.descripcion,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(fecha),
                            trailing:
                                Chip(label: Text(etiquetaEstado(o.estado))),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OrdenDetalleScreen(
                                    ordenId: o.id, esEmpleado: esEmpleado),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}