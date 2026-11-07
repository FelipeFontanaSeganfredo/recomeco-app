import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../assistant/presentation/assistant_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../consumption/presentation/daily_log_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../data/firestore_achievement_repository.dart';
import '../domain/achievement.dart';
import '../domain/achievement_evaluator.dart';
import '../domain/achievement_repository.dart';
import '../domain/unlocked_achievement.dart';

/// Repositório de conquistas usado pela aplicação.
final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  return FirestoreAchievementRepository(FirebaseFirestore.instance);
});

/// Conquistas já gravadas do usuário autenticado.
final unlockedAchievementsProvider = StreamProvider<List<UnlockedAchievement>>((
  ref,
) async* {
  final uid = ref.watch(authStateProvider.select((state) => state.value?.uid));
  if (uid == null) {
    yield const <UnlockedAchievement>[];
    return;
  }

  yield* ref.watch(achievementRepositoryProvider).watchUnlocked(uid);
}, retry: (retryCount, error) => null);

/// Dados atuais usados para calcular o progresso das conquistas.
final achievementInputsProvider = Provider<AchievementInputs?>((ref) {
  final progress = ref.watch(progressSummaryProvider);
  final logs = ref.watch(dailyLogsProvider);
  final conversations = ref.watch(conversationsProvider);

  if (progress.isLoading ||
      logs.isLoading ||
      conversations.isLoading ||
      !progress.hasValue ||
      !logs.hasValue ||
      !conversations.hasValue) {
    return null;
  }

  final summary = progress.value;
  final dailyLogs = logs.value;
  final conversationList = conversations.value;
  if (summary == null || dailyLogs == null || conversationList == null) {
    return null;
  }

  return AchievementInputs(
    daysWithoutSmoking: summary.daysWithoutSmoking,
    cigarettesAvoided: summary.cigarettesAvoided,
    moneySaved: summary.moneySaved,
    relapseCount: summary.relapseCount,
    loggedDays: <String>{for (final log in dailyLogs) log.date}.length,
    conversationCount: conversationList
        .where((conversation) => conversation.messageCount > 0)
        .length,
  );
});

/// Progresso de todas as conquistas do catálogo.
final achievementProgressProvider =
    Provider<AsyncValue<List<AchievementProgress>>>((ref) {
      final unlocked = ref.watch(unlockedAchievementsProvider);
      final inputs = ref.watch(achievementInputsProvider);

      if (unlocked.hasError) {
        return AsyncError<List<AchievementProgress>>(
          unlocked.error!,
          unlocked.stackTrace ?? StackTrace.empty,
        );
      }

      if (!unlocked.hasValue || inputs == null) {
        return const AsyncLoading<List<AchievementProgress>>();
      }

      final unlockedList = unlocked.value ?? const <UnlockedAchievement>[];
      final unlockedById = <String, DateTime?>{
        for (final achievement in unlockedList)
          achievement.id: achievement.unlockedAt,
      };

      return AsyncData(buildProgress(inputs, unlockedById));
    });
