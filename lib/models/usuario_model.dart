class UsuarioModel {
  int? idUsuario;
  String nombre;
  String email;
  String password;
  String estado;

  UsuarioModel({
    this.idUsuario,
    required this.nombre,
    required this.email,
    required this.password,
    required this.estado,
  });

  // Convertir de json a clase (GET)
  factory UsuarioModel.fromMap(Map<String, dynamic> data) {
    return UsuarioModel(
      idUsuario: data['id_usuario'],
      nombre: data['nombre'],
      email: data['email'],
      password: data['password'],
      estado: data['estado'],
    );
  }

  // Convertir de clase a map/json (POST, PATCH)
  Map<String, dynamic> toMap() {
    return {
      "id_usuario": idUsuario,
      "nombre": nombre,
      "email": email,
      "password": password,
      "estado": estado,
    };
  }
}
