import '../../../core/errors/app_failure.dart';
import 'assistant_gateway.dart';
import 'assistant_instructions.dart';
import 'chat_message.dart';
import 'conversation_repository.dart';

/// Falha ao enviar uma mensagem depois que ela já foi gravada.
class AssistantSendFailure extends AppFailure {
  const AssistantSendFailure(
    super.message, {
    required this.conversationId,
    required this.cause,
  });

  /// Conversa na qual a mensagem do usuário já foi gravada.
  final String conversationId;

  /// Erro original que impediu a resposta do assistente.
  final Object cause;
}

/// Orquestra o envio de mensagens e a geração de respostas e resumos.
class AssistantService {
  AssistantService({
    required this.conversationRepository,
    required this.assistantGateway,
  });

  /// Quantidade de mensagens recentes enviadas ao modelo.
  static const int recentMessagesLimit = 12;

  /// Intervalo, em mensagens, entre a geração de resumos.
  static const int summaryInterval = 10;

  /// Tamanho máximo de uma mensagem do usuário.
  static const int maxMessageLength = 2000;

  /// Tamanho máximo do título gerado para uma conversa.
  static const int maxTitleLength = 60;

  final ConversationRepository conversationRepository;
  final AssistantGateway assistantGateway;

  /// Gera um título curto a partir da primeira mensagem.
  String titleFromMessage(String text) {
    final singleLine = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (singleLine.length <= maxTitleLength) {
      return singleLine;
    }

    final cut = singleLine.substring(0, maxTitleLength - 1).trimRight();
    return '$cut…';
  }

  /// Remove mensagens do início até a primeira mensagem do usuário.
  List<ChatMessage> messagesForModel(List<ChatMessage> messages) {
    final firstUser = messages.indexWhere(
      (message) => message.role == ChatRole.user,
    );
    if (firstUser < 0) {
      return const <ChatMessage>[];
    }
    return messages.sublist(firstUser);
  }

  /// Indica se a conversa chegou a um intervalo de geração de resumo.
  ///
  /// A verificação ocorre depois de cada resposta. Uma resposta que falha
  /// deixa duas mensagens do usuário seguidas e torna o total ímpar, então o
  /// total seguinte ao múltiplo também conta para o resumo não parar de vez.
  bool shouldSummarize(int messageCount) {
    return messageCount >= summaryInterval &&
        messageCount % summaryInterval <= 1;
  }

  /// Grava a mensagem do usuário e gera a resposta do assistente.
  Future<String> sendMessage({
    required String uid,
    String? conversationId,
    required String text,
    required AssistantContext context,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      throw const AppFailure('Escreva uma mensagem antes de enviar.');
    }
    if (trimmedText.length > maxMessageLength) {
      throw const AppFailure(
        'A mensagem pode ter no máximo $maxMessageLength caracteres.',
      );
    }

    final activeConversationId =
        conversationId ??
        await conversationRepository.createConversation(
          uid,
          title: titleFromMessage(trimmedText),
        );

    await conversationRepository.addMessage(
      uid,
      activeConversationId,
      role: ChatRole.user,
      text: trimmedText,
    );

    try {
      await generateReplyFor(
        uid: uid,
        conversationId: activeConversationId,
        context: context,
      );
    } catch (error) {
      final message = error is AppFailure
          ? error.message
          : 'Não foi possível falar com o assistente. Verifique sua internet '
                'e tente novamente.';
      throw AssistantSendFailure(
        message,
        conversationId: activeConversationId,
        cause: error,
      );
    }

    return activeConversationId;
  }

  /// Gera e grava a resposta do assistente para a conversa.
  Future<void> generateReplyFor({
    required String uid,
    required String conversationId,
    required AssistantContext context,
  }) async {
    final conversation = await conversationRepository.fetchConversation(
      uid,
      conversationId,
    );
    if (conversation == null) {
      throw const AppFailure('Não foi possível encontrar a conversa.');
    }

    final messages = await conversationRepository.fetchRecentMessages(
      uid,
      conversationId,
      limit: recentMessagesLimit,
    );

    final reply = await assistantGateway.generateReply(
      systemInstruction: buildSystemInstruction(
        context: context,
        summary: conversation.summary,
      ),
      messages: messagesForModel(messages),
    );

    await conversationRepository.addMessage(
      uid,
      conversationId,
      role: ChatRole.model,
      text: reply,
    );

    final updatedConversation = await conversationRepository.fetchConversation(
      uid,
      conversationId,
    );
    if (updatedConversation == null ||
        !shouldSummarize(updatedConversation.messageCount)) {
      return;
    }

    try {
      final recentMessages = await conversationRepository.fetchRecentMessages(
        uid,
        conversationId,
        limit: recentMessagesLimit,
      );
      final summary = await assistantGateway.generateSummary(
        previousSummary: updatedConversation.summary,
        messages: recentMessages,
      );
      await conversationRepository.updateSummary(uid, conversationId, summary);
    } catch (_) {
      // Uma falha no resumo não pode desfazer o envio da resposta.
    }
  }
}
