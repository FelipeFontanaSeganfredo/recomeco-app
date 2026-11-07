import 'dart:async';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';
import 'package:recomeco/features/consumption/domain/daily_log_repository.dart';

/// Repositório de registros diários em memória usado nos testes.
class FakeDailyLogRepository implements DailyLogRepository {
  FakeDailyLogRepository({Map<String, List<DailyLog>>? logs, this.failure})
    : _logs = {
        for (final entry in (logs ?? const {}).entries)
          entry.key: [...entry.value],
      };

  final Map<String, List<DailyLog>> _logs;

  /// Falha configurável aplicada às operações do repositório.
  AppFailure? failure;

  /// Nomes das operações chamadas, na ordem em que ocorreram.
  final List<String> calls = <String>[];

  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Registros do usuário, do mais recente para o mais antigo.
  List<DailyLog> logsFor(String uid) => List.unmodifiable(_sortedLogs(uid));

  @override
  Stream<List<DailyLog>> watchLogs(String uid) async* {
    calls.add('watchLogs');
    _failIfConfigured();
    yield _sortedLogs(uid);

    await for (final _ in _changes.stream) {
      _failIfConfigured();
      yield _sortedLogs(uid);
    }
  }

  @override
  Future<void> createLog(String uid, DailyLog log) async {
    calls.add('createLog');
    _failIfConfigured();
    final logs = _logs[uid] ??= <DailyLog>[];
    logs.removeWhere((item) => item.date == log.date);
    logs.add(log);
    _changes.add(null);
  }

  @override
  Future<void> updateLog(String uid, DailyLog log) async {
    calls.add('updateLog');
    _failIfConfigured();
    final logs = _logs[uid] ??= <DailyLog>[];
    final index = logs.indexWhere((item) => item.date == log.date);
    if (index >= 0) {
      logs[index] = log;
    } else {
      logs.add(log);
    }
    _changes.add(null);
  }

  @override
  Future<void> deleteLog(String uid, String date) async {
    calls.add('deleteLog');
    _failIfConfigured();
    _logs[uid]?.removeWhere((log) => log.date == date);
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();

  List<DailyLog> _sortedLogs(String uid) {
    final logs = [...?_logs[uid]];
    logs.sort((a, b) => b.date.compareTo(a.date));
    return logs;
  }

  void _failIfConfigured() {
    final configuredFailure = failure;
    if (configuredFailure != null) {
      throw configuredFailure;
    }
  }
}
