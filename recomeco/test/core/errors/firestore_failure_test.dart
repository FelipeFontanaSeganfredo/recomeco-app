import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/core/errors/firestore_failure.dart';

void main() {
  group('firestoreFailureFromCode', () {
    test('permission-denied', () {
      final failure = firestoreFailureFromCode('permission-denied');

      expect(failure, isA<AppFailure>());
      expect(
        failure.message,
        'Você não tem permissão para acessar estes dados.',
      );
    });

    test('unavailable', () {
      final failure = firestoreFailureFromCode('unavailable');

      expect(
        failure.message,
        'Sem conexão com o servidor. Verifique sua internet e tente novamente.',
      );
    });

    test('deadline-exceeded', () {
      final failure = firestoreFailureFromCode('deadline-exceeded');

      expect(
        failure.message,
        'Sem conexão com o servidor. Verifique sua internet e tente novamente.',
      );
    });

    test('qualquer outro código', () {
      final failure = firestoreFailureFromCode('not-found');

      expect(
        failure.message,
        'Não foi possível acessar seus dados. Tente novamente.',
      );
    });
  });
}
