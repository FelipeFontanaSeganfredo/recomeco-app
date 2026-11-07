import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/data/firestore_fields.dart';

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
  group('requiredField', () {
    test('returns the value when it has the expected type', () {
      expect(requiredField<String>({'name': 'Ana'}, 'name'), 'Ana');
    });

    test('throws FormatException with the field name when it is missing', () {
      expect(
        () => requiredField<String>(<String, dynamic>{}, 'name'),
        _throwsFormatExceptionFor('name'),
      );
    });

    test(
      'throws FormatException with the field name when the type is wrong',
      () {
        expect(
          () => requiredField<int>({'name': 'Ana'}, 'name'),
          _throwsFormatExceptionFor('name'),
        );
      },
    );
  });

  group('optionalField', () {
    test('returns null when the field is missing', () {
      expect(optionalField<int>(<String, dynamic>{}, 'count'), isNull);
    });

    test('returns null when the field is explicitly null', () {
      expect(optionalField<int>({'count': null}, 'count'), isNull);
    });

    test('returns the value when it has the expected type', () {
      expect(optionalField<int>({'count': 3}, 'count'), 3);
    });

    test(
      'throws FormatException with the field name when the type is wrong',
      () {
        expect(
          () => optionalField<int>({'count': 'three'}, 'count'),
          _throwsFormatExceptionFor('count'),
        );
      },
    );
  });

  group('requiredTimestamp', () {
    test('converts a Timestamp to a local DateTime', () {
      final date = DateTime(2026, 3, 5, 10, 30);

      expect(
        requiredTimestamp({'date': Timestamp.fromDate(date)}, 'date'),
        date,
      );
    });

    test('throws FormatException with the field name when it is missing', () {
      expect(
        () => requiredTimestamp(<String, dynamic>{}, 'date'),
        _throwsFormatExceptionFor('date'),
      );
    });
  });

  group('optionalTimestamp', () {
    test('returns null when the field is missing', () {
      expect(optionalTimestamp(<String, dynamic>{}, 'date'), isNull);
    });

    test('returns null when the server timestamp is still pending', () {
      expect(optionalTimestamp({'date': null}, 'date'), isNull);
    });

    test('converts a Timestamp to a local DateTime', () {
      final date = DateTime(2026, 3, 5, 10, 30);

      expect(
        optionalTimestamp({'date': Timestamp.fromDate(date)}, 'date'),
        date,
      );
    });

    test(
      'throws FormatException with the field name when the type is wrong',
      () {
        expect(
          () => optionalTimestamp({'date': '2026-03-05'}, 'date'),
          _throwsFormatExceptionFor('date'),
        );
      },
    );
  });
}
