class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.summary,
    required this.messageCount,
    this.createdAt,
    this.lastMessageAt,
  });

  final String id;
  final String title;
  final String summary;
  final int messageCount;
  final DateTime? createdAt;
  final DateTime? lastMessageAt;

  Conversation copyWith({
    String? id,
    String? title,
    String? summary,
    int? messageCount,
    DateTime? createdAt,
    DateTime? lastMessageAt,
  }) {
    return Conversation(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      messageCount: messageCount ?? this.messageCount,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Conversation &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            title == other.title &&
            summary == other.summary &&
            messageCount == other.messageCount &&
            createdAt == other.createdAt &&
            lastMessageAt == other.lastMessageAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      summary,
      messageCount,
      createdAt,
      lastMessageAt,
    );
  }
}
