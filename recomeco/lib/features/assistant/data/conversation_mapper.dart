import '../../../core/data/firestore_fields.dart';
import '../domain/conversation.dart';

class ConversationMapper {
  const ConversationMapper._();

  static Conversation fromFirestore(String id, Map<String, dynamic> data) {
    return Conversation(
      id: id,
      title: requiredField<String>(data, 'title'),
      summary: requiredField<String>(data, 'summary'),
      messageCount: requiredField<int>(data, 'messageCount'),
      createdAt: optionalTimestamp(data, 'createdAt'),
      lastMessageAt: optionalTimestamp(data, 'lastMessageAt'),
    );
  }

  static Map<String, dynamic> toFirestore(Conversation conversation) {
    return {
      'title': conversation.title,
      'summary': conversation.summary,
      'messageCount': conversation.messageCount,
    };
  }
}
