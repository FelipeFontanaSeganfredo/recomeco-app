import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_guard.dart';
import '../../auth/domain/app_user.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';
import 'user_profile_mapper.dart';

/// Implementação de [ProfileRepository] baseada no Cloud Firestore.
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._firestore);

  static const _invalidDataMessage = 'Os dados do seu perfil estão inválidos.';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    final snapshots = _users.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return null;
      }
      return UserProfileMapper.fromFirestore(uid, data);
    });

    return guardFirestoreStream(
      snapshots,
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<void> ensureProfile(AppUser user) {
    return guardFirestore<void>(() async {
      final document = _users.doc(user.uid);
      final snapshot = await document.get();
      if (snapshot.exists) {
        return;
      }

      await document.set({
        'displayName': defaultDisplayName(user),
        'email': user.email ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }, invalidDataMessage: _invalidDataMessage);
  }

  @override
  Future<void> updateProfile(UserProfile profile) {
    return guardFirestore(
      () => _users.doc(profile.uid).update({
        ...UserProfileMapper.toFirestore(profile),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
      invalidDataMessage: _invalidDataMessage,
    );
  }
}
