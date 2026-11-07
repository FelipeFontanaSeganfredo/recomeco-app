import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/profile/data/user_profile_mapper.dart';
import 'package:recomeco/features/profile/domain/user_profile.dart';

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
  final quitDate = DateTime(2026, 1, 2, 8);
  final createdAt = DateTime(2026, 1, 2, 9);
  final updatedAt = DateTime(2026, 1, 2, 10, 30);

  const profile = UserProfile(
    uid: 'uid-1',
    displayName: 'Ana',
    email: 'ana@example.com',
    cigarettesPerDay: 15,
    cigarettesPerPack: 20,
    pricePerPack: 8.5,
  );

  group('UserProfileMapper.fromFirestore', () {
    test('reads every field', () {
      final data = <String, dynamic>{
        'displayName': 'Ana',
        'email': 'ana@example.com',
        'quitDate': Timestamp.fromDate(quitDate),
        'cigarettesPerDay': 15,
        'cigarettesPerPack': 20,
        'pricePerPack': 8.5,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

      expect(
        UserProfileMapper.fromFirestore('uid-1', data),
        profile.copyWith(
          quitDate: quitDate,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );
    });

    test('reads a document with only the required fields', () {
      final data = <String, dynamic>{
        'displayName': 'Ana',
        'email': 'ana@example.com',
      };

      expect(
        UserProfileMapper.fromFirestore('uid-1', data),
        const UserProfile(
          uid: 'uid-1',
          displayName: 'Ana',
          email: 'ana@example.com',
        ),
      );
    });

    test('returns null for pending server timestamps', () {
      final data = <String, dynamic>{
        'displayName': 'Ana',
        'email': 'ana@example.com',
        'quitDate': null,
        'createdAt': null,
        'updatedAt': null,
      };

      final result = UserProfileMapper.fromFirestore('uid-1', data);

      expect(result.quitDate, isNull);
      expect(result.createdAt, isNull);
      expect(result.updatedAt, isNull);
    });

    test('reads pricePerPack received as an int', () {
      final data = <String, dynamic>{
        'displayName': 'Ana',
        'email': 'ana@example.com',
        'pricePerPack': 8,
      };

      final result = UserProfileMapper.fromFirestore('uid-1', data);

      expect(result.pricePerPack, 8.0);
      expect(result.pricePerPack, isA<double>());
    });

    test('throws FormatException when pricePerPack has the wrong type', () {
      expect(
        () => UserProfileMapper.fromFirestore('uid-1', {
          'displayName': 'Ana',
          'email': 'ana@example.com',
          'pricePerPack': 'oito',
        }),
        _throwsFormatExceptionFor('pricePerPack'),
      );
    });

    test('throws FormatException when displayName is missing', () {
      expect(
        () => UserProfileMapper.fromFirestore('uid-1', {'email': 'a@b.com'}),
        _throwsFormatExceptionFor('displayName'),
      );
    });

    test('throws FormatException when email is missing', () {
      expect(
        () => UserProfileMapper.fromFirestore('uid-1', {'displayName': 'Ana'}),
        _throwsFormatExceptionFor('email'),
      );
    });
  });

  group('UserProfileMapper.toFirestore', () {
    test('writes every field except the identifier and server timestamps', () {
      final data = UserProfileMapper.toFirestore(
        profile.copyWith(
          quitDate: quitDate,
          createdAt: createdAt,
          updatedAt: updatedAt,
        ),
      );

      expect(data, <String, dynamic>{
        'displayName': 'Ana',
        'email': 'ana@example.com',
        'quitDate': Timestamp.fromDate(quitDate),
        'cigarettesPerDay': 15,
        'cigarettesPerPack': 20,
        'pricePerPack': 8.5,
      });
    });

    test('omits uid, server timestamps and null fields', () {
      final data = UserProfileMapper.toFirestore(
        const UserProfile(
          uid: 'uid-1',
          displayName: 'Ana',
          email: 'ana@example.com',
        ),
      );

      expect(data.keys, unorderedEquals(['displayName', 'email']));
    });

    test('round-trips all fields', () {
      final model = profile.copyWith(
        quitDate: quitDate,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final restored = UserProfileMapper.fromFirestore(model.uid, {
        ...UserProfileMapper.toFirestore(model),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      });

      expect(restored, model);
    });
  });
}
