import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/resultado.dart';

class ResultadoService {
  final _col = FirebaseFirestore.instance.collection('resultados');

  Stream<Resultado?> porOrden(String ordenId) => _col
      .doc(ordenId)
      .snapshots()
      .map((d) => d.exists ? Resultado.fromDoc(d) : null);

  Future<void> guardar(Resultado r) => _col.doc(r.ordenId).set({
        ...r.toMap(),
        'ordenId': r.ordenId,
        'fecha': FieldValue.serverTimestamp(),
      });
}