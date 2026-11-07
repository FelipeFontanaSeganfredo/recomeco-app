import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_guard.dart';
import '../domain/relapse.dart';
import '../domain/relapse_repository.dart';
import 'relapse_mapper.dart';

/// Implementação de [RelapseRepository] baseada no Cloud Firestore.
class FirestoreRelapseRepository implements RelapseRepository {
  FirestoreRelapseRepository(this._firestore);

  static const _invalidDataMessage =
      'Os dados das suas recaídas estão inválidos.';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _relapses(String uid) {
    return _firestore.collection('users').doc(uid).collection('relapses');
  }

  @override
  Stream<List<Relapse>> watchRelapses(String uid) {
    final snapshots = _relapses(uid)
        .orderBy('occurredAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    RelapseMapper.fromFirestore(document.id, document.data()),
              )
              .toList(),
        );

    return guardFirestoreStream(
      snapshots,
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<void> createRelapse(String uid, Relapse relapse) {
    return guardFirestore<void>(() async {
      await _relapses(uid).add({
        ...RelapseMapper.toFirestore(relapse),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }, invalidDataMessage: _invalidDataMessage);
  }

  @override
  Future<void> updateRelapse(String uid, Relapse relapse) {
    return guardFirestore<void>(() async {
      await _relapses(uid).doc(relapse.id).update({
        ...RelapseMapper.toFirestore(relapse),
        'updatedAt': FieldValue.serverTimestamp(),
        if (relapse.trigger == null) 'trigger': FieldValue.delete(),
        if (relapse.note == null) 'note': FieldValue.delete(),
      });
    }, invalidDataMessage: _invalidDataMessage);
  }

  @override
  Future<void> deleteRelapse(String uid, String id) {
    return guardFirestore<void>(
      () => _relapses(uid).doc(id).delete(),
      invalidDataMessage: _invalidDataMessage,
    );
  }
}
