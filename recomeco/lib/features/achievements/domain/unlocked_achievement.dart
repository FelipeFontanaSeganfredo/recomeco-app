class UnlockedAchievement {
  const UnlockedAchievement({required this.id, this.unlockedAt});

  final String id;
  final DateTime? unlockedAt;

  UnlockedAchievement copyWith({String? id, DateTime? unlockedAt}) {
    return UnlockedAchievement(
      id: id ?? this.id,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UnlockedAchievement &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            unlockedAt == other.unlockedAt;
  }

  @override
  int get hashCode => Object.hash(id, unlockedAt);
}
