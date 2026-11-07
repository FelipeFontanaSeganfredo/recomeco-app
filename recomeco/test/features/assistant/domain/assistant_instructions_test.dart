import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/assistant/domain/assistant_instructions.dart';

void main() {
  const context = AssistantContext(
    daysWithoutSmoking: 12,
    cigarettesAvoided: 144,
    relapseCount: 2,
  );

  group('buildSystemInstruction', () {
    test('includes the emergency and health guidance', () {
      final instruction = buildSystemInstruction(context: context, summary: '');

      expect(instruction, contains('CVV'));
      expect(instruction, contains('188'));
      expect(instruction, contains('24 horas'));
      expect(instruction, contains('SAMU'));
      expect(instruction, contains('192'));
      expect(instruction, contains('SUS'));
      expect(instruction, contains('médico'));
      expect(instruction, contains('medicamentos'));
      expect(instruction, contains('reposição de nicotina'));
      expect(instruction, contains('suicídio'));
    });

    test('asks for plain text without formatting', () {
      final instruction = buildSystemInstruction(context: context, summary: '');

      expect(
        instruction,
        contains(
          'Formato: escreva em texto simples, sem markdown, sem asteriscos e '
          'sem títulos.',
        ),
      );
    });

    test('includes the user context, without identifying data', () {
      final instruction = buildSystemInstruction(context: context, summary: '');

      expect(instruction, isNot(contains('Nome')));
      expect(instruction, contains('12'));
      expect(instruction, contains('144'));
      expect(instruction, contains('2'));
    });

    test('includes the summary when it is not empty', () {
      final instruction = buildSystemInstruction(
        context: context,
        summary: 'Falou sobre a vontade de fumar depois do café.',
      );

      expect(instruction, contains('Resumo da conversa até aqui:'));
      expect(
        instruction,
        contains('Falou sobre a vontade de fumar depois do café.'),
      );
    });

    test('omits the summary section when it is empty', () {
      final empty = buildSystemInstruction(context: context, summary: '');
      final blank = buildSystemInstruction(context: context, summary: '   ');

      expect(empty, isNot(contains('Resumo da conversa até aqui')));
      expect(blank, isNot(contains('Resumo da conversa até aqui')));
    });
  });
}
