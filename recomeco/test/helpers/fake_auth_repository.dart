import 'dart:async';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/auth/domain/auth_repository.dart';

/// Repositório de autenticação em memória usado nos testes.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? initialUser, this.failure})
    : _currentUser = initialUser;

  AppUser? _currentUser;
  AppFailure? failure;

  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();

  /// Nomes das operações chamadas, na ordem em que ocorreram.
  final List<String> calls = <String>[];

  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    calls.add('signInWithEmail');
    _failIfConfigured();
    _setUser(AppUser(uid: 'usuario-1', email: email.trim()));
  }

  @override
  Future<void> registerWithEmail({
    required String email,
    required String password,
  }) async {
    calls.add('registerWithEmail');
    _failIfConfigured();
    _setUser(AppUser(uid: 'usuario-1', email: email.trim()));
  }

  @override
  Future<void> signInWithGoogle() async {
    calls.add('signInWithGoogle');
    _failIfConfigured();
    _setUser(const AppUser(uid: 'usuario-google', email: 'usuario@gmail.com'));
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    calls.add('sendPasswordReset');
    _failIfConfigured();
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _failIfConfigured();
    _setUser(null);
  }

  Future<void> dispose() => _controller.close();

  void _failIfConfigured() {
    final configuredFailure = failure;
    if (configuredFailure != null) {
      throw configuredFailure;
    }
  }

  void _setUser(AppUser? user) {
    _currentUser = user;
    _controller.add(user);
  }
}
