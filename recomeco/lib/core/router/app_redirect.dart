import 'app_routes.dart';

/// Estado da sessão do usuário usado para decidir o redirecionamento.
enum AppSessionStatus {
  loading,
  signedOut,
  needsOnboarding,
  ready,
  profileError,
}

const Set<String> _signedOutLocations = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

const Set<String> _readyLocations = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
  AppRoutes.loading,
  AppRoutes.onboarding,
  AppRoutes.sessionError,
};

/// Devolve o local para onde o aplicativo deve redirecionar, ou `null`
/// quando o usuário pode permanecer no local atual.
String? appRedirect({
  required AppSessionStatus status,
  required String location,
}) {
  switch (status) {
    case AppSessionStatus.loading:
      return location == AppRoutes.loading ? null : AppRoutes.loading;
    case AppSessionStatus.signedOut:
      return _signedOutLocations.contains(location) ? null : AppRoutes.login;
    case AppSessionStatus.needsOnboarding:
      return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
    case AppSessionStatus.profileError:
      return location == AppRoutes.sessionError ? null : AppRoutes.sessionError;
    case AppSessionStatus.ready:
      return _readyLocations.contains(location) ? AppRoutes.dashboard : null;
  }
}
