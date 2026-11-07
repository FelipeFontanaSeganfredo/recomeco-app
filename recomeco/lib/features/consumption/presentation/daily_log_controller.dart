import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/daily_log.dart';
import '../domain/daily_log_repository.dart';
import 'daily_log_providers.dart';

/// Executa as operações dos registros diários e expõe o andamento delas.
final dailyLogControllerProvider =
    AsyncNotifierProvider<DailyLogController, void>(DailyLogController.new);

class DailyLogController extends AsyncNotifier<void> {
  DailyLogRepository get _repository => ref.read(dailyLogRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<void> create(DailyLog log) {
    return _run((uid) => _repository.createLog(uid, log));
  }

  Future<void> save(DailyLog log) {
    return _run((uid) => _repository.updateLog(uid, log));
  }

  Future<void> delete(String date) {
    return _run((uid) => _repository.deleteLog(uid, date));
  }

  Future<void> _run(Future<void> Function(String uid) action) async {
    final uid = ref.read(authStateProvider).value?.uid;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      if (uid == null) {
        throw const AppFailure('Sua sessão expirou. Entre novamente.');
      }
      await action(uid);
    });
  }
}
