class CanchaModel {
  int? idCancha;
  String tipo;
  double precioHora;
  String estado;
  String ubicacion;
  int capacidad;

  CanchaModel({
    this.idCancha,
    required this.tipo,
    required this.precioHora,
    required this.estado,
    required this.ubicacion,
    required this.capacidad,
  });

  factory CanchaModel.fromMap(Map<String, dynamic> data) {
    return CanchaModel(
      idCancha: data['id_cancha'],
      tipo: data['tipo'],
      precioHora: data['precio_hora'],
      estado: data['estado'],
      ubicacion: data['ubicacion'],
      capacidad: data['capacidad'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id_cancha": idCancha,
      "tipo": tipo,
      "precio_hora": precioHora,
      "estado": estado,
      "ubicacion": ubicacion,
      "capacidad": capacidad,
    };
  }
}
