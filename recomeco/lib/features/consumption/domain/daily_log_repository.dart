import 'daily_log.dart';

/// Contrato de acesso aos registros diários de consumo.
abstract class DailyLogRepository {
  Stream<List<DailyLog>> watchLogs(String uid);

  Future<void> createLog(String uid, DailyLog log);

  Future<void> updateLog(String uid, DailyLog log);

  Future<void> deleteLog(String uid, String date);
}
