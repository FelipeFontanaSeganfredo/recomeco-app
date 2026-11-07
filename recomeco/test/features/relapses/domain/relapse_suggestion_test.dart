import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/relapses/domain/relapse.dart';
import 'package:recomeco/features/relapses/domain/relapse_suggestion.dart';

Relapse _relapse(DateTime occurredAt) {
  return Relapse(id: 'recaida-1', occurredAt: occurredAt, cigarettesSmoked: 2);
}

void main() {
  final quitDate = DateTime(2026, 3, 1, 8);

  bool suggest({
    String logDate = '2026-03-05',
    int cigarettesSmoked = 2,
    DateTime? quit,
    List<Relapse> relapses = const [],
  }) {
    return shouldSuggestRelapse(
      logDate: logDate,
      cigarettesSmoked: cigarettesSmoked,
      quitDate: quit,
      relapses: relapses,
    );
  }

  group('shouldSuggestRelapse', () {
    test('does not suggest when there was no consumption', () {
      expect(suggest(cigarettesSmoked: 0, quit: quitDate), isFalse);
    });

    test('does not suggest when the quit date is null', () {
      expect(suggest(quit: null), isFalse);
    });

    test('does not suggest when the log date equals the quit date', () {
      expect(suggest(logDate: '2026-03-01', quit: quitDate), isFalse);
      expect(
        suggest(logDate: '2026-03-01', quit: DateTime(2026, 3, 1, 23, 59)),
        isFalse,
      );
    });

    test('does not suggest when the log date is before the quit date', () {
      expect(suggest(logDate: '2026-02-28', quit: quitDate), isFalse);
    });

    test('suggests when the log date is after the quit date', () {
      expect(suggest(logDate: '2026-03-02', quit: quitDate), isTrue);
      expect(
        suggest(logDate: '2026-03-02', quit: DateTime(2026, 3, 1, 23, 59)),
        isTrue,
      );
    });

    test('does not suggest when a relapse already exists on that date', () {
      expect(
        suggest(
          quit: quitDate,
          relapses: [_relapse(DateTime(2026, 3, 5, 22, 30))],
        ),
        isFalse,
      );
    });

    test('suggests when existing relapses are on other dates', () {
      expect(
        suggest(
          quit: quitDate,
          relapses: [
            _relapse(DateTime(2026, 3, 4)),
            _relapse(DateTime(2026, 3, 6)),
          ],
        ),
        isTrue,
      );
    });
  });
}
