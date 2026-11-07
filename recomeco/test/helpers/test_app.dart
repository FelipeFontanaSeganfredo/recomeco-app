import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/app.dart';
import 'package:recomeco/core/errors/app_failure.dart';
import 'package:recomeco/core/time/clock_provider.dart';
import 'package:recomeco/features/achievements/domain/unlocked_achievement.dart';
import 'package:recomeco/features/achievements/presentation/achievement_providers.dart';
import 'package:recomeco/features/auth/domain/app_user.dart';
import 'package:recomeco/features/auth/presentation/auth_providers.dart';
import 'package:recomeco/features/assistant/domain/chat_message.dart';
import 'package:recomeco/features/assistant/domain/conversation.dart';
import 'package:recomeco/features/assistant/presentation/assistant_providers.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';
import 'package:recomeco/features/consumption/presentation/daily_log_providers.dart';
import 'package:recomeco/features/profile/domain/user_profile.dart';
import 'package:recomeco/features/profile/presentation/profile_providers.dart';
import 'package:recomeco/features/relapses/domain/relapse.dart';
import 'package:recomeco/features/relapses/presentation/relapse_providers.dart';
import 'package:recomeco/features/settings/domain/app_theme_preference.dart';
import 'package:recomeco/features/settings/presentation/theme_preference_controller.dart';

import 'fake_auth_repository.dart';
import 'fake_achievement_repository.dart';
import 'fake_assistant_gateway.dart';
import 'fake_conversation_repository.dart';
import 'fake_daily_log_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_relapse_repository.dart';
import 'fake_theme_preference_repository.dart';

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
    required this.relapse,
    required this.conversation,
    required this.assistantGateway,
    required this.themePreference,
    required this.achievement,
  });

  final FakeAuthRepository auth;
  final FakeProfileRepository profile;
  final FakeDailyLogRepository dailyLog;
  final FakeRelapseRepository relapse;
  final FakeConversationRepository conversation;
  final FakeAssistantGateway assistantGateway;
  final FakeThemePreferenceRepository themePreference;
  final FakeAchievementRepository achievement;
}

/// Monta o aplicativo com os repositórios falsos e aguarda a estabilização.
Future<TestRepositories> pumpTestApp(
  WidgetTester tester, {
  AppUser? initialUser,
  AppFailure? authFailure,
  AppFailure? profileFailure,
  AppFailure? dailyLogFailure,
  AppFailure? relapseFailure,
  AppFailure? conversationFailure,
  Map<String, UserProfile>? profiles,
  Map<String, List<DailyLog>>? dailyLogs,
  Map<String, List<Relapse>>? relapses,
  Map<String, List<Conversation>>? conversations,
  Map<String, Map<String, List<ChatMessage>>>? messages,
  Map<String, List<UnlockedAchievement>>? unlockedAchievements,
  FakeAssistantGateway? assistantGateway,
  DateTime? now,
  DateTime Function()? clock,
  AppThemePreference themePreference = AppThemePreference.system,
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
  final relapse = FakeRelapseRepository(
    relapses: relapses,
    failure: relapseFailure,
  );
  final conversation = FakeConversationRepository(
    conversations: conversations,
    messages: messages,
    failure: conversationFailure,
  );
  final achievement = FakeAchievementRepository(
    unlocked: unlockedAchievements,
    clock: clock ?? (now == null ? null : () => now),
  );
  final gateway = assistantGateway ?? FakeAssistantGateway();
  final themePreferenceRepository = FakeThemePreferenceRepository(
    initialPreference: themePreference,
  );
  addTearDown(auth.dispose);
  addTearDown(profile.dispose);
  addTearDown(dailyLog.dispose);
  addTearDown(relapse.dispose);
  addTearDown(conversation.dispose);
  addTearDown(achievement.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profile),
        dailyLogRepositoryProvider.overrideWithValue(dailyLog),
        relapseRepositoryProvider.overrideWithValue(relapse),
        conversationRepositoryProvider.overrideWithValue(conversation),
        achievementRepositoryProvider.overrideWithValue(achievement),
        assistantGatewayProvider.overrideWithValue(gateway),
        themePreferenceRepositoryProvider.overrideWithValue(
          themePreferenceRepository,
        ),
        if (clock != null)
          clockProvider.overrideWithValue(clock)
        else if (now != null)
          clockProvider.overrideWithValue(() => now),
      ],
      child: const RecomecoApp(),
    ),
  );
  await tester.pumpAndSettle();

  return TestRepositories(
    auth: auth,
    profile: profile,
    dailyLog: dailyLog,
    relapse: relapse,
    conversation: conversation,
    assistantGateway: gateway,
    themePreference: themePreferenceRepository,
    achievement: achievement,
  );
}
