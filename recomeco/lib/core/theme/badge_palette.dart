import 'package:flutter/material.dart';

/// Cores de uma medalha: disco central, contorno e raios, e ícone.
@immutable
class BadgeColors {
  const BadgeColors({
    required this.disc,
    required this.ring,
    required this.foreground,
  });

  /// Preenchimento do disco central.
  final Color disc;

  /// Contorno do disco e raios ao redor dele.
  final Color ring;

  /// Ícone desenhado sobre o disco. Contraste mínimo de 4,5:1 com [disc].
  final Color foreground;

  static BadgeColors lerp(BadgeColors a, BadgeColors b, double t) {
    return BadgeColors(
      disc: Color.lerp(a.disc, b.disc, t)!,
      ring: Color.lerp(a.ring, b.ring, t)!,
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
    );
  }
}

/// Paleta das medalhas de conquistas, por nível.
///
/// As medalhas desbloqueadas usam as mesmas cores nos temas claro e escuro,
/// como objetos. As bloqueadas usam [locked], que segue o tema.
@immutable
class BadgePalette extends ThemeExtension<BadgePalette> {
  const BadgePalette({
    required this.bronze,
    required this.silver,
    required this.gold,
    required this.legendary,
    required this.special,
    required this.locked,
  });

  final BadgeColors bronze;
  final BadgeColors silver;
  final BadgeColors gold;
  final BadgeColors legendary;
  final BadgeColors special;
  final BadgeColors locked;

  static const BadgeColors _bronze = BadgeColors(
    disc: Color(0xFFA0602A),
    ring: Color(0xFFE2B48A),
    foreground: Color(0xFFFFF7EE),
  );
  static const BadgeColors _silver = BadgeColors(
    disc: Color(0xFF66717D),
    ring: Color(0xFFC9D1D9),
    foreground: Color(0xFFFFFFFF),
  );
  static const BadgeColors _gold = BadgeColors(
    disc: Color(0xFFE0AE3A),
    ring: Color(0xFF8A5F10),
    foreground: Color(0xFF3E2A20),
  );
  static const BadgeColors _legendary = BadgeColors(
    disc: Color(0xFFB5472F),
    ring: Color(0xFFF0A58C),
    foreground: Color(0xFFFFF7EE),
  );
  static const BadgeColors _special = BadgeColors(
    disc: Color(0xFF6B4A8C),
    ring: Color(0xFFC7A6E0),
    foreground: Color(0xFFFFFFFF),
  );

  /// Paleta montada a partir do esquema de cores do tema.
  factory BadgePalette.fromScheme(ColorScheme colors) {
    return BadgePalette(
      bronze: _bronze,
      silver: _silver,
      gold: _gold,
      legendary: _legendary,
      special: _special,
      locked: BadgeColors(
        disc: colors.surfaceContainerHighest,
        ring: colors.outlineVariant,
        foreground: colors.onSurfaceVariant,
      ),
    );
  }

  /// Paleta do tema atual.
  static BadgePalette of(BuildContext context) {
    return Theme.of(context).extension<BadgePalette>()!;
  }

  @override
  BadgePalette copyWith({
    BadgeColors? bronze,
    BadgeColors? silver,
    BadgeColors? gold,
    BadgeColors? legendary,
    BadgeColors? special,
    BadgeColors? locked,
  }) {
    return BadgePalette(
      bronze: bronze ?? this.bronze,
      silver: silver ?? this.silver,
      gold: gold ?? this.gold,
      legendary: legendary ?? this.legendary,
      special: special ?? this.special,
      locked: locked ?? this.locked,
    );
  }

  @override
  BadgePalette lerp(BadgePalette? other, double t) {
    if (other == null) {
      return this;
    }
    return BadgePalette(
      bronze: BadgeColors.lerp(bronze, other.bronze, t),
      silver: BadgeColors.lerp(silver, other.silver, t),
      gold: BadgeColors.lerp(gold, other.gold, t),
      legendary: BadgeColors.lerp(legendary, other.legendary, t),
      special: BadgeColors.lerp(special, other.special, t),
      locked: BadgeColors.lerp(locked, other.locked, t),
    );
  }
}
