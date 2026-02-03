import '../models/reserva_model.dart';
import '../services/db_connection.dart';

class ReservaRepository {
  final tableName = "reservas";
  final database = DBConnection();

  Future<int> create(ReservaModel data) async {
    final db = await database.db;
    return await db.insert(tableName, data.toMap());
  }

  Future<int> edit(ReservaModel data) async {
    final db = await database.db;
    return await db.update(
      tableName,
      data.toMap(),
      where: 'id_reserva = ?',
      whereArgs: [data.idReserva],
    );
  }

  Future<int> delete(int idReserva) async {
    final db = await database.db;
    return await db.delete(
      tableName,
      where: 'id_reserva = ?',
      whereArgs: [idReserva],
    );
  }

  Future<List<ReservaModel>> getAll() async {
    final db = await database.db;
    final response = await db.query(tableName);
    return response.map((e) => ReservaModel.fromMap(e)).toList();
  }
}
