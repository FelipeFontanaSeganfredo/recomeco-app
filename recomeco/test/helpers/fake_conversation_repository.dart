import 'dart:async';

import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/assistant/domain/chat_message.dart';
import 'package:recomeco/features/assistant/domain/conversation.dart';
import 'package:recomeco/features/assistant/domain/conversation_repository.dart';

/// Repositório de conversas em memória usado nos testes.
class FakeConversationRepository implements ConversationRepository {
  FakeConversationRepository({
    Map<String, List<Conversation>>? conversations,
    Map<String, Map<String, List<ChatMessage>>>? messages,
    this.failure,
    DateTime Function()? clock,
  }) : _conversations = {
         for (final entry in (conversations ?? const {}).entries)
           entry.key: [...entry.value],
       },
       _messages = {
         for (final user in (messages ?? const {}).entries)
           user.key: {
             for (final conversation in user.value.entries)
               conversation.key: [...conversation.value],
           },
       },
       _clock = clock ?? DateTime.now;

  final Map<String, List<Conversation>> _conversations;
  final Map<String, Map<String, List<ChatMessage>>> _messages;
  final DateTime Function() _clock;

  /// Falha configurável aplicada às operações do repositório.
  AppFailure? failure;

  /// Nomes das operações chamadas, na ordem em que ocorreram.
  final List<String> calls = <String>[];

  final StreamController<void> _changes = StreamController<void>.broadcast();

  int _nextConversationId = 1;
  int _nextMessageId = 1;
  DateTime? _lastTimestamp;

  /// Conversas do usuário, da mais recente para a mais antiga.
  List<Conversation> conversationsFor(String uid) {
    return List.unmodifiable(_sortedConversations(uid));
  }

  /// Mensagens da conversa, da mais antiga para a mais recente.
  List<ChatMessage> messagesFor(String uid, String conversationId) {
    return List.unmodifiable(_sortedMessages(uid, conversationId));
  }

  Future<void> dispose() => _changes.close();

  @override
  Stream<List<Conversation>> watchConversations(String uid) async* {
    calls.add('watchConversations');
    _failIfConfigured();
    yield _sortedConversations(uid);

    await for (final _ in _changes.stream) {
      _failIfConfigured();
      yield _sortedConversations(uid);
    }
  }

  @override
  Stream<List<ChatMessage>> watchMessages(
    String uid,
    String conversationId,
  ) async* {
    calls.add('watchMessages');
    _failIfConfigured();
    yield _sortedMessages(uid, conversationId);

    await for (final _ in _changes.stream) {
      _failIfConfigured();
      yield _sortedMessages(uid, conversationId);
    }
  }

  @override
  Future<Conversation?> fetchConversation(
    String uid,
    String conversationId,
  ) async {
    calls.add('fetchConversation');
    _failIfConfigured();
    return _findConversation(uid, conversationId);
  }

  @override
  Future<List<ChatMessage>> fetchRecentMessages(
    String uid,
    String conversationId, {
    required int limit,
  }) async {
    calls.add('fetchRecentMessages');
    _failIfConfigured();
    final messages = _sortedMessages(uid, conversationId);
    if (limit <= 0 || messages.isEmpty) {
      return const <ChatMessage>[];
    }
    final start = messages.length > limit ? messages.length - limit : 0;
    return messages.sublist(start);
  }

  @override
  Future<String> createConversation(String uid, {required String title}) async {
    calls.add('createConversation');
    _failIfConfigured();
    final now = _now();
    final id = 'conversa-${_nextConversationId++}';
    final conversation = Conversation(
      id: id,
      title: title,
      summary: '',
      messageCount: 0,
      createdAt: now,
      lastMessageAt: now,
    );
    final conversations = _conversations[uid] ??= <Conversation>[];
    conversations.add(conversation);
    _changes.add(null);
    return id;
  }

  @override
  Future<void> addMessage(
    String uid,
    String conversationId, {
    required ChatRole role,
    required String text,
  }) async {
    calls.add('addMessage');
    _failIfConfigured();
    final now = _now();
    final message = ChatMessage(
      id: 'mensagem-${_nextMessageId++}',
      role: role,
      text: text,
      createdAt: now,
    );
    final userMessages = _messages[uid] ??= <String, List<ChatMessage>>{};
    final messages = userMessages[conversationId] ??= <ChatMessage>[];
    messages.add(message);

    final conversations = _conversations[uid];
    if (conversations != null) {
      final index = conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (index >= 0) {
        conversations[index] = conversations[index].copyWith(
          messageCount: conversations[index].messageCount + 1,
          lastMessageAt: now,
        );
      }
    }

    _changes.add(null);
  }

  @override
  Future<void> updateSummary(
    String uid,
    String conversationId,
    String summary,
  ) async {
    calls.add('updateSummary');
    _failIfConfigured();
    final conversations = _conversations[uid];
    if (conversations != null) {
      final index = conversations.indexWhere(
        (conversation) => conversation.id == conversationId,
      );
      if (index >= 0) {
        conversations[index] = conversations[index].copyWith(summary: summary);
      }
    }
    _changes.add(null);
  }

  @override
  Future<void> deleteConversation(String uid, String conversationId) async {
    calls.add('deleteConversation');
    _failIfConfigured();
    _conversations[uid]?.removeWhere(
      (conversation) => conversation.id == conversationId,
    );
    _messages[uid]?.remove(conversationId);
    _changes.add(null);
  }

  Conversation? _findConversation(String uid, String conversationId) {
    final conversations = _conversations[uid];
    if (conversations == null) {
      return null;
    }
    for (final conversation in conversations) {
      if (conversation.id == conversationId) {
        return conversation;
      }
    }
    return null;
  }

  List<Conversation> _sortedConversations(String uid) {
    final conversations = [...?_conversations[uid]];
    conversations.sort((a, b) {
      final aTime = a.lastMessageAt;
      final bTime = b.lastMessageAt;
      if (aTime == null && bTime == null) {
        return b.id.compareTo(a.id);
      }
      if (aTime == null) {
        return 1;
      }
      if (bTime == null) {
        return -1;
      }
      final result = bTime.compareTo(aTime);
      return result != 0 ? result : b.id.compareTo(a.id);
    });
    return conversations;
  }

  List<ChatMessage> _sortedMessages(String uid, String conversationId) {
    final messages = [...?_messages[uid]?[conversationId]];
    messages.sort((a, b) {
      final aTime = a.createdAt;
      final bTime = b.createdAt;
      if (aTime == null && bTime == null) {
        return a.id.compareTo(b.id);
      }
      if (aTime == null) {
        return -1;
      }
      if (bTime == null) {
        return 1;
      }
      final result = aTime.compareTo(bTime);
      return result != 0 ? result : a.id.compareTo(b.id);
    });
    return messages;
  }

  DateTime _now() {
    final now = _clock();
    final previous = _lastTimestamp;
    final value = previous != null && !now.isAfter(previous)
        ? previous.add(const Duration(microseconds: 1))
        : now;
    _lastTimestamp = value;
    return value;
  }

  void _failIfConfigured() {
    final configuredFailure = failure;
    if (configuredFailure != null) {
      throw configuredFailure;
    }
  }
}
