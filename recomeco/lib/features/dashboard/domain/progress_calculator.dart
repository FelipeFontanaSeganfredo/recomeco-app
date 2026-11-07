import '../../consumption/domain/daily_log.dart';
import '../../relapses/domain/relapse.dart';
import 'progress_summary.dart';

/// Calcula o resumo de progresso a partir dos dados do usuário.
///
/// Todas as contas usam apenas a data, ignorando as horas, e comparam as datas
/// em UTC para não sofrer com horário de verão.
ProgressSummary calculateProgress({
  required DateTime quitDate,
  required int cigarettesPerDay,
  required int cigarettesPerPack,
  required double pricePerPack,
  required Iterable<DailyLog> logs,
  required Iterable<Relapse> relapses,
  required DateTime now,
}) {
  final today = _dateOnly(now);
  final quit = _dateOnly(quitDate);
  final relapseList = relapses.toList();

  final relapsesByDay = <DateTime, int>{};
  for (final relapse in relapseList) {
    final date = _dateOnly(relapse.occurredAt);
    relapsesByDay[date] = (relapsesByDay[date] ?? 0) + relapse.cigarettesSmoked;
  }

  final consumptionByDay = <DateTime, int>{};
  for (final log in logs) {
    final date = _dateOnly(DailyLog.dateFromKey(log.date));
    final current = consumptionByDay.putIfAbsent(date, () => 0);
    if (log.cigarettesSmoked > current) {
      consumptionByDay[date] = log.cigarettesSmoked;
    }
  }
  for (final entry in relapsesByDay.entries) {
    final current = consumptionByDay.putIfAbsent(entry.key, () => 0);
    if (entry.value > current) {
      consumptionByDay[entry.key] = entry.value;
    }
  }

  var countingSince = quit;
  for (final date in relapsesByDay.keys) {
    if (date.isAfter(today)) {
      continue;
    }
    if (date.isAfter(countingSince)) {
      countingSince = date;
    }
  }

  final daysWithoutSmoking = _daysBetween(countingSince, today);

  final daysElapsed = _daysBetween(quit, today);
  final expected = daysElapsed * cigarettesPerDay;
  var smoked = 0;
  for (final entry in consumptionByDay.entries) {
    if (entry.key.isBefore(quit) || !entry.key.isBefore(today)) {
      continue;
    }
    smoked += entry.value;
  }

  final avoided = expected - smoked;
  final cigarettesAvoided = avoided < 0 ? 0 : avoided;
  final moneySaved = cigarettesPerPack <= 0
      ? 0.0
      : cigarettesAvoided / cigarettesPerPack * pricePerPack;

  final relapseCount = relapseList
      .where((relapse) => !_dateOnly(relapse.occurredAt).isBefore(quit))
      .length;

  final lastSevenDays = <DayProgress>[];
  for (var offset = 6; offset >= 0; offset--) {
    final date = today.subtract(Duration(days: offset));
    if (date.isBefore(quit)) {
      continue;
    }
    lastSevenDays.add(
      DayProgress(
        date: DateTime(date.year, date.month, date.day),
        cigarettes: consumptionByDay[date],
      ),
    );
  }

  return ProgressSummary(
    daysWithoutSmoking: daysWithoutSmoking,
    countingSince: DateTime(
      countingSince.year,
      countingSince.month,
      countingSince.day,
    ),
    cigarettesAvoided: cigarettesAvoided,
    moneySaved: moneySaved,
    relapseCount: relapseCount,
    lastSevenDays: lastSevenDays,
  );
}

DateTime _dateOnly(DateTime value) {
  return DateTime.utc(value.year, value.month, value.day);
}

int _daysBetween(DateTime start, DateTime end) {
  final difference = end.difference(start).inDays;
  return difference < 0 ? 0 : difference;
}
