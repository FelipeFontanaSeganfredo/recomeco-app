/// Caminhos das rotas do aplicativo.
class AppRoutes {
  const AppRoutes._();

  static const String loading = '/carregando';
  static const String login = '/login';
  static const String register = '/cadastro';
  static const String forgotPassword = '/recuperar-senha';
  static const String onboarding = '/configuracao';
  static const String sessionError = '/erro';
  static const String dashboard = '/inicio';
  static const String achievements = '/conquistas';
  static const String consumption = '/registros';
  static const String consumptionNew = '/registros/novo';
  static String consumptionEdit(String date) => '/registros/$date';
  static const String relapseNew = '/registros/recaidas/nova';
  static String relapseEdit(String id) => '/registros/recaidas/$id';
  static String relapseNewFromLog({
    required String date,
    required int cigarettes,
  }) => '/registros/recaidas/nova?data=$date&cigarros=$cigarettes';
  static const String assistant = '/assistente';
  static const String assistantNew = '/assistente/nova';
  static String assistantChat(String id) => '/assistente/$id';
  static const String profile = '/perfil';
  static const String profileEdit = '/perfil/editar';
  static const String settings = '/perfil/configuracoes';
}
