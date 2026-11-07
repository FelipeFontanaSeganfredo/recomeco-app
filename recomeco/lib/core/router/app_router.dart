import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/achievements/presentation/achievements_page.dart';
import '../../features/assistant/presentation/assistant_page.dart';
import '../../features/assistant/presentation/chat_page.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/consumption/presentation/consumption_page.dart';
import '../../features/consumption/presentation/daily_log_form_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/profile/presentation/profile_form_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/relapses/presentation/relapse_form_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../widgets/app_shell.dart';
import '../widgets/loading_page.dart';
import '../widgets/session_error_page.dart';
import 'app_redirect.dart';
import 'app_routes.dart';
import 'app_session_provider.dart';

/// Roteador do aplicativo com as cinco abas principais e as rotas de
/// autenticação, configuração inicial e erro de perfil.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<int>(0);

  ref.listen(appSessionStatusProvider, (previous, next) {
    refreshNotifier.value++;
  });

  final router = GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      return appRedirect(
        status: ref.read(appSessionStatusProvider),
        location: state.matchedLocation,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const LoadingPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) =>
            const ProfileFormPage(mode: ProfileFormMode.onboarding),
      ),
      GoRoute(
        path: AppRoutes.sessionError,
        builder: (context, state) => const SessionErrorPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.achievements,
                builder: (context, state) => const AchievementsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.consumption,
                builder: (context, state) => const ConsumptionPage(),
                routes: [
                  GoRoute(
                    path: 'novo',
                    builder: (context, state) => const DailyLogFormPage(),
                  ),
                  GoRoute(
                    path: 'recaidas/nova',
                    builder: (context, state) => RelapseFormPage(
                      initialDate: state.uri.queryParameters['data'],
                      initialCigarettes: state.uri.queryParameters['cigarros'],
                    ),
                  ),
                  GoRoute(
                    path: 'recaidas/:id',
                    builder: (context, state) =>
                        RelapseFormPage(id: state.pathParameters['id']),
                  ),
                  GoRoute(
                    path: ':date',
                    builder: (context, state) =>
                        DailyLogFormPage(date: state.pathParameters['date']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.assistant,
                builder: (context, state) => const AssistantPage(),
                routes: [
                  GoRoute(
                    path: 'nova',
                    builder: (context, state) => const ChatPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        ChatPage(conversationId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'editar',
                    builder: (context, state) =>
                        const ProfileFormPage(mode: ProfileFormMode.edit),
                  ),
                  GoRoute(
                    path: 'configuracoes',
                    builder: (context, state) => const SettingsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});
