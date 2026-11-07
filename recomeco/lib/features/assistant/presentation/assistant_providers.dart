import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../data/firestore_conversation_repository.dart';
import '../data/gemini_assistant_gateway.dart';
import '../domain/assistant_gateway.dart';
import '../domain/assistant_instructions.dart';
import '../domain/assistant_service.dart';
import '../domain/chat_message.dart';
import '../domain/conversation.dart';
import '../domain/conversation_repository.dart';

/// Repositório de conversas usado pela aplicação.
final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  return FirestoreConversationRepository(FirebaseFirestore.instance);
});

/// Gateway do assistente usado pela aplicação.
final assistantGatewayProvider = Provider<AssistantGateway>((ref) {
  return const GeminiAssistantGateway();
});

/// Serviço que orquestra o assistente.
final assistantServiceProvider = Provider<AssistantService>((ref) {
  return AssistantService(
    conversationRepository: ref.watch(conversationRepositoryProvider),
    assistantGateway: ref.watch(assistantGatewayProvider),
  );
});

/// Conversas do usuário autenticado, da mais recente para a mais antiga.
final conversationsProvider = StreamProvider<List<Conversation>>((ref) async* {
  final uid = ref.watch(authStateProvider.select((state) => state.value?.uid));
  if (uid == null) {
    yield const <Conversation>[];
    return;
  }

  yield* ref.watch(conversationRepositoryProvider).watchConversations(uid);
}, retry: (retryCount, error) => null);

/// Mensagens de uma conversa, da mais antiga para a mais recente.
final messagesProvider = StreamProvider.family<List<ChatMessage>, String>((
  ref,
  conversationId,
) async* {
  final uid = ref.watch(authStateProvider.select((state) => state.value?.uid));
  if (uid == null) {
    yield const <ChatMessage>[];
    return;
  }

  yield* ref
      .watch(conversationRepositoryProvider)
      .watchMessages(uid, conversationId);
}, retry: (retryCount, error) => null);

/// Contexto do usuário usado para personalizar o assistente.
final assistantContextProvider = Provider<AssistantContext?>((ref) {
  final progress = ref.watch(progressSummaryProvider).value;
  if (progress == null) {
    return null;
  }

  return AssistantContext(
    daysWithoutSmoking: progress.daysWithoutSmoking,
    cigarettesAvoided: progress.cigarettesAvoided,
    relapseCount: progress.relapseCount,
  );
});
