import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/theme/app_theme.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/dashboard/domain/progress_summary.dart';
import 'package:recomeco/features/dashboard/presentation/week_progress_chart.dart';

import '../../../helpers/test_app.dart';

void main() {
  const user = AppUser(uid: 'usuario-1', email: 'usuario@exemplo.com');

  Future<void> pumpDashboard(
    WidgetTester tester, {
    required DateTime quitDate,
    required DateTime Function() clock,
  }) {
    return pumpTestApp(
      tester,
      initialUser: user,
      profiles: {
        'usuario-1': sampleCompleteProfile.copyWith(
          quitDate: quitDate,
          cigarettesPerDay: 20,
          cigarettesPerPack: 20,
          pricePerPack: 10,
        ),
      },
      clock: clock,
    );
  }

  Finder bigNumber(String value) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data == value &&
          widget.style?.fontSize == 64,
    );
  }

  testWidgets('saudação acompanha os limites do dia', (tester) async {
    final cases = <(DateTime, String)>[
      (DateTime(2026, 3, 11, 4, 59), 'Boa noite, Ana'),
      (DateTime(2026, 3, 11, 5), 'Bom dia, Ana'),
      (DateTime(2026, 3, 11, 11, 59), 'Bom dia, Ana'),
      (DateTime(2026, 3, 11, 12), 'Boa tarde, Ana'),
      (DateTime(2026, 3, 11, 17, 59), 'Boa tarde, Ana'),
      (DateTime(2026, 3, 11, 18), 'Boa noite, Ana'),
    ];

    for (final (now, greeting) in cases) {
      await pumpDashboard(
        tester,
        quitDate: DateTime(2026, 3, 1),
        clock: () => now,
      );

      expect(find.text(greeting), findsOneWidget, reason: 'às $now');
    }
  });

  testWidgets('cartão de destaque usa o plural para vários dias', (
    tester,
  ) async {
    await pumpDashboard(
      tester,
      quitDate: DateTime(2026, 3, 1),
      clock: () => DateTime(2026, 3, 11, 12),
    );

    expect(find.text('10 dias de recomeço'), findsOneWidget);
    expect(bigNumber('10'), findsOneWidget);
  });

  testWidgets('cartão de destaque usa o singular para um dia', (tester) async {
    await pumpDashboard(
      tester,
      quitDate: DateTime(2026, 3, 10),
      clock: () => DateTime(2026, 3, 11, 12),
    );

    expect(find.text('1 dia de recomeço'), findsOneWidget);
    expect(bigNumber('1'), findsOneWidget);
  });

  testWidgets('cartão de destaque não mostra o zero grande', (tester) async {
    await pumpDashboard(
      tester,
      quitDate: DateTime(2026, 3, 11),
      clock: () => DateTime(2026, 3, 11, 12),
    );

    expect(find.text('Hoje é um novo começo'), findsOneWidget);
    expect(bigNumber('0'), findsNothing);
  });

  testWidgets('WeekProgressChart mostra valores, travessões e iniciais', (
    tester,
  ) async {
    final days = [
      DayProgress(date: DateTime(2026, 3, 1), cigarettes: null),
      DayProgress(date: DateTime(2026, 3, 2), cigarettes: 0),
      DayProgress(date: DateTime(2026, 3, 3), cigarettes: 1),
      DayProgress(date: DateTime(2026, 3, 4), cigarettes: 5),
      DayProgress(date: DateTime(2026, 3, 5), cigarettes: 10),
      DayProgress(date: DateTime(2026, 3, 6), cigarettes: 2),
      DayProgress(date: DateTime(2026, 3, 7), cigarettes: null),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: WeekProgressChart(days: days, cigarettesPerDay: 10),
          ),
        ),
      ),
    );

    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    expect(find.text('D'), findsOneWidget);
    expect(find.text('S'), findsNWidgets(3));
    expect(find.text('T'), findsOneWidget);
    expect(find.text('Q'), findsNWidgets(2));
  });

  testWidgets('WeekProgressChart descreve cada dia para acessibilidade', (
    tester,
  ) async {
    final days = [
      DayProgress(date: DateTime(2026, 3, 1), cigarettes: null),
      DayProgress(date: DateTime(2026, 3, 2), cigarettes: 1),
      DayProgress(date: DateTime(2026, 3, 3), cigarettes: 5),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: WeekProgressChart(days: days, cigarettesPerDay: 10),
          ),
        ),
      ),
    );

    final context = tester.element(find.byType(WeekProgressChart));
    final localizations = MaterialLocalizations.of(context);
    final first = localizations.formatCompactDate(days[0].date);
    final second = localizations.formatCompactDate(days[1].date);
    final third = localizations.formatCompactDate(days[2].date);

    Finder semanticsLabel(String label) {
      return find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == label,
      );
    }

    expect(semanticsLabel('$first: sem registro'), findsOneWidget);
    expect(semanticsLabel('$second: 1 cigarro'), findsOneWidget);
    expect(semanticsLabel('$third: 5 cigarros'), findsOneWidget);
  });

  testWidgets('voltar ao app em outro dia atualiza a contagem', (tester) async {
    var current = DateTime(2026, 3, 11, 12);

    await pumpDashboard(
      tester,
      quitDate: DateTime(2026, 3, 1),
      clock: () => current,
    );

    expect(find.text('10 dias de recomeço'), findsOneWidget);

    current = DateTime(2026, 3, 12, 12);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('11 dias de recomeço'), findsOneWidget);
  });

  testWidgets('Início e Perfil não estouram com tela pequena e fonte grande', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await pumpDashboard(
      tester,
      quitDate: DateTime(2026, 3, 1),
      clock: () => DateTime(2026, 3, 11, 12),
    );

    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Perfil'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
