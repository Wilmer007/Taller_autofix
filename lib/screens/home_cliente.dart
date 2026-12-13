import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/cliente.dart';
import '../models/orden_trabajo.dart';
import '../models/usuario.dart';
import '../models/vehiculo.dart';
import '../services/auth_service.dart';
import '../services/cliente_service.dart';
import '../services/orden_service.dart';
import '../services/vehiculo_service.dart';
import '../utils/estados.dart';
import 'orden_detalle_screen.dart';
import 'package:intl/intl.dart';
import '../models/cita.dart';
import '../services/cita_service.dart';

import 'historial_vehiculo_screen.dart';

class HomeCliente extends StatefulWidget {
  final Usuario usuario;
  const HomeCliente({super.key, required this.usuario});

  @override
  State<HomeCliente> createState() => _HomeClienteState();
}

class _HomeClienteState extends State<HomeCliente> {
  late final Future<Cliente?> _futuro;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser!;
    _futuro = ClienteService().clienteDeUsuario(user.uid, user.email ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final salir = IconButton(
      icon: const Icon(Icons.logout),
      onPressed: () => AuthService().cerrarSesion(),
    );

    return FutureBuilder<Cliente?>(
      future: _futuro,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: const Text('Taller AutoFix'), actions: [salir]),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final cliente = snap.data;
        if (snap.hasError || cliente == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Taller AutoFix'), actions: [salir]),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Tu cuenta aún no está vinculada a un cliente del taller. '
                  'Pide al taller que registre tu correo en tu ficha de cliente.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text('Hola, ${cliente.nombre}'),
              actions: [salir],
             bottom: const TabBar(
                tabs: [
                  Tab(text: 'Mis órdenes'),
                  Tab(text: 'Mis citas'),
                  Tab(text: 'Mis vehículos'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _ListaOrdenes(clienteId: cliente.id),
                _ListaCitas(clienteId: cliente.id),
                _ListaVehiculos(clienteId: cliente.id),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ListaOrdenes extends StatelessWidget {
  final String clienteId;
  const _ListaOrdenes({required this.clienteId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrdenTrabajo>>(
      stream: OrdenService().deCliente(clienteId),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(child: Text('Error al cargar tus órdenes'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final lista = snap.data!;
        if (lista.isEmpty) {
          return const Center(child: Text('No tienes órdenes de trabajo'));
        }
        return ListView.builder(
          itemCount: lista.length,
          itemBuilder: (context, i) {
            final o = lista[i];
            final requiereAprobacion =
                o.estado == 'esperando_aprobacion' && o.decisionCliente.isEmpty;
            return ListTile(
              leading: const Icon(Icons.build),
              title: Text(o.placa),
              subtitle: Text(o.descripcion,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Chip(
                label: Text(requiereAprobacion
                    ? 'Requiere tu aprobación'
                    : etiquetaEstado(o.estado)),
                backgroundColor: requiereAprobacion
                    ? Theme.of(context).colorScheme.tertiaryContainer
                    : null,
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      OrdenDetalleScreen(ordenId: o.id, esEmpleado: false),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ListaVehiculos extends StatelessWidget {
  final String clienteId;
  const _ListaVehiculos({required this.clienteId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Vehiculo>>(
      stream: VehiculoService().porCliente(clienteId),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(child: Text('Error al cargar tus vehículos'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final lista = snap.data!;
        if (lista.isEmpty) {
          return const Center(child: Text('No tienes vehículos registrados'));
        }
        return ListView.builder(
          itemCount: lista.length,
          itemBuilder: (context, i) {
            final v = lista[i];
            return ListTile(
              leading: const Icon(Icons.directions_car),
              title: Text('${v.marca} ${v.modelo} ${v.anio}'),
              subtitle: Text('Placa ${v.placa}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      HistorialVehiculoScreen(vehiculo: v, esEmpleado: false),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
class _ListaCitas extends StatelessWidget {
  final String clienteId;
  const _ListaCitas({required this.clienteId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Cita>>(
      stream: CitaService().deCliente(clienteId),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(child: Text('Error al cargar tus citas'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        // Las más recientes primero
        final lista = snap.data!.reversed.toList();
        if (lista.isEmpty) {
          return const Center(child: Text('No tienes citas'));
        }
        return ListView.builder(
          itemCount: lista.length,
          itemBuilder: (context, i) {
            final c = lista[i];
            return ListTile(
              leading: const Icon(Icons.event),
              title: Text(c.motivo),
              subtitle: Text(
                  '${DateFormat('dd/MM/yyyy HH:mm').format(c.fecha)} · ${c.placa}'),
              trailing: Chip(label: Text(etiquetaEstado(c.estado))),
            );
          },
        );
      },
    );
  }
}