import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cita.dart';

class CitaService {
  final _col = FirebaseFirestore.instance.collection('citas');

  Stream<List<Cita>> citas() => _col.snapshots().map((snap) =>
      snap.docs.map(Cita.fromDoc).toList()
        ..sort((a, b) => a.fecha.compareTo(b.fecha)));

  Future<void> crear(Cita c) =>
      _col.add({...c.toMap(), 'creadaEn': FieldValue.serverTimestamp()});

  Future<void> actualizar(Cita c) => _col.doc(c.id).update(c.toMap());

  Future<void> cambiarEstado(String id, String estado) =>
      _col.doc(id).update({'estado': estado});

        Stream<List<Cita>> deCliente(String clienteId) => _col
      .where('clienteId', isEqualTo: clienteId)
      .snapshots()
      .map((snap) => snap.docs.map(Cita.fromDoc).toList()
        ..sort((a, b) => a.fecha.compareTo(b.fecha)));
}