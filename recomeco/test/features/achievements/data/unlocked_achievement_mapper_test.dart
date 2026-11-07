import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/achievements/data/unlocked_achievement_mapper.dart';
import 'package:recomeco/features/achievements/domain/unlocked_achievement.dart';

void main() {
  final unlockedAt = DateTime(2026, 5, 1, 12);

  group('UnlockedAchievementMapper.fromFirestore', () {
    test('reads every field', () {
      final data = <String, dynamic>{
        'unlockedAt': Timestamp.fromDate(unlockedAt),
      };

      expect(
        UnlockedAchievementMapper.fromFirestore('first-week', data),
        UnlockedAchievement(id: 'first-week', unlockedAt: unlockedAt),
      );
    });

    test('returns null for a pending server timestamp', () {
      final data = <String, dynamic>{'unlockedAt': null};

      final result = UnlockedAchievementMapper.fromFirestore(
        'first-week',
        data,
      );

      expect(result.unlockedAt, isNull);
    });

    test('reads an empty document without throwing', () {
      final result = UnlockedAchievementMapper.fromFirestore(
        'first-week',
        <String, dynamic>{},
      );

      expect(result, const UnlockedAchievement(id: 'first-week'));
    });
  });

  group('UnlockedAchievementMapper.toFirestore', () {
    test('returns an empty map, leaving the timestamp to the server', () {
      expect(
        UnlockedAchievementMapper.toFirestore(
          UnlockedAchievement(id: 'first-week', unlockedAt: unlockedAt),
        ),
        <String, dynamic>{},
      );
    });
  });
}
