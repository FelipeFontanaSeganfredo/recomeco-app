import 'chat_message.dart';
import 'conversation.dart';

/// Contrato de acesso ao histórico de conversas do usuário.
abstract class ConversationRepository {
  Stream<List<Conversation>> watchConversations(String uid);

  Stream<List<ChatMessage>> watchMessages(String uid, String conversationId);

  Future<Conversation?> fetchConversation(String uid, String conversationId);

  Future<List<ChatMessage>> fetchRecentMessages(
    String uid,
    String conversationId, {
    required int limit,
  });

  Future<String> createConversation(String uid, {required String title});

  Future<void> addMessage(
    String uid,
    String conversationId, {
    required ChatRole role,
    required String text,
  });

  Future<void> updateSummary(String uid, String conversationId, String summary);

  Future<void> deleteConversation(String uid, String conversationId);
}
