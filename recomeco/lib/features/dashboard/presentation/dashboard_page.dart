import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/currency_format.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../consumption/presentation/daily_log_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../relapses/presentation/relapse_providers.dart';
import '../domain/progress_summary.dart';
import 'dashboard_providers.dart';

/// Aba inicial do aplicativo, com o resumo do progresso do usuário.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(progressSummaryProvider);
    final profile = ref.watch(currentProfileProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Início')),
      body: SafeArea(
        child: summary.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _DashboardError(
            message: errorMessageFor(error),
            onRetry: () {
              ref.invalidate(currentProfileProvider);
              ref.invalidate(dailyLogsProvider);
              ref.invalidate(relapsesProvider);
            },
          ),
          data: (summary) => _DashboardContent(
            summary: summary,
            displayName: profile?.displayName ?? '',
            cigarettesPerDay: profile?.cigarettesPerDay ?? 0,
          ),
        ),
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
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
  });

  final ProgressSummary summary;
  final String displayName;
  final int cigarettesPerDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Olá, $displayName!', style: theme.textTheme.headlineSmall),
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
                    children: [avoided, const SizedBox(height: 12), savings],
                  );
                },
              ),
              if (summary.relapseCount > 0) ...[
                const SizedBox(height: 16),
                _RelapseCountCard(count: summary.relapseCount),
              ],
              const SizedBox(height: 24),
              Text('Últimos 7 dias', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      for (
                        var index = 0;
                        index < summary.lastSevenDays.length;
                        index++
                      ) ...[
                        if (index > 0) const SizedBox(height: 12),
                        _DayProgressRow(
                          day: summary.lastSevenDays[index],
                          cigarettesPerDay: cigarettesPerDay,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Dias sem registro contam como dias sem cigarros.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    final label = days == 1 ? '1 dia sem fumar' : '$days dias sem fumar';

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              '$days',
              style: theme.textTheme.displayLarge?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Contando desde '
              '${MaterialLocalizations.of(context).formatCompactDate(summary.countingSince)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onPrimaryContainer,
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RelapseCountCard extends StatelessWidget {
  const _RelapseCountCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count == 1
        ? '1 recaída registrada'
        : '$count recaídas registradas';

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(label),
      ),
    );
  }
}

class _DayProgressRow extends StatelessWidget {
  const _DayProgressRow({required this.day, required this.cigarettesPerDay});

  final DayProgress day;
  final int cigarettesPerDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cigarettes = day.cigarettes;
    final ratio = cigarettes == null || cigarettesPerDay <= 0
        ? 0.0
        : (cigarettes / cigarettesPerDay).clamp(0.0, 1.0).toDouble();

    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(
            MaterialLocalizations.of(context).formatCompactDate(day.date),
            style: theme.textTheme.bodySmall,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 48,
          child: Text(
            cigarettes?.toString() ?? '—',
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
