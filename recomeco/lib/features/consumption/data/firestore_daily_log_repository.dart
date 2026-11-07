import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_guard.dart';
import '../domain/daily_log.dart';
import '../domain/daily_log_repository.dart';
import 'daily_log_mapper.dart';

/// Implementação de [DailyLogRepository] baseada no Cloud Firestore.
class FirestoreDailyLogRepository implements DailyLogRepository {
  FirestoreDailyLogRepository(this._firestore);

  static const _invalidDataMessage =
      'Os dados dos seus registros estão inválidos.';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _logs(String uid) {
    return _firestore.collection('users').doc(uid).collection('dailyLogs');
  }

  @override
  Stream<List<DailyLog>> watchLogs(String uid) {
    final snapshots = _logs(uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    DailyLogMapper.fromFirestore(document.id, document.data()),
              )
              .toList(),
        );

    return guardFirestoreStream(
      snapshots,
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<void> createLog(String uid, DailyLog log) {
    return guardFirestore(
      () => _logs(uid).doc(log.date).set({
        ...DailyLogMapper.toFirestore(log),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<void> updateLog(String uid, DailyLog log) {
    return guardFirestore(
      () => _logs(uid).doc(log.date).update({
        ...DailyLogMapper.toFirestore(log),
        'updatedAt': FieldValue.serverTimestamp(),
        if (log.cravingLevel == null) 'cravingLevel': FieldValue.delete(),
        if (log.note == null) 'note': FieldValue.delete(),
      }),
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<void> deleteLog(String uid, String date) {
    return guardFirestore(
      () => _logs(uid).doc(date).delete(),
      invalidDataMessage: _invalidDataMessage,
    );
  }
}
