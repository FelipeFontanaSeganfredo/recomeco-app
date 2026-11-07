import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/firestore_daily_log_repository.dart';
import '../domain/daily_log.dart';
import '../domain/daily_log_repository.dart';

/// Repositório de registros diários usado pela aplicação.
final dailyLogRepositoryProvider = Provider<DailyLogRepository>((ref) {
  return FirestoreDailyLogRepository(FirebaseFirestore.instance);
});

/// Registros diários do usuário autenticado, do mais recente para o mais antigo.
final dailyLogsProvider = StreamProvider<List<DailyLog>>((ref) async* {
  final uid = ref.watch(authStateProvider.select((state) => state.value?.uid));
  if (uid == null) {
    yield const <DailyLog>[];
    return;
  }

  yield* ref.watch(dailyLogRepositoryProvider).watchLogs(uid);
}, retry: (retryCount, error) => null);
