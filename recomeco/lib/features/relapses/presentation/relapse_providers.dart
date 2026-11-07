import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/firestore_relapse_repository.dart';
import '../domain/relapse.dart';
import '../domain/relapse_repository.dart';

/// Repositório de recaídas usado pela aplicação.
final relapseRepositoryProvider = Provider<RelapseRepository>((ref) {
  return FirestoreRelapseRepository(FirebaseFirestore.instance);
});

/// Recaídas do usuário autenticado, da mais recente para a mais antiga.
final relapsesProvider = StreamProvider<List<Relapse>>((ref) async* {
  final uid = ref.watch(authStateProvider.select((state) => state.value?.uid));
  if (uid == null) {
    yield const <Relapse>[];
    return;
  }

  yield* ref.watch(relapseRepositoryProvider).watchRelapses(uid);
}, retry: (retryCount, error) => null);
