class ReservaModel {
  int? idReserva;
  String fecha;
  String horaInicio;
  String horaFin;
  int idCliente;
  int idCancha;

  ReservaModel({
    this.idReserva,
    required this.fecha,
    required this.horaInicio,
    required this.horaFin,
    required this.idCliente,
    required this.idCancha,
  });

  factory ReservaModel.fromMap(Map<String, dynamic> data) {
    return ReservaModel(
      idReserva: data['id_reserva'],
      fecha: data['fecha'],
      horaInicio: data['hora_inicio'],
      horaFin: data['hora_fin'],
      idCliente: data['id_cliente'],
      idCancha: data['id_cancha'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id_reserva": idReserva,
      "fecha": fecha,
      "hora_inicio": horaInicio,
      "hora_fin": horaFin,
      "id_cliente": idCliente,
      "id_cancha": idCancha,
    };
  }
}
