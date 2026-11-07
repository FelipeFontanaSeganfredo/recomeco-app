import 'package:flutter/material.dart';

/// Aviso fixo sobre o assistente, o tratamento dos dados e os serviços de
/// emergência.
class AssistantNotice extends StatelessWidget {
  const AssistantNotice({super.key});

  /// Texto exibido no aviso.
  static const String text =
      'Sou um assistente de inteligência artificial, não um profissional de '
      'saúde. As conversas são processadas pelo Gemini, do Google, e podem ser '
      'revisadas para melhorar o serviço: não compartilhe dados pessoais nem '
      'informações sensíveis. Uso para maiores de 18 anos.\n\n'
      'Se estiver em crise, ligue para o CVV: 188, 24 horas. Em emergência '
      'médica, ligue para o SAMU: 192.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 20, color: colors.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
