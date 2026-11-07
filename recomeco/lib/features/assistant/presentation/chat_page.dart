import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/assistant_service.dart';
import '../domain/chat_message.dart';
import 'assistant_controller.dart';
import 'assistant_notice.dart';
import 'assistant_providers.dart';
import 'chat_bubble.dart';

/// Tela de conversa com o assistente.
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key, this.conversationId});

  /// Identificador da conversa existente, ou `null` numa conversa nova.
  final String? conversationId;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  static const double _maxWidth = 720;
  static const String _typingText = 'Escrevendo…';

  final TextEditingController _textController = TextEditingController();
  String? _conversationId;

  /// Primeira mensagem de uma conversa nova, mostrada enquanto o id não chega.
  String? _pendingText;

  @override
  void initState() {
    super.initState();
    _conversationId = widget.conversationId;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    listenAsyncErrors(context, ref, assistantControllerProvider);
    final isSending = ref.watch(assistantControllerProvider).isLoading;
    final assistantContext = ref.watch(assistantContextProvider);
    final currentId = _conversationId;
    final messages = currentId == null
        ? const AsyncValue<List<ChatMessage>>.data(<ChatMessage>[])
        : ref.watch(messagesProvider(currentId));
    final canSend =
        _textController.text.trim().isNotEmpty &&
        assistantContext != null &&
        !isSending;

    return Scaffold(
      appBar: AppBar(title: const Text('Assistente')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: _buildMessages(messages, isSending),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          minLines: 1,
                          maxLines: 4,
                          maxLength: AssistantService.maxMessageLength,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Escreva sua mensagem',
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: canSend ? _send : null,
                        icon: const Icon(Icons.send),
                        tooltip: 'Enviar',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages(
    AsyncValue<List<ChatMessage>> messages,
    bool isSending,
  ) {
    final error = messages.error;
    final currentId = _conversationId;
    if (error != null && currentId != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ErrorState(
            message: errorMessageFor(error),
            onRetry: () => ref.invalidate(messagesProvider(currentId)),
          ),
        ),
      );
    }

    final chatMessages = messages.value ?? const <ChatMessage>[];
    final lastMessage = chatMessages.isEmpty ? null : chatMessages.last;
    final canRetry =
        !isSending && lastMessage != null && lastMessage.role == ChatRole.user;

    final items = <Widget>[
      const AssistantNotice(),
      for (final message in chatMessages) ChatBubble(message: message),
      if (_pendingText case final pendingText?)
        ChatBubble(
          message: ChatMessage(
            id: 'pendente',
            role: ChatRole.user,
            text: pendingText,
          ),
        ),
      if (isSending)
        const ChatBubble(
          message: ChatMessage(
            id: 'escrevendo',
            role: ChatRole.model,
            text: _typingText,
          ),
        ),
      if (canRetry) _RetryPrompt(onRetry: _retry),
    ];

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: items[items.length - 1 - index],
        );
      },
    );
  }

  Future<void> _send() async {
    final text = _textController.text;
    if (text.trim().isEmpty) {
      return;
    }

    _textController.clear();
    setState(() {
      _pendingText = _conversationId == null ? text.trim() : null;
    });

    try {
      final conversationId = await ref
          .read(assistantControllerProvider.notifier)
          .send(conversationId: _conversationId, text: text);
      if (!mounted) {
        return;
      }
      setState(() {
        _pendingText = null;
        _conversationId = conversationId ?? _conversationId;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      _textController.text = text;
      setState(() => _pendingText = null);
    }
  }

  Future<void> _retry() async {
    final conversationId = _conversationId;
    if (conversationId == null) {
      return;
    }

    try {
      await ref
          .read(assistantControllerProvider.notifier)
          .retry(conversationId);
      if (!mounted) {
        return;
      }
    } catch (_) {
      // O erro é exibido por listenAsyncErrors.
    }
  }
}

class _RetryPrompt extends StatelessWidget {
  const _RetryPrompt({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O assistente não respondeu.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Tentar novamente')),
        ],
      ),
    );
  }
}
