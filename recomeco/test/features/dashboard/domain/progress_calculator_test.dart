import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/features/consumption/domain/daily_log.dart';
import 'package:recomeco/features/dashboard/domain/progress_calculator.dart';
import 'package:recomeco/features/dashboard/domain/progress_summary.dart';
import 'package:recomeco/features/relapses/domain/relapse.dart';

void main() {
  final now = DateTime(2026, 3, 11, 18, 30);
  final quitDate = DateTime(2026, 3, 1);

  DailyLog log(DateTime date, int cigarettes) {
    return DailyLog(
      date: DailyLog.dateKeyFor(date),
      cigarettesSmoked: cigarettes,
    );
  }

  Relapse relapse(DateTime date, int cigarettes, {String id = 'recaida'}) {
    return Relapse(id: id, occurredAt: date, cigarettesSmoked: cigarettes);
  }

  ProgressSummary progress({
    DateTime? quit,
    int cigarettesPerDay = 20,
    int cigarettesPerPack = 20,
    double pricePerPack = 10,
    List<DailyLog> logs = const [],
    List<Relapse> relapses = const [],
    DateTime? at,
  }) {
    return calculateProgress(
      quitDate: quit ?? quitDate,
      cigarettesPerDay: cigarettesPerDay,
      cigarettesPerPack: cigarettesPerPack,
      pricePerPack: pricePerPack,
      logs: logs,
      relapses: relapses,
      now: at ?? now,
    );
  }

  group('exemplo da especificação', () {
    test('sem registros', () {
      final summary = progress();

      expect(summary.daysWithoutSmoking, 10);
      expect(summary.countingSince, DateTime(2026, 3, 1));
      expect(summary.cigarettesAvoided, 200);
      expect(summary.moneySaved, 100.0);
      expect(summary.relapseCount, 0);
    });

    test('registro de 5 cigarros em 05/03', () {
      final summary = progress(logs: [log(DateTime(2026, 3, 5), 5)]);

      expect(summary.daysWithoutSmoking, 10);
      expect(summary.cigarettesAvoided, 195);
      expect(summary.moneySaved, 97.5);
    });

    test('registro de 5 e recaída de 2 em 08/03', () {
      final summary = progress(
        logs: [log(DateTime(2026, 3, 8), 5)],
        relapses: [relapse(DateTime(2026, 3, 8), 2)],
      );

      expect(summary.daysWithoutSmoking, 3);
      expect(summary.countingSince, DateTime(2026, 3, 8));
      expect(summary.cigarettesAvoided, 195);
      expect(summary.moneySaved, 97.5);
      expect(summary.relapseCount, 1);
    });

    test('registro de 30 cigarros hoje', () {
      final summary = progress(logs: [log(DateTime(2026, 3, 11), 30)]);

      expect(summary.daysWithoutSmoking, 10);
      expect(summary.cigarettesAvoided, 200);
      expect(summary.moneySaved, 100.0);
    });

    test('parada hoje', () {
      final summary = progress(quit: DateTime(2026, 3, 11));

      expect(summary.daysWithoutSmoking, 0);
      expect(summary.cigarettesAvoided, 0);
      expect(summary.moneySaved, 0.0);
    });
  });

  test('recaída futura é ignorada em countingSince', () {
    final summary = progress(relapses: [relapse(DateTime(2026, 3, 20), 2)]);

    expect(summary.countingSince, DateTime(2026, 3, 1));
    expect(summary.daysWithoutSmoking, 10);
  });

  test('várias recaídas no mesmo dia são somadas', () {
    final summary = progress(
      relapses: [
        relapse(DateTime(2026, 3, 5), 2, id: 'recaida-1'),
        relapse(DateTime(2026, 3, 5), 3, id: 'recaida-2'),
      ],
    );

    final day = summary.lastSevenDays.firstWhere(
      (item) => item.date == DateTime(2026, 3, 5),
    );
    expect(day.cigarettes, 5);
  });

  test('registro sem recaída não muda os dias sem fumar', () {
    final summary = progress(logs: [log(DateTime(2026, 3, 5), 10)]);

    expect(summary.daysWithoutSmoking, 10);
  });

  test('consumo maior que o esperado resulta em zero evitados', () {
    final summary = progress(
      quit: DateTime(2026, 3, 10),
      logs: [log(DateTime(2026, 3, 10), 30)],
    );

    expect(summary.cigarettesAvoided, 0);
    expect(summary.moneySaved, 0.0);
  });

  test('parada no futuro resulta em zero dias e zero evitados', () {
    final summary = progress(
      quit: DateTime(2026, 3, 20),
      logs: [log(DateTime(2026, 3, 5), 5)],
      relapses: [relapse(DateTime(2026, 3, 6), 2)],
    );

    expect(summary.daysWithoutSmoking, 0);
    expect(summary.cigarettesAvoided, 0);
    expect(summary.moneySaved, 0.0);
    expect(summary.lastSevenDays, isEmpty);
  });

  test('registros anteriores à parada são ignorados', () {
    final summary = progress(
      logs: [log(DateTime(2026, 2, 25), 50)],
      relapses: [relapse(DateTime(2026, 2, 26), 10)],
    );

    expect(summary.cigarettesAvoided, 200);
    expect(summary.moneySaved, 100.0);
  });

  test('relapseCount ignora recaídas anteriores à parada', () {
    final summary = progress(
      relapses: [
        relapse(DateTime(2026, 2, 25), 2, id: 'antiga'),
        relapse(DateTime(2026, 3, 5), 2, id: 'atual'),
      ],
    );

    expect(summary.relapseCount, 1);
  });

  test('lastSevenDays tem sete itens em ordem e distingue null de zero', () {
    final summary = progress(logs: [log(DateTime(2026, 3, 7), 0)]);

    expect(summary.lastSevenDays, hasLength(7));
    expect(summary.lastSevenDays.first.date, DateTime(2026, 3, 5));
    expect(summary.lastSevenDays.last.date, DateTime(2026, 3, 11));

    int? cigarettesOn(int day) {
      return summary.lastSevenDays
          .firstWhere((item) => item.date == DateTime(2026, 3, day))
          .cigarettes;
    }

    expect(cigarettesOn(5), isNull);
    expect(cigarettesOn(6), isNull);
    expect(cigarettesOn(7), 0);
    expect(cigarettesOn(11), isNull);
  });

  test('lastSevenDays tem menos itens quando a parada é recente', () {
    final summary = progress(quit: DateTime(2026, 3, 9));

    expect(summary.lastSevenDays, hasLength(3));
    expect(summary.lastSevenDays.map((item) => item.date), [
      DateTime(2026, 3, 9),
      DateTime(2026, 3, 10),
      DateTime(2026, 3, 11),
    ]);
  });

  test('calcula a virada de mês e de ano', () {
    final summary = progress(
      quit: DateTime(2025, 12, 28),
      at: DateTime(2026, 1, 2, 8),
    );

    expect(summary.daysWithoutSmoking, 5);
    expect(summary.countingSince, DateTime(2025, 12, 28));
    expect(summary.cigarettesAvoided, 100);
    expect(summary.moneySaved, 50.0);
    expect(summary.lastSevenDays, hasLength(6));
    expect(summary.lastSevenDays.first.date, DateTime(2025, 12, 28));
    expect(summary.lastSevenDays.last.date, DateTime(2026, 1, 2));
  });
}
