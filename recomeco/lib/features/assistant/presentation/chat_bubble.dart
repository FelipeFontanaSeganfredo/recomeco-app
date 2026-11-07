import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/chat_message.dart';

/// Bolha com uma mensagem da conversa.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isUser = message.role == ChatRole.user;
    final background = isUser ? colors.primary : colors.surfaceContainerHigh;
    final foreground = isUser ? colors.onPrimary : colors.onSurface;
    final author = isUser ? 'Você' : 'Assistente';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        container: true,
        label: '$author: ${message.text}',
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.min(constraints.maxWidth * 0.8, 560),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: SelectableText(
                      message.text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
