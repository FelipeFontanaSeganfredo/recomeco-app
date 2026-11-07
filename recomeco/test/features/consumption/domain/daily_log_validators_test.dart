import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/consumption/domain/daily_log_validators.dart';

void main() {
  group('validateCigarettesSmoked', () {
    test('rejects a missing value', () {
      expect(validateCigarettesSmoked(null), isNotNull);
      expect(validateCigarettesSmoked(''), isNotNull);
      expect(validateCigarettesSmoked('   '), isNotNull);
    });

    test('accepts integers from 0 to 200', () {
      expect(validateCigarettesSmoked('0'), isNull);
      expect(validateCigarettesSmoked('5'), isNull);
      expect(validateCigarettesSmoked(' 200 '), isNull);
    });

    test('rejects values outside the range and non-integers', () {
      expect(validateCigarettesSmoked('-1'), isNotNull);
      expect(validateCigarettesSmoked('201'), isNotNull);
      expect(validateCigarettesSmoked('2,5'), isNotNull);
      expect(validateCigarettesSmoked('abc'), isNotNull);
    });
  });

  group('validateLogNote', () {
    test('accepts missing and empty notes', () {
      expect(validateLogNote(null), isNull);
      expect(validateLogNote(''), isNull);
      expect(validateLogNote('   '), isNull);
    });

    test('accepts up to 500 characters', () {
      expect(validateLogNote('a' * 500), isNull);
      expect(validateLogNote(' ${'a' * 500} '), isNull);
    });

    test('rejects more than 500 characters', () {
      expect(validateLogNote('a' * 501), isNotNull);
      expect(validateLogNote(' ${'a' * 501} '), isNotNull);
    });
  });

  group('validateLogDate', () {
    final today = DateTime(2026, 3, 10, 18, 30);

    test('requires a date', () {
      expect(validateLogDate(null, today, const []), isNotNull);
    });

    test('accepts today and past dates', () {
      expect(
        validateLogDate(DateTime(2026, 3, 10, 8), today, const []),
        isNull,
      );
      expect(validateLogDate(DateTime(2026, 3, 9), today, const []), isNull);
      expect(validateLogDate(DateTime(1999, 12, 31), today, const []), isNull);
    });

    test('rejects a future date', () {
      expect(
        validateLogDate(DateTime(2026, 3, 11), today, const []),
        'A data não pode ser posterior a hoje.',
      );
    });

    test('rejects a date that already has a log', () {
      expect(
        validateLogDate(DateTime(2026, 3, 9, 23), today, const ['2026-03-09']),
        'Já existe um registro nesta data. Abra-o na lista para editar.',
      );
    });

    test('compares only the date, ignoring the time', () {
      expect(
        validateLogDate(DateTime(2026, 3, 10, 0, 1), today, const []),
        isNull,
      );
      expect(
        validateLogDate(DateTime(2026, 3, 10, 23, 59), today, const []),
        isNull,
      );
    });
  });
}
