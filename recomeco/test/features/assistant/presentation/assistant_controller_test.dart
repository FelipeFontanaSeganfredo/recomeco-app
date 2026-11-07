import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/auth/presentation/auth_providers.dart';
import 'package:recomeco/features/assistant/domain/assistant_instructions.dart';
import 'package:recomeco/features/assistant/domain/chat_message.dart';
import 'package:recomeco/features/assistant/presentation/assistant_controller.dart';
import 'package:recomeco/features/assistant/presentation/assistant_providers.dart';

import '../../../helpers/fake_assistant_gateway.dart';
import '../../../helpers/fake_conversation_repository.dart';

void main() {
  const uid = 'usuario-1';
  const user = AppUser(uid: uid, email: 'usuario@exemplo.com');
  const context = AssistantContext(
    daysWithoutSmoking: 12,
    cigarettesAvoided: 144,
    relapseCount: 2,
  );

  Future<ProviderContainer> createContainer({
    AppUser? currentUser = user,
    AssistantContext? assistantContext = context,
    required FakeConversationRepository repository,
    required FakeAssistantGateway gateway,
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        authStateProvider.overrideWithValue(AsyncData<AppUser?>(currentUser)),
        assistantContextProvider.overrideWithValue(assistantContext),
        conversationRepositoryProvider.overrideWithValue(repository),
        assistantGatewayProvider.overrideWithValue(gateway),
      ],
    );
    await container.read(assistantControllerProvider.future);
    return container;
  }

  group('AssistantController', () {
    test('sends a message successfully', () async {
      final repository = FakeConversationRepository();
      addTearDown(repository.dispose);
      final gateway = FakeAssistantGateway();
      final container = await createContainer(
        repository: repository,
        gateway: gateway,
      );
      final controller = container.read(assistantControllerProvider.notifier);

      final id = await controller.send(text: 'Quero parar de fumar.');

      expect(id, isNotNull);
      expect(repository.messagesFor(uid, id!).map((message) => message.role), [
        ChatRole.user,
        ChatRole.model,
      ]);
      expect(
        container.read(assistantControllerProvider),
        isA<AsyncData<void>>(),
      );
    });

    test('preserves the conversation id when the reply fails', () async {
      final repository = FakeConversationRepository();
      addTearDown(repository.dispose);
      final gateway = FakeAssistantGateway();
      final container = await createContainer(
        repository: repository,
        gateway: gateway,
      );
      final controller = container.read(assistantControllerProvider.notifier);
      gateway.failure = const AppFailure('Falha do assistente.');

      final id = await controller.send(text: 'Quero parar de fumar.');

      expect(id, isNotNull);
      final state = container.read(assistantControllerProvider);
      expect(state, isA<AsyncError<void>>());
      final failure = state.error;
      expect(failure, isA<AssistantSendFailure>());
      expect((failure! as AssistantSendFailure).conversationId, id);
      expect(repository.messagesFor(uid, id!).single.role, ChatRole.user);
    });

    test(
      'retries generating the reply without duplicating the message',
      () async {
        final repository = FakeConversationRepository();
        addTearDown(repository.dispose);
        final gateway = FakeAssistantGateway();
        final container = await createContainer(
          repository: repository,
          gateway: gateway,
        );
        final controller = container.read(assistantControllerProvider.notifier);
        gateway.failure = const AppFailure('Falha do assistente.');

        final id = (await controller.send(text: 'Quero parar de fumar.'))!;

        gateway.failure = null;
        gateway.reply = 'Resposta recuperada.';
        await controller.retry(id);

        final messages = repository.messagesFor(uid, id);
        expect(messages, hasLength(2));
        expect(
          messages.where((message) => message.role == ChatRole.user),
          hasLength(1),
        );
        expect(messages.last.text, 'Resposta recuperada.');
        expect(
          container.read(assistantControllerProvider),
          isA<AsyncData<void>>(),
        );
      },
    );

    test('deletes the conversation', () async {
      final repository = FakeConversationRepository();
      addTearDown(repository.dispose);
      final gateway = FakeAssistantGateway();
      final container = await createContainer(
        repository: repository,
        gateway: gateway,
      );
      final controller = container.read(assistantControllerProvider.notifier);

      final id = (await controller.send(text: 'Quero parar de fumar.'))!;
      await controller.deleteConversation(id);

      expect(repository.conversationsFor(uid), isEmpty);
      expect(repository.messagesFor(uid, id), isEmpty);
      expect(
        container.read(assistantControllerProvider),
        isA<AsyncData<void>>(),
      );
    });

    test('throws when there is no authenticated user', () async {
      final repository = FakeConversationRepository();
      addTearDown(repository.dispose);
      final gateway = FakeAssistantGateway();
      final container = await createContainer(
        currentUser: null,
        repository: repository,
        gateway: gateway,
      );
      final controller = container.read(assistantControllerProvider.notifier);

      await expectLater(
        controller.send(text: 'Olá.'),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.message,
            'message',
            'Sua sessão expirou. Entre novamente.',
          ),
        ),
      );
      expect(repository.calls, isEmpty);
    });

    test('throws when the assistant context is not available', () async {
      final repository = FakeConversationRepository();
      addTearDown(repository.dispose);
      final gateway = FakeAssistantGateway();
      final container = await createContainer(
        assistantContext: null,
        repository: repository,
        gateway: gateway,
      );
      final controller = container.read(assistantControllerProvider.notifier);

      await expectLater(
        controller.send(text: 'Olá.'),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.message,
            'message',
            'Sua sessão expirou. Entre novamente.',
          ),
        ),
      );
      expect(repository.calls, isEmpty);
    });
  });
}
