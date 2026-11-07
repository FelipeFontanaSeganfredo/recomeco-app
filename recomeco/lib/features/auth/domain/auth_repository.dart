import 'app_user.dart';

/// Contrato de autenticação usado pela camada de apresentação.
abstract class AuthRepository {
  Stream<AppUser?> authStateChanges();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> registerWithEmail({
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> sendPasswordReset({required String email});

  Future<void> signOut();
}
