import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/settings/domain/app_theme_preference.dart';

import '../../../helpers/test_app.dart';

void main() {
  const user = AppUser(uid: 'usuario-1', email: 'usuario@exemplo.com');
  final profile = {'usuario-1': sampleCompleteProfile};

  Future<void> openProfileTab(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Perfil'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester) async {
    await openProfileTab(tester);
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
  }

  Finder optionSemantics(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
    );
  }

  bool isSelected(WidgetTester tester, String label) {
    final semantics = tester.widget<Semantics>(optionSemantics(label));
    return semantics.properties.selected ?? false;
  }

  ThemeMode themeModeOf(WidgetTester tester) {
    return tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
  }

  testWidgets('a aba Perfil tem o botão que abre as configurações', (
    tester,
  ) async {
    await pumpTestApp(tester, initialUser: user, profiles: profile);

    await openProfileTab(tester);

    expect(find.byTooltip('Configurações'), findsOneWidget);

    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Configurações'),
      ),
      findsOneWidget,
    );
    expect(find.text('Aparência'), findsOneWidget);
    expect(
      find.text('Escolha como o Recomeço aparece neste aparelho.'),
      findsOneWidget,
    );
  });

  testWidgets('as três opções aparecem e a atual está selecionada', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: profile,
      themePreference: AppThemePreference.light,
    );

    await openSettings(tester);

    expect(find.text('Sistema'), findsOneWidget);
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Escuro'), findsOneWidget);

    expect(isSelected(tester, 'Claro'), isTrue);
    expect(isSelected(tester, 'Sistema'), isFalse);
    expect(isSelected(tester, 'Escuro'), isFalse);
  });

  testWidgets('escolher Escuro e Claro muda o tema e salva a preferência', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: profile,
    );

    await openSettings(tester);

    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(themeModeOf(tester), ThemeMode.dark);
    expect(repositories.themePreference.saved.last, AppThemePreference.dark);
    expect(isSelected(tester, 'Escuro'), isTrue);

    await tester.tap(find.text('Claro'));
    await tester.pumpAndSettle();

    expect(themeModeOf(tester), ThemeMode.light);
    expect(repositories.themePreference.saved.last, AppThemePreference.light);
    expect(isSelected(tester, 'Claro'), isTrue);
  });

  testWidgets('começar com a preferência dark abre o app no tema escuro', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      initialUser: user,
      profiles: profile,
      themePreference: AppThemePreference.dark,
    );

    expect(themeModeOf(tester), ThemeMode.dark);
  });

  testWidgets('falha ao salvar mantém a escolha na sessão, sem exceção', (
    tester,
  ) async {
    final repositories = await pumpTestApp(
      tester,
      initialUser: user,
      profiles: profile,
    );

    await openSettings(tester);
    repositories.themePreference.failOnSave = true;

    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(themeModeOf(tester), ThemeMode.dark);
    expect(isSelected(tester, 'Escuro'), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tela não estoura com tela pequena e fonte grande', (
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

    await pumpTestApp(tester, initialUser: user, profiles: profile);
    await openSettings(tester);

    expect(tester.takeException(), isNull);
  });
}
