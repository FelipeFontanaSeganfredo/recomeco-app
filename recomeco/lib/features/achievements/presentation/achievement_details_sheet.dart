import 'package:flutter/material.dart';

import '../domain/achievement.dart';
import 'achievement_formatting.dart';
import 'achievement_tile.dart';
import 'badge_emblem.dart';

/// Abre a folha de detalhes de uma conquista.
Future<void> showAchievementDetails(
  BuildContext context,
  AchievementProgress progress,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colors = theme.colorScheme;
      final achievement = progress.achievement;

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BadgeEmblem(
                    achievement: achievement,
                    unlocked: progress.isUnlocked,
                    size: 120,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    achievement.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tierLabel(achievement.tier),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    achievement.description,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  AchievementStatus(progress: progress),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
