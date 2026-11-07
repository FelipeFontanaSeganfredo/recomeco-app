class DailyLog {
  const DailyLog({
    required this.date,
    required this.cigarettesSmoked,
    this.cravingLevel,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  final String date;
  final int cigarettesSmoked;
  final int? cravingLevel;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Returns the local date as `yyyy-MM-dd`, matching the document ID.
  static String dateKeyFor(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  /// Returns the local date represented by a `yyyy-MM-dd` key.
  static DateTime dateFromKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  DailyLog copyWith({
    String? date,
    int? cigarettesSmoked,
    int? cravingLevel,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyLog(
      date: date ?? this.date,
      cigarettesSmoked: cigarettesSmoked ?? this.cigarettesSmoked,
      cravingLevel: cravingLevel ?? this.cravingLevel,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DailyLog &&
            runtimeType == other.runtimeType &&
            date == other.date &&
            cigarettesSmoked == other.cigarettesSmoked &&
            cravingLevel == other.cravingLevel &&
            note == other.note &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      date,
      cigarettesSmoked,
      cravingLevel,
      note,
      createdAt,
      updatedAt,
    );
  }
}
