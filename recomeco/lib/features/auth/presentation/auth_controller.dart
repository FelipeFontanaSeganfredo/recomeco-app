import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/auth_repository.dart';
import 'auth_providers.dart';

/// Executa as operações de autenticação e expõe o andamento delas.
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<void> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _run(
      () => _repository.signInWithEmail(email: email, password: password),
    );
  }

  Future<void> registerWithEmail({
    required String email,
    required String password,
  }) {
    return _run(
      () => _repository.registerWithEmail(email: email, password: password),
    );
  }

  Future<void> signInWithGoogle() {
    return _run(_repository.signInWithGoogle);
  }

  Future<void> sendPasswordReset({required String email}) {
    return _run(() => _repository.sendPasswordReset(email: email));
  }

  Future<void> signOut() {
    return _run(_repository.signOut);
  }

  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
  }
}
