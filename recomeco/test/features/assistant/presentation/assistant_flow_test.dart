import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/assistant/domain/chat_message.dart';
import 'package:recomeco/features/assistant/domain/conversation.dart';
import 'package:recomeco/features/assistant/presentation/assistant_notice.dart';
import 'package:recomeco/features/assistant/presentation/chat_bubble.dart';

import '../../../helpers/fake_assistant_gateway.dart';
import '../../../helpers/test_app.dart';

/// Gateway cuja resposta só termina quando o teste liberar.
class _ControlledAssistantGateway extends FakeAssistantGateway {
  final Completer<String> _reply = Completer<String>();

  void completeReply(String text) => _reply.complete(text);

  @override
  Future<String> generateReply({
    required String systemInstruction,
    required List<ChatMessage> messages,
  }) {
    replyCalls.add((
      systemInstruction: systemInstruction,
      messages: List.unmodifiable(messages),
    ));
    return _reply.future;
  }
}

void main() {
  const user = AppUser(uid: 'usuario-1', email: 'usuario@exemplo.com');
  const emptyMessage =
      'Quando bater a vontade ou surgir uma dúvida, comece uma conversa.';

  Conversation conversation({
    String id = 'conversa-1',
    String title = 'Vontade de fumar',
    int messageCount = 2,
    DateTime? lastMessageAt,
  }) {
    return Conversation(
      id: id,
      title: title,
      summary: '',
      messageCount: messageCount,
      createdAt: lastMessageAt,
      lastMessageAt: lastMessageAt,
    );
  }

  ChatMessage message({
    required String id,
    required ChatRole role,
    required String text,
    DateTime? createdAt,
  }) {
    return ChatMessage(id: id, role: role, text: text, createdAt: createdAt);
  }

  Future<TestRepositories> pumpApp(
    WidgetTester tester, {
    Map<String, List<Conversation>>? conversations,
    Map<String, Map<String, List<ChatMessage>>>? messages,
    AppFailure? conversationFailure,
    FakeAssistantGateway? assistantGateway,
  }) {
    return pumpTestApp(
      tester,
      initialUser: user,
      profiles: {'usuario-1': sampleCompleteProfile},
      conversations: conversations,
      messages: messages,
      conversationFailure: conversationFailure,
      assistantGateway: assistantGateway,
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

  IconButton sendButton(WidgetTester tester) {
    return tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.send),
    );
  }

  Future<void> openAssistant(WidgetTester tester) async {
    await tester.tap(navigationBarText('Assistente'));
    await tester.pumpAndSettle();
  }

  Future<void> openNewConversation(WidgetTester tester) async {
    await tester.tap(find.text('Nova conversa'));
    await tester.pumpAndSettle();
  }

  Future<void> sendMessage(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();
  }

  testWidgets('sem conversas mostra o aviso e o estado vazio', (tester) async {
    await pumpApp(tester);
    await openAssistant(tester);

    expect(find.byType(AssistantNotice), findsOneWidget);
    expect(find.text(emptyMessage), findsOneWidget);
    expect(find.byType(ChatBubble), findsNothing);
  });

  testWidgets('o aviso traz os contatos de emergência e a idade mínima', (
    tester,
  ) async {
    await pumpApp(tester);
    await openAssistant(tester);

    final notice = tester.widget<Text>(
      find.descendant(
        of: find.byType(AssistantNotice),
        matching: find.byType(Text),
      ),
    );
    final text = notice.data ?? '';

    expect(text, contains('CVV'));
    expect(text, contains('188'));
    expect(text, contains('SAMU'));
    expect(text, contains('192'));
    expect(text, contains('18 anos'));
  });

  testWidgets('conversa sem mensagens não aparece na lista', (tester) async {
    await pumpApp(
      tester,
      conversations: {
        'usuario-1': [
          conversation(id: 'vazia', title: 'Conversa vazia', messageCount: 0),
          conversation(
            id: 'com-mensagens',
            title: 'Conversa com mensagens',
            lastMessageAt: DateTime(2026, 1, 5),
          ),
        ],
      },
    );
    await openAssistant(tester);

    expect(find.text('Conversa com mensagens'), findsOneWidget);
    expect(find.text('Conversa vazia'), findsNothing);
  });

  testWidgets('a lista mostra as conversas e abre a escolhida', (tester) async {
    final date = DateTime(2026, 1, 5);

    await pumpApp(
      tester,
      conversations: {
        'usuario-1': [
          conversation(
            id: 'conversa-1',
            title: 'Primeira conversa',
            lastMessageAt: date,
          ),
          conversation(
            id: 'conversa-2',
            title: 'Segunda conversa',
            lastMessageAt: DateTime(2026, 1, 4),
          ),
          conversation(id: 'conversa-3', title: 'Sem data'),
        ],
      },
      messages: {
        'usuario-1': {
          'conversa-2': [
            message(
              id: 'm1',
              role: ChatRole.user,
              text: 'Mensagem da segunda.',
              createdAt: DateTime(2026, 1, 4, 10),
            ),
            message(
              id: 'm2',
              role: ChatRole.model,
              text: 'Resposta da segunda.',
              createdAt: DateTime(2026, 1, 4, 10, 1),
            ),
          ],
        },
      },
    );
    await openAssistant(tester);

    final localizations = MaterialLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    expect(find.text('Primeira conversa'), findsOneWidget);
    expect(find.text('Segunda conversa'), findsOneWidget);
    expect(find.text('Sem data'), findsOneWidget);
    expect(find.text(localizations.formatCompactDate(date)), findsOneWidget);
    expect(find.text('Agora'), findsOneWidget);

    await tester.tap(find.text('Segunda conversa'));
    await tester.pumpAndSettle();

    expect(appBarText('Assistente'), findsOneWidget);
    expect(find.text('Mensagem da segunda.'), findsOneWidget);
    expect(find.text('Resposta da segunda.'), findsOneWidget);
    expect(find.byType(AssistantNotice), findsOneWidget);

    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Você: Mensagem da segunda.'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Assistente: Resposta da segunda.'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('erro ao carregar a lista mostra a mensagem e recupera', (
    tester,
  ) async {
    final repositories = await pumpApp(
      tester,
      conversationFailure: const AppFailure('Sem conexão com as conversas.'),
    );
    await openAssistant(tester);

    expect(find.text('Sem conexão com as conversas.'), findsOneWidget);

    repositories.conversation.failure = null;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text(emptyMessage), findsOneWidget);
  });

  testWidgets('excluir pede confirmação e respeita a escolha', (tester) async {
    final repositories = await pumpApp(
      tester,
      conversations: {
        'usuario-1': [
          conversation(
            id: 'conversa-1',
            title: 'Conversa para excluir',
            lastMessageAt: DateTime(2026, 1, 5),
          ),
        ],
      },
    );
    await openAssistant(tester);

    await tester.longPress(find.text('Conversa para excluir'));
    await tester.pumpAndSettle();

    expect(find.text('Excluir conversa?'), findsOneWidget);
    expect(
      find.text('Esta conversa e todas as mensagens serão apagadas.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Conversa para excluir'), findsOneWidget);
    expect(
      repositories.conversation.calls,
      isNot(contains('deleteConversation')),
    );

    await tester.longPress(find.text('Conversa para excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(repositories.conversation.calls, contains('deleteConversation'));
    expect(find.text('Conversa para excluir'), findsNothing);
    expect(find.text(emptyMessage), findsOneWidget);
  });

  testWidgets('nova conversa envia a mensagem e mostra a resposta', (
    tester,
  ) async {
    final repositories = await pumpApp(tester);
    await openAssistant(tester);
    await openNewConversation(tester);

    await sendMessage(tester, 'Quero parar de fumar.');

    expect(find.text('Quero parar de fumar.'), findsOneWidget);
    expect(find.text('Resposta do assistente.'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(
      repositories.conversation.conversationsFor('usuario-1'),
      hasLength(1),
    );
  });

  testWidgets('o botão de enviar fica desativado com o campo vazio', (
    tester,
  ) async {
    await pumpApp(tester);
    await openAssistant(tester);
    await openNewConversation(tester);

    expect(sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Olá.');
    await tester.pump();

    expect(sendButton(tester).onPressed, isNotNull);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();

    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('enviar numa conversa existente não cria outra', (tester) async {
    final repositories = await pumpApp(
      tester,
      conversations: {
        'usuario-1': [
          conversation(
            id: 'conversa-1',
            title: 'Conversa existente',
            lastMessageAt: DateTime(2026, 1, 5),
          ),
        ],
      },
      messages: {
        'usuario-1': {
          'conversa-1': [
            message(
              id: 'm1',
              role: ChatRole.user,
              text: 'Mensagem antiga.',
              createdAt: DateTime(2026, 1, 5, 10),
            ),
            message(
              id: 'm2',
              role: ChatRole.model,
              text: 'Resposta antiga.',
              createdAt: DateTime(2026, 1, 5, 10, 1),
            ),
          ],
        },
      },
    );
    await openAssistant(tester);
    await tester.tap(find.text('Conversa existente'));
    await tester.pumpAndSettle();

    await sendMessage(tester, 'Nova mensagem.');

    expect(
      repositories.conversation.calls,
      isNot(contains('createConversation')),
    );
    expect(
      repositories.conversation.conversationsFor('usuario-1'),
      hasLength(1),
    );
    expect(
      repositories.conversation.messagesFor('usuario-1', 'conversa-1'),
      hasLength(4),
    );
    expect(find.text('Nova mensagem.'), findsOneWidget);
  });

  testWidgets('falha do Gemini permite tentar novamente sem duplicar', (
    tester,
  ) async {
    final gateway = FakeAssistantGateway(
      failure: const AppFailure('Falha do assistente.'),
    );
    final repositories = await pumpApp(tester, assistantGateway: gateway);
    await openAssistant(tester);
    await openNewConversation(tester);

    await sendMessage(tester, 'Quero parar de fumar.');

    expect(find.text('Quero parar de fumar.'), findsOneWidget);
    expect(find.text('O assistente não respondeu.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);

    final conversationId = repositories.conversation
        .conversationsFor('usuario-1')
        .single
        .id;
    expect(
      repositories.conversation.messagesFor('usuario-1', conversationId),
      hasLength(1),
    );

    gateway
      ..failure = null
      ..reply = 'Resposta recuperada.';

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Resposta recuperada.'), findsOneWidget);
    expect(find.text('Quero parar de fumar.'), findsOneWidget);
    final messages = repositories.conversation.messagesFor(
      'usuario-1',
      conversationId,
    );
    expect(messages, hasLength(2));
    expect(
      messages.where((message) => message.role == ChatRole.user),
      hasLength(1),
    );
  });

  testWidgets('mostra a bolha Escrevendo durante o envio', (tester) async {
    final gateway = _ControlledAssistantGateway();
    await pumpApp(tester, assistantGateway: gateway);
    await openAssistant(tester);
    await openNewConversation(tester);

    await tester.enterText(find.byType(TextField), 'Mensagem lenta.');
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Escrevendo…'), findsOneWidget);
    expect(find.text('Mensagem lenta.'), findsOneWidget);

    gateway.completeReply('Resposta controlada.');
    await tester.pumpAndSettle();

    expect(find.text('Escrevendo…'), findsNothing);
    expect(find.text('Mensagem lenta.'), findsOneWidget);
    expect(find.text('Resposta controlada.'), findsOneWidget);
  });

  testWidgets('a lista e o chat não geram overflow em tela pequena', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(
      tester,
      conversations: {
        'usuario-1': [
          conversation(
            id: 'conversa-1',
            title: 'Uma conversa com um título bem comprido para o teste',
            lastMessageAt: DateTime(2026, 1, 5),
          ),
        ],
      },
      messages: {
        'usuario-1': {
          'conversa-1': [
            message(
              id: 'm1',
              role: ChatRole.user,
              text:
                  'Uma mensagem do usuário razoavelmente longa para ocupar '
                  'bastante espaço na tela.',
              createdAt: DateTime(2026, 1, 5, 10),
            ),
            message(
              id: 'm2',
              role: ChatRole.model,
              text:
                  'Uma resposta do assistente também longa, para verificar a '
                  'quebra de linha no espaço disponível.',
              createdAt: DateTime(2026, 1, 5, 10, 1),
            ),
          ],
        },
      },
    );

    await openAssistant(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.textContaining('Uma conversa com um título'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
