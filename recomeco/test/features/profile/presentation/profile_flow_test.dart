import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';

import '../../../helpers/test_app.dart';

void main() {
  Finder appBarText(String text) {
    return find.descendant(of: find.byType(AppBar), matching: find.text(text));
  }

  Finder fieldWithLabel(String label) {
    return find.widgetWithText(TextFormField, label);
  }

  Finder navigationBarText(String text) {
    return find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(text),
    );
  }

  Future<void> openProfileTab(WidgetTester tester) async {
    await tester.tap(navigationBarText('Perfil'));
    await tester.pumpAndSettle();
  }

  Future<void> openEditForm(WidgetTester tester) async {
    await openProfileTab(tester);
    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();
  }

  Future<void> pickTodayAsQuitDate(WidgetTester tester) async {
    await tester.tap(fieldWithLabel('Data em que parou de fumar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  testWidgets('usuário novo vai para Configuração inicial, sem abas', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: const AppUser(uid: 'novo', email: 'novo@exemplo.com'),
      profiles: {},
    );

    expect(appBarText('Configuração inicial'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('formulário inválido não chama updateProfile', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await openEditForm(tester);
    await tester.enterText(fieldWithLabel('Como quer ser chamado'), '   ');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(repositories.profile.calls, isNot(contains('updateProfile')));
    expect(appBarText('Editar perfil'), findsOneWidget);
  });

  testWidgets('concluir a configuração grava os valores e leva à aba Início', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: const AppUser(uid: 'novo', email: 'novo@exemplo.com'),
      profiles: {},
    );

    await tester.enterText(fieldWithLabel('Como quer ser chamado'), 'Bruno');
    await pickTodayAsQuitDate(tester);
    await tester.enterText(fieldWithLabel('Cigarros por dia'), '10');
    await tester.enterText(fieldWithLabel('Preço do maço (R\$)'), '12,50');
    final startButton = find.widgetWithText(FilledButton, 'Começar');
    await tester.ensureVisible(startButton);
    await tester.pumpAndSettle();
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    final saved = repositories.profile.profileFor('novo');

    expect(repositories.profile.calls, contains('updateProfile'));
    expect(saved?.displayName, 'Bruno');
    expect(saved?.cigarettesPerDay, 10);
    expect(saved?.cigarettesPerPack, 20);
    expect(saved?.pricePerPack, 12.5);
    expect(saved?.quitDate, isNotNull);
    expect(appBarText('Início'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('usuário com perfil completo vai direto para a aba Início', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    expect(appBarText('Início'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(appBarText('Configuração inicial'), findsNothing);
  });

  testWidgets('a aba Perfil mostra os dados', (tester) async {
    await pumpTestApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await openProfileTab(tester);

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('usuario@exemplo.com'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('R\$ 12,50'), findsOneWidget);
  });

  testWidgets('editar salva e volta para o perfil', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await openEditForm(tester);
    await tester.enterText(
      fieldWithLabel('Como quer ser chamado'),
      'Ana Maria',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(repositories.profile.calls, contains('updateProfile'));
    expect(
      repositories.profile.profileFor('usuario-1')?.displayName,
      'Ana Maria',
    );
    expect(appBarText('Perfil'), findsOneWidget);
    expect(find.text('Ana Maria'), findsOneWidget);
  });

  testWidgets('falha ao salvar mostra a mensagem e permanece no formulário', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await openEditForm(tester);
    repositories.profile.failure = const AppFailure(
      'Não foi possível salvar o perfil.',
    );
    await tester.enterText(
      fieldWithLabel('Como quer ser chamado'),
      'Ana Maria',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível salvar o perfil.'), findsOneWidget);
    expect(appBarText('Editar perfil'), findsOneWidget);
  });

  testWidgets('falha ao carregar leva à tela de erro e Tentar novamente '
      'recupera', (tester) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
      profileFailure: const AppFailure('Sem conexão com o servidor.'),
    );

    expect(find.text('Sem conexão com o servidor.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    repositories.profile.failure = null;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(appBarText('Início'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets(
    'sair e entrar com outro usuário não mostra os dados do anterior',
    (tester) async {
      await pumpTestApp(
        tester,
        initialUser: const AppUser(
          uid: 'usuario-1',
          email: 'usuario@exemplo.com',
        ),
        profiles: {
          'usuario-1': sampleCompleteProfile,
          'usuario-google': sampleCompleteProfile.copyWith(
            uid: 'usuario-google',
            displayName: 'Bruno',
            email: 'usuario@gmail.com',
          ),
        },
      );

      await openProfileTab(tester);
      expect(find.text('Ana'), findsOneWidget);

      final signOutButton = find.widgetWithText(OutlinedButton, 'Sair');
      await tester.ensureVisible(signOutButton);
      await tester.pumpAndSettle();
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);

      await tester.tap(find.text('Continuar com Google'));
      await tester.pumpAndSettle();

      await openProfileTab(tester);

      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text('usuario@gmail.com'), findsOneWidget);
      expect(find.text('Ana'), findsNothing);
      expect(find.text('usuario@exemplo.com'), findsNothing);
    },
  );
}
