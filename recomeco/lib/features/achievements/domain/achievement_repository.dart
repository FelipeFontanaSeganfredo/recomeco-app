import 'unlocked_achievement.dart';

/// Contrato de acesso às conquistas desbloqueadas do usuário.
abstract class AchievementRepository {
  Stream<List<UnlockedAchievement>> watchUnlocked(String uid);

  Future<void> unlock(String uid, String achievementId);
}
