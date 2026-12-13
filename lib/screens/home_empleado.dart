import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cita.dart';
import '../models/orden_trabajo.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';
import '../services/cita_service.dart';
import '../services/orden_service.dart';
import '../utils/estados.dart';
import 'cita_form_screen.dart';
import 'citas_screen.dart';
import 'clientes_screen.dart';
import 'orden_detalle_screen.dart';
import 'ordenes_screen.dart';
import 'usuarios_screen.dart';

class HomeEmpleado extends StatelessWidget {
  final Usuario usuario;
  const HomeEmpleado({super.key, required this.usuario});

  Widget _acceso(BuildContext context, IconData icono, String titulo,
      Widget pantalla) {
    return Card(
      child: ListTile(
        leading: Icon(icono),
        title: Text(titulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => pantalla),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del taller'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().cerrarSesion(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Bienvenido, ${usuario.nombre}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          const _PanelCitas(),
          const _PanelOrdenes(),
          Text('Accesos', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _acceso(context, Icons.people, 'Clientes y vehículos',
              const ClientesScreen()),
          _acceso(context, Icons.event, 'Citas', const CitasScreen()),
          _acceso(context, Icons.build, 'Órdenes de trabajo',
              const OrdenesScreen()),
                        _acceso(context, Icons.admin_panel_settings, 'Usuarios y roles',
              UsuariosScreen(miUid: usuario.uid)),
        ],
      ),
    );
  }
}

String _fecha(DateTime f) {
  final n = DateTime.now();
  final hoy = f.year == n.year && f.month == n.month && f.day == n.day;
  return hoy
      ? 'Hoy ${DateFormat('HH:mm').format(f)}'
      : DateFormat('dd/MM HH:mm').format(f);
}

class _PanelCitas extends StatelessWidget {
  const _PanelCitas();

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    final inicioHoy = DateTime(ahora.year, ahora.month, ahora.day);

    return StreamBuilder<List<Cita>>(
      stream: CitaService().citas(),
      builder: (context, snap) {
        if (snap.hasError) {
          return const _Bloque(
              titulo: 'Citas próximas',
              vacio: 'Error al cargar las citas',
              hijos: []);
        }
        if (!snap.hasData) return const LinearProgressIndicator();
        final proximas = snap.data!
            .where((c) =>
                (c.estado == 'programada' || c.estado == 'confirmada') &&
                !c.fecha.isBefore(inicioHoy))
            .toList();
        return _Bloque(
          titulo: 'Citas próximas (${proximas.length})',
          vacio: 'No hay citas próximas',
          hijos: [
            for (final c in proximas.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text('${c.nombreCliente} · ${c.placa}'),
                subtitle: Text('${_fecha(c.fecha)} · ${c.motivo}',
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CitaFormScreen(cita: c)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PanelOrdenes extends StatelessWidget {
  const _PanelOrdenes();

  String _nota(OrdenTrabajo o) {
    if (o.decisionCliente == 'rechazada') return 'El cliente rechazó el trabajo';
    if (o.estado == 'esperando_aprobacion') {
      return 'Esperando respuesta del cliente';
    }
    return o.descripcion;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrdenTrabajo>>(
      stream: OrdenService().ordenes(),
      builder: (context, snap) {
        if (snap.hasError) {
          return const _Bloque(
              titulo: 'Trabajos pendientes',
              vacio: 'Error al cargar las órdenes',
              hijos: []);
        }
        if (!snap.hasData) return const LinearProgressIndicator();
        final activas =
            snap.data!.where((o) => o.estado != 'entregado').toList();
        return _Bloque(
          titulo: 'Trabajos pendientes (${activas.length})',
          vacio: 'No hay trabajos pendientes',
          accion: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrdenesScreen()),
            ),
            child: const Text('Ver todas'),
          ),
          hijos: [
            for (final o in activas.take(8))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.build),
                title: Text('${o.placa} · ${o.nombreCliente}'),
                subtitle: Text(_nota(o),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Chip(label: Text(etiquetaEstado(o.estado))),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        OrdenDetalleScreen(ordenId: o.id, esEmpleado: true),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Bloque extends StatelessWidget {
  final String titulo;
  final String vacio;
  final List<Widget> hijos;
  final Widget? accion;
  const _Bloque({
    required this.titulo,
    required this.vacio,
    required this.hijos,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(titulo,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                if (accion != null) accion!,
              ],
            ),
            const SizedBox(height: 8),
            if (hijos.isEmpty) Text(vacio) else ...hijos,
          ],
        ),
      ),
    );
  }
}