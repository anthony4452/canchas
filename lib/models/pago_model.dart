class PagoModel {
  int? idPago;
  int idReserva;
  double monto;
  String metodoPago;
  String estadoPago;
  String fechaPago;

  PagoModel({
    this.idPago,
    required this.idReserva,
    required this.monto,
    required this.metodoPago,
    required this.estadoPago,
    required this.fechaPago,
  });

  factory PagoModel.fromMap(Map<String, dynamic> data) {
    return PagoModel(
      idPago: data['id_pago'],
      idReserva: data['id_reserva'],
      monto: data['monto'],
      metodoPago: data['metodo_pago'],
      estadoPago: data['estado_pago'],
      fechaPago: data['fecha_pago'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id_pago": idPago,
      "id_reserva": idReserva,
      "monto": monto,
      "metodo_pago": metodoPago,
      "estado_pago": estadoPago,
      "fecha_pago": fechaPago,
    };
  }
}
