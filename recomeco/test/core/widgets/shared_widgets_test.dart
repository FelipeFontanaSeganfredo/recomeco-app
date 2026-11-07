import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/theme/app_theme.dart';
import 'package:recomeco/core/widgets/brand_mark.dart';
import 'package:recomeco/core/widgets/empty_state.dart';
import 'package:recomeco/core/widgets/error_state.dart';
import 'package:recomeco/core/widgets/page_content.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    );
  }

  testWidgets('BrandMark mostra o logotipo com rótulo acessível', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(const BrandMark()));

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 96);
    expect(image.height, 96);
    expect(image.semanticLabel, 'Recomeço');
  });

  testWidgets('BrandMark respeita o tamanho informado', (tester) async {
    await tester.pumpWidget(buildApp(const BrandMark(size: 72)));

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 72);
    expect(image.height, 72);
  });

  testWidgets('EmptyState mostra ícone e mensagem centralizados', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const EmptyState(
          icon: Icons.edit_note,
          message: 'Nenhum item por aqui.',
        ),
      ),
    );

    final context = tester.element(find.byType(EmptyState));
    final theme = Theme.of(context);
    final icon = tester.widget<Icon>(find.byIcon(Icons.edit_note));
    final message = tester.widget<Text>(find.text('Nenhum item por aqui.'));

    expect(icon.size, 48);
    expect(icon.color, theme.colorScheme.onSurfaceVariant);
    expect(message.textAlign, TextAlign.center);
    expect(message.style?.color, theme.colorScheme.onSurfaceVariant);
    expect(message.style?.fontSize, theme.textTheme.bodyLarge?.fontSize);
  });

  testWidgets('ErrorState chama onRetry ao tocar em Tentar novamente', (
    tester,
  ) async {
    var retries = 0;

    await tester.pumpWidget(
      buildApp(ErrorState(message: 'Sem conexão.', onRetry: () => retries++)),
    );

    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(find.text('Sem conexão.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));

    expect(retries, 1);
  });

  testWidgets('PageContent usa o padding e a largura máxima padrão', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const PageContent(
          child: SizedBox(height: 1200, child: Text('Conteúdo')),
        ),
      ),
    );

    final scrollView = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    final constraintBox = tester.widget<ConstrainedBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox && widget.constraints.maxWidth.isFinite,
      ),
    );

    expect(
      scrollView.padding,
      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
    expect(constraintBox.constraints.maxWidth, 720);
  });

  testWidgets('PageContent aceita uma largura máxima diferente', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        const PageContent(
          maxWidth: 420,
          child: SizedBox(height: 1200, child: Text('Conteúdo')),
        ),
      ),
    );

    final constraintBox = tester.widget<ConstrainedBox>(
      find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox && widget.constraints.maxWidth.isFinite,
      ),
    );

    expect(constraintBox.constraints.maxWidth, 420);
  });
}
