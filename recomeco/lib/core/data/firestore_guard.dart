import 'package:cloud_firestore/cloud_firestore.dart';

import '../errors/app_failure.dart';
import '../errors/firestore_failure.dart';

/// Executa [action], convertendo erros do Firestore em falhas da aplicação.
Future<T> guardFirestore<T>(
  Future<T> Function() action, {
  required String invalidDataMessage,
}) async {
  try {
    return await action();
  } on FirebaseException catch (error) {
    throw firestoreFailureFromCode(error.code);
  } on FormatException {
    throw AppFailure(invalidDataMessage);
  }
}

/// Repassa os valores de [source], convertendo erros em falhas da aplicação.
///
/// Usa `await for` dentro do `try`: erros repassados por `yield*` não são
/// capturados e chegariam à tela sem conversão.
Stream<T> guardFirestoreStream<T>(
  Stream<T> source, {
  required String invalidDataMessage,
}) async* {
  try {
    await for (final value in source) {
      yield value;
    }
  } on FirebaseException catch (error) {
    throw firestoreFailureFromCode(error.code);
  } on FormatException {
    throw AppFailure(invalidDataMessage);
  }
}
