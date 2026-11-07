import 'dart:async';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/relapses/domain/relapse.dart';
import 'package:recomeco/features/relapses/domain/relapse_repository.dart';

/// Repositório de recaídas em memória usado nos testes.
class FakeRelapseRepository implements RelapseRepository {
  FakeRelapseRepository({Map<String, List<Relapse>>? relapses, this.failure})
    : _relapses = {
        for (final entry in (relapses ?? const {}).entries)
          entry.key: [...entry.value],
      };

  final Map<String, List<Relapse>> _relapses;

  /// Falha configurável aplicada às operações do repositório.
  AppFailure? failure;

  /// Nomes das operações chamadas, na ordem em que ocorreram.
  final List<String> calls = <String>[];

  final StreamController<void> _changes = StreamController<void>.broadcast();

  int _nextId = 1;

  /// Recaídas do usuário, da mais recente para a mais antiga.
  List<Relapse> relapsesFor(String uid) => List.unmodifiable(_sorted(uid));

  @override
  Stream<List<Relapse>> watchRelapses(String uid) async* {
    calls.add('watchRelapses');
    _failIfConfigured();
    yield _sorted(uid);

    await for (final _ in _changes.stream) {
      _failIfConfigured();
      yield _sorted(uid);
    }
  }

  @override
  Future<void> createRelapse(String uid, Relapse relapse) async {
    calls.add('createRelapse');
    _failIfConfigured();
    final relapses = _relapses[uid] ??= <Relapse>[];
    final id = relapse.id.isEmpty ? 'recaida-${_nextId++}' : relapse.id;
    relapses.add(relapse.copyWith(id: id));
    _changes.add(null);
  }

  @override
  Future<void> updateRelapse(String uid, Relapse relapse) async {
    calls.add('updateRelapse');
    _failIfConfigured();
    final relapses = _relapses[uid] ??= <Relapse>[];
    final index = relapses.indexWhere((item) => item.id == relapse.id);
    if (index >= 0) {
      relapses[index] = relapse;
    } else {
      relapses.add(relapse);
    }
    _changes.add(null);
  }

  @override
  Future<void> deleteRelapse(String uid, String id) async {
    calls.add('deleteRelapse');
    _failIfConfigured();
    _relapses[uid]?.removeWhere((relapse) => relapse.id == id);
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();

  List<Relapse> _sorted(String uid) {
    final relapses = [...?_relapses[uid]];
    relapses.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return relapses;
  }

  void _failIfConfigured() {
    final configuredFailure = failure;
    if (configuredFailure != null) {
      throw configuredFailure;
    }
  }
}
