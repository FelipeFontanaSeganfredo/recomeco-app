import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/badge_palette.dart';
import '../domain/achievement.dart';
import 'achievement_formatting.dart';

/// Medalha desenhada por código para uma conquista.
class BadgeEmblem extends StatelessWidget {
  const BadgeEmblem({
    super.key,
    required this.achievement,
    required this.unlocked,
    this.size = 72,
  });

  final Achievement achievement;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = BadgePalette.of(context);
    final colors = unlocked
        ? badgeColorsFor(achievement.tier, palette)
        : palette.locked;
    final themColors = Theme.of(context).colorScheme;

    return Semantics(
      label:
          'Medalha ${achievement.name}, '
          '${unlocked ? 'conquistada' : 'bloqueada'}',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _BadgePainter(colors: colors, tier: achievement.tier),
              ),
              Center(
                child: Icon(
                  iconFor(achievement.symbol),
                  size: size * 0.38,
                  color: colors.foreground,
                ),
              ),
              if (!unlocked)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: size * 0.36,
                    height: size * 0.36,
                    decoration: BoxDecoration(
                      color: themColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock,
                      size: size * 0.26,
                      color: colors.foreground,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter({required this.colors, required this.tier});

  final BadgeColors colors;
  final AchievementTier tier;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final totalRadius = size.shortestSide / 2;
    final thickness = size.shortestSide;

    if (tier == AchievementTier.legendary || tier == AchievementTier.special) {
      final aura = Paint()
        ..style = PaintingStyle.stroke
        ..color = colors.ring
        ..strokeWidth = thickness * 0.012;
      canvas.drawCircle(center, totalRadius * 0.99, aura);
    }

    final rayPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = colors.ring
      ..strokeWidth = thickness * 0.06;

    for (var index = 0; index < 12; index++) {
      final angle = index * 2 * math.pi / 12;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (totalRadius * 0.70),
        center + direction * (totalRadius * 0.96),
        rayPaint,
      );
    }

    final discPaint = Paint()..color = colors.disc;
    canvas.drawCircle(center, totalRadius * 0.62, discPaint);

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..color = colors.ring
      ..strokeWidth = thickness * 0.04;
    canvas.drawCircle(center, totalRadius * 0.62, outline);
  }

  @override
  bool shouldRepaint(_BadgePainter oldDelegate) {
    return oldDelegate.colors.disc != colors.disc ||
        oldDelegate.colors.ring != colors.ring ||
        oldDelegate.colors.foreground != colors.foreground ||
        oldDelegate.tier != tier;
  }
}
