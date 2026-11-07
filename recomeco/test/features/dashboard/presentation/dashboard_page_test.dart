import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';
import 'package:recomeco/features/relapses/domain/relapse.dart';

import '../../../helpers/test_app.dart';

void main() {
  const user = AppUser(uid: 'usuario-1', email: 'usuario@exemplo.com');
  final now = DateTime(2026, 3, 11, 12);
  final quitDate = DateTime(2026, 3, 1);

  final profile = sampleCompleteProfile.copyWith(
    quitDate: quitDate,
    cigarettesPerDay: 20,
    cigarettesPerPack: 20,
    pricePerPack: 10,
  );

  Future<TestRepositories> pumpDashboard(
    WidgetTester tester, {
    AppFailure? dailyLogFailure,
  }) {
    return pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
      dailyLogFailure: dailyLogFailure,
      now: now,
    );
  }

  String compactDate(WidgetTester tester, DateTime date) {
    final context = tester.element(find.byType(NavigationBar));
    return MaterialLocalizations.of(context).formatCompactDate(date);
  }

  testWidgets('mostra saudação, dias, evitados e economia', (tester) async {
    await pumpDashboard(tester);

    expect(find.text('Boa tarde, Ana'), findsOneWidget);
    expect(find.text('10 dias de recomeço'), findsOneWidget);
    expect(find.text('Desde ${compactDate(tester, quitDate)}'), findsOneWidget);
    expect(find.text('Cigarros evitados'), findsOneWidget);
    expect(find.text('200'), findsOneWidget);
    expect(find.text('Economia'), findsOneWidget);
    expect(find.text('R\$ 100,00'), findsOneWidget);
  });

  testWidgets('usa o plural para vários dias e o singular para um dia', (
    tester,
  ) async {
    await pumpDashboard(tester);
    expect(find.text('10 dias de recomeço'), findsOneWidget);

    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {
        'usuario-1': profile.copyWith(quitDate: DateTime(2026, 3, 10)),
      },
      now: now,
    );

    expect(find.text('1 dia de recomeço'), findsOneWidget);
  });

  testWidgets('sem recaídas a seção de recaídas não aparece', (tester) async {
    await pumpDashboard(tester);

    expect(find.textContaining('recaída registrada'), findsNothing);
    expect(find.textContaining('recaídas registradas'), findsNothing);
  });

  testWidgets('dia sem registro mostra travessão no lugar do valor', (
    tester,
  ) async {
    await pumpDashboard(tester);

    expect(find.text('—'), findsNWidgets(7));
  });

  testWidgets(
    'falha ao carregar mostra a mensagem e Tentar novamente recupera',
    (tester) async {
      final repositories = await pumpDashboard(
        tester,
        dailyLogFailure: const AppFailure('Sem conexão com o painel.'),
      );

      expect(find.text('Sem conexão com o painel.'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);

      repositories.dailyLog.failure = null;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('Boa tarde, Ana'), findsOneWidget);
      expect(find.text('10 dias de recomeço'), findsOneWidget);
    },
  );

  testWidgets('criar uma recaída hoje zera os dias sem fumar', (tester) async {
    final repositories = await pumpDashboard(tester);

    expect(find.text('10 dias de recomeço'), findsOneWidget);

    await repositories.relapse.createRelapse(
      'usuario-1',
      Relapse(
        id: '',
        occurredAt: DateTime(2026, 3, 11, 9),
        cigarettesSmoked: 2,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hoje é um novo começo'), findsOneWidget);
    expect(find.text('200'), findsOneWidget);
    expect(find.text('R\$ 100,00'), findsOneWidget);
    expect(find.text('1 recaída registrada'), findsOneWidget);
  });

  testWidgets('criar apenas um registro não zera os dias sem fumar', (
    tester,
  ) async {
    final repositories = await pumpDashboard(tester);

    expect(find.text('10 dias de recomeço'), findsOneWidget);

    await repositories.dailyLog.createLog(
      'usuario-1',
      DailyLog(
        date: DailyLog.dateKeyFor(DateTime(2026, 3, 11)),
        cigarettesSmoked: 5,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('10 dias de recomeço'), findsOneWidget);
  });
}
