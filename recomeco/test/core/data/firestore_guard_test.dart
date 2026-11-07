import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/data/firestore_guard.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/core/errors/firestore_failure.dart';

FirebaseException _firebaseException() {
  return FirebaseException(plugin: 'firestore', code: 'permission-denied');
}

Stream<int> _failingStream(Object error) async* {
  yield 1;
  yield 2;
  throw error;
}

Future<Object> _errorFrom(Stream<int> stream, List<int> values) {
  final completer = Completer<Object>();
  stream.listen(
    values.add,
    onError: (Object error) {
      if (!completer.isCompleted) {
        completer.complete(error);
      }
    },
  );
  return completer.future;
}

Matcher _isAppFailure(String message) {
  return isA<AppFailure>().having((error) => error.message, 'message', message);
}

void main() {
  group('guardFirestore', () {
    test('returns the value produced by the action', () async {
      final value = await guardFirestore(
        () async => 42,
        invalidDataMessage: 'Dados inválidos.',
      );

      expect(value, 42);
    });

    test('converts FirebaseException using its code', () async {
      await expectLater(
        () => guardFirestore<void>(
          () async => throw _firebaseException(),
          invalidDataMessage: 'Dados inválidos.',
        ),
        throwsA(
          _isAppFailure(firestoreFailureFromCode('permission-denied').message),
        ),
      );
    });

    test('converts FormatException into the invalid data message', () async {
      await expectLater(
        () => guardFirestore<void>(
          () async => throw const FormatException('campo inválido'),
          invalidDataMessage: 'Dados inválidos.',
        ),
        throwsA(_isAppFailure('Dados inválidos.')),
      );
    });
  });

  group('guardFirestoreStream', () {
    test('forwards the values and converts a FirebaseException', () async {
      final values = <int>[];

      final error = await _errorFrom(
        guardFirestoreStream(
          _failingStream(_firebaseException()),
          invalidDataMessage: 'Dados inválidos.',
        ),
        values,
      );

      expect(values, [1, 2]);
      expect(
        error,
        _isAppFailure(firestoreFailureFromCode('permission-denied').message),
      );
    });

    test('forwards the values and converts a FormatException', () async {
      final values = <int>[];

      final error = await _errorFrom(
        guardFirestoreStream(
          _failingStream(const FormatException('campo inválido')),
          invalidDataMessage: 'Dados inválidos.',
        ),
        values,
      );

      expect(values, [1, 2]);
      expect(error, _isAppFailure('Dados inválidos.'));
    });
  });
}
