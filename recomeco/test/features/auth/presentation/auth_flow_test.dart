import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/profile/domain/user_profile.dart';

import '../../../helpers/test_app.dart';

void main() {
  Future<TestRepositories> pumpApp(
    WidgetTester tester, {
    AppUser? initialUser,
    AppFailure? failure,
    Map<String, UserProfile>? profiles,
  }) {
    return pumpTestApp(
      tester,
      initialUser: initialUser,
      authFailure: failure,
      profiles: profiles,
    );
  }

  Finder appBarText(String text) {
    return find.descendant(of: find.byType(AppBar), matching: find.text(text));
  }

  Finder fieldWithLabel(String label) {
    return find.widgetWithText(TextFormField, label);
  }

  Future<void> fillLogin(
    WidgetTester tester, {
    String email = 'usuario@exemplo.com',
    String password = 'senha123',
  }) async {
    await tester.enterText(fieldWithLabel('E-mail'), email);
    await tester.enterText(fieldWithLabel('Senha'), password);
  }

  testWidgets('sem usuário, o app abre em Login e nenhuma aba aparece', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('formulário inválido no login não chama o repositório', (
    tester,
  ) async {
    final repositories = await pumpApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(repositories.auth.calls, isEmpty);
    expect(find.text('Informe o e-mail.'), findsOneWidget);
    expect(find.text('Informe a senha.'), findsOneWidget);
  });

  testWidgets('login válido leva à aba Início', (tester) async {
    final repositories = await pumpApp(
      tester,
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await fillLogin(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(repositories.auth.calls, contains('signInWithEmail'));
    expect(appBarText('Início'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('falha no login mostra a mensagem e permanece na tela', (
    tester,
  ) async {
    await pumpApp(
      tester,
      failure: const AppFailure('E-mail ou senha incorretos.'),
    );

    await fillLogin(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
    expect(find.text('Recomeço'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Continuar com Google chama o repositório', (tester) async {
    final repositories = await pumpApp(
      tester,
      profiles: {
        'usuario-google': sampleCompleteProfile.copyWith(
          uid: 'usuario-google',
          email: 'usuario@gmail.com',
        ),
      },
    );

    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();

    expect(repositories.auth.calls, contains('signInWithGoogle'));
    expect(appBarText('Início'), findsOneWidget);
  });

  testWidgets('cadastro com senhas diferentes é rejeitado', (tester) async {
    final repositories = await pumpApp(tester);

    final createAccount = find.widgetWithText(TextButton, 'Criar conta');
    await tester.ensureVisible(createAccount);
    await tester.pumpAndSettle();
    await tester.tap(createAccount);
    await tester.pumpAndSettle();

    expect(appBarText('Criar conta'), findsOneWidget);

    await tester.enterText(fieldWithLabel('E-mail'), 'novo@exemplo.com');
    await tester.enterText(fieldWithLabel('Senha'), 'senha123');
    await tester.enterText(fieldWithLabel('Confirmar senha'), 'senha456');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(repositories.auth.calls, isEmpty);
    expect(find.text('As senhas não coincidem.'), findsOneWidget);
    expect(appBarText('Criar conta'), findsOneWidget);
  });

  testWidgets('cadastro válido leva à Configuração inicial', (tester) async {
    final repositories = await pumpApp(tester, profiles: {});

    final createAccount = find.widgetWithText(TextButton, 'Criar conta');
    await tester.ensureVisible(createAccount);
    await tester.pumpAndSettle();
    await tester.tap(createAccount);
    await tester.pumpAndSettle();

    await tester.enterText(fieldWithLabel('E-mail'), 'novo@exemplo.com');
    await tester.enterText(fieldWithLabel('Senha'), 'senha123');
    await tester.enterText(fieldWithLabel('Confirmar senha'), 'senha123');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(repositories.auth.calls, contains('registerWithEmail'));
    expect(appBarText('Configuração inicial'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('recuperação de senha mostra a mensagem de confirmação', (
    tester,
  ) async {
    final repositories = await pumpApp(tester);

    final forgotPassword = find.text('Esqueci minha senha');
    await tester.ensureVisible(forgotPassword);
    await tester.pumpAndSettle();
    await tester.tap(forgotPassword);
    await tester.pumpAndSettle();

    expect(appBarText('Recuperar senha'), findsOneWidget);

    await tester.enterText(fieldWithLabel('E-mail'), 'usuario@exemplo.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Enviar link'));
    await tester.pumpAndSettle();

    expect(repositories.auth.calls, contains('sendPasswordReset'));
    expect(
      find.text(
        'Se houver uma conta com este e-mail, enviamos um link para '
        'redefinir a senha.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Sair na aba Perfil volta para Login', (tester) async {
    final repositories = await pumpApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Perfil'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('usuario@exemplo.com'), findsOneWidget);

    final signOutButton = find.widgetWithText(OutlinedButton, 'Sair');
    await tester.ensureVisible(signOutButton);
    await tester.pumpAndSettle();
    await tester.tap(signOutButton);
    await tester.pumpAndSettle();

    expect(repositories.auth.calls, contains('signOut'));
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
