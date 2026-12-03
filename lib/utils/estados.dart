const estadosCita = ['programada', 'confirmada', 'completada', 'cancelada'];

const estadosOrden = [
  'pendiente',
  'en_diagnostico',
  'esperando_aprobacion',
  'en_reparacion',
  'listo',
  'entregado',
];

String etiquetaEstado(String estado) {
  final texto = estado.replaceAll('_', ' ');
  return texto[0].toUpperCase() + texto.substring(1);
}
const estadosPostAprobacion = ['en_reparacion', 'listo', 'entregado'];

const revisionesVehiculo = {
  'luces': 'Luces',
  'frenos': 'Frenos',
  'llantas': 'Llantas',
  'fluidos': 'Fluidos',
  'bateria': 'Batería',
  'carroceria': 'Carrocería',
};

const nivelesCombustible = ['Vacío', '1/4', '1/2', '3/4', 'Lleno'];