import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/app.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RecomecoApp()));
    await tester.pumpAndSettle();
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

  testWidgets('abre na aba Início', (tester) async {
    await pumpApp(tester);

    expect(appBarText('Início'), findsOneWidget);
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
