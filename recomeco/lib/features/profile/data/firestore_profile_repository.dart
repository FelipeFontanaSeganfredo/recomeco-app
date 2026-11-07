import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/firestore_failure.dart';
import '../../auth/domain/app_user.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';
import 'user_profile_mapper.dart';

/// Implementação de [ProfileRepository] baseada no Cloud Firestore.
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    try {
      await for (final snapshot in _users.doc(uid).snapshots()) {
        final data = snapshot.data();
        if (data == null) {
          yield null;
          continue;
        }
        yield UserProfileMapper.fromFirestore(uid, data);
      }
    } on FirebaseException catch (error) {
      throw firestoreFailureFromCode(error.code);
    } on FormatException {
      throw const AppFailure('Os dados do seu perfil estão inválidos.');
    }
  }

  @override
  Future<void> ensureProfile(AppUser user) async {
    try {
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
    } on FirebaseException catch (error) {
      throw firestoreFailureFromCode(error.code);
    } on FormatException {
      throw const AppFailure('Os dados do seu perfil estão inválidos.');
    }
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    try {
      await _users.doc(profile.uid).update({
        ...UserProfileMapper.toFirestore(profile),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw firestoreFailureFromCode(error.code);
    } on FormatException {
      throw const AppFailure('Os dados do seu perfil estão inválidos.');
    }
  }
}
