import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/firestore_profile_repository.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';

/// Repositório de perfil usado pela aplicação.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return FirestoreProfileRepository(FirebaseFirestore.instance);
});

/// Perfil do usuário autenticado, criado no primeiro acesso quando necessário.
final currentProfileProvider = StreamProvider<UserProfile?>((ref) async* {
  final user = ref.watch(authStateProvider.select((state) => state.value));
  if (user == null) {
    yield null;
    return;
  }

  final repository = ref.watch(profileRepositoryProvider);
  await repository.ensureProfile(user);
  yield* repository.watchProfile(user.uid);
}, retry: (retryCount, error) => null);
