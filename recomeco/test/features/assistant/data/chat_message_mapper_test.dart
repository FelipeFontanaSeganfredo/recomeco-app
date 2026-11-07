import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/assistant/data/chat_message_mapper.dart';
import 'package:recomeco/features/assistant/domain/chat_message.dart';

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
  final createdAt = DateTime(2026, 4, 1, 20, 5);

  const message = ChatMessage(
    id: 'message-1',
    role: ChatRole.user,
    text: 'Estou com vontade de fumar.',
  );

  group('ChatMessageMapper.fromFirestore', () {
    test('reads every field', () {
      final data = <String, dynamic>{
        'role': 'user',
        'text': 'Estou com vontade de fumar.',
        'createdAt': Timestamp.fromDate(createdAt),
      };

      expect(
        ChatMessageMapper.fromFirestore('message-1', data),
        message.copyWith(createdAt: createdAt),
      );
    });

    test('reads a document with only the required fields', () {
      final data = <String, dynamic>{
        'role': 'model',
        'text': 'Vamos respirar juntos.',
      };

      expect(
        ChatMessageMapper.fromFirestore('message-1', data),
        const ChatMessage(
          id: 'message-1',
          role: ChatRole.model,
          text: 'Vamos respirar juntos.',
        ),
      );
    });

    test('returns null for a pending server timestamp', () {
      final data = <String, dynamic>{
        'role': 'user',
        'text': 'Estou com vontade de fumar.',
        'createdAt': null,
      };

      final result = ChatMessageMapper.fromFirestore('message-1', data);

      expect(result.createdAt, isNull);
    });

    test('throws FormatException when role is unknown', () {
      final data = <String, dynamic>{
        'role': 'assistant',
        'text': 'Vamos respirar juntos.',
      };

      expect(
        () => ChatMessageMapper.fromFirestore('message-1', data),
        _throwsFormatExceptionFor('role'),
      );
    });

    test('throws FormatException when role is missing', () {
      expect(
        () => ChatMessageMapper.fromFirestore('message-1', {
          'text': 'Vamos respirar juntos.',
        }),
        _throwsFormatExceptionFor('role'),
      );
    });

    test('throws FormatException when text is missing', () {
      expect(
        () => ChatMessageMapper.fromFirestore('message-1', {'role': 'user'}),
        _throwsFormatExceptionFor('text'),
      );
    });
  });

  group('ChatMessageMapper.toFirestore', () {
    test('writes role as text and omits the identifier and createdAt', () {
      final data = ChatMessageMapper.toFirestore(
        message.copyWith(createdAt: createdAt),
      );

      expect(data, <String, dynamic>{
        'role': 'user',
        'text': 'Estou com vontade de fumar.',
      });
    });

    test('writes the model role', () {
      final data = ChatMessageMapper.toFirestore(
        const ChatMessage(
          id: 'message-2',
          role: ChatRole.model,
          text: 'Vamos respirar juntos.',
        ),
      );

      expect(data['role'], 'model');
    });

    test('omits createdAt and uses only role and text', () {
      final data = ChatMessageMapper.toFirestore(message);

      expect(data.keys, unorderedEquals(['role', 'text']));
    });

    test('round-trips all fields', () {
      final model = message.copyWith(createdAt: createdAt);

      final restored = ChatMessageMapper.fromFirestore(model.id, {
        ...ChatMessageMapper.toFirestore(model),
        'createdAt': Timestamp.fromDate(createdAt),
      });

      expect(restored, model);
    });
  });
}
