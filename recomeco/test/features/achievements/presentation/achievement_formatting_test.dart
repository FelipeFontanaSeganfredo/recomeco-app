import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/theme/app_colors.dart';
import 'package:recomeco/core/theme/badge_palette.dart';
import 'package:recomeco/features/achievements/domain/achievement.dart';
import 'package:recomeco/features/achievements/domain/achievement_catalog.dart';
import 'package:recomeco/features/achievements/presentation/achievement_formatting.dart';

void main() {
  AchievementProgress progressFor(String id, int current) {
    return AchievementProgress(
      achievement: achievementById(id)!,
      current: current,
    );
  }

  group('progressLabel', () {
    test('formata economia sem centavos', () {
      expect(progressLabel(progressFor('money_50', 32)), 'R\$ 32 de R\$ 50');
      expect(
        progressLabel(progressFor('money_2500', 1250)),
        'R\$ 1.250 de R\$ 2.500',
      );
    });

    test('formata cada categoria com a unidade certa', () {
      expect(progressLabel(progressFor('time_7', 5)), '5 de 7 dias');
      expect(
        progressLabel(progressFor('avoided_100', 50)),
        '50 de 100 cigarros',
      );
      expect(progressLabel(progressFor('log_7', 5)), '5 de 7 dias registrados');
      expect(progressLabel(progressFor('support_1', 0)), '0 de 1 conversa');
      expect(progressLabel(progressFor('comeback_1', 0)), '0 de 1 dia');
    });

    test('separa milhares fora da economia', () {
      expect(
        progressLabel(progressFor('avoided_5000', 1549)),
        '1.549 de 5.000 cigarros',
      );
      expect(progressLabel(progressFor('time_365', 12)), '12 de 365 dias');
    });

    test('usa o singular quando o alvo é 1', () {
      expect(progressLabel(progressFor('time_1', 0)), '0 de 1 dia');
      expect(progressLabel(progressFor('log_1', 0)), '0 de 1 dia registrado');
      expect(progressLabel(progressFor('support_1', 0)), '0 de 1 conversa');
      expect(progressLabel(progressFor('comeback_1', 0)), '0 de 1 dia');
    });
  });

  group('categoryTitle', () {
    test('traduz todas as categorias', () {
      expect(categoryTitle(AchievementCategory.time), 'Dias de recomeço');
      expect(categoryTitle(AchievementCategory.money), 'Economia');
      expect(categoryTitle(AchievementCategory.avoided), 'Cigarros evitados');
      expect(categoryTitle(AchievementCategory.consistency), 'Constância');
      expect(categoryTitle(AchievementCategory.support), 'Apoio');
      expect(categoryTitle(AchievementCategory.comeback), 'Recomeço');
    });
  });

  group('tierLabel', () {
    test('traduz todos os níveis', () {
      expect(tierLabel(AchievementTier.bronze), 'Bronze');
      expect(tierLabel(AchievementTier.silver), 'Prata');
      expect(tierLabel(AchievementTier.gold), 'Ouro');
      expect(tierLabel(AchievementTier.legendary), 'Lendária');
      expect(tierLabel(AchievementTier.special), 'Especial');
    });
  });

  group('iconFor', () {
    test('cobre todos os símbolos do catálogo', () {
      const expected = <AchievementSymbol, IconData>{
        AchievementSymbol.sunrise: Icons.wb_twilight,
        AchievementSymbol.breeze: Icons.air,
        AchievementSymbol.sun: Icons.wb_sunny_outlined,
        AchievementSymbol.sparkle: Icons.auto_awesome,
        AchievementSymbol.moon: Icons.nightlight_round,
        AchievementSymbol.leaf: Icons.eco_outlined,
        AchievementSymbol.cloud: Icons.cloud_outlined,
        AchievementSymbol.orbit: Icons.public,
        AchievementSymbol.coin: Icons.savings_outlined,
        AchievementSymbol.pizza: Icons.local_pizza_outlined,
        AchievementSymbol.ticket: Icons.confirmation_number_outlined,
        AchievementSymbol.headphones: Icons.headphones,
        AchievementSymbol.beach: Icons.beach_access_outlined,
        AchievementSymbol.phone: Icons.smartphone,
        AchievementSymbol.suitcase: Icons.luggage_outlined,
        AchievementSymbol.passport: Icons.flight_takeoff,
        AchievementSymbol.smokeFree: Icons.smoke_free,
        AchievementSymbol.mountain: Icons.landscape_outlined,
        AchievementSymbol.book: Icons.menu_book_outlined,
        AchievementSymbol.calendar: Icons.calendar_month_outlined,
        AchievementSymbol.shield: Icons.shield_outlined,
        AchievementSymbol.chat: Icons.forum_outlined,
        AchievementSymbol.phoenix: Icons.local_fire_department_outlined,
      };

      expect(expected.keys.toSet(), AchievementSymbol.values.toSet());
      for (final entry in expected.entries) {
        expect(iconFor(entry.key), entry.value);
      }
    });
  });

  group('badgeColorsFor', () {
    test('devolve a cor do nível na paleta', () {
      final palette = BadgePalette.fromScheme(AppColors.light);

      expect(badgeColorsFor(AchievementTier.bronze, palette), palette.bronze);
      expect(badgeColorsFor(AchievementTier.silver, palette), palette.silver);
      expect(badgeColorsFor(AchievementTier.gold, palette), palette.gold);
      expect(
        badgeColorsFor(AchievementTier.legendary, palette),
        palette.legendary,
      );
      expect(badgeColorsFor(AchievementTier.special, palette), palette.special);
    });
  });
}
