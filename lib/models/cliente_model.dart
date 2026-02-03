class ClienteModel {
  int? idCliente;
  String cedula;
  String nombre;
  String telefono;
  String email;
  String estado;

  ClienteModel({
    this.idCliente,
    required this.cedula,
    required this.nombre,
    required this.telefono,
    required this.email,
    required this.estado,
  });

  // Convertir de json a clase (GET)
  factory ClienteModel.fromMap(Map<String, dynamic> data) {
    return ClienteModel(
      idCliente: data['id_cliente'],
      cedula: data['cedula'],
      nombre: data['nombre'],
      telefono: data['telefono'],
      email: data['email'],
      estado: data['estado'],
    );
  }

  // Convertir de clase a map/json (POST, PATCH)
  Map<String, dynamic> toMap() {
    return {
      "id_cliente": idCliente,
      "cedula": cedula,
      "nombre": nombre,
      "telefono": telefono,
      "email": email,
      "estado": estado,
    };
  }
}
