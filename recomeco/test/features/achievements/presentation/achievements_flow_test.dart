import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/core/theme/app_theme.dart';
import 'package:recomeco/features/achievements/domain/achievement.dart';
import 'package:recomeco/features/achievements/domain/unlocked_achievement.dart';
import 'package:recomeco/features/achievements/presentation/achievement_providers.dart';
import 'package:recomeco/features/achievements/presentation/achievement_tile.dart';
import 'package:recomeco/features/achievements/presentation/achievements_page.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/auth/presentation/auth_providers.dart';

import '../../../helpers/fake_achievement_repository.dart';
import '../../../helpers/test_app.dart';

class _FailOnceAchievementRepository extends FakeAchievementRepository {
  bool failWatch = true;

  @override
  Stream<List<UnlockedAchievement>> watchUnlocked(String uid) async* {
    if (failWatch) {
      throw const AppFailure('Sem conexão com as conquistas.');
    }
    yield* super.watchUnlocked(uid);
  }
}

void main() {
  const uid = 'usuario-1';
  const user = AppUser(uid: uid, email: 'usuario@exemplo.com');
  final now = DateTime(2026, 3, 11, 12);
  final profile = sampleCompleteProfile.copyWith(
    quitDate: DateTime(2026, 3, 1),
  );
  const expectedUnlockIds = <String>[
    'time_1',
    'time_3',
    'time_7',
    'money_50',
    'avoided_100',
  ];

  Future<TestRepositories> pumpAchievementsApp(
    WidgetTester tester, {
    Map<String, List<UnlockedAchievement>>? unlocked,
    Size? surfaceSize,
    double textScale = 1,
  }) {
    if (surfaceSize != null) {
      tester.view.physicalSize = surfaceSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }
    if (textScale != 1) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    return pumpTestApp(
      tester,
      initialUser: user,
      profiles: {uid: profile},
      unlockedAchievements: unlocked,
      now: now,
    );
  }

  Finder navigationBarText(String text) {
    return find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(text),
    );
  }

  Finder appBarText(String text) {
    return find.descendant(of: find.byType(AppBar), matching: find.text(text));
  }

  Future<void> openAchievements(WidgetTester tester) async {
    await tester.tap(navigationBarText('Conquistas'));
    await tester.pumpAndSettle();
  }

  Future<void> dismissSnackBar(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('a barra mostra Conquistas entre Início e Registros', (
    tester,
  ) async {
    await pumpAchievementsApp(tester);

    final navigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    final labels = navigationBar.destinations
        .map((destination) => (destination as NavigationDestination).label)
        .toList();

    expect(labels, <String>[
      'Início',
      'Conquistas',
      'Registros',
      'Assistente',
      'Perfil',
    ]);

    await openAchievements(tester);
    expect(appBarText('Conquistas'), findsOneWidget);

    await dismissSnackBar(tester);
  });

  testWidgets('resumo e conquistas de dez dias aparecem desbloqueados', (
    tester,
  ) async {
    await pumpAchievementsApp(tester);
    await openAchievements(tester);

    expect(find.text('5 de 25 conquistas'), findsOneWidget);

    for (final id in <String>['time_1', 'time_3', 'time_7']) {
      final tileFinder = find.byWidgetPredicate(
        (widget) =>
            widget is AchievementTile && widget.progress.achievement.id == id,
      );
      expect(tileFinder, findsOneWidget);
      expect(
        tester.widget<AchievementTile>(tileFinder).progress.isUnlocked,
        isTrue,
      );
    }

    expect(
      find.widgetWithText(AchievementTile, 'Primeiro Amanhecer'),
      findsOneWidget,
    );
    expect(find.widgetWithText(AchievementTile, 'Brisa Nova'), findsOneWidget);
    expect(find.widgetWithText(AchievementTile, 'Sete Sóis'), findsOneWidget);

    await dismissSnackBar(tester);
  });

  testWidgets('conquista bloqueada mostra o progresso', (tester) async {
    await pumpAchievementsApp(tester);
    await openAchievements(tester);

    expect(find.text('10 de 14 dias'), findsOneWidget);

    final tileFinder = find.byWidgetPredicate(
      (widget) =>
          widget is AchievementTile &&
          widget.progress.achievement.id == 'time_14',
    );
    expect(tileFinder, findsOneWidget);
    expect(
      tester.widget<AchievementTile>(tileFinder).progress.isUnlocked,
      isFalse,
    );

    await dismissSnackBar(tester);
  });

  testWidgets('tocar num tile abre os detalhes com a descrição', (
    tester,
  ) async {
    await pumpAchievementsApp(tester);
    await openAchievements(tester);

    await tester.tap(find.widgetWithText(AchievementTile, 'Quinzena Luminosa'));
    await tester.pumpAndSettle();

    expect(find.text('Duas semanas firmes.'), findsOneWidget);
    expect(find.text('Prata'), findsOneWidget);

    await dismissSnackBar(tester);
  });

  testWidgets('a sincronização grava e comemora as conquistas ganhas', (
    tester,
  ) async {
    final repositories = await pumpAchievementsApp(tester);

    expect(repositories.achievement.unlockCalls, expectedUnlockIds);
    expect(find.text('5 novas conquistas desbloqueadas'), findsOneWidget);

    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();

    expect(appBarText('Conquistas'), findsOneWidget);
    expect(find.text('5 de 25 conquistas'), findsOneWidget);
  });

  testWidgets('abrir de novo não grava nem comemora outra vez', (tester) async {
    final stored = <UnlockedAchievement>[
      for (final id in expectedUnlockIds)
        UnlockedAchievement(id: id, unlockedAt: DateTime(2026, 3, 10)),
    ];
    final repositories = await pumpAchievementsApp(
      tester,
      unlocked: {uid: stored},
    );

    expect(repositories.achievement.unlockCalls, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.textContaining('desbloqueada'), findsNothing);
    expect(repositories.achievement.unlockedFor(uid), hasLength(stored.length));
  });

  testWidgets(
    'erro ao carregar mostra a mensagem e Tentar novamente recupera',
    (tester) async {
      final repositories = _FailOnceAchievementRepository();
      addTearDown(repositories.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWithValue(
              const AsyncData<AppUser?>(user),
            ),
            achievementRepositoryProvider.overrideWithValue(repositories),
            achievementInputsProvider.overrideWithValue(
              const AchievementInputs(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const AchievementsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sem conexão com as conquistas.'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);

      repositories.failWatch = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('0 de 25 conquistas'), findsOneWidget);
      expect(find.text('Sem conexão com as conquistas.'), findsNothing);
    },
  );

  testWidgets('não estoura em tela pequena com fonte aumentada', (
    tester,
  ) async {
    await pumpAchievementsApp(
      tester,
      surfaceSize: const Size(320, 640),
      textScale: 1.5,
    );

    await openAchievements(tester);
    expect(tester.takeException(), isNull);

    await dismissSnackBar(tester);

    final tileFinder = find.widgetWithText(
      AchievementTile,
      'Primeiro Amanhecer',
    );
    await tester.ensureVisible(tileFinder);
    await tester.pumpAndSettle();
    await tester.tap(tileFinder);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('O primeiro dia inteiro de recomeço.'), findsOneWidget);
  });
}
