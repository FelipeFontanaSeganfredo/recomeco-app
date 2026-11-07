import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/app.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/auth/presentation/auth_providers.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';
import 'package:recomeco/features/consumption/presentation/daily_log_providers.dart';
import 'package:recomeco/features/profile/domain/user_profile.dart';
import 'package:recomeco/features/profile/presentation/profile_providers.dart';

import 'fake_auth_repository.dart';
import 'fake_daily_log_repository.dart';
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
  const TestRepositories({
    required this.auth,
    required this.profile,
    required this.dailyLog,
  });

  final FakeAuthRepository auth;
  final FakeProfileRepository profile;
  final FakeDailyLogRepository dailyLog;
}

/// Monta o aplicativo com os repositórios falsos e aguarda a estabilização.
Future<TestRepositories> pumpTestApp(
  WidgetTester tester, {
  AppUser? initialUser,
  AppFailure? authFailure,
  AppFailure? profileFailure,
  AppFailure? dailyLogFailure,
  Map<String, UserProfile>? profiles,
  Map<String, List<DailyLog>>? dailyLogs,
}) async {
  final auth = FakeAuthRepository(
    initialUser: initialUser,
    failure: authFailure,
  );
  final profile = FakeProfileRepository(
    profiles: profiles,
    failure: profileFailure,
  );
  final dailyLog = FakeDailyLogRepository(
    logs: dailyLogs,
    failure: dailyLogFailure,
  );
  addTearDown(auth.dispose);
  addTearDown(profile.dispose);
  addTearDown(dailyLog.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profile),
        dailyLogRepositoryProvider.overrideWithValue(dailyLog),
      ],
      child: const RecomecoApp(),
    ),
  );
  await tester.pumpAndSettle();

  return TestRepositories(auth: auth, profile: profile, dailyLog: dailyLog);
}
