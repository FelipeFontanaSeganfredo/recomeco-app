enum ChatRole { user, model }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.createdAt,
  });

  final String id;
  final ChatRole role;
  final String text;
  final DateTime? createdAt;

  ChatMessage copyWith({
    String? id,
    ChatRole? role,
    String? text,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      role: role ?? this.role,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ChatMessage &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            role == other.role &&
            text == other.text &&
            createdAt == other.createdAt;
  }

  @override
  int get hashCode => Object.hash(id, role, text, createdAt);
}
