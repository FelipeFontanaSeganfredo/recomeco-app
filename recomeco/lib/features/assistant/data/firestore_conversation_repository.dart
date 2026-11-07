import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_guard.dart';
import '../domain/chat_message.dart';
import '../domain/conversation.dart';
import '../domain/conversation_repository.dart';
import 'chat_message_mapper.dart';
import 'conversation_mapper.dart';

/// Implementação de [ConversationRepository] baseada no Cloud Firestore.
class FirestoreConversationRepository implements ConversationRepository {
  FirestoreConversationRepository(this._firestore);

  static const _invalidDataMessage =
      'Os dados das suas conversas estão inválidos.';

  /// Tamanho máximo de cada lote de exclusão de mensagens.
  static const _deleteBatchSize = 400;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _conversations(String uid) {
    return _firestore.collection('users').doc(uid).collection('conversations');
  }

  DocumentReference<Map<String, dynamic>> _conversation(
    String uid,
    String conversationId,
  ) {
    return _conversations(uid).doc(conversationId);
  }

  CollectionReference<Map<String, dynamic>> _messages(
    String uid,
    String conversationId,
  ) {
    return _conversation(uid, conversationId).collection('messages');
  }

  @override
  Stream<List<Conversation>> watchConversations(String uid) {
    final snapshots = _conversations(uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => ConversationMapper.fromFirestore(
                  document.id,
                  document.data(),
                ),
              )
              .toList(),
        );

    return guardFirestoreStream(
      snapshots,
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String uid, String conversationId) {
    final snapshots = _messages(uid, conversationId)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => ChatMessageMapper.fromFirestore(
                  document.id,
                  document.data(),
                ),
              )
              .toList(),
        );

    return guardFirestoreStream(
      snapshots,
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<Conversation?> fetchConversation(String uid, String conversationId) {
    return guardFirestore<Conversation?>(() async {
      final snapshot = await _conversation(uid, conversationId).get();
      final data = snapshot.data();
      if (data == null) {
        return null;
      }
      return ConversationMapper.fromFirestore(snapshot.id, data);
    }, invalidDataMessage: _invalidDataMessage);
  }

  @override
  Future<List<ChatMessage>> fetchRecentMessages(
    String uid,
    String conversationId, {
    required int limit,
  }) {
    return guardFirestore<List<ChatMessage>>(() async {
      final snapshot = await _messages(
        uid,
        conversationId,
      ).orderBy('createdAt', descending: true).limit(limit).get();

      final messages = snapshot.docs
          .map(
            (document) =>
                ChatMessageMapper.fromFirestore(document.id, document.data()),
          )
          .toList();

      return messages.reversed.toList();
    }, invalidDataMessage: _invalidDataMessage);
  }

  @override
  Future<String> createConversation(String uid, {required String title}) {
    return guardFirestore<String>(() async {
      final reference = _conversations(uid).doc();
      await reference.set({
        'title': title,
        'summary': '',
        'messageCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
      return reference.id;
    }, invalidDataMessage: _invalidDataMessage);
  }

  @override
  Future<void> addMessage(
    String uid,
    String conversationId, {
    required ChatRole role,
    required String text,
  }) {
    return guardFirestore<void>(() async {
      final batch = _firestore.batch();
      final messageReference = _messages(uid, conversationId).doc();
      final message = ChatMessage(id: '', role: role, text: text);

      batch.set(messageReference, {
        ...ChatMessageMapper.toFirestore(message),
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.update(_conversation(uid, conversationId), {
        'messageCount': FieldValue.increment(1),
        'lastMessageAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    }, invalidDataMessage: _invalidDataMessage);
  }

  @override
  Future<void> updateSummary(
    String uid,
    String conversationId,
    String summary,
  ) {
    return guardFirestore<void>(
      () => _conversation(uid, conversationId).update({'summary': summary}),
      invalidDataMessage: _invalidDataMessage,
    );
  }

  @override
  Future<void> deleteConversation(String uid, String conversationId) {
    return guardFirestore<void>(() async {
      final messages = _messages(uid, conversationId);
      while (true) {
        final snapshot = await messages.limit(_deleteBatchSize).get();
        if (snapshot.docs.isEmpty) {
          break;
        }

        final batch = _firestore.batch();
        for (final document in snapshot.docs) {
          batch.delete(document.reference);
        }
        await batch.commit();
      }

      await _conversation(uid, conversationId).delete();
    }, invalidDataMessage: _invalidDataMessage);
  }
}
