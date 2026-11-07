import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../domain/daily_log.dart';
import 'daily_log_providers.dart';

/// Aba de registros de consumo.
class ConsumptionPage extends ConsumerWidget {
  const ConsumptionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(dailyLogsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Registros')),
      body: SafeArea(
        child: logs.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessageFor(error), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => ref.invalidate(dailyLogsProvider),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          ),
          data: (logs) {
            if (logs.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhum registro ainda. Toque em Registrar para começar.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                return ListTile(
                  title: Text(
                    MaterialLocalizations.of(context)
                        .formatCompactDate(DailyLog.dateFromKey(log.date)),
                  ),
                  subtitle: Text(_subtitleFor(log)),
                  onTap: () =>
                      context.push(AppRoutes.consumptionEdit(log.date)),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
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
