import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/achievements/domain/achievement.dart';
import 'package:recomeco/features/achievements/domain/achievement_catalog.dart';
import 'package:recomeco/features/achievements/domain/achievement_evaluator.dart';

void main() {
  AchievementInputs inputs({
    int daysWithoutSmoking = 0,
    int cigarettesAvoided = 0,
    double moneySaved = 0,
    int relapseCount = 0,
    int loggedDays = 0,
    int conversationCount = 0,
  }) {
    return AchievementInputs(
      daysWithoutSmoking: daysWithoutSmoking,
      cigarettesAvoided: cigarettesAvoided,
      moneySaved: moneySaved,
      relapseCount: relapseCount,
      loggedDays: loggedDays,
      conversationCount: conversationCount,
    );
  }

  Achievement achievement(String id) => achievementById(id)!;

  group('currentValueFor', () {
    test('reads the value for each category', () {
      final values = inputs(
        daysWithoutSmoking: 30,
        cigarettesAvoided: 1200,
        moneySaved: 2500.75,
        relapseCount: 2,
        loggedDays: 8,
        conversationCount: 3,
      );

      expect(currentValueFor(achievement('time_30'), values), 30);
      expect(currentValueFor(achievement('money_2500'), values), 2500);
      expect(currentValueFor(achievement('avoided_1000'), values), 1200);
      expect(currentValueFor(achievement('log_7'), values), 8);
      expect(currentValueFor(achievement('support_1'), values), 3);
    });

    test('uses only the whole part of moneySaved', () {
      expect(
        currentValueFor(achievement('money_50'), inputs(moneySaved: 49.99)),
        49,
      );
      expect(
        currentValueFor(achievement('money_50'), inputs(moneySaved: 50.99)),
        50,
      );
    });

    test('Phoenix measures days only after a relapse', () {
      final phoenix = achievement('comeback_1');

      expect(currentValueFor(phoenix, inputs(daysWithoutSmoking: 40)), 0);
      expect(
        currentValueFor(
          phoenix,
          inputs(daysWithoutSmoking: 2, relapseCount: 1),
        ),
        2,
      );
    });
  });

  group('earnedAchievementIds', () {
    test('returns every achievement whose target was reached', () {
      final earned = earnedAchievementIds(
        inputs(
          daysWithoutSmoking: 7,
          cigarettesAvoided: 100,
          moneySaved: 50,
          loggedDays: 1,
          conversationCount: 1,
        ),
      );

      expect(
        earned,
        containsAll(<String>[
          'time_1',
          'time_3',
          'time_7',
          'money_50',
          'avoided_100',
          'log_1',
          'support_1',
        ]),
      );
      expect(earned, isNot(contains('time_14')));
      expect(earned, isNot(contains('comeback_1')));
    });

    test('49,99 does not reach fifty reais', () {
      final earned = earnedAchievementIds(inputs(moneySaved: 49.99));

      expect(earned, isNot(contains('money_50')));
      expect(earned, isEmpty);
    });

    test('Phoenix is earned after a relapse with one day', () {
      expect(
        earnedAchievementIds(inputs(daysWithoutSmoking: 1, relapseCount: 1)),
        contains('comeback_1'),
      );
      expect(
        earnedAchievementIds(inputs(daysWithoutSmoking: 1)),
        isNot(contains('comeback_1')),
      );
    });
  });

  group('missingUnlocks', () {
    test('lists earned achievements not stored yet in catalog order', () {
      final missing = missingUnlocks(
        inputs(daysWithoutSmoking: 7, loggedDays: 1),
        <String>{'time_1'},
      );

      expect(missing, <String>['time_3', 'time_7', 'log_1']);
    });

    test('returns an empty list when everything is stored', () {
      final missing = missingUnlocks(inputs(daysWithoutSmoking: 3), <String>{
        'time_1',
        'time_3',
      });

      expect(missing, isEmpty);
    });
  });

  group('buildProgress', () {
    test('returns one item per catalog entry, in catalog order', () {
      final progress = buildProgress(inputs(), const <String, DateTime?>{});

      expect(
        progress.map((item) => item.achievement.id).toList(),
        achievementCatalog.map((item) => item.id).toList(),
      );
    });

    test('limits current and fraction to the target', () {
      final progress = buildProgress(
        inputs(daysWithoutSmoking: 400),
        const <String, DateTime?>{},
      );
      final year = progress.firstWhere(
        (item) => item.achievement.id == 'time_365',
      );

      expect(year.current, year.achievement.target);
      expect(year.fraction, 1);
    });

    test('computes fraction from the current value', () {
      final progress = buildProgress(
        inputs(daysWithoutSmoking: 1),
        const <String, DateTime?>{},
      );
      final week = progress.firstWhere(
        (item) => item.achievement.id == 'time_7',
      );

      expect(week.current, 1);
      expect(week.fraction, closeTo(1 / 7, 1e-9));
      expect(week.isUnlocked, isFalse);
    });

    test('keeps an unlocked achievement unlocked after the value drops', () {
      final unlockedAt = DateTime(2026, 4, 1, 12);
      final progress = buildProgress(
        inputs(daysWithoutSmoking: 2, relapseCount: 1),
        <String, DateTime?>{'time_30': unlockedAt},
      );
      final month = progress.firstWhere(
        (item) => item.achievement.id == 'time_30',
      );

      expect(month.isUnlocked, isTrue);
      expect(month.unlockedAt, unlockedAt);
      expect(month.current, month.achievement.target);
      expect(month.fraction, 1);
    });

    test('treats a pending server timestamp as unlocked', () {
      final progress = buildProgress(inputs(), const <String, DateTime?>{
        'time_1': null,
      });
      final firstDay = progress.firstWhere(
        (item) => item.achievement.id == 'time_1',
      );

      expect(firstDay.isUnlocked, isTrue);
      expect(firstDay.unlockedAt, isNull);
      expect(firstDay.current, firstDay.achievement.target);
    });
  });
}
