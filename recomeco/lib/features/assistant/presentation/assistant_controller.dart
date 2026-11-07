import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/assistant_instructions.dart';
import '../domain/assistant_service.dart';
import 'assistant_providers.dart';

export '../domain/assistant_service.dart' show AssistantSendFailure;

/// Executa as operações do assistente e expõe o andamento delas.
final assistantControllerProvider =
    AsyncNotifierProvider<AssistantController, void>(AssistantController.new);

class AssistantController extends AsyncNotifier<void> {
  AssistantService get _service => ref.read(assistantServiceProvider);

  @override
  Future<void> build() async {}

  /// Envia uma mensagem e devolve o id da conversa usada.
  Future<String?> send({String? conversationId, required String text}) async {
    state = const AsyncLoading();
    try {
      final (uid, context) = _requireSession();
      final activeConversationId = await _service.sendMessage(
        uid: uid,
        conversationId: conversationId,
        text: text,
        context: context,
      );
      state = const AsyncData<void>(null);
      return activeConversationId;
    } on AssistantSendFailure catch (failure, stackTrace) {
      state = AsyncError(failure, stackTrace);
      return failure.conversationId;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  /// Gera novamente a resposta do assistente para a conversa.
  Future<void> retry(String conversationId) async {
    state = const AsyncLoading();
    try {
      final (uid, context) = _requireSession();
      await _service.generateReplyFor(
        uid: uid,
        conversationId: conversationId,
        context: context,
      );
      state = const AsyncData<void>(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  /// Exclui a conversa e as mensagens dela.
  Future<void> deleteConversation(String conversationId) async {
    state = const AsyncLoading();
    try {
      final (uid, _) = _requireSession();
      await ref
          .read(conversationRepositoryProvider)
          .deleteConversation(uid, conversationId);
      state = const AsyncData<void>(null);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  (String, AssistantContext) _requireSession() {
    final uid = ref.read(authStateProvider).value?.uid;
    final context = ref.read(assistantContextProvider);
    if (uid == null || context == null) {
      throw const AppFailure('Sua sessão expirou. Entre novamente.');
    }
    return (uid, context);
  }
}
