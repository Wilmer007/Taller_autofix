import 'package:cloud_firestore/cloud_firestore.dart';

class OrdenTrabajo {
  final String id;
  final String clienteId;
  final String vehiculoId;
  final String citaId;
  final String nombreCliente;
  final String placa;
  final String descripcion;
  final String diagnostico;
  final double costoEstimado;
  final double costoFinal;
  final String estado;
  final bool aprobadaPorCliente;
  final String decisionCliente; // '', 'aprobada' o 'rechazada'
  final DateTime? fechaAprobacion;
  final Map<String, dynamic>? evaluacion;
  final DateTime? creadaEn;

  OrdenTrabajo({
    required this.id,
    required this.clienteId,
    required this.vehiculoId,
    this.citaId = '',
    required this.nombreCliente,
    required this.placa,
    required this.descripcion,
    this.diagnostico = '',
    this.costoEstimado = 0,
    this.costoFinal = 0,
    this.estado = 'pendiente',
    this.aprobadaPorCliente = false,
    this.decisionCliente = '',
    this.fechaAprobacion,
    this.evaluacion,
    this.creadaEn,
  });

  factory OrdenTrabajo.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return OrdenTrabajo(
      id: doc.id,
      clienteId: d['clienteId'] ?? '',
      vehiculoId: d['vehiculoId'] ?? '',
      citaId: d['citaId'] ?? '',
      nombreCliente: d['nombreCliente'] ?? '',
      placa: d['placa'] ?? '',
      descripcion: d['descripcion'] ?? '',
      diagnostico: d['diagnostico'] ?? '',
      costoEstimado: (d['costoEstimado'] ?? 0).toDouble(),
      costoFinal: (d['costoFinal'] ?? 0).toDouble(),
      estado: d['estado'] ?? 'pendiente',
      aprobadaPorCliente: d['aprobadaPorCliente'] ?? false,
      decisionCliente: d['decisionCliente'] ?? '',
      fechaAprobacion: (d['fechaAprobacion'] as Timestamp?)?.toDate(),
      evaluacion: d['evaluacion'] == null
          ? null
          : Map<String, dynamic>.from(d['evaluacion']),
      creadaEn: (d['creadaEn'] as Timestamp?)?.toDate(),
    );
  }

  // No incluye aprobación ni evaluación: tienen sus propios métodos en el servicio
  Map<String, dynamic> toMap() => {
        'clienteId': clienteId,
        'vehiculoId': vehiculoId,
        'citaId': citaId,
        'nombreCliente': nombreCliente,
        'placa': placa,
        'descripcion': descripcion,
        'diagnostico': diagnostico,
        'costoEstimado': costoEstimado,
        'costoFinal': costoFinal,
        'estado': estado,
      };
}