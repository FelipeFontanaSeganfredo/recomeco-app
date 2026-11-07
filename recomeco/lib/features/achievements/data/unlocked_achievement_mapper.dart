import '../../../core/data/firestore_fields.dart';
import '../domain/unlocked_achievement.dart';

class UnlockedAchievementMapper {
  const UnlockedAchievementMapper._();

  static UnlockedAchievement fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return UnlockedAchievement(
      id: id,
      unlockedAt: optionalTimestamp(data, 'unlockedAt'),
    );
  }

  static Map<String, dynamic> toFirestore(UnlockedAchievement achievement) {
    return <String, dynamic>{};
  }
}
