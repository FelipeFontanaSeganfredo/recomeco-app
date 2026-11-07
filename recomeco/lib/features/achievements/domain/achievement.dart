/// Categoria de uma conquista, usada para agrupar e medir o progresso.
enum AchievementCategory {
  time,
  money,
  avoided,
  consistency,
  support,
  comeback,
}

/// Nível de raridade de uma conquista.
enum AchievementTier { bronze, silver, gold, legendary, special }

/// Símbolo desenhado na tela para representar a conquista.
enum AchievementSymbol {
  sunrise,
  breeze,
  sun,
  sparkle,
  moon,
  leaf,
  cloud,
  orbit,
  coin,
  pizza,
  ticket,
  headphones,
  beach,
  phone,
  suitcase,
  passport,
  smokeFree,
  mountain,
  book,
  calendar,
  shield,
  chat,
  phoenix,
}

/// Valores atuais usados para calcular o progresso das conquistas.
class AchievementInputs {
  const AchievementInputs({
    this.daysWithoutSmoking = 0,
    this.cigarettesAvoided = 0,
    this.moneySaved = 0,
    this.relapseCount = 0,
    this.loggedDays = 0,
    this.conversationCount = 0,
  });

  final int daysWithoutSmoking;
  final int cigarettesAvoided;
  final double moneySaved;
  final int relapseCount;
  final int loggedDays;
  final int conversationCount;
}

/// Definição de uma conquista do catálogo.
class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.tier,
    required this.symbol,
    required this.target,
    required this.unit,
  });

  final String id;
  final String name;
  final String description;
  final AchievementCategory category;
  final AchievementTier tier;
  final AchievementSymbol symbol;
  final int target;
  final String unit;
}

/// Progresso de uma conquista em relação aos dados atuais do usuário.
class AchievementProgress {
  const AchievementProgress({
    required this.achievement,
    required int current,
    this.unlockedAt,
    this.unlocked = false,
  }) : _current = current; // ignore: prefer_initializing_formals

  final Achievement achievement;
  final DateTime? unlockedAt;

  /// Indica que existe um registro de desbloqueio, mesmo que o servidor ainda
  /// não tenha confirmado a data.
  final bool unlocked;

  final int _current;

  /// Valor atual, limitado entre zero e o alvo da conquista.
  int get current {
    if (_current < 0) {
      return 0;
    }
    return _current > achievement.target ? achievement.target : _current;
  }

  bool get isUnlocked => unlocked || unlockedAt != null;

  /// Fração do alvo já alcançada, de 0 a 1.
  double get fraction {
    if (achievement.target <= 0) {
      return 1;
    }
    final value = current / achievement.target;
    if (value < 0) {
      return 0;
    }
    return value > 1 ? 1 : value;
  }
}
