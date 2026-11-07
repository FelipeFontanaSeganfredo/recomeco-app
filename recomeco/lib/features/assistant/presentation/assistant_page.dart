import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/page_content.dart';
import '../domain/conversation.dart';
import 'assistant_controller.dart';
import 'assistant_notice.dart';
import 'assistant_providers.dart';

/// Aba do assistente, com a lista de conversas.
class AssistantPage extends ConsumerWidget {
  const AssistantPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenAsyncErrors(context, ref, assistantControllerProvider);
    final conversations = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Assistente')),
      body: SafeArea(
        child: conversations.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ErrorState(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(conversationsProvider),
              ),
            ),
          ),
          data: (conversations) {
            final visible = conversations
                .where((conversation) => conversation.messageCount > 0)
                .toList(growable: false);

            if (visible.isEmpty) {
              return const PageContent(
                child: Column(
                  children: [
                    AssistantNotice(),
                    SizedBox(height: 24),
                    EmptyState(
                      icon: Icons.chat_bubble_outline,
                      message:
                          'Quando bater a vontade ou surgir uma dúvida, '
                          'comece uma conversa.',
                    ),
                  ],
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
                  itemCount: visible.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final conversation = visible[index];
                    return ListTile(
                      title: Text(
                        conversation.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        conversation.lastMessageAt == null
                            ? 'Agora'
                            : MaterialLocalizations.of(
                                context,
                              ).formatCompactDate(conversation.lastMessageAt!),
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: colors.onSurfaceVariant,
                      ),
                      onTap: () => context.push(
                        AppRoutes.assistantChat(conversation.id),
                      ),
                      onLongPress: () =>
                          _confirmDelete(context, ref, conversation),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'assistantFab',
        onPressed: () => context.push(AppRoutes.assistantNew),
        icon: const Icon(Icons.add),
        label: const Text('Nova conversa'),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Conversation conversation,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir conversa?'),
          content: const Text(
            'Esta conversa e todas as mensagens serão apagadas.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref
          .read(assistantControllerProvider.notifier)
          .deleteConversation(conversation.id);
    } catch (_) {
      // O erro é exibido por listenAsyncErrors.
    }
  }
}
