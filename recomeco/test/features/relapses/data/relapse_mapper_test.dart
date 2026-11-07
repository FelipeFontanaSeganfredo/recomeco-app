import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/relapses/data/relapse_mapper.dart';
import 'package:recomeco/features/relapses/domain/relapse.dart';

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
  final occurredAt = DateTime(2026, 2, 10, 21);
  final createdAt = DateTime(2026, 2, 10, 21, 5);
  final updatedAt = DateTime(2026, 2, 10, 21, 10);

  final relapse = Relapse(
    id: 'relapse-1',
    occurredAt: occurredAt,
    cigarettesSmoked: 2,
  );

  group('RelapseMapper.fromFirestore', () {
    test('reads every field', () {
      final data = <String, dynamic>{
        'occurredAt': Timestamp.fromDate(occurredAt),
        'cigarettesSmoked': 2,
        'trigger': 'Estresse',
        'note': 'Depois do trabalho.',
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

      expect(
        RelapseMapper.fromFirestore('relapse-1', data),
        relapse.copyWith(
          trigger: 'Estresse',
          note: 'Depois do trabalho.',
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );
    });

    test('reads a document with only the required fields', () {
      final data = <String, dynamic>{
        'occurredAt': Timestamp.fromDate(occurredAt),
        'cigarettesSmoked': 2,
      };

      expect(RelapseMapper.fromFirestore('relapse-1', data), relapse);
    });

    test('returns null for pending timestamps', () {
      final data = <String, dynamic>{
        'occurredAt': Timestamp.fromDate(occurredAt),
        'cigarettesSmoked': 2,
        'createdAt': null,
        'updatedAt': null,
      };

      final result = RelapseMapper.fromFirestore('relapse-1', data);

      expect(result.createdAt, isNull);
      expect(result.updatedAt, isNull);
    });

    test('throws FormatException when occurredAt is missing', () {
      expect(
        () => RelapseMapper.fromFirestore('relapse-1', {'cigarettesSmoked': 2}),
        _throwsFormatExceptionFor('occurredAt'),
      );
    });

    test('throws FormatException when cigarettesSmoked is missing', () {
      expect(
        () => RelapseMapper.fromFirestore('relapse-1', {
          'occurredAt': Timestamp.fromDate(occurredAt),
        }),
        _throwsFormatExceptionFor('cigarettesSmoked'),
      );
    });
  });

  group('RelapseMapper.toFirestore', () {
    test('writes every field except the identifier and server timestamps', () {
      final data = RelapseMapper.toFirestore(
        relapse.copyWith(
          trigger: 'Estresse',
          note: 'Depois do trabalho.',
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );

      expect(data, <String, dynamic>{
        'occurredAt': Timestamp.fromDate(occurredAt),
        'cigarettesSmoked': 2,
        'trigger': 'Estresse',
        'note': 'Depois do trabalho.',
      });
    });

    test('omits id, server timestamps and null fields', () {
      final data = RelapseMapper.toFirestore(relapse);

      expect(data.keys, unorderedEquals(['occurredAt', 'cigarettesSmoked']));
    });

    test('round-trips all fields', () {
      final model = relapse.copyWith(
        trigger: 'Estresse',
        note: 'Depois do trabalho.',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final restored = RelapseMapper.fromFirestore(model.id, {
        ...RelapseMapper.toFirestore(model),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      });

      expect(restored, model);
    });
  });
}
