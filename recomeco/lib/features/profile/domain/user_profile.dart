class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.quitDate,
    this.cigarettesPerDay,
    this.cigarettesPerPack,
    this.pricePerPack,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final DateTime? quitDate;
  final int? cigarettesPerDay;
  final int? cigarettesPerPack;
  final double? pricePerPack;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Indica se a configuração inicial do perfil foi concluída.
  bool get isOnboardingComplete {
    return quitDate != null &&
        cigarettesPerDay != null &&
        cigarettesPerPack != null &&
        pricePerPack != null;
  }

  UserProfile copyWith({
    String? uid,
    String? displayName,
    String? email,
    DateTime? quitDate,
    int? cigarettesPerDay,
    int? cigarettesPerPack,
    double? pricePerPack,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      quitDate: quitDate ?? this.quitDate,
      cigarettesPerDay: cigarettesPerDay ?? this.cigarettesPerDay,
      cigarettesPerPack: cigarettesPerPack ?? this.cigarettesPerPack,
      pricePerPack: pricePerPack ?? this.pricePerPack,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserProfile &&
            runtimeType == other.runtimeType &&
            uid == other.uid &&
            displayName == other.displayName &&
            email == other.email &&
            quitDate == other.quitDate &&
            cigarettesPerDay == other.cigarettesPerDay &&
            cigarettesPerPack == other.cigarettesPerPack &&
            pricePerPack == other.pricePerPack &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      uid,
      displayName,
      email,
      quitDate,
      cigarettesPerDay,
      cigarettesPerPack,
      pricePerPack,
      createdAt,
      updatedAt,
    );
  }
}
