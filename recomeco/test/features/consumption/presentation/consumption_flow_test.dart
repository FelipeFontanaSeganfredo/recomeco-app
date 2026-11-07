import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';

import '../../../helpers/test_app.dart';

void main() {
  const user = AppUser(uid: 'usuario-1', email: 'usuario@exemplo.com');

  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final todayKey = DailyLog.dateKeyFor(todayDate);
  final newerKey = DailyLog.dateKeyFor(
    DateTime(todayDate.year, todayDate.month, todayDate.day - 1),
  );
  final olderKey = DailyLog.dateKeyFor(
    DateTime(todayDate.year, todayDate.month, todayDate.day - 3),
  );

  DailyLog newerLog() {
    return DailyLog(
      date: newerKey,
      cigarettesSmoked: 4,
      cravingLevel: 2,
      note: 'Dia difícil.',
    );
  }

  DailyLog olderLog() {
    return DailyLog(date: olderKey, cigarettesSmoked: 1);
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

  String compactDate(WidgetTester tester, String key) {
    final context = tester.element(find.byType(NavigationBar));
    return MaterialLocalizations.of(context)
        .formatCompactDate(DailyLog.dateFromKey(key));
  }

  Future<void> openConsumptionTab(WidgetTester tester) async {
    await tester.tap(navigationBarText('Registros'));
    await tester.pumpAndSettle();
  }

  Future<void> openNewForm(WidgetTester tester) async {
    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();
  }

  Future<void> openEditForm(WidgetTester tester, String dateKey) async {
    await tester.tap(find.text(compactDate(tester, dateKey)));
    await tester.pumpAndSettle();
  }

  Future<void> selectCraving(WidgetTester tester, String label) async {
    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
  }

  testWidgets('lista vazia mostra a mensagem', (tester) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await openConsumptionTab(tester);

    expect(
      find.text('Nenhum registro ainda. Toque em Registrar para começar.'),
      findsOneWidget,
    );
  });

  testWidgets('lista mostra os registros do mais recente para o mais antigo', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
      dailyLogs: {
        'usuario-1': [olderLog(), newerLog()],
      },
    );

    await openConsumptionTab(tester);

    expect(find.text(compactDate(tester, newerKey)), findsOneWidget);
    expect(find.text(compactDate(tester, olderKey)), findsOneWidget);
    expect(find.text('1 cigarro'), findsOneWidget);
    expect(find.textContaining('4 cigarros'), findsOneWidget);
    expect(find.textContaining('Vontade: 2/5'), findsOneWidget);
    expect(find.textContaining('Dia difícil.'), findsOneWidget);

    final newerTop = tester.getTopLeft(
      find.text(compactDate(tester, newerKey)),
    );
    final olderTop = tester.getTopLeft(
      find.text(compactDate(tester, olderKey)),
    );
    expect(newerTop.dy, lessThan(olderTop.dy));
  });

  testWidgets(
    'falha ao carregar mostra a mensagem e Tentar novamente recupera',
    (tester) async {
      final repositories = await pumpTestApp(
        tester,
        initialUser: user,
        profiles: {'usuario-1': sampleCompleteProfile},
        dailyLogFailure: const AppFailure('Sem conexão com os registros.'),
      );

      await openConsumptionTab(tester);

      expect(find.text('Sem conexão com os registros.'), findsOneWidget);

      repositories.dailyLog.failure = null;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(
        find.text('Nenhum registro ainda. Toque em Registrar para começar.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('formulário inválido não chama createLog', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await openConsumptionTab(tester);
    await openNewForm(tester);
    await tapSave(tester);

    expect(repositories.dailyLog.calls, isNot(contains('createLog')));
    expect(appBarText('Novo registro'), findsOneWidget);
    expect(find.text('Informe quantos cigarros você fumou.'), findsOneWidget);
  });

  testWidgets('criar registro grava os valores e volta para a lista', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await openConsumptionTab(tester);
    await openNewForm(tester);
    expect(appBarText('Novo registro'), findsOneWidget);

    await tester.enterText(fieldWithLabel('Cigarros fumados'), '5');
    await tester.enterText(
      fieldWithLabel('Observação'),
      '  Depois do almoço.  ',
    );
    await tapSave(tester);
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();

    expect(repositories.dailyLog.calls, contains('createLog'));
    final saved = repositories.dailyLog.logsFor('usuario-1').single;
    expect(saved.date, todayKey);
    expect(saved.cigarettesSmoked, 5);
    expect(saved.cravingLevel, isNull);
    expect(saved.note, 'Depois do almoço.');
    expect(appBarText('Registros'), findsOneWidget);
    expect(find.textContaining('5 cigarros'), findsOneWidget);
  });

  testWidgets('criar em data já registrada é rejeitado', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
      dailyLogs: {
        'usuario-1': [DailyLog(date: todayKey, cigarettesSmoked: 2)],
      },
    );

    await openConsumptionTab(tester);
    await openNewForm(tester);

    await tester.enterText(fieldWithLabel('Cigarros fumados'), '3');
    await tapSave(tester);

    expect(repositories.dailyLog.calls, isNot(contains('createLog')));
    expect(appBarText('Novo registro'), findsOneWidget);
    expect(
      find.text(
        'Já existe um registro nesta data. Abra-o na lista para editar.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('editar altera os valores e volta para a lista', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
      dailyLogs: {
        'usuario-1': [newerLog()],
      },
    );

    await openConsumptionTab(tester);
    await openEditForm(tester, newerKey);
    expect(appBarText('Editar registro'), findsOneWidget);

    await tester.enterText(fieldWithLabel('Cigarros fumados'), '2');
    await tester.enterText(fieldWithLabel('Observação'), 'Dia melhor.');
    await selectCraving(tester, '5');
    await tapSave(tester);

    expect(repositories.dailyLog.calls, contains('updateLog'));
    final saved = repositories.dailyLog.logsFor('usuario-1').single;
    expect(saved.date, newerKey);
    expect(saved.cigarettesSmoked, 2);
    expect(saved.cravingLevel, 5);
    expect(saved.note, 'Dia melhor.');
    expect(appBarText('Registros'), findsOneWidget);
    expect(find.textContaining('2 cigarros'), findsOneWidget);
    expect(find.textContaining('Vontade: 5/5'), findsOneWidget);
  });

  testWidgets('limpar vontade e observação na edição grava null', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
      dailyLogs: {
        'usuario-1': [newerLog()],
      },
    );

    await openConsumptionTab(tester);
    await openEditForm(tester, newerKey);

    await selectCraving(tester, 'Não informar');
    await tester.enterText(fieldWithLabel('Observação'), '');
    await tapSave(tester);

    final saved = repositories.dailyLog.logsFor('usuario-1').single;
    expect(saved.cravingLevel, isNull);
    expect(saved.note, isNull);
  });

  testWidgets(
    'excluir pede confirmação; Cancelar não exclui e Excluir remove',
    (tester) async {
      final repositories = await pumpTestApp(
        tester,
        initialUser: user,
        profiles: {'usuario-1': sampleCompleteProfile},
        dailyLogs: {
          'usuario-1': [newerLog()],
        },
      );

      await openConsumptionTab(tester);
      await openEditForm(tester, newerKey);

      await tester.tap(find.text('Excluir registro'));
      await tester.pumpAndSettle();
      expect(find.text('Excluir registro?'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(repositories.dailyLog.calls, isNot(contains('deleteLog')));
      expect(appBarText('Editar registro'), findsOneWidget);

      await tester.tap(find.text('Excluir registro'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(repositories.dailyLog.calls, contains('deleteLog'));
      expect(appBarText('Registros'), findsOneWidget);
      expect(
        find.text('Nenhum registro ainda. Toque em Registrar para começar.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('falha ao salvar mostra a mensagem e permanece no formulário', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
      dailyLogs: {
        'usuario-1': [newerLog()],
      },
    );

    await openConsumptionTab(tester);
    await openEditForm(tester, newerKey);

    repositories.dailyLog.failure = const AppFailure(
      'Não foi possível salvar o registro.',
    );
    await tester.enterText(fieldWithLabel('Cigarros fumados'), '7');
    await tapSave(tester);

    expect(find.text('Não foi possível salvar o registro.'), findsOneWidget);
    expect(appBarText('Editar registro'), findsOneWidget);
  });

  testWidgets('com outro usuário os registros do anterior não aparecem', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: {
        'usuario-1': sampleCompleteProfile,
        'usuario-google': sampleCompleteProfile.copyWith(
          uid: 'usuario-google',
          displayName: 'Bruno',
          email: 'usuario@gmail.com',
        ),
      },
      dailyLogs: {
        'usuario-1': [
          DailyLog(date: olderKey, cigarettesSmoked: 1, note: 'Segredo.'),
        ],
      },
    );

    await openConsumptionTab(tester);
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
    await openConsumptionTab(tester);

    expect(find.textContaining('Segredo.'), findsNothing);
    expect(
      find.text('Nenhum registro ainda. Toque em Registrar para começar.'),
      findsOneWidget,
    );
  });
}
