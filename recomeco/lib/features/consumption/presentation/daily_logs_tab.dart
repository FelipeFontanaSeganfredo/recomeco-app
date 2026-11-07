import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/daily_log.dart';
import 'daily_log_providers.dart';

/// Aba com a lista de registros diários de consumo.
class DailyLogsTab extends ConsumerWidget {
  const DailyLogsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(dailyLogsProvider);

    return Scaffold(
      body: SafeArea(
        child: logs.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorState(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(dailyLogsProvider),
              ),
            ),
          ),
          data: (logs) {
            if (logs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: EmptyState(
                  icon: Icons.edit_note,
                  message:
                      'Nenhum registro ainda. Toque em Registrar para começar.',
                ),
              );
            }

            final theme = Theme.of(context);
            final colors = theme.colorScheme;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: logs.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.secondaryContainer,
                        child: Text(
                          '${log.cigarettesSmoked}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      title: Text(
                        MaterialLocalizations.of(context)
                            .formatCompactDate(DailyLog.dateFromKey(log.date)),
                      ),
                      subtitle: Text(_subtitleFor(log)),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: colors.onSurfaceVariant,
                      ),
                      onTap: () =>
                          context.push(AppRoutes.consumptionEdit(log.date)),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dailyLogsFab',
        onPressed: () => context.push(AppRoutes.consumptionNew),
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
    );
  }

  String _subtitleFor(DailyLog log) {
    final parts = <String>[
      log.cigarettesSmoked == 1
          ? '1 cigarro'
          : '${log.cigarettesSmoked} cigarros',
    ];

    final craving = log.cravingLevel;
    if (craving != null) {
      parts.add('Vontade: $craving/5');
    }

    final note = log.note;
    if (note != null && note.isNotEmpty) {
      parts.add(note);
    }

    return parts.join(' · ');
  }
}
