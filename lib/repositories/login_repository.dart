import 'package:sqflite/sqflite.dart';
import '../services/db_connection.dart';
import '../models/usuario_model.dart';

class LoginRepository {
  final tableName = "usuarios";

  // función de login
  Future<bool> login(String email, String password) async {
    final Database db = await DBConnection().db;

    final result = await db.query(
      tableName,
      where: 'email = ? AND password = ? AND estado = ?',
      whereArgs: [email, password, 'ACTIVO'],
    );

    return result.isNotEmpty;
  }

  // crear usuario
  Future<int> create(UsuarioModel data) async {
    final Database db = await DBConnection().db;
    return await db.insert(tableName, data.toMap());
  }

  // editar usuario
  Future<int> edit(UsuarioModel data) async {
    final Database db = await DBConnection().db;
    return await db.update(
      tableName,
      data.toMap(),
      where: 'id_usuario = ?',
      whereArgs: [data.idUsuario],
    );
  }

  // eliminar usuario
  Future<int> delete(int idUsuario) async {
    final Database db = await DBConnection().db;
    return await db.delete(
      tableName,
      where: 'id_usuario = ?',
      whereArgs: [idUsuario],
    );
  }

  // listar todos los usuarios
  Future<List<UsuarioModel>> getAll() async {
    final Database db = await DBConnection().db;
    final response = await db.query(tableName);
    return response.map((e) => UsuarioModel.fromMap(e)).toList();
  }

  // buscar usuario por email
  Future<UsuarioModel?> getByEmail(String email) async {
    final Database db = await DBConnection().db;
    final response = await db.query(
      tableName,
      where: 'email = ?',
      whereArgs: [email],
    );

    if (response.isNotEmpty) {
      return UsuarioModel.fromMap(response.first);
    }
    return null;
  }
}
