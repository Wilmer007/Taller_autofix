import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/auth_service.dart';
import 'citas_screen.dart';
import 'clientes_screen.dart';
import 'ordenes_screen.dart';

class HomeEmpleado extends StatelessWidget {
  final Usuario usuario;
  const HomeEmpleado({super.key, required this.usuario});

  Widget _opcion(BuildContext context, IconData icono, String titulo, Widget pantalla) {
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
          _opcion(context, Icons.people, 'Clientes y vehículos',
              const ClientesScreen()),
          _opcion(context, Icons.event, 'Citas', const CitasScreen()),
          _opcion(context, Icons.build, 'Órdenes de trabajo',
              const OrdenesScreen()),
        ],
      ),
    );
  }
}