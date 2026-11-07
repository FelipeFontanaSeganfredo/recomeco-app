import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/relapses/domain/relapse_validators.dart';

void main() {
  group('validateRelapseCigarettes', () {
    test('rejects a missing value', () {
      expect(validateRelapseCigarettes(null), isNotNull);
      expect(validateRelapseCigarettes(''), isNotNull);
      expect(validateRelapseCigarettes('   '), isNotNull);
    });

    test('accepts integers from 1 to 200', () {
      expect(validateRelapseCigarettes('1'), isNull);
      expect(validateRelapseCigarettes('5'), isNull);
      expect(validateRelapseCigarettes(' 200 '), isNull);
    });

    test('rejects zero, values outside the range and non-integers', () {
      expect(validateRelapseCigarettes('0'), isNotNull);
      expect(validateRelapseCigarettes('-1'), isNotNull);
      expect(validateRelapseCigarettes('201'), isNotNull);
      expect(validateRelapseCigarettes('2,5'), isNotNull);
      expect(validateRelapseCigarettes('abc'), isNotNull);
    });
  });

  group('validateRelapseTrigger', () {
    test('accepts missing and empty values', () {
      expect(validateRelapseTrigger(null), isNull);
      expect(validateRelapseTrigger(''), isNull);
      expect(validateRelapseTrigger('   '), isNull);
    });

    test('accepts up to 100 characters', () {
      expect(validateRelapseTrigger('a' * 100), isNull);
      expect(validateRelapseTrigger(' ${'a' * 100} '), isNull);
    });

    test('rejects more than 100 characters', () {
      expect(validateRelapseTrigger('a' * 101), isNotNull);
      expect(validateRelapseTrigger(' ${'a' * 101} '), isNotNull);
    });
  });

  group('validateRelapseNote', () {
    test('accepts missing and empty values', () {
      expect(validateRelapseNote(null), isNull);
      expect(validateRelapseNote(''), isNull);
      expect(validateRelapseNote('   '), isNull);
    });

    test('accepts up to 500 characters', () {
      expect(validateRelapseNote('a' * 500), isNull);
      expect(validateRelapseNote(' ${'a' * 500} '), isNull);
    });

    test('rejects more than 500 characters', () {
      expect(validateRelapseNote('a' * 501), isNotNull);
      expect(validateRelapseNote(' ${'a' * 501} '), isNotNull);
    });
  });

  group('validateRelapseDate', () {
    final today = DateTime(2026, 3, 10, 18, 30);
    final quitDate = DateTime(2026, 3, 1, 8);

    test('requires a date', () {
      expect(validateRelapseDate(null, today, quitDate), isNotNull);
    });

    test('accepts dates between the quit date and today', () {
      expect(
        validateRelapseDate(DateTime(2026, 3, 10, 8), today, quitDate),
        isNull,
      );
      expect(
        validateRelapseDate(DateTime(2026, 3, 5), today, quitDate),
        isNull,
      );
      expect(
        validateRelapseDate(DateTime(2026, 3, 1), today, quitDate),
        isNull,
      );
    });

    test('rejects a future date', () {
      expect(
        validateRelapseDate(DateTime(2026, 3, 11), today, quitDate),
        'A data não pode ser posterior a hoje.',
      );
    });

    test('rejects a date before the quit date', () {
      expect(
        validateRelapseDate(DateTime(2026, 2, 28), today, quitDate),
        'A recaída não pode ser anterior à data em que você parou de fumar.',
      );
    });

    test('accepts any past date when the quit date is null', () {
      expect(validateRelapseDate(DateTime(1999, 12, 31), today, null), isNull);
    });

    test('compares only the date, ignoring the time', () {
      expect(
        validateRelapseDate(DateTime(2026, 3, 10, 0, 1), today, quitDate),
        isNull,
      );
      expect(
        validateRelapseDate(DateTime(2026, 3, 10, 23, 59), today, quitDate),
        isNull,
      );
      expect(
        validateRelapseDate(DateTime(2026, 3, 1, 23, 59), today, quitDate),
        isNull,
      );
    });
  });
}
