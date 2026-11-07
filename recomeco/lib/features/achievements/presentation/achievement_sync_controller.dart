import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../domain/achievement.dart';
import '../domain/achievement_catalog.dart';
import '../domain/achievement_evaluator.dart';
import 'achievement_providers.dart';

/// Controla a gravação das conquistas ganhas e as celebrações da sessão.
final achievementSyncProvider =
    NotifierProvider<AchievementSyncController, List<Achievement>>(
      AchievementSyncController.new,
    );

class AchievementSyncController extends Notifier<List<Achievement>> {
  bool _running = false;
  String? _writtenUid;
  final Set<String> _writtenIds = <String>{};

  @override
  List<Achievement> build() => const <Achievement>[];

  /// Grava as conquistas ganhas que ainda não estão no Firestore.
  Future<void> sync() async {
    if (_running) {
      return;
    }

    final uid = ref.read(authStateProvider).value?.uid;
    final inputs = ref.read(achievementInputsProvider);
    final unlockedState = ref.read(unlockedAchievementsProvider);
    final unlockedList = unlockedState.value;

    if (uid == null ||
        inputs == null ||
        unlockedState.isLoading ||
        !unlockedState.hasValue ||
        unlockedList == null) {
      return;
    }

    if (_writtenUid != uid) {
      _writtenUid = uid;
      _writtenIds.clear();
    }

    final unlockedIds = <String>{
      for (final achievement in unlockedList) achievement.id,
      ..._writtenIds,
    };
    final missing = missingUnlocks(inputs, unlockedIds);
    if (missing.isEmpty) {
      return;
    }

    _running = true;
    try {
      final repository = ref.read(achievementRepositoryProvider);
      final newlyUnlocked = <Achievement>[];

      for (final id in missing) {
        try {
          await repository.unlock(uid, id);
        } catch (_) {
          // Uma falha isolada não impede as outras conquistas.
          continue;
        }

        final achievement = achievementById(id);
        if (achievement != null) {
          _writtenIds.add(id);
          newlyUnlocked.add(achievement);
        }
      }

      if (newlyUnlocked.isNotEmpty) {
        final knownIds = state.map((achievement) => achievement.id).toSet();
        state = <Achievement>[
          ...state,
          ...newlyUnlocked.where((achievement) => knownIds.add(achievement.id)),
        ];
      }
    } finally {
      _running = false;
    }
  }

  /// Esvazia as conquistas recentes usadas para comemorar.
  void clearCelebrations() {
    state = const <Achievement>[];
  }
}
