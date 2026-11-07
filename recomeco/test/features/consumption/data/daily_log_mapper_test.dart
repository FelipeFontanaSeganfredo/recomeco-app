import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/consumption/data/daily_log_mapper.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';

Matcher _throwsFormatExceptionFor(String field) {
  return throwsA(
    isA<FormatException>().having(
      (error) => error.message,
      'message',
      contains(field),
    ),
  );
}

void main() {
  final createdAt = DateTime(2026, 3, 5, 9);
  final updatedAt = DateTime(2026, 3, 5, 10, 30);

  const log = DailyLog(date: '2026-03-05', cigarettesSmoked: 4);

  group('DailyLogMapper.fromFirestore', () {
    test('reads every field', () {
      final data = <String, dynamic>{
        'date': '2026-03-05',
        'cigarettesSmoked': 4,
        'cravingLevel': 3,
        'note': 'Dia difícil.',
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

      expect(
        DailyLogMapper.fromFirestore('2026-03-05', data),
        log.copyWith(
          cravingLevel: 3,
          note: 'Dia difícil.',
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );
    });

    test('reads a document with only the required fields', () {
      final data = <String, dynamic>{
        'date': '2026-03-05',
        'cigarettesSmoked': 4,
      };

      expect(DailyLogMapper.fromFirestore('2026-03-05', data), log);
    });

    test('returns null for pending timestamps', () {
      final data = <String, dynamic>{
        'date': '2026-03-05',
        'cigarettesSmoked': 4,
        'createdAt': null,
        'updatedAt': null,
      };

      final result = DailyLogMapper.fromFirestore('2026-03-05', data);

      expect(result.createdAt, isNull);
      expect(result.updatedAt, isNull);
    });

    test('throws FormatException when date is missing', () {
      expect(
        () =>
            DailyLogMapper.fromFirestore('2026-03-05', {'cigarettesSmoked': 4}),
        _throwsFormatExceptionFor('date'),
      );
    });

    test('throws FormatException when cigarettesSmoked is missing', () {
      expect(
        () =>
            DailyLogMapper.fromFirestore('2026-03-05', {'date': '2026-03-05'}),
        _throwsFormatExceptionFor('cigarettesSmoked'),
      );
    });
  });

  group('DailyLogMapper.toFirestore', () {
    test('writes every field except server timestamps', () {
      final data = DailyLogMapper.toFirestore(
        log.copyWith(
          cravingLevel: 3,
          note: 'Dia difícil.',
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );

      expect(data, <String, dynamic>{
        'date': '2026-03-05',
        'cigarettesSmoked': 4,
        'cravingLevel': 3,
        'note': 'Dia difícil.',
      });
    });

    test('omits server timestamps and null fields', () {
      final data = DailyLogMapper.toFirestore(log);

      expect(data.keys, unorderedEquals(['date', 'cigarettesSmoked']));
    });

    test('round-trips all fields', () {
      final model = log.copyWith(
        cravingLevel: 3,
        note: 'Dia difícil.',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final restored = DailyLogMapper.fromFirestore(model.date, {
        ...DailyLogMapper.toFirestore(model),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      });

      expect(restored, model);
    });
  });
}
