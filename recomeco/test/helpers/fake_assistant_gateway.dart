import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/assistant/domain/assistant_gateway.dart';
import 'package:recomeco/features/assistant/domain/chat_message.dart';

/// Argumentos recebidos por [FakeAssistantGateway.generateReply].
typedef AssistantReplyCall = ({
  String systemInstruction,
  List<ChatMessage> messages,
});

/// Argumentos recebidos por [FakeAssistantGateway.generateSummary].
typedef AssistantSummaryCall = ({
  String previousSummary,
  List<ChatMessage> messages,
});

/// Gateway do assistente em memória usado nos testes.
class FakeAssistantGateway implements AssistantGateway {
  FakeAssistantGateway({
    this.reply = 'Resposta do assistente.',
    this.summary = 'Resumo da conversa.',
    this.failure,
    this.summaryFailure,
  });

  /// Resposta devolvida por [generateReply].
  String reply;

  /// Resumo devolvido por [generateSummary].
  String summary;

  /// Falha configurável aplicada a [generateReply].
  AppFailure? failure;

  /// Falha configurável aplicada a [generateSummary].
  AppFailure? summaryFailure;

  /// Chamadas de resposta recebidas, na ordem em que ocorreram.
  final List<AssistantReplyCall> replyCalls = <AssistantReplyCall>[];

  /// Chamadas de resumo recebidas, na ordem em que ocorreram.
  final List<AssistantSummaryCall> summaryCalls = <AssistantSummaryCall>[];

  @override
  Future<String> generateReply({
    required String systemInstruction,
    required List<ChatMessage> messages,
  }) async {
    replyCalls.add((
      systemInstruction: systemInstruction,
      messages: List.unmodifiable(messages),
    ));

    final configuredFailure = failure;
    if (configuredFailure != null) {
      throw configuredFailure;
    }
    return reply;
  }

  @override
  Future<String> generateSummary({
    required String previousSummary,
    required List<ChatMessage> messages,
  }) async {
    summaryCalls.add((
      previousSummary: previousSummary,
      messages: List.unmodifiable(messages),
    ));

    final configuredFailure = summaryFailure;
    if (configuredFailure != null) {
      throw configuredFailure;
    }
    return summary;
  }
}
