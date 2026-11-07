import 'package:flutter/material.dart';

import '../../../core/formatting/currency_format.dart';
import '../../../core/theme/badge_palette.dart';
import '../domain/achievement.dart';

/// Cores da medalha de acordo com o nível da conquista.
BadgeColors badgeColorsFor(AchievementTier tier, BadgePalette palette) {
  return switch (tier) {
    AchievementTier.bronze => palette.bronze,
    AchievementTier.silver => palette.silver,
    AchievementTier.gold => palette.gold,
    AchievementTier.legendary => palette.legendary,
    AchievementTier.special => palette.special,
  };
}

/// Ícone que representa o símbolo de uma conquista.
IconData iconFor(AchievementSymbol symbol) {
  return switch (symbol) {
    AchievementSymbol.sunrise => Icons.wb_twilight,
    AchievementSymbol.breeze => Icons.air,
    AchievementSymbol.sun => Icons.wb_sunny_outlined,
    AchievementSymbol.sparkle => Icons.auto_awesome,
    AchievementSymbol.moon => Icons.nightlight_round,
    AchievementSymbol.leaf => Icons.eco_outlined,
    AchievementSymbol.cloud => Icons.cloud_outlined,
    AchievementSymbol.orbit => Icons.public,
    AchievementSymbol.coin => Icons.savings_outlined,
    AchievementSymbol.pizza => Icons.local_pizza_outlined,
    AchievementSymbol.ticket => Icons.confirmation_number_outlined,
    AchievementSymbol.headphones => Icons.headphones,
    AchievementSymbol.beach => Icons.beach_access_outlined,
    AchievementSymbol.phone => Icons.smartphone,
    AchievementSymbol.suitcase => Icons.luggage_outlined,
    AchievementSymbol.passport => Icons.flight_takeoff,
    AchievementSymbol.smokeFree => Icons.smoke_free,
    AchievementSymbol.mountain => Icons.landscape_outlined,
    AchievementSymbol.book => Icons.menu_book_outlined,
    AchievementSymbol.calendar => Icons.calendar_month_outlined,
    AchievementSymbol.shield => Icons.shield_outlined,
    AchievementSymbol.chat => Icons.forum_outlined,
    AchievementSymbol.phoenix => Icons.local_fire_department_outlined,
  };
}

/// Texto do progresso de uma conquista ainda bloqueada.
String progressLabel(AchievementProgress progress) {
  final achievement = progress.achievement;
  final current = progress.current;

  if (achievement.category == AchievementCategory.money) {
    return '${_currencyWithoutCents(current)} de '
        '${_currencyWithoutCents(achievement.target)}';
  }

  final unit = achievement.target == 1
      ? _singularUnit(achievement.unit)
      : achievement.unit;
  return '${_groupThousands(current)} de '
      '${_groupThousands(achievement.target)} $unit';
}

/// Separa os milhares com ponto, como em `1.549`.
String _groupThousands(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[index]);
  }
  return buffer.toString();
}

/// Título da seção de uma categoria de conquistas.
String categoryTitle(AchievementCategory category) {
  return switch (category) {
    AchievementCategory.time => 'Dias de recomeço',
    AchievementCategory.money => 'Economia',
    AchievementCategory.avoided => 'Cigarros evitados',
    AchievementCategory.consistency => 'Constância',
    AchievementCategory.support => 'Apoio',
    AchievementCategory.comeback => 'Recomeço',
  };
}

/// Nome do nível de uma conquista.
String tierLabel(AchievementTier tier) {
  return switch (tier) {
    AchievementTier.bronze => 'Bronze',
    AchievementTier.silver => 'Prata',
    AchievementTier.gold => 'Ouro',
    AchievementTier.legendary => 'Lendária',
    AchievementTier.special => 'Especial',
  };
}

String _currencyWithoutCents(int value) {
  return formatCurrency(value.toDouble()).replaceFirst(',00', '');
}

String _singularUnit(String unit) {
  return switch (unit) {
    'dias' => 'dia',
    'dias registrados' => 'dia registrado',
    'cigarros' => 'cigarro',
    'conversas' => 'conversa',
    _ => unit,
  };
}
