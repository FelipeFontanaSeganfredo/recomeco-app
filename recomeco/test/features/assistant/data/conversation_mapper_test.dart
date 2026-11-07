import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/assistant/data/conversation_mapper.dart';
import 'package:recomeco/features/assistant/domain/conversation.dart';

Matcher _throwsFormatExceptionFor(String field) {
  return throwsA(
    isA<FormatException>().having(
      (error) => error.message,
      'message',
      contains(field),
    ),
  );
}

void main() {
  final createdAt = DateTime(2026, 4, 1, 20);
  final lastMessageAt = DateTime(2026, 4, 1, 20, 15);

  const conversation = Conversation(
    id: 'conversation-1',
    title: 'Como lidar com a vontade',
    summary: 'Resumo da conversa.',
    messageCount: 4,
  );

  group('ConversationMapper.fromFirestore', () {
    test('reads every field', () {
      final data = <String, dynamic>{
        'title': 'Como lidar com a vontade',
        'summary': 'Resumo da conversa.',
        'messageCount': 4,
        'createdAt': Timestamp.fromDate(createdAt),
        'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      };

      expect(
        ConversationMapper.fromFirestore('conversation-1', data),
        conversation.copyWith(
          createdAt: createdAt,
          lastMessageAt: lastMessageAt,
        ),
      );
    });

    test('reads a document with only the required fields', () {
      final data = <String, dynamic>{
        'title': 'Como lidar com a vontade',
        'summary': 'Resumo da conversa.',
        'messageCount': 4,
      };

      expect(
        ConversationMapper.fromFirestore('conversation-1', data),
        conversation,
      );
    });

    test('returns null for pending server timestamps', () {
      final data = <String, dynamic>{
        'title': 'Como lidar com a vontade',
        'summary': 'Resumo da conversa.',
        'messageCount': 4,
        'createdAt': null,
        'lastMessageAt': null,
      };

      final result = ConversationMapper.fromFirestore('conversation-1', data);

      expect(result.createdAt, isNull);
      expect(result.lastMessageAt, isNull);
    });

    test('throws FormatException when title is missing', () {
      expect(
        () => ConversationMapper.fromFirestore('conversation-1', {
          'summary': 'Resumo da conversa.',
          'messageCount': 4,
        }),
        _throwsFormatExceptionFor('title'),
      );
    });

    test('throws FormatException when summary is missing', () {
      expect(
        () => ConversationMapper.fromFirestore('conversation-1', {
          'title': 'Como lidar com a vontade',
          'messageCount': 4,
        }),
        _throwsFormatExceptionFor('summary'),
      );
    });

    test('throws FormatException when messageCount is missing', () {
      expect(
        () => ConversationMapper.fromFirestore('conversation-1', {
          'title': 'Como lidar com a vontade',
          'summary': 'Resumo da conversa.',
        }),
        _throwsFormatExceptionFor('messageCount'),
      );
    });
  });

  group('ConversationMapper.toFirestore', () {
    test('writes every field except the identifier and server timestamps', () {
      final data = ConversationMapper.toFirestore(
        conversation.copyWith(
          createdAt: createdAt,
          lastMessageAt: lastMessageAt,
        ),
      );

      expect(data, <String, dynamic>{
        'title': 'Como lidar com a vontade',
        'summary': 'Resumo da conversa.',
        'messageCount': 4,
      });
    });

    test('omits id and server timestamps', () {
      final data = ConversationMapper.toFirestore(conversation);

      expect(data.keys, unorderedEquals(['title', 'summary', 'messageCount']));
    });

    test('round-trips all fields', () {
      final model = conversation.copyWith(
        createdAt: createdAt,
        lastMessageAt: lastMessageAt,
      );

      final restored = ConversationMapper.fromFirestore(model.id, {
        ...ConversationMapper.toFirestore(model),
        'createdAt': Timestamp.fromDate(createdAt),
        'lastMessageAt': Timestamp.fromDate(lastMessageAt),
      });

      expect(restored, model);
    });
  });
}
