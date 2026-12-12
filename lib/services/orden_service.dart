import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/orden_trabajo.dart';

class OrdenService {
  final _col = FirebaseFirestore.instance.collection('ordenes_trabajo');

  List<OrdenTrabajo> _ordenar(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map(OrdenTrabajo.fromDoc).toList()
        ..sort((a, b) => (b.creadaEn ?? DateTime.now())
            .compareTo(a.creadaEn ?? DateTime.now()));

  Stream<List<OrdenTrabajo>> ordenes() => _col.snapshots().map(_ordenar);

  Stream<List<OrdenTrabajo>> deCliente(String clienteId) => _col
      .where('clienteId', isEqualTo: clienteId)
      .snapshots()
      .map(_ordenar);

  Stream<OrdenTrabajo?> porId(String id) => _col
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? OrdenTrabajo.fromDoc(d) : null);

      Stream<List<OrdenTrabajo>> deVehiculo(String clienteId, String vehiculoId) =>
      _col
          .where('clienteId', isEqualTo: clienteId)
          .where('vehiculoId', isEqualTo: vehiculoId)
          .snapshots()
          .map(_ordenar);

  Future<void> crear(OrdenTrabajo o) => _col.add({
        ...o.toMap(),
        'aprobadaPorCliente': false,
        'decisionCliente': '',
        'fechaAprobacion': null,
        'creadaEn': FieldValue.serverTimestamp(),
        'actualizadaEn': FieldValue.serverTimestamp(),
      });

  Future<void> actualizar(OrdenTrabajo o) => _col
      .doc(o.id)
      .update({...o.toMap(), 'actualizadaEn': FieldValue.serverTimestamp()});

  Future<void> guardarEvaluacion(String id, Map<String, dynamic> evaluacion) =>
      _col.doc(id).update({
        'evaluacion': {...evaluacion, 'fecha': Timestamp.now()},
        'actualizadaEn': FieldValue.serverTimestamp(),
      });

  // El empleado pide la aprobación (también sirve para pedirla de nuevo)
  Future<void> solicitarAprobacion(String id) => _col.doc(id).update({
        'estado': 'esperando_aprobacion',
        'decisionCliente': '',
        'aprobadaPorCliente': false,
        'fechaAprobacion': null,
        'actualizadaEn': FieldValue.serverTimestamp(),
      });

  // El cliente aprueba o rechaza; si aprueba, la orden pasa a reparación
  Future<void> responderAprobacion(String id, {required bool aprobada}) =>
      _col.doc(id).update({
        'decisionCliente': aprobada ? 'aprobada' : 'rechazada',
        'aprobadaPorCliente': aprobada,
        'fechaAprobacion': FieldValue.serverTimestamp(),
        if (aprobada) 'estado': 'en_reparacion',
        'actualizadaEn': FieldValue.serverTimestamp(),
      });
}