import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/usuario_service.dart';

class UsuariosScreen extends StatelessWidget {
  final String miUid;
  const UsuariosScreen({super.key, required this.miUid});

  Future<void> _cambiar(
      BuildContext context, Usuario u, bool seraEmpleado) async {
    final nombre = u.nombre.isEmpty ? u.correo : u.nombre;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar rol'),
        content: Text(seraEmpleado
            ? '$nombre tendrá acceso completo a la gestión del taller.'
            : '$nombre pasará a ser cliente y perderá el acceso a la gestión del taller.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await UsuarioService()
          .cambiarRol(u.uid, seraEmpleado ? 'empleado' : 'cliente');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo cambiar el rol')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios y roles')),
      body: StreamBuilder<List<Usuario>>(
        stream: UsuarioService().usuarios(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Error al cargar los usuarios'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final lista = snap.data!;
          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, i) {
              final u = lista[i];
              final esYo = u.uid == miUid;
              final esEmpleado = u.rol == 'empleado';
              return SwitchListTile(
                secondary: CircleAvatar(
                  child: Icon(esEmpleado ? Icons.engineering : Icons.person),
                ),
                title: Text(u.nombre.isEmpty ? u.correo : u.nombre),
                subtitle: Text(
                    '${u.correo}\n${esYo ? 'Tu cuenta' : (esEmpleado ? 'Empleado' : 'Cliente')}'),
                isThreeLine: true,
                value: esEmpleado,
                onChanged:
                    esYo ? null : (v) => _cambiar(context, u, v),
              );
            },
          );
        },
      ),
    );
  }
}