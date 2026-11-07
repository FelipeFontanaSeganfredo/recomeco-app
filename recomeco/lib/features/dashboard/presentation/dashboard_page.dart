import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/currency_format.dart';
import '../../../core/time/clock_provider.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/page_content.dart';
import '../../consumption/presentation/daily_log_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../relapses/presentation/relapse_providers.dart';
import '../domain/progress_summary.dart';
import 'dashboard_providers.dart';
import 'week_progress_chart.dart';

/// Aba inicial do aplicativo, com o resumo do progresso do usuário.
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => ref.invalidate(progressSummaryProvider),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(progressSummaryProvider);
    final profile = ref.watch(currentProfileProvider).value;
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(title: const Text('Início')),
      body: SafeArea(
        child: summary.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorState(
                message: errorMessageFor(error),
                onRetry: () {
                  ref.invalidate(currentProfileProvider);
                  ref.invalidate(dailyLogsProvider);
                  ref.invalidate(relapsesProvider);
                },
              ),
            ),
          ),
          data: (summary) => PageContent(
            child: _DashboardContent(
              summary: summary,
              displayName: profile?.displayName ?? '',
              cigarettesPerDay: profile?.cigarettesPerDay ?? 0,
              now: now,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.summary,
    required this.displayName,
    required this.cigarettesPerDay,
    required this.now,
  });

  final ProgressSummary summary;
  final String displayName;
  final int cigarettesPerDay;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_greetingFor(now)}, $displayName',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        _DaysWithoutSmokingCard(summary: summary),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final avoided = _MetricCard(
              label: 'Cigarros evitados',
              value: '${summary.cigarettesAvoided}',
            );
            final savings = _MetricCard(
              label: 'Economia',
              value: formatCurrency(summary.moneySaved),
            );

            if (constraints.maxWidth >= 480) {
              return Row(
                children: [
                  Expanded(child: avoided),
                  const SizedBox(width: 16),
                  Expanded(child: savings),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [avoided, const SizedBox(height: 12), savings],
            );
          },
        ),
        if (summary.relapseCount > 0) ...[
          const SizedBox(height: 16),
          Text(
            summary.relapseCount == 1
                ? '1 recaída registrada'
                : '${summary.relapseCount} recaídas registradas',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Últimos 7 dias', style: theme.textTheme.titleMedium),
                const SizedBox(height: 16),
                WeekProgressChart(
                  days: summary.lastSevenDays,
                  cigarettesPerDay: cigarettesPerDay,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Dias sem registro contam como dias sem cigarros.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _greetingFor(DateTime now) {
    if (now.hour >= 5 && now.hour < 12) {
      return 'Bom dia';
    }
    if (now.hour >= 12 && now.hour < 18) {
      return 'Boa tarde';
    }
    return 'Boa noite';
  }
}

class _DaysWithoutSmokingCard extends StatelessWidget {
  const _DaysWithoutSmokingCard({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final days = summary.daysWithoutSmoking;
    final label = days == 0
        ? 'Hoje é um novo começo'
        : days == 1
        ? '1 dia de recomeço'
        : '$days dias de recomeço';

    return Card(
      color: colors.primary,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (days > 0) ...[
              Text(
                '$days',
                style: theme.textTheme.displayLarge?.copyWith(
                  color: colors.onPrimary,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Desde '
              '${MaterialLocalizations.of(context).formatCompactDate(summary.countingSince)}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
