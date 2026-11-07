import 'dart:async';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/profile/domain/profile_repository.dart';
import 'package:recomeco/features/profile/domain/user_profile.dart';

/// Repositório de perfil em memória usado nos testes.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({Map<String, UserProfile>? profiles, this.failure})
    : _profiles = {...?profiles};

  final Map<String, UserProfile> _profiles;

  /// Falha configurável aplicada às operações do repositório.
  AppFailure? failure;

  /// Nomes das operações chamadas, na ordem em que ocorreram.
  final List<String> calls = <String>[];

  final StreamController<void> _changes = StreamController<void>.broadcast();

  UserProfile? profileFor(String uid) => _profiles[uid];

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    calls.add('watchProfile');
    _failIfConfigured();
    yield _profiles[uid];

    await for (final _ in _changes.stream) {
      _failIfConfigured();
      yield _profiles[uid];
    }
  }

  @override
  Future<void> ensureProfile(AppUser user) async {
    calls.add('ensureProfile');
    _failIfConfigured();
    _profiles.putIfAbsent(
      user.uid,
      () => UserProfile(
        uid: user.uid,
        displayName: defaultDisplayName(user),
        email: user.email ?? '',
      ),
    );
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    calls.add('updateProfile');
    _failIfConfigured();
    _profiles[profile.uid] = profile;
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();

  void _failIfConfigured() {
    final configuredFailure = failure;
    if (configuredFailure != null) {
      throw configuredFailure;
    }
  }
}
