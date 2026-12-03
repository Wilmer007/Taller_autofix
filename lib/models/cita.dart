import 'package:cloud_firestore/cloud_firestore.dart';

class Cita {
  final String id;
  final String clienteId;
  final String vehiculoId;
  final String nombreCliente; // copia para mostrar en listas
  final String placa; // copia para mostrar en listas
  final DateTime fecha;
  final String motivo;
  final String estado;

  Cita({
    required this.id,
    required this.clienteId,
    required this.vehiculoId,
    required this.nombreCliente,
    required this.placa,
    required this.fecha,
    required this.motivo,
    this.estado = 'programada',
  });

  factory Cita.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Cita(
      id: doc.id,
      clienteId: d['clienteId'] ?? '',
      vehiculoId: d['vehiculoId'] ?? '',
      nombreCliente: d['nombreCliente'] ?? '',
      placa: d['placa'] ?? '',
      fecha: (d['fecha'] as Timestamp).toDate(),
      motivo: d['motivo'] ?? '',
      estado: d['estado'] ?? 'programada',
    );
  }

  Map<String, dynamic> toMap() => {
        'clienteId': clienteId,
        'vehiculoId': vehiculoId,
        'nombreCliente': nombreCliente,
        'placa': placa,
        'fecha': Timestamp.fromDate(fecha),
        'motivo': motivo,
        'estado': estado,
      };
}