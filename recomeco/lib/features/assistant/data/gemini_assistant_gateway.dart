import 'package:firebase_ai/firebase_ai.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/assistant_gateway.dart';
import '../domain/chat_message.dart';

/// Implementação de [AssistantGateway] baseada no Firebase AI Logic (Gemini).
class GeminiAssistantGateway implements AssistantGateway {
  const GeminiAssistantGateway();

  /// Nome do modelo usado pelo assistente.
  static const String modelName = 'gemini-3.5-flash-lite';

  static const _replyMaxOutputTokens = 1024;
  static const _summaryMaxOutputTokens = 512;
  static const _summaryMaxCharacters = 4000;

  static const _quotaMessage =
      'O assistente atingiu o limite de uso no momento. Tente novamente mais '
      'tarde.';
  static const _blockedMessage =
      'Não consegui responder a isso. Tente escrever de outra forma.';
  static const _genericMessage =
      'Não foi possível falar com o assistente. Verifique sua internet e tente '
      'novamente.';

  @override
  Future<String> generateReply({
    required String systemInstruction,
    required List<ChatMessage> messages,
  }) {
    return _generate(
      systemInstruction: systemInstruction,
      messages: messages,
      maxOutputTokens: _replyMaxOutputTokens,
    );
  }

  @override
  Future<String> generateSummary({
    required String previousSummary,
    required List<ChatMessage> messages,
  }) {
    return _generate(
      systemInstruction: _summaryInstruction(previousSummary),
      messages: messages,
      maxOutputTokens: _summaryMaxOutputTokens,
      maxCharacters: _summaryMaxCharacters,
    );
  }

  Future<String> _generate({
    required String systemInstruction,
    required List<ChatMessage> messages,
    required int maxOutputTokens,
    int? maxCharacters,
  }) async {
    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: modelName,
        systemInstruction: Content.system(systemInstruction),
        generationConfig: GenerationConfig(maxOutputTokens: maxOutputTokens),
      );

      final response = await model.generateContent([
        for (final message in messages)
          message.role == ChatRole.user
              ? Content('user', [TextPart(message.text)])
              : Content('model', [TextPart(message.text)]),
      ]);

      String? text;
      try {
        text = response.text;
      } on FirebaseAIException {
        throw const AppFailure(_blockedMessage);
      }

      final trimmed = text?.trim();
      if (trimmed == null || trimmed.isEmpty) {
        throw const AppFailure(_blockedMessage);
      }

      if (maxCharacters != null && trimmed.length > maxCharacters) {
        return trimmed.substring(0, maxCharacters).trimRight();
      }
      return trimmed;
    } on AppFailure {
      rethrow;
    } on QuotaExceeded {
      throw const AppFailure(_quotaMessage);
    } catch (_) {
      throw const AppFailure(_genericMessage);
    }
  }

  String _summaryInstruction(String previousSummary) {
    final previous = previousSummary.trim();
    return [
      'Você resume conversas do assistente do Recomeço, que apoia pessoas que '
          'estão parando de fumar.',
      '',
      'Produza um resumo factual em português do Brasil, com no máximo 150 '
          'palavras, combinando o resumo anterior e as mensagens fornecidas.',
      'Mantenha os gatilhos, as dificuldades e o que já ajudou a pessoa.',
      'Não invente informações.',
      if (previous.isNotEmpty) ...['', 'Resumo anterior:', previous],
    ].join('\n');
  }
}
