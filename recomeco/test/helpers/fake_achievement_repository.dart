import 'dart:async';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/achievements/domain/achievement_repository.dart';
import 'package:recomeco/features/achievements/domain/unlocked_achievement.dart';

/// Repositório de conquistas em memória usado nos testes.
class FakeAchievementRepository implements AchievementRepository {
  FakeAchievementRepository({
    Map<String, List<UnlockedAchievement>>? unlocked,
    Map<String, AppFailure>? failures,
    DateTime Function()? clock,
    this.unlockDelay,
  }) : _unlocked = {
         for (final entry in (unlocked ?? const {}).entries)
           entry.key: [...entry.value],
       },
       failures = {...?failures},
       _clock = clock ?? DateTime.now;

  final Map<String, List<UnlockedAchievement>> _unlocked;

  /// Falhas configuráveis por id de conquista.
  final Map<String, AppFailure> failures;

  final DateTime Function() _clock;

  /// Espera aplicada antes de gravar, usada para testar chamadas simultâneas.
  final Duration? unlockDelay;

  /// Nomes das operações chamadas, na ordem em que ocorreram.
  final List<String> calls = <String>[];

  /// Ids passados para [unlock], na ordem em que ocorreram.
  final List<String> unlockCalls = <String>[];

  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Conquistas gravadas do usuário.
  List<UnlockedAchievement> unlockedFor(String uid) {
    return List.unmodifiable(_unlocked[uid] ?? const <UnlockedAchievement>[]);
  }

  @override
  Stream<List<UnlockedAchievement>> watchUnlocked(String uid) async* {
    calls.add('watchUnlocked');
    yield unlockedFor(uid);

    await for (final _ in _changes.stream) {
      yield unlockedFor(uid);
    }
  }

  @override
  Future<void> unlock(String uid, String achievementId) async {
    calls.add('unlock');
    unlockCalls.add(achievementId);

    final failure = failures[achievementId];
    if (failure != null) {
      throw failure;
    }

    if (unlockDelay != null) {
      await Future<void>.delayed(unlockDelay!);
    }

    final achievements = _unlocked[uid] ??= <UnlockedAchievement>[];
    final alreadyUnlocked = achievements.any(
      (achievement) => achievement.id == achievementId,
    );
    if (!alreadyUnlocked) {
      achievements.add(
        UnlockedAchievement(id: achievementId, unlockedAt: _clock()),
      );
      _changes.add(null);
    }
  }

  Future<void> dispose() => _changes.close();
}
