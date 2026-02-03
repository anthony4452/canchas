import '../models/pago_model.dart';
import '../services/db_connection.dart';

class PagoRepository {
  final tableName = "pagos";
  final database = DBConnection();

  Future<int> create(PagoModel data) async {
    final db = await database.db;
    return await db.insert(tableName, data.toMap());
  }

  Future<int> edit(PagoModel data) async {
    final db = await database.db;
    return await db.update(
      tableName,
      data.toMap(),
      where: 'id_pago = ?',
      whereArgs: [data.idPago],
    );
  }

  Future<int> delete(int idPago) async {
    final db = await database.db;
    return await db.delete(
      tableName,
      where: 'id_pago = ?',
      whereArgs: [idPago],
    );
  }

  Future<List<PagoModel>> getAll() async {
    final db = await database.db;
    final response = await db.query(tableName);
    return response.map((e) => PagoModel.fromMap(e)).toList();
  }
}
