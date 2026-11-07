class Relapse {
  const Relapse({
    required this.id,
    required this.occurredAt,
    required this.cigarettesSmoked,
    this.trigger,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final DateTime occurredAt;
  final int cigarettesSmoked;
  final String? trigger;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Relapse copyWith({
    String? id,
    DateTime? occurredAt,
    int? cigarettesSmoked,
    String? trigger,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Relapse(
      id: id ?? this.id,
      occurredAt: occurredAt ?? this.occurredAt,
      cigarettesSmoked: cigarettesSmoked ?? this.cigarettesSmoked,
      trigger: trigger ?? this.trigger,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Relapse &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            occurredAt == other.occurredAt &&
            cigarettesSmoked == other.cigarettesSmoked &&
            trigger == other.trigger &&
            note == other.note &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      occurredAt,
      cigarettesSmoked,
      trigger,
      note,
      createdAt,
      updatedAt,
    );
  }
}
