import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/relapse.dart';
import '../domain/relapse_repository.dart';
import 'relapse_providers.dart';

/// Executa as operações das recaídas e expõe o andamento delas.
final relapseControllerProvider =
    AsyncNotifierProvider<RelapseController, void>(RelapseController.new);

class RelapseController extends AsyncNotifier<void> {
  RelapseRepository get _repository => ref.read(relapseRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<void> create(Relapse relapse) {
    return _run((uid) => _repository.createRelapse(uid, relapse));
  }

  Future<void> save(Relapse relapse) {
    return _run((uid) => _repository.updateRelapse(uid, relapse));
  }

  Future<void> delete(String id) {
    return _run((uid) => _repository.deleteRelapse(uid, id));
  }

  Future<void> _run(Future<void> Function(String uid) action) async {
    final uid = ref.read(authStateProvider).value?.uid;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      if (uid == null) {
        throw const AppFailure('Sua sessão expirou. Entre novamente.');
      }
      await action(uid);
    });
  }
}
