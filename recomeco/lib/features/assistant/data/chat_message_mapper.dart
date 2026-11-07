import '../../../core/data/firestore_fields.dart';
import '../domain/chat_message.dart';

class ChatMessageMapper {
  const ChatMessageMapper._();

  static ChatMessage fromFirestore(String id, Map<String, dynamic> data) {
    return ChatMessage(
      id: id,
      role: _roleFromFirestore(requiredField<String>(data, 'role')),
      text: requiredField<String>(data, 'text'),
      createdAt: optionalTimestamp(data, 'createdAt'),
    );
  }

  static Map<String, dynamic> toFirestore(ChatMessage message) {
    return {'role': message.role.name, 'text': message.text};
  }

  static ChatRole _roleFromFirestore(String value) {
    switch (value) {
      case 'user':
        return ChatRole.user;
      case 'model':
        return ChatRole.model;
      default:
        throw FormatException(
          'Required field "role" has an invalid value: $value.',
        );
    }
  }
}
