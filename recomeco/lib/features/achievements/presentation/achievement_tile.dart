import 'package:flutter/material.dart';

import '../domain/achievement.dart';
import 'achievement_details_sheet.dart';
import 'achievement_formatting.dart';
import 'badge_emblem.dart';

/// Cartão de uma conquista na grade da aba Conquistas.
class AchievementTile extends StatelessWidget {
  const AchievementTile({super.key, required this.progress});

  final AchievementProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showAchievementDetails(context, progress),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BadgeEmblem(
                achievement: progress.achievement,
                unlocked: progress.isUnlocked,
              ),
              const SizedBox(height: 8),
              Text(
                progress.achievement.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              AchievementStatus(progress: progress),
            ],
          ),
        ),
      ),
    );
  }
}

/// Status de uma conquista, usado no cartão e na folha de detalhes.
class AchievementStatus extends StatelessWidget {
  const AchievementStatus({super.key, required this.progress});

  final AchievementProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    if (progress.isUnlocked) {
      final date = progress.unlockedAt;
      final label = date == null
          ? 'Conquistada'
          : 'Conquistada em '
                '${MaterialLocalizations.of(context).formatCompactDate(date)}';
      return Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: textStyle,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          progressLabel(progress),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textStyle,
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress.fraction,
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
