import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/router/app_redirect.dart';
import 'package:recomeco/core/router/app_routes.dart';

void main() {
  group('appRedirect', () {
    const cases = <(AppSessionStatus, String, String?)>[
      (AppSessionStatus.loading, AppRoutes.loading, null),
      (AppSessionStatus.loading, AppRoutes.dashboard, AppRoutes.loading),
      (AppSessionStatus.loading, AppRoutes.profile, AppRoutes.loading),
      (AppSessionStatus.loading, AppRoutes.onboarding, AppRoutes.loading),
      (AppSessionStatus.signedOut, AppRoutes.login, null),
      (AppSessionStatus.signedOut, AppRoutes.register, null),
      (AppSessionStatus.signedOut, AppRoutes.forgotPassword, null),
      (AppSessionStatus.signedOut, AppRoutes.dashboard, AppRoutes.login),
      (AppSessionStatus.signedOut, AppRoutes.profile, AppRoutes.login),
      (AppSessionStatus.needsOnboarding, AppRoutes.onboarding, null),
      (
        AppSessionStatus.needsOnboarding,
        AppRoutes.dashboard,
        AppRoutes.onboarding,
      ),
      (
        AppSessionStatus.needsOnboarding,
        AppRoutes.profile,
        AppRoutes.onboarding,
      ),
      (AppSessionStatus.profileError, AppRoutes.sessionError, null),
      (
        AppSessionStatus.profileError,
        AppRoutes.dashboard,
        AppRoutes.sessionError,
      ),
      (
        AppSessionStatus.profileError,
        AppRoutes.profile,
        AppRoutes.sessionError,
      ),
      (AppSessionStatus.ready, AppRoutes.login, AppRoutes.dashboard),
      (AppSessionStatus.ready, AppRoutes.register, AppRoutes.dashboard),
      (AppSessionStatus.ready, AppRoutes.forgotPassword, AppRoutes.dashboard),
      (AppSessionStatus.ready, AppRoutes.loading, AppRoutes.dashboard),
      (AppSessionStatus.ready, AppRoutes.onboarding, AppRoutes.dashboard),
      (AppSessionStatus.ready, AppRoutes.sessionError, AppRoutes.dashboard),
      (AppSessionStatus.ready, AppRoutes.dashboard, null),
      (AppSessionStatus.ready, AppRoutes.profile, null),
    ];

    for (final (status, location, expected) in cases) {
      test('$status em $location devolve $expected', () {
        expect(appRedirect(status: status, location: location), expected);
      });
    }
  });
}
