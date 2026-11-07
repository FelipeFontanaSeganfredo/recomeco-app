import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/profile/presentation/profile_providers.dart';
import 'app_redirect.dart';

/// Estado da sessão derivado da autenticação e do perfil do usuário.
final appSessionStatusProvider = Provider<AppSessionStatus>((ref) {
  final authState = ref.watch(authStateProvider);
  if (authState.isLoading) {
    return AppSessionStatus.loading;
  }
  if (authState.hasError) {
    return AppSessionStatus.signedOut;
  }

  final user = authState.value;
  if (user == null) {
    return AppSessionStatus.signedOut;
  }

  final profileState = ref.watch(currentProfileProvider);
  if (profileState.isLoading) {
    return AppSessionStatus.loading;
  }
  if (profileState.hasError) {
    return AppSessionStatus.profileError;
  }

  final profile = profileState.value;
  if (profile == null) {
    return AppSessionStatus.loading;
  }
  return profile.isOnboardingComplete
      ? AppSessionStatus.ready
      : AppSessionStatus.needsOnboarding;
});
