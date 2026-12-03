import 'package:cloud_firestore/cloud_firestore.dart';

class Cliente {
  final String id;
  final String nombre;
  final String telefono;
  final String correo;
  final String direccion;
  final String usuarioId; // uid de su cuenta, si ya se registró

  Cliente({
    required this.id,
    required this.nombre,
    required this.telefono,
    this.correo = '',
    this.direccion = '',
    this.usuarioId = '',
  });

  factory Cliente.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Cliente(
      id: doc.id,
      nombre: d['nombre'] ?? '',
      telefono: d['telefono'] ?? '',
      correo: d['correo'] ?? '',
      direccion: d['direccion'] ?? '',
      usuarioId: d['usuarioId'] ?? '',
    );
  }

  // No incluye usuarioId para que editar la ficha no borre el vínculo
  Map<String, dynamic> toMap() => {
        'nombre': nombre,
        'telefono': telefono,
        'correo': correo,
        'direccion': direccion,
      };
}