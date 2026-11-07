import 'achievement.dart';
import 'achievement_catalog.dart';

/// Valor atual da conquista de acordo com os dados do usuário.
int currentValueFor(Achievement achievement, AchievementInputs inputs) {
  switch (achievement.category) {
    case AchievementCategory.time:
      return inputs.daysWithoutSmoking;
    case AchievementCategory.money:
      return inputs.moneySaved.floor();
    case AchievementCategory.avoided:
      return inputs.cigarettesAvoided;
    case AchievementCategory.consistency:
      return inputs.loggedDays;
    case AchievementCategory.support:
      return inputs.conversationCount;
    case AchievementCategory.comeback:
      return inputs.relapseCount > 0 ? inputs.daysWithoutSmoking : 0;
  }
}

/// Ids das conquistas cujo valor atual alcançou o alvo.
Set<String> earnedAchievementIds(AchievementInputs inputs) {
  return <String>{
    for (final achievement in achievementCatalog)
      if (currentValueFor(achievement, inputs) >= achievement.target)
        achievement.id,
  };
}

/// Progresso de todas as conquistas do catálogo, na ordem dele.
///
/// [unlocked] mapeia o id de cada conquista gravada para a data de
/// desbloqueio, que pode ser nula enquanto o servidor não confirmar o horário.
List<AchievementProgress> buildProgress(
  AchievementInputs inputs,
  Map<String, DateTime?> unlocked,
) {
  return <AchievementProgress>[
    for (final achievement in achievementCatalog)
      _progressFor(achievement, inputs, unlocked),
  ];
}

/// Ids das conquistas ganhas que ainda não foram gravadas, na ordem do
/// catálogo.
List<String> missingUnlocks(AchievementInputs inputs, Set<String> unlockedIds) {
  return <String>[
    for (final achievement in achievementCatalog)
      if (!unlockedIds.contains(achievement.id) &&
          currentValueFor(achievement, inputs) >= achievement.target)
        achievement.id,
  ];
}

AchievementProgress _progressFor(
  Achievement achievement,
  AchievementInputs inputs,
  Map<String, DateTime?> unlocked,
) {
  final hasRecord = unlocked.containsKey(achievement.id);
  final current = currentValueFor(achievement, inputs);

  return AchievementProgress(
    achievement: achievement,
    current: hasRecord && current < achievement.target
        ? achievement.target
        : current,
    unlockedAt: unlocked[achievement.id],
    unlocked: hasRecord,
  );
}
