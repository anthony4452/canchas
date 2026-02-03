import '../models/cliente_model.dart';
import '../services/db_connection.dart';

class ClienteRepository {
  final tableName = "clientes";
  final database = DBConnection();

  Future<int> create(ClienteModel data) async {
    final db = await database.db;
    return await db.insert(tableName, data.toMap());
  }

  Future<int> edit(ClienteModel data) async {
    final db = await database.db;
    return await db.update(
      tableName,
      data.toMap(),
      where: 'id_cliente = ?',
      whereArgs: [data.idCliente],
    );
  }

  Future<int> delete(int idCliente) async {
    final db = await database.db;
    return await db.delete(
      tableName,
      where: 'id_cliente = ?',
      whereArgs: [idCliente],
    );
  }

  Future<List<ClienteModel>> getAll() async {
    final db = await database.db;
    final response = await db.query(tableName);
    return response.map((e) => ClienteModel.fromMap(e)).toList();
  }
}
