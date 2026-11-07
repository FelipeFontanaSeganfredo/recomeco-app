import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/relapse.dart';
import 'relapse_providers.dart';

/// Aba com a lista de recaídas registradas.
class RelapsesTab extends ConsumerWidget {
  const RelapsesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relapses = ref.watch(relapsesProvider);

    return Scaffold(
      body: SafeArea(
        child: relapses.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorState(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(relapsesProvider),
              ),
            ),
          ),
          data: (relapses) {
            if (relapses.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: EmptyState(
                  icon: Icons.spa_outlined,
                  message: 'Nenhuma recaída registrada.',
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
                  itemCount: relapses.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final relapse = relapses[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.secondaryContainer,
                        child: Text(
                          '${relapse.cigarettesSmoked}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      title: Text(
                        MaterialLocalizations.of(context)
                            .formatCompactDate(relapse.occurredAt),
                      ),
                      subtitle: Text(_subtitleFor(relapse)),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: colors.onSurfaceVariant,
                      ),
                      onTap: () =>
                          context.push(AppRoutes.relapseEdit(relapse.id)),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'relapsesFab',
        onPressed: () => context.push(AppRoutes.relapseNew),
        icon: const Icon(Icons.add),
        label: const Text('Registrar recaída'),
      ),
    );
  }

  String _subtitleFor(Relapse relapse) {
    final parts = <String>[
      relapse.cigarettesSmoked == 1
          ? '1 cigarro'
          : '${relapse.cigarettesSmoked} cigarros',
    ];

    final trigger = relapse.trigger;
    if (trigger != null && trigger.isNotEmpty) {
      parts.add('Gatilho: $trigger');
    }

    final note = relapse.note;
    if (note != null && note.isNotEmpty) {
      parts.add(note);
    }

    return parts.join(' · ');
  }
}
