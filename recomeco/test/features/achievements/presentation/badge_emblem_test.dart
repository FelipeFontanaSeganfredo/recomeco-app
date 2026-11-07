import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/theme/app_theme.dart';
import 'package:recomeco/features/achievements/domain/achievement.dart';
import 'package:recomeco/features/achievements/presentation/badge_emblem.dart';

void main() {
  Achievement achievementFor(AchievementTier tier) {
    return Achievement(
      id: 'teste',
      name: 'Sete Sóis',
      description: 'Uma semana inteira de recomeço.',
      category: AchievementCategory.time,
      tier: tier,
      symbol: AchievementSymbol.sun,
      target: 7,
      unit: 'dias',
    );
  }

  Future<void> pumpBadge(
    WidgetTester tester, {
    required AchievementTier tier,
    required bool unlocked,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: BadgeEmblem(
              achievement: achievementFor(tier),
              unlocked: unlocked,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('desenha os cinco níveis bloqueados e desbloqueados', (
    tester,
  ) async {
    for (final tier in AchievementTier.values) {
      await pumpBadge(tester, tier: tier, unlocked: true);
      expect(tester.takeException(), isNull);

      await pumpBadge(tester, tier: tier, unlocked: false);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('mostra o cadeado só quando a conquista está bloqueada', (
    tester,
  ) async {
    await pumpBadge(tester, tier: AchievementTier.bronze, unlocked: false);
    expect(find.byIcon(Icons.lock), findsOneWidget);

    await pumpBadge(tester, tier: AchievementTier.bronze, unlocked: true);
    expect(find.byIcon(Icons.lock), findsNothing);
  });

  testWidgets('expõe o rótulo de semântica da medalha', (tester) async {
    final handle = tester.ensureSemantics();

    await pumpBadge(tester, tier: AchievementTier.gold, unlocked: true);
    expect(
      find.bySemanticsLabel('Medalha Sete Sóis, conquistada'),
      findsOneWidget,
    );

    await pumpBadge(tester, tier: AchievementTier.gold, unlocked: false);
    expect(
      find.bySemanticsLabel('Medalha Sete Sóis, bloqueada'),
      findsOneWidget,
    );

    handle.dispose();
  });
}
