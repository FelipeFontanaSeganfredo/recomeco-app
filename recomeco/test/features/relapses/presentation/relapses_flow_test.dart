import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';
import 'package:recomeco/features/relapses/domain/relapse.dart';

import '../../../helpers/test_app.dart';

void main() {
  const user = AppUser(uid: 'usuario-1', email: 'usuario@exemplo.com');

  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final yesterdayDate = DateTime(
    todayDate.year,
    todayDate.month,
    todayDate.day - 1,
  );
  final yesterdayKey = DailyLog.dateKeyFor(yesterdayDate);
  final quitDate = DateTime(
    todayDate.year,
    todayDate.month,
    todayDate.day - 10,
  );

  final profile = sampleCompleteProfile.copyWith(quitDate: quitDate);

  Relapse relapse({
    String id = 'recaida-1',
    DateTime? occurredAt,
    int cigarettesSmoked = 2,
    String? trigger,
    String? note,
  }) {
    return Relapse(
      id: id,
      occurredAt: occurredAt ?? todayDate,
      cigarettesSmoked: cigarettesSmoked,
      trigger: trigger,
      note: note,
    );
  }

  Finder appBarText(String text) {
    return find.descendant(of: find.byType(AppBar), matching: find.text(text));
  }

  Finder navigationBarText(String text) {
    return find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(text),
    );
  }

  Finder fieldWithLabel(String label) {
    return find.widgetWithText(TextFormField, label);
  }

  String fieldText(WidgetTester tester, String label) {
    return tester.widget<TextFormField>(fieldWithLabel(label)).controller!.text;
  }

  String compactDate(WidgetTester tester, DateTime date) {
    final context = tester.element(find.byType(Scaffold).first);
    return MaterialLocalizations.of(context).formatCompactDate(date);
  }

  Future<void> openLogs(WidgetTester tester) async {
    await tester.tap(navigationBarText('Registros'));
    await tester.pumpAndSettle();
  }

  Future<void> openRelapsesTab(WidgetTester tester) async {
    await tester.tap(find.text('Recaídas'));
    await tester.pumpAndSettle();
  }

  Future<void> openNewRelapseForm(WidgetTester tester) async {
    await tester.tap(find.text('Registrar recaída'));
    await tester.pumpAndSettle();
  }

  Future<void> openRelapse(WidgetTester tester, DateTime date) async {
    await tester.tap(find.text(compactDate(tester, date)));
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
  }

  Future<void> openNewLogForm(WidgetTester tester) async {
    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();
  }

  Future<void> dismissSuggestion(WidgetTester tester) async {
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
  }

  testWidgets('lista vazia mostra a mensagem', (tester) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
    );

    await openLogs(tester);
    await openRelapsesTab(tester);

    expect(find.text('Nenhuma recaída registrada.'), findsOneWidget);
  });

  testWidgets('lista mostra as recaídas da mais recente para a mais antiga', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
      relapses: {
        'usuario-1': [
          relapse(occurredAt: yesterdayDate, cigarettesSmoked: 3),
          relapse(
            trigger: 'Estresse',
            note: 'Depois do trabalho.',
            cigarettesSmoked: 1,
          ),
        ],
      },
    );

    await openLogs(tester);
    await openRelapsesTab(tester);

    expect(find.text(compactDate(tester, todayDate)), findsOneWidget);
    expect(find.text(compactDate(tester, yesterdayDate)), findsOneWidget);
    expect(
      find.text('1 cigarro · Gatilho: Estresse · Depois do trabalho.'),
      findsOneWidget,
    );
    expect(find.text('3 cigarros'), findsOneWidget);

    final newerTop = tester.getTopLeft(
      find.text(compactDate(tester, todayDate)),
    );
    final olderTop = tester.getTopLeft(
      find.text(compactDate(tester, yesterdayDate)),
    );
    expect(newerTop.dy, lessThan(olderTop.dy));
  });

  testWidgets(
    'falha ao carregar mostra a mensagem e Tentar novamente recupera',
    (tester) async {
      final repositories = await pumpTestApp(
        tester,
        initialUser: user,
        profiles: {'usuario-1': profile},
        relapseFailure: const AppFailure('Sem conexão com as recaídas.'),
      );

      await openLogs(tester);
      await openRelapsesTab(tester);

      expect(find.text('Sem conexão com as recaídas.'), findsOneWidget);

      repositories.relapse.failure = null;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('Nenhuma recaída registrada.'), findsOneWidget);
    },
  );

  testWidgets('formulário inválido não chama createRelapse', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
    );

    await openLogs(tester);
    await openRelapsesTab(tester);
    await openNewRelapseForm(tester);
    await tapSave(tester);

    expect(repositories.relapse.calls, isNot(contains('createRelapse')));
    expect(appBarText('Nova recaída'), findsOneWidget);
    expect(find.text('Informe quantos cigarros você fumou.'), findsOneWidget);
  });

  testWidgets('criar recaída grava os valores e volta para a lista', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
    );

    await openLogs(tester);
    await openRelapsesTab(tester);
    await openNewRelapseForm(tester);
    expect(appBarText('Nova recaída'), findsOneWidget);

    await tester.enterText(fieldWithLabel('Cigarros fumados'), '2');
    await tester.enterText(fieldWithLabel('O que motivou'), '  Estresse  ');
    await tester.enterText(
      fieldWithLabel('Observação'),
      '  Depois do trabalho.  ',
    );
    await tapSave(tester);

    expect(repositories.relapse.calls, contains('createRelapse'));
    final saved = repositories.relapse.relapsesFor('usuario-1').single;
    expect(saved.id, isNotEmpty);
    expect(saved.occurredAt, todayDate);
    expect(saved.cigarettesSmoked, 2);
    expect(saved.trigger, 'Estresse');
    expect(saved.note, 'Depois do trabalho.');
    expect(appBarText('Registros'), findsOneWidget);
    expect(find.textContaining('2 cigarros'), findsOneWidget);
  });

  testWidgets('editar altera os valores e volta para a lista', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
      relapses: {
        'usuario-1': [relapse(trigger: 'Estresse', note: 'Antes.')],
      },
    );

    await openLogs(tester);
    await openRelapsesTab(tester);
    await openRelapse(tester, todayDate);
    expect(appBarText('Editar recaída'), findsOneWidget);

    await tester.enterText(fieldWithLabel('Cigarros fumados'), '3');
    await tester.enterText(fieldWithLabel('O que motivou'), 'Ansiedade');
    await tester.enterText(fieldWithLabel('Observação'), 'Depois do almoço.');
    await tapSave(tester);

    expect(repositories.relapse.calls, contains('updateRelapse'));
    final saved = repositories.relapse.relapsesFor('usuario-1').single;
    expect(saved.id, 'recaida-1');
    expect(saved.occurredAt, todayDate);
    expect(saved.cigarettesSmoked, 3);
    expect(saved.trigger, 'Ansiedade');
    expect(saved.note, 'Depois do almoço.');
    expect(appBarText('Registros'), findsOneWidget);
    expect(find.textContaining('3 cigarros'), findsOneWidget);
  });

  testWidgets('limpar os campos opcionais na edição grava null', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
      relapses: {
        'usuario-1': [relapse(trigger: 'Estresse', note: 'Antes.')],
      },
    );

    await openLogs(tester);
    await openRelapsesTab(tester);
    await openRelapse(tester, todayDate);

    await tester.enterText(fieldWithLabel('O que motivou'), '');
    await tester.enterText(fieldWithLabel('Observação'), '');
    await tapSave(tester);

    final saved = repositories.relapse.relapsesFor('usuario-1').single;
    expect(saved.trigger, isNull);
    expect(saved.note, isNull);
  });

  testWidgets(
    'excluir pede confirmação; Cancelar não exclui e Excluir remove',
    (tester) async {
      final repositories = await pumpTestApp(
        tester,
        initialUser: user,
        profiles: {'usuario-1': profile},
        relapses: {
          'usuario-1': [relapse()],
        },
      );

      await openLogs(tester);
      await openRelapsesTab(tester);
      await openRelapse(tester, todayDate);

      await tester.tap(find.text('Excluir recaída'));
      await tester.pumpAndSettle();
      expect(find.text('Excluir recaída?'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(repositories.relapse.calls, isNot(contains('deleteRelapse')));
      expect(appBarText('Editar recaída'), findsOneWidget);

      await tester.tap(find.text('Excluir recaída'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(repositories.relapse.calls, contains('deleteRelapse'));
      expect(appBarText('Registros'), findsOneWidget);
      expect(find.text('Nenhuma recaída registrada.'), findsOneWidget);
    },
  );

  testWidgets('criar um registro com consumo depois da parada sugere recaída', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
    );

    await openLogs(tester);
    await openNewLogForm(tester);
    await tester.enterText(fieldWithLabel('Cigarros fumados'), '3');
    await tapSave(tester);

    expect(find.text('Registrar como recaída?'), findsOneWidget);
    expect(
      find.text(
        'Registrar um dia com cigarros não zera sua contagem. '
        'Se você considera este dia uma recaída, pode registrá-lo agora.',
      ),
      findsOneWidget,
    );

    await dismissSuggestion(tester);

    expect(appBarText('Registros'), findsOneWidget);
    expect(repositories.relapse.calls, isNot(contains('createRelapse')));
    expect(repositories.relapse.relapsesFor('usuario-1'), isEmpty);
    expect(repositories.profile.profileFor('usuario-1')!.quitDate, quitDate);
  });

  testWidgets('Registrar recaída abre o formulário preenchido e salva', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
    );

    await openLogs(tester);
    await openNewLogForm(tester);
    await tester.enterText(fieldWithLabel('Cigarros fumados'), '3');
    await tapSave(tester);

    await tester.tap(find.text('Registrar recaída'));
    await tester.pumpAndSettle();

    expect(appBarText('Nova recaída'), findsOneWidget);
    expect(fieldText(tester, 'Data'), compactDate(tester, todayDate));
    expect(fieldText(tester, 'Cigarros fumados'), '3');

    await tapSave(tester);

    expect(repositories.relapse.calls, contains('createRelapse'));
    final saved = repositories.relapse.relapsesFor('usuario-1').single;
    expect(saved.occurredAt, todayDate);
    expect(saved.cigarettesSmoked, 3);

    await openRelapsesTab(tester);
    expect(find.text(compactDate(tester, todayDate)), findsOneWidget);
    expect(find.textContaining('3 cigarros'), findsOneWidget);
  });

  testWidgets('registro com 0 cigarros não sugere recaída', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
    );

    await openLogs(tester);
    await openNewLogForm(tester);
    await tester.enterText(fieldWithLabel('Cigarros fumados'), '0');
    await tapSave(tester);

    expect(find.text('Registrar como recaída?'), findsNothing);
    expect(appBarText('Registros'), findsOneWidget);
    expect(repositories.relapse.calls, isNot(contains('createRelapse')));
  });

  testWidgets('recaída já registrada na data não sugere recaída', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
      relapses: {
        'usuario-1': [relapse()],
      },
    );

    await openLogs(tester);
    await openNewLogForm(tester);
    await tester.enterText(fieldWithLabel('Cigarros fumados'), '3');
    await tapSave(tester);

    expect(find.text('Registrar como recaída?'), findsNothing);
    expect(appBarText('Registros'), findsOneWidget);
    expect(repositories.relapse.calls, isNot(contains('createRelapse')));
  });

  testWidgets('editar um registro que já tinha consumo não sugere recaída', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
      dailyLogs: {
        'usuario-1': [DailyLog(date: yesterdayKey, cigarettesSmoked: 2)],
      },
    );

    await openLogs(tester);
    await tester.tap(find.text(compactDate(tester, yesterdayDate)));
    await tester.pumpAndSettle();
    expect(appBarText('Editar registro'), findsOneWidget);

    await tester.enterText(fieldWithLabel('Cigarros fumados'), '5');
    await tapSave(tester);

    expect(find.text('Registrar como recaída?'), findsNothing);
    expect(appBarText('Registros'), findsOneWidget);
    expect(repositories.relapse.calls, isNot(contains('createRelapse')));
  });

  testWidgets('registrar consumo não altera a data de parada', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': profile},
    );

    await openLogs(tester);
    await openNewLogForm(tester);
    await tester.enterText(fieldWithLabel('Cigarros fumados'), '1');
    await tapSave(tester);
    await dismissSuggestion(tester);

    expect(repositories.profile.profileFor('usuario-1')!.quitDate, quitDate);
    expect(repositories.relapse.calls, isNot(contains('createRelapse')));
  });

  testWidgets('com outro usuário as recaídas do anterior não aparecem', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {
        'usuario-1': profile,
        'usuario-google': profile.copyWith(
          uid: 'usuario-google',
          displayName: 'Bruno',
          email: 'usuario@gmail.com',
        ),
      },
      relapses: {
        'usuario-1': [relapse(note: 'Segredo.')],
      },
    );

    await openLogs(tester);
    await openRelapsesTab(tester);
    expect(find.textContaining('Segredo.'), findsOneWidget);

    await tester.tap(navigationBarText('Perfil'));
    await tester.pumpAndSettle();
    final signOutButton = find.widgetWithText(OutlinedButton, 'Sair');
    await tester.ensureVisible(signOutButton);
    await tester.pumpAndSettle();
    await tester.tap(signOutButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();
    await openLogs(tester);
    await openRelapsesTab(tester);

    expect(find.textContaining('Segredo.'), findsNothing);
    expect(find.text('Nenhuma recaída registrada.'), findsOneWidget);
  });
}
