/// Consumo registrado em um dia do progresso.
class DayProgress {
  const DayProgress({required this.date, required this.cigarettes});

  /// Dia considerado, à meia-noite local.
  final DateTime date;

  /// Cigarros fumados no dia, ou `null` quando o dia não tem registro nem
  /// recaída.
  final int? cigarettes;
}

/// Resumo calculado a partir do perfil, dos registros diários e das recaídas.
class ProgressSummary {
  const ProgressSummary({
    required this.daysWithoutSmoking,
    required this.countingSince,
    required this.cigarettesAvoided,
    required this.moneySaved,
    required this.relapseCount,
    required this.lastSevenDays,
  });

  /// Dias consecutivos sem fumar desde [countingSince].
  final int daysWithoutSmoking;

  /// Data a partir da qual a contagem atual começou.
  final DateTime countingSince;

  /// Cigarros que deixaram de ser fumados desde a data de parada.
  final int cigarettesAvoided;

  /// Dinheiro economizado pelos cigarros evitados.
  final double moneySaved;

  /// Recaídas registradas a partir da data de parada.
  final int relapseCount;

  /// Consumo dos últimos sete dias, do mais antigo para o mais recente.
  final List<DayProgress> lastSevenDays;
}
