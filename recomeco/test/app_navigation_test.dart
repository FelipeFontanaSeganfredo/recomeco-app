import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/features/auth/domain/app_user.dart';

import 'helpers/test_app.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await pumpTestApp(
      tester,
      initialUser: const AppUser(
        uid: 'usuario-1',
        email: 'usuario@exemplo.com',
      ),
      profiles: {'usuario-1': sampleCompleteProfile},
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

  testWidgets('abre na aba Início com um usuário logado', (tester) async {
    await pumpApp(tester);

    expect(appBarText('Início'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('navega entre as abas', (tester) async {
    await pumpApp(tester);

    for (final label in ['Registros', 'Assistente', 'Perfil', 'Início']) {
      await tester.tap(navigationBarText(label));
      await tester.pumpAndSettle();

      expect(appBarText(label), findsOneWidget);
    }
  });
}
