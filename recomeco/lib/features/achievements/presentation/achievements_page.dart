import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/achievement.dart';
import '../domain/achievement_catalog.dart';
import 'achievement_formatting.dart';
import 'achievement_providers.dart';
import 'achievement_tile.dart';

/// Aba com o catálogo de conquistas do usuário.
class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(achievementProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Conquistas')),
      body: SafeArea(
        child: progress.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorState(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(unlockedAchievementsProvider),
              ),
            ),
          ),
          data: (progress) => _AchievementsContent(progress: progress),
        ),
      ),
    );
  }
}

class _AchievementsContent extends StatelessWidget {
  const _AchievementsContent({required this.progress});

  final List<AchievementProgress> progress;

  @override
  Widget build(BuildContext context) {
    final sections = <AchievementCategory, List<AchievementProgress>>{};
    for (final item in progress) {
      sections
          .putIfAbsent(item.achievement.category, () => <AchievementProgress>[])
          .add(item);
    }

    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gridWidth = constraints.maxWidth - 40;
            final columns = math.max(2, gridWidth ~/ 140);
            final tileExtent = _tileExtent(context);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: _SummaryCard(progress: progress),
                  ),
                ),
                for (final entry in sections.entries) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        categoryTitle(entry.key),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: tileExtent,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            AchievementTile(progress: entry.value[index]),
                        childCount: entry.value.length,
                      ),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }

  double _tileExtent(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final title = textTheme.titleSmall;
    final body = textTheme.bodySmall;
    final titleLine =
        scaler.scale(title?.fontSize ?? 15) * (title?.height ?? 1.4);
    final bodyLine = scaler.scale(body?.fontSize ?? 12) * (body?.height ?? 1.4);

    // Maior caso: título em 2 linhas e status desbloqueado em 2 linhas, ou
    // status bloqueado com 1 linha mais a barra de progresso (6 + 6).
    final status = math.max(bodyLine * 2, bodyLine + 12);
    // Folga de 16 para as métricas reais da fonte, maiores que fontSize * height.
    return 12 + 72 + 8 + titleLine * 2 + 4 + status + 12 + 16;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.progress});

  final List<AchievementProgress> progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unlocked = progress.where((item) => item.isUnlocked).length;
    final total = achievementCatalog.length;
    final fraction = total == 0 ? 0.0 : unlocked / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$unlocked de $total conquistas',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: fraction, minHeight: 8),
            ),
          ],
        ),
      ),
    );
  }
}
