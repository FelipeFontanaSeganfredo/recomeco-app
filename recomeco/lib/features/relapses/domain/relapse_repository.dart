import 'relapse.dart';

/// Contrato de acesso às recaídas do usuário.
abstract class RelapseRepository {
  Stream<List<Relapse>> watchRelapses(String uid);

  Future<void> createRelapse(String uid, Relapse relapse);

  Future<void> updateRelapse(String uid, Relapse relapse);

  Future<void> deleteRelapse(String uid, String id);
}
