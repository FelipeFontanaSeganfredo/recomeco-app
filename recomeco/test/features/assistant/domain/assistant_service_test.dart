import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/assistant/domain/assistant_instructions.dart';
import 'package:recomeco/features/assistant/domain/assistant_service.dart';
import 'package:recomeco/features/assistant/domain/chat_message.dart';
import 'package:recomeco/features/assistant/domain/conversation.dart';

import '../../../helpers/fake_assistant_gateway.dart';
import '../../../helpers/fake_conversation_repository.dart';

void main() {
  const uid = 'usuario-1';
  const conversationId = 'conversa-1';
  const context = AssistantContext(
    daysWithoutSmoking: 12,
    cigarettesAvoided: 144,
    relapseCount: 2,
  );

  ChatMessage message(
    String id,
    ChatRole role,
    String text, {
    DateTime? createdAt,
  }) {
    return ChatMessage(id: id, role: role, text: text, createdAt: createdAt);
  }

  List<ChatMessage> alternatingMessages(int count) {
    return [
      for (var index = 0; index < count; index++)
        message(
          'mensagem-${index.toString().padLeft(2, '0')}',
          index.isEven ? ChatRole.user : ChatRole.model,
          'Mensagem $index',
          createdAt: DateTime(2026, 1, 1, 0, 0, index),
        ),
    ];
  }

  Conversation conversation({
    String id = conversationId,
    String title = 'Conversa',
    String summary = '',
    int messageCount = 0,
  }) {
    return Conversation(
      id: id,
      title: title,
      summary: summary,
      messageCount: messageCount,
    );
  }

  late FakeConversationRepository repository;
  late FakeAssistantGateway gateway;
  late AssistantService service;

  void setUpService({
    List<Conversation>? conversations,
    Map<String, List<ChatMessage>>? messages,
  }) {
    repository = FakeConversationRepository(
      conversations: {uid: conversations ?? <Conversation>[]},
      messages: {uid: messages ?? <String, List<ChatMessage>>{}},
    );
    gateway = FakeAssistantGateway();
    service = AssistantService(
      conversationRepository: repository,
      assistantGateway: gateway,
    );
  }

  tearDown(() => repository.dispose());

  group('titleFromMessage', () {
    test('trims a short message', () {
      setUpService();

      expect(
        service.titleFromMessage('  Como lidar com a vontade?  '),
        'Como lidar com a vontade?',
      );
    });

    test('cuts a long message and adds an ellipsis', () {
      setUpService();
      final longText = 'a'.padRight(80, 'a');

      final title = service.titleFromMessage(longText);

      expect(title.length, AssistantService.maxTitleLength);
      expect(title, endsWith('…'));
    });

    test('removes line breaks', () {
      setUpService();

      expect(
        service.titleFromMessage('Primeira linha\nSegunda linha\r\nTerceira'),
        'Primeira linha Segunda linha Terceira',
      );
    });
  });

  group('messagesForModel', () {
    test('drops the messages before the first user message', () {
      setUpService();
      final messages = [
        message('1', ChatRole.model, 'Olá!'),
        message('2', ChatRole.user, 'Quero parar de fumar.'),
        message('3', ChatRole.model, 'Vamos lá.'),
      ];

      expect(service.messagesForModel(messages), [messages[1], messages[2]]);
    });

    test('returns an empty list for an empty conversation', () {
      setUpService();

      expect(service.messagesForModel(const []), isEmpty);
    });

    test('returns an empty list when there is no user message', () {
      setUpService();
      final messages = [
        message('1', ChatRole.model, 'Olá!'),
        message('2', ChatRole.model, 'Tudo bem?'),
      ];

      expect(service.messagesForModel(messages), isEmpty);
    });
  });

  group('shouldSummarize', () {
    test('returns true at the interval, for even and odd totals', () {
      setUpService();

      expect(service.shouldSummarize(0), isFalse);
      expect(service.shouldSummarize(1), isFalse);
      expect(service.shouldSummarize(9), isFalse);
      expect(service.shouldSummarize(10), isTrue);
      expect(service.shouldSummarize(11), isTrue);
      expect(service.shouldSummarize(12), isFalse);
      expect(service.shouldSummarize(20), isTrue);
      expect(service.shouldSummarize(21), isTrue);
    });
  });

  group('sendMessage', () {
    test('creates a conversation only when there is no identifier', () async {
      setUpService();

      final id = await service.sendMessage(
        uid: uid,
        text: 'Quero parar de fumar.',
        context: context,
      );

      expect(repository.calls, contains('createConversation'));
      expect(id, isNotEmpty);
      expect(
        repository.conversationsFor(uid).single.title,
        'Quero parar de fumar.',
      );
    });

    test('uses the given conversation without creating another', () async {
      setUpService(conversations: [conversation()]);

      final id = await service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: 'Já estou nesta conversa.',
        context: context,
      );

      expect(id, conversationId);
      expect(repository.calls, isNot(contains('createConversation')));
      expect(repository.conversationsFor(uid), hasLength(1));
    });

    test('stores the user message and then the reply', () async {
      setUpService(conversations: [conversation()]);
      gateway.reply = 'Resposta personalizada.';

      await service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: '  Estou com vontade de fumar.  ',
        context: context,
      );

      final messages = repository.messagesFor(uid, conversationId);
      expect(messages.map((item) => item.role), [
        ChatRole.user,
        ChatRole.model,
      ]);
      expect(messages.first.text, 'Estou com vontade de fumar.');
      expect(messages.last.text, 'Resposta personalizada.');
      expect(gateway.replyCalls.single.messages.map((item) => item.role), [
        ChatRole.user,
      ]);
    });

    test('does not store anything for empty or too long messages', () async {
      setUpService();

      await expectLater(
        service.sendMessage(uid: uid, text: '   ', context: context),
        throwsA(isA<AppFailure>()),
      );
      await expectLater(
        service.sendMessage(
          uid: uid,
          text: 'a'.padRight(AssistantService.maxMessageLength + 1, 'a'),
          context: context,
        ),
        throwsA(isA<AppFailure>()),
      );

      expect(repository.calls, isEmpty);
    });

    test('keeps the user message when the assistant fails', () async {
      setUpService(conversations: [conversation()]);
      gateway.failure = const AppFailure('Falha do assistente.');

      await expectLater(
        service.sendMessage(
          uid: uid,
          conversationId: conversationId,
          text: 'Olá.',
          context: context,
        ),
        throwsA(
          isA<AssistantSendFailure>().having(
            (failure) => failure.conversationId,
            'conversationId',
            conversationId,
          ),
        ),
      );

      final messages = repository.messagesFor(uid, conversationId);
      expect(messages, hasLength(1));
      expect(messages.single.role, ChatRole.user);
      expect(repository.calls, isNot(contains('updateSummary')));
    });

    test('sends at most the recent messages to the model', () async {
      setUpService(
        conversations: [conversation(messageCount: 13)],
        messages: {conversationId: alternatingMessages(13)},
      );

      await service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: 'Nova mensagem.',
        context: context,
      );

      final sent = gateway.replyCalls.single.messages;
      expect(sent, hasLength(AssistantService.recentMessagesLimit));
      expect(sent.first.role, ChatRole.user);
    });

    test('generates a summary at the right interval', () async {
      setUpService(
        conversations: [conversation(messageCount: 8)],
        messages: {conversationId: alternatingMessages(8)},
      );
      gateway.summary = 'Resumo gerado.';

      await service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: 'Mais uma mensagem.',
        context: context,
      );

      expect(gateway.summaryCalls, hasLength(1));
      expect(gateway.summaryCalls.single.previousSummary, isEmpty);
      expect(repository.conversationsFor(uid).single.summary, 'Resumo gerado.');
    });

    test('does not generate a summary outside the interval', () async {
      setUpService(
        conversations: [conversation(messageCount: 7)],
        messages: {conversationId: alternatingMessages(7)},
      );

      await service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: 'Mais uma mensagem.',
        context: context,
      );

      expect(gateway.summaryCalls, isEmpty);
      expect(repository.calls, isNot(contains('updateSummary')));
    });

    test('ignores a summary failure', () async {
      setUpService(
        conversations: [conversation(messageCount: 8)],
        messages: {conversationId: alternatingMessages(8)},
      );
      gateway.summaryFailure = const AppFailure('Falha no resumo.');

      await service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: 'Mais uma mensagem.',
        context: context,
      );

      expect(gateway.summaryCalls, hasLength(1));
      expect(
        repository.messagesFor(uid, conversationId).map((item) => item.role),
        containsAllInOrder([ChatRole.user, ChatRole.model]),
      );
      expect(repository.conversationsFor(uid).single.summary, isEmpty);
    });

    test('uses the existing summary in the system instruction', () async {
      setUpService(
        conversations: [conversation(summary: 'Já falamos sobre o trabalho.')],
      );

      await service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: 'Voltei.',
        context: context,
      );

      final instruction = gateway.replyCalls.single.systemInstruction;
      expect(instruction, contains('Resumo da conversa até aqui:'));
      expect(instruction, contains('Já falamos sobre o trabalho.'));
    });
  });

  group('generateReplyFor', () {
    test('does not duplicate the user message', () async {
      setUpService(
        conversations: [conversation(messageCount: 1)],
        messages: {
          conversationId: [
            message(
              'mensagem-1',
              ChatRole.user,
              'Quero parar de fumar.',
              createdAt: DateTime(2026, 1, 1),
            ),
          ],
        },
      );

      await service.generateReplyFor(
        uid: uid,
        conversationId: conversationId,
        context: context,
      );

      final messages = repository.messagesFor(uid, conversationId);
      expect(messages, hasLength(2));
      expect(
        messages.where((item) => item.role == ChatRole.user),
        hasLength(1),
      );
      expect(
        gateway.replyCalls.single.messages.where(
          (item) => item.role == ChatRole.user,
        ),
        hasLength(1),
      );
      expect(repository.calls, isNot(contains('createConversation')));
    });
  });
}
