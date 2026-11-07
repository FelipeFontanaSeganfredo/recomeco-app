import '../../consumption/domain/daily_log.dart';
import 'relapse.dart';

/// Decide se vale sugerir o registro de uma recaída para um dia com consumo.
bool shouldSuggestRelapse({
  required String logDate,
  required int cigarettesSmoked,
  required DateTime? quitDate,
  required Iterable<Relapse> relapses,
}) {
  if (cigarettesSmoked <= 0 || quitDate == null) {
    return false;
  }

  final date = DailyLog.dateFromKey(logDate);
  final quit = DateTime(quitDate.year, quitDate.month, quitDate.day);
  if (!date.isAfter(quit)) {
    return false;
  }

  final alreadyRegistered = relapses.any((relapse) {
    final occurredAt = relapse.occurredAt;
    return occurredAt.year == date.year &&
        occurredAt.month == date.month &&
        occurredAt.day == date.day;
  });
  return !alreadyRegistered;
}
