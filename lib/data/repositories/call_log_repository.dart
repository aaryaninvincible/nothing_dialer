import '../local/app_database.dart';
import '../models/call_log_model.dart';

class CallLogRepository {
  Future<List<CallLogModel>> getCallLogs({CallLogType? filter}) async {
    final db = await AppDatabase.instance;
    final List<Map<String, dynamic>> maps;

    if (filter != null) {
      maps = await db.query(
        'call_logs',
        where: 'type = ?',
        whereArgs: [filter.name],
        orderBy: 'timestamp DESC',
      );
    } else {
      maps = await db.query(
        'call_logs',
        orderBy: 'timestamp DESC',
      );
    }

    return maps.map((map) => CallLogModel.fromMap(map)).toList();
  }

  Future<int> addCallLog(CallLogModel log) async {
    final db = await AppDatabase.instance;
    return await db.insert('call_logs', log.toMap());
  }

  Future<int> deleteCallLog(int id) async {
    final db = await AppDatabase.instance;
    return await db.delete('call_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllLogs() async {
    final db = await AppDatabase.instance;
    await db.delete('call_logs');
  }
}
