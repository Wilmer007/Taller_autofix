import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';

class UsuarioService {
  final _col = FirebaseFirestore.instance.collection('usuarios');

  Stream<List<Usuario>> usuarios() => _col.snapshots().map((snap) =>
      snap.docs.map((d) => Usuario.fromMap(d.id, d.data())).toList()
        ..sort((a, b) =>
            a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase())));

  Future<void> cambiarRol(String uid, String rol) =>
      _col.doc(uid).update({'rol': rol});
}