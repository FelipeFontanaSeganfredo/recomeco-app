import 'chat_message.dart';

/// Contrato de geração de respostas e resumos do assistente.
abstract class AssistantGateway {
  Future<String> generateReply({
    required String systemInstruction,
    required List<ChatMessage> messages,
  });

  Future<String> generateSummary({
    required String previousSummary,
    required List<ChatMessage> messages,
  });
}
