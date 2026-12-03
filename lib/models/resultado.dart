import 'package:cloud_firestore/cloud_firestore.dart';

class Resultado {
  final String ordenId; // el documento se llama igual que la orden
  final String observaciones;
  final String diagnosticoFinal;
  final String recomendaciones;
  final DateTime? fecha;

  Resultado({
    required this.ordenId,
    this.observaciones = '',
    required this.diagnosticoFinal,
    this.recomendaciones = '',
    this.fecha,
  });

  factory Resultado.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Resultado(
      ordenId: doc.id,
      observaciones: d['observaciones'] ?? '',
      diagnosticoFinal: d['diagnosticoFinal'] ?? '',
      recomendaciones: d['recomendaciones'] ?? '',
      fecha: (d['fecha'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'observaciones': observaciones,
        'diagnosticoFinal': diagnosticoFinal,
        'recomendaciones': recomendaciones,
      };
}