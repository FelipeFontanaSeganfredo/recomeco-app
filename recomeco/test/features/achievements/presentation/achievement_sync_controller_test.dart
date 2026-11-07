import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/achievements/domain/achievement.dart';
import 'package:recomeco/features/achievements/domain/unlocked_achievement.dart';
import 'package:recomeco/features/achievements/presentation/achievement_providers.dart';
import 'package:recomeco/features/achievements/presentation/achievement_sync_controller.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/auth/presentation/auth_providers.dart';

import '../../../helpers/fake_achievement_repository.dart';

void main() {
  const uid = 'usuario-1';
  const user = AppUser(uid: uid, email: 'usuario@exemplo.com');

  AchievementInputs inputs({
    int daysWithoutSmoking = 7,
    int cigarettesAvoided = 0,
    double moneySaved = 0,
    int relapseCount = 0,
    int loggedDays = 0,
    int conversationCount = 0,
  }) {
    return AchievementInputs(
      daysWithoutSmoking: daysWithoutSmoking,
      cigarettesAvoided: cigarettesAvoided,
      moneySaved: moneySaved,
      relapseCount: relapseCount,
      loggedDays: loggedDays,
      conversationCount: conversationCount,
    );
  }

  ProviderContainer createContainer({
    AppUser? currentUser = user,
    AchievementInputs? achievementInputs,
    AsyncValue<List<UnlockedAchievement>>? unlockedState,
    required FakeAchievementRepository repository,
  }) {
    return ProviderContainer.test(
      overrides: [
        authStateProvider.overrideWithValue(AsyncData<AppUser?>(currentUser)),
        achievementRepositoryProvider.overrideWithValue(repository),
        achievementInputsProvider.overrideWithValue(achievementInputs),
        if (unlockedState != null)
          unlockedAchievementsProvider.overrideWithValue(unlockedState),
      ],
    );
  }

  Future<void> waitForUnlocked(
    ProviderContainer container,
    Set<String> expectedIds,
  ) async {
    for (var attempt = 0; attempt < 200; attempt++) {
      final value = container.read(unlockedAchievementsProvider).value;
      if (value != null &&
          value
              .map((achievement) => achievement.id)
              .toSet()
              .containsAll(expectedIds)) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    fail('As conquistas gravadas não chegaram a tempo.');
  }

  List<String> stateIds(ProviderContainer container) {
    return container
        .read(achievementSyncProvider)
        .map((achievement) => achievement.id)
        .toList();
  }

  test('does nothing without an authenticated user', () async {
    final repository = FakeAchievementRepository();
    addTearDown(repository.dispose);
    final container = createContainer(
      currentUser: null,
      achievementInputs: inputs(),
      unlockedState: const AsyncData<List<UnlockedAchievement>>(
        <UnlockedAchievement>[],
      ),
      repository: repository,
    );

    await container.read(achievementSyncProvider.notifier).sync();

    expect(repository.unlockCalls, isEmpty);
    expect(stateIds(container), isEmpty);
  });

  test('does nothing while the inputs are not available', () async {
    final repository = FakeAchievementRepository();
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: null,
      unlockedState: const AsyncData<List<UnlockedAchievement>>(
        <UnlockedAchievement>[],
      ),
      repository: repository,
    );

    await container.read(achievementSyncProvider.notifier).sync();

    expect(repository.unlockCalls, isEmpty);
  });

  test('writes nothing before the stored achievements are loaded', () async {
    final repository = FakeAchievementRepository();
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: inputs(),
      unlockedState: const AsyncLoading<List<UnlockedAchievement>>(),
      repository: repository,
    );

    await container.read(achievementSyncProvider.notifier).sync();

    expect(repository.unlockCalls, isEmpty);
    expect(repository.unlockedFor(uid), isEmpty);
  });

  test('writes only the achievements that are still missing', () async {
    final repository = FakeAchievementRepository(
      unlocked: {
        uid: [
          UnlockedAchievement(id: 'time_1', unlockedAt: DateTime(2026, 4, 1)),
        ],
      },
    );
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: inputs(),
      unlockedState: AsyncData<List<UnlockedAchievement>>([
        UnlockedAchievement(id: 'time_1', unlockedAt: DateTime(2026, 4, 1)),
      ]),
      repository: repository,
    );

    await container.read(achievementSyncProvider.notifier).sync();

    expect(repository.unlockCalls, <String>['time_3', 'time_7']);
    expect(
      repository.unlockedFor(uid).map((achievement) => achievement.id),
      containsAll(<String>['time_1', 'time_3', 'time_7']),
    );
  });

  test('keeps going when one achievement fails', () async {
    final repository = FakeAchievementRepository(
      failures: {
        'time_3': const AppFailure('Não foi possível gravar a conquista.'),
      },
    );
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: inputs(),
      unlockedState: const AsyncData<List<UnlockedAchievement>>(
        <UnlockedAchievement>[],
      ),
      repository: repository,
    );
    final controller = container.read(achievementSyncProvider.notifier);

    await controller.sync();

    expect(repository.unlockCalls, <String>['time_1', 'time_3', 'time_7']);
    expect(stateIds(container), <String>['time_1', 'time_7']);
    expect(
      repository.unlockedFor(uid).map((achievement) => achievement.id),
      <String>['time_1', 'time_7'],
    );
  });

  test('does not duplicate writes on consecutive calls', () async {
    final repository = FakeAchievementRepository();
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: inputs(),
      repository: repository,
    );
    final subscription = container.listen(
      unlockedAchievementsProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await waitForUnlocked(container, const <String>{});
    final controller = container.read(achievementSyncProvider.notifier);

    await controller.sync();
    await waitForUnlocked(container, <String>{'time_1', 'time_3', 'time_7'});
    await controller.sync();

    expect(repository.unlockCalls, <String>['time_1', 'time_3', 'time_7']);
    expect(stateIds(container), <String>['time_1', 'time_3', 'time_7']);
  });

  test('does not write again before the stored list catches up', () async {
    final repository = FakeAchievementRepository();
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: inputs(),
      unlockedState: const AsyncData<List<UnlockedAchievement>>(
        <UnlockedAchievement>[],
      ),
      repository: repository,
    );
    final controller = container.read(achievementSyncProvider.notifier);

    await controller.sync();
    await controller.sync();

    expect(repository.unlockCalls, <String>['time_1', 'time_3', 'time_7']);
    expect(stateIds(container), <String>['time_1', 'time_3', 'time_7']);
  });

  test('does not run twice at the same time', () async {
    final repository = FakeAchievementRepository(
      unlockDelay: const Duration(milliseconds: 5),
    );
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: inputs(),
      unlockedState: const AsyncData<List<UnlockedAchievement>>(
        <UnlockedAchievement>[],
      ),
      repository: repository,
    );
    final controller = container.read(achievementSyncProvider.notifier);

    await Future.wait(<Future<void>>[controller.sync(), controller.sync()]);

    expect(repository.unlockCalls, <String>['time_1', 'time_3', 'time_7']);
    expect(stateIds(container), <String>['time_1', 'time_3', 'time_7']);
  });

  test('lists the new achievements until clearCelebrations', () async {
    final repository = FakeAchievementRepository();
    addTearDown(repository.dispose);
    final container = createContainer(
      achievementInputs: inputs(),
      unlockedState: const AsyncData<List<UnlockedAchievement>>(
        <UnlockedAchievement>[],
      ),
      repository: repository,
    );
    final controller = container.read(achievementSyncProvider.notifier);

    await controller.sync();

    expect(stateIds(container), <String>['time_1', 'time_3', 'time_7']);

    controller.clearCelebrations();

    expect(stateIds(container), isEmpty);
  });
}
