import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock_provider.dart';
import '../../consumption/presentation/daily_log_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../relapses/presentation/relapse_providers.dart';
import '../domain/progress_calculator.dart';
import '../domain/progress_summary.dart';

/// Resumo do progresso do usuário, combinando perfil, registros e recaídas.
final progressSummaryProvider = Provider<AsyncValue<ProgressSummary>>((ref) {
  final profile = ref.watch(currentProfileProvider);
  final logs = ref.watch(dailyLogsProvider);
  final relapses = ref.watch(relapsesProvider);

  for (final state in [profile, logs, relapses]) {
    final error = state.error;
    if (error != null) {
      return AsyncError<ProgressSummary>(
        error,
        state.stackTrace ?? StackTrace.empty,
      );
    }
  }

  if (!profile.hasValue ||
      !logs.hasValue ||
      !relapses.hasValue ||
      profile.value == null ||
      !profile.value!.isOnboardingComplete) {
    return const AsyncLoading<ProgressSummary>();
  }

  final now = ref.watch(clockProvider)();
  return AsyncData(
    calculateProgress(
      quitDate: profile.value!.quitDate!,
      cigarettesPerDay: profile.value!.cigarettesPerDay!,
      cigarettesPerPack: profile.value!.cigarettesPerPack!,
      pricePerPack: profile.value!.pricePerPack!,
      logs: logs.value!,
      relapses: relapses.value!,
      now: now,
    ),
  );
});
