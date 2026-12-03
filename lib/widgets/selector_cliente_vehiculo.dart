import 'package:flutter/material.dart';
import '../models/cliente.dart';
import '../models/vehiculo.dart';
import '../services/cliente_service.dart';
import '../services/vehiculo_service.dart';
import 'campo_selector.dart';

class SelectorClienteVehiculo extends StatefulWidget {
  final String? clienteIdInicial;
  final String? vehiculoIdInicial;
  final bool bloqueado;
  final void Function(Cliente? cliente, Vehiculo? vehiculo) onChanged;

  const SelectorClienteVehiculo({
    super.key,
    this.clienteIdInicial,
    this.vehiculoIdInicial,
    this.bloqueado = false,
    required this.onChanged,
  });

  @override
  State<SelectorClienteVehiculo> createState() =>
      _SelectorClienteVehiculoState();
}

class _SelectorClienteVehiculoState extends State<SelectorClienteVehiculo> {
  String? _clienteId;
  String? _vehiculoId;
  Cliente? _cliente;

  @override
  void initState() {
    super.initState();
    _clienteId = widget.clienteIdInicial;
    _vehiculoId = widget.vehiculoIdInicial;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StreamBuilder<List<Cliente>>(
          stream: ClienteService().clientes(),
          builder: (context, snap) {
            final clientes = snap.data ?? [];
            return CampoSelector<String>(
              etiqueta: 'Cliente',
              valor: clientes.any((c) => c.id == _clienteId) ? _clienteId : null,
              items: clientes
                  .map((c) =>
                      DropdownMenuItem(value: c.id, child: Text(c.nombre)))
                  .toList(),
              onChanged: widget.bloqueado
                  ? null
                  : (id) {
                      if (id == null) return;
                      final cliente = clientes.firstWhere((c) => c.id == id);
                      setState(() {
                        _clienteId = id;
                        _vehiculoId = null;
                        _cliente = cliente;
                      });
                      widget.onChanged(cliente, null);
                    },
            );
          },
        ),
        if (_clienteId != null)
          StreamBuilder<List<Vehiculo>>(
            stream: VehiculoService().porCliente(_clienteId!),
            builder: (context, snap) {
              final vehiculos = snap.data ?? [];
              return CampoSelector<String>(
                etiqueta: 'Vehículo',
                valor: vehiculos.any((v) => v.id == _vehiculoId)
                    ? _vehiculoId
                    : null,
                items: vehiculos
                    .map((v) => DropdownMenuItem(
                          value: v.id,
                          child: Text('${v.marca} ${v.modelo} · ${v.placa}'),
                        ))
                    .toList(),
                onChanged: widget.bloqueado
                    ? null
                    : (id) {
                        if (id == null) return;
                        final vehiculo =
                            vehiculos.firstWhere((v) => v.id == id);
                        setState(() => _vehiculoId = id);
                        widget.onChanged(_cliente, vehiculo);
                      },
              );
            },
          ),
      ],
    );
  }
}