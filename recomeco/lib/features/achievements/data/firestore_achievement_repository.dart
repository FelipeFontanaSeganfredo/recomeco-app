import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_guard.dart';
import '../domain/achievement_repository.dart';
import '../domain/unlocked_achievement.dart';
import 'unlocked_achievement_mapper.dart';

/// Implementação de [AchievementRepository] baseada no Cloud Firestore.
class FirestoreAchievementRepository implements AchievementRepository {
  FirestoreAchievementRepository(this._firestore);

  static const _invalidDataMessage =
      'Os dados das suas conquistas estão inválidos.';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _achievements(String uid) {
    return _firestore.collection('users').doc(uid).collection('achievements');
  }

  @override
  Stream<List<UnlockedAchievement>> watchUnlocked(String uid) {
    final snapshots = _achievements(uid).snapshots().map(
      (snapshot) => snapshot.docs
          .map(
            (document) => UnlockedAchievementMapper.fromFirestore(
              document.id,
              document.data(),
            ),
          )
          .toList(),
    );

    return guardFirestoreStream(
      snapshots,
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<void> unlock(String uid, String achievementId) {
    return guardFirestore<void>(() async {
      await _achievements(uid)
          .doc(achievementId)
          .set(<String, dynamic>{'unlockedAt': FieldValue.serverTimestamp()});
    }, invalidDataMessage: _invalidDataMessage);
  }
}
