import 'package:flutter/material.dart';

import '../../../core/widgets/page_content.dart';
import 'appearance_selector.dart';

/// Tela de configurações do aplicativo.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: SafeArea(
        child: PageContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Aparência', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Escolha como o Recomeço aparece neste aparelho.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              const AppearanceSelector(),
            ],
          ),
        ),
      ),
    );
  }
}
