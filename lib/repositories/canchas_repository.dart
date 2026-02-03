import '../models/cancha_model.dart';
import '../services/db_connection.dart';

class CanchaRepository {
  final tableName = "canchas";
  final database = DBConnection();

  Future<int> create(CanchaModel data) async {
    final db = await database.db;
    return await db.insert(tableName, data.toMap());
  }

  Future<int> edit(CanchaModel data) async {
    final db = await database.db;
    return await db.update(
      tableName,
      data.toMap(),
      where: 'id_cancha = ?',
      whereArgs: [data.idCancha],
    );
  }

  Future<int> delete(int idCancha) async {
    final db = await database.db;
    return await db.delete(
      tableName,
      where: 'id_cancha = ?',
      whereArgs: [idCancha],
    );
  }

  Future<List<CanchaModel>> getAll() async {
    final db = await database.db;
    final response = await db.query(tableName);
    return response.map((e) => CanchaModel.fromMap(e)).toList();
  }
}
