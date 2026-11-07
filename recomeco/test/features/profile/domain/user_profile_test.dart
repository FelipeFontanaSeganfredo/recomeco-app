import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/profile/domain/profile_repository.dart';
import 'package:recomeco/features/profile/domain/user_profile.dart';

void main() {
  group('isOnboardingComplete', () {
    const complete = UserProfile(
      uid: 'uid-1',
      displayName: 'Ana',
      email: 'ana@exemplo.com',
      cigarettesPerDay: 10,
      cigarettesPerPack: 20,
      pricePerPack: 8.5,
    );
    final quitDate = DateTime(2026, 1, 5);

    test('é verdadeiro com todos os campos do onboarding preenchidos', () {
      expect(
        complete.copyWith(quitDate: quitDate).isOnboardingComplete,
        isTrue,
      );
    });

    test('é falso sem a data de parada', () {
      expect(complete.isOnboardingComplete, isFalse);
    });

    test('é falso sem cigarros por dia', () {
      final profile = UserProfile(
        uid: complete.uid,
        displayName: complete.displayName,
        email: complete.email,
        quitDate: quitDate,
        cigarettesPerPack: complete.cigarettesPerPack,
        pricePerPack: complete.pricePerPack,
      );

      expect(profile.isOnboardingComplete, isFalse);
    });

    test('é falso sem cigarros por maço', () {
      final profile = UserProfile(
        uid: complete.uid,
        displayName: complete.displayName,
        email: complete.email,
        quitDate: quitDate,
        cigarettesPerDay: complete.cigarettesPerDay,
        pricePerPack: complete.pricePerPack,
      );

      expect(profile.isOnboardingComplete, isFalse);
    });

    test('é falso sem o preço do maço', () {
      final profile = UserProfile(
        uid: complete.uid,
        displayName: complete.displayName,
        email: complete.email,
        quitDate: quitDate,
        cigarettesPerDay: complete.cigarettesPerDay,
        cigarettesPerPack: complete.cigarettesPerPack,
      );

      expect(profile.isOnboardingComplete, isFalse);
    });
  });

  group('defaultDisplayName', () {
    test('usa o displayName sem espaços nas pontas', () {
      const user = AppUser(
        uid: 'uid-1',
        email: 'ana@exemplo.com',
        displayName: '  Ana  ',
      );

      expect(defaultDisplayName(user), 'Ana');
    });

    test('usa a parte do e-mail antes do @ quando não há displayName', () {
      const user = AppUser(uid: 'uid-1', email: 'ana.silva@exemplo.com');

      expect(defaultDisplayName(user), 'ana.silva');
    });

    test('usa Usuário quando não há displayName nem e-mail', () {
      const user = AppUser(uid: 'uid-1');

      expect(defaultDisplayName(user), 'Usuário');
    });

    test('limita o resultado a 100 caracteres', () {
      final user = AppUser(uid: 'uid-1', displayName: 'a' * 150);

      expect(defaultDisplayName(user).length, 100);
    });

    test('limita a parte do e-mail a 100 caracteres', () {
      const user = AppUser(uid: 'uid-1', email: 'ana@exemplo.com');

      expect(defaultDisplayName(user).length, lessThanOrEqualTo(100));
    });
  });
}
