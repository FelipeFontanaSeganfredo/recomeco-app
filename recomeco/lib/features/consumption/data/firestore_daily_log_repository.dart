import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/firestore_failure.dart';
import '../domain/daily_log.dart';
import '../domain/daily_log_repository.dart';
import 'daily_log_mapper.dart';

/// Implementação de [DailyLogRepository] baseada no Cloud Firestore.
class FirestoreDailyLogRepository implements DailyLogRepository {
  FirestoreDailyLogRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _logs(String uid) {
    return _firestore.collection('users').doc(uid).collection('dailyLogs');
  }

  @override
  Stream<List<DailyLog>> watchLogs(String uid) async* {
    try {
      // `await for`, e nao `yield*`: erros repassados por `yield*` nao passam
      // pelos blocos `on` abaixo e chegariam sem conversao a tela.
      final snapshots = _logs(uid)
          .orderBy('date', descending: true)
          .snapshots();
      await for (final snapshot in snapshots) {
        yield snapshot.docs
            .map(
              (document) =>
                  DailyLogMapper.fromFirestore(document.id, document.data()),
            )
            .toList();
      }
    } on FirebaseException catch (error) {
      throw firestoreFailureFromCode(error.code);
    } on FormatException {
      throw const AppFailure('Os dados dos seus registros estão inválidos.');
    }
  }

  @override
  Future<void> createLog(String uid, DailyLog log) async {
    try {
      await _logs(uid).doc(log.date).set({
        ...DailyLogMapper.toFirestore(log),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw firestoreFailureFromCode(error.code);
    } on FormatException {
      throw const AppFailure('Os dados dos seus registros estão inválidos.');
    }
  }

  @override
  Future<void> updateLog(String uid, DailyLog log) async {
    try {
      await _logs(uid).doc(log.date).update({
        ...DailyLogMapper.toFirestore(log),
        'updatedAt': FieldValue.serverTimestamp(),
        if (log.cravingLevel == null) 'cravingLevel': FieldValue.delete(),
        if (log.note == null) 'note': FieldValue.delete(),
      });
    } on FirebaseException catch (error) {
      throw firestoreFailureFromCode(error.code);
    } on FormatException {
      throw const AppFailure('Os dados dos seus registros estão inválidos.');
    }
  }

  @override
  Future<void> deleteLog(String uid, String date) async {
    try {
      await _logs(uid).doc(date).delete();
    } on FirebaseException catch (error) {
      throw firestoreFailureFromCode(error.code);
    } on FormatException {
      throw const AppFailure('Os dados dos seus registros estão inválidos.');
    }
  }
}
