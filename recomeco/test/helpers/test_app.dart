import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/app.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/auth/presentation/auth_providers.dart';
import 'package:recomeco/features/profile/domain/user_profile.dart';
import 'package:recomeco/features/profile/presentation/profile_providers.dart';

import 'fake_auth_repository.dart';
import 'fake_profile_repository.dart';

/// Perfil completo usado como exemplo nos testes.
final UserProfile sampleCompleteProfile = UserProfile(
  uid: 'usuario-1',
  displayName: 'Ana',
  email: 'usuario@exemplo.com',
  quitDate: DateTime(2026, 1, 5),
  cigarettesPerDay: 12,
  cigarettesPerPack: 20,
  pricePerPack: 12.5,
);

/// Repositórios falsos devolvidos por [pumpTestApp].
class TestRepositories {
  const TestRepositories({required this.auth, required this.profile});

  final FakeAuthRepository auth;
  final FakeProfileRepository profile;
}

/// Monta o aplicativo com os repositórios falsos e aguarda a estabilização.
Future<TestRepositories> pumpTestApp(
  WidgetTester tester, {
  AppUser? initialUser,
  AppFailure? authFailure,
  AppFailure? profileFailure,
  Map<String, UserProfile>? profiles,
}) async {
  final auth = FakeAuthRepository(
    initialUser: initialUser,
    failure: authFailure,
  );
  final profile = FakeProfileRepository(
    profiles: profiles,
    failure: profileFailure,
  );
  addTearDown(auth.dispose);
  addTearDown(profile.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profile),
      ],
      child: const RecomecoApp(),
    ),
  );
  await tester.pumpAndSettle();

  return TestRepositories(auth: auth, profile: profile);
}
