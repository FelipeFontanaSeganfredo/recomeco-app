import '../../../core/errors/app_failure.dart';

const Set<String> _cancelledAuthCodes = {
  'canceled',
  'web-context-canceled',
  'popup-closed-by-user',
  'cancelled-popup-request',
};

/// Converte um código de erro do Firebase Authentication em [AppFailure].
AppFailure authFailureFromCode(String code) {
  final message = switch (code) {
    'invalid-email' => 'E-mail inválido.',
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'E-mail ou senha incorretos.',
    'user-disabled' => 'Esta conta foi desativada.',
    'email-already-in-use' => 'Já existe uma conta com este e-mail.',
    'weak-password' => 'A senha é muito fraca. Use pelo menos 6 caracteres.',
    'account-exists-with-different-credential' =>
      'Este e-mail já está cadastrado com outra forma de login.',
    'operation-not-allowed' =>
      'Esta forma de login não está disponível no momento.',
    'network-request-failed' =>
      'Sem conexão. Verifique sua internet e tente novamente.',
    'too-many-requests' =>
      'Muitas tentativas. Aguarde um pouco e tente novamente.',
    'popup-blocked' => 'O navegador bloqueou a janela de login. Permita pop-ups e tente novamente.',
    _ => 'Não foi possível concluir a operação. Tente novamente.',
  };

  return AppFailure(message);
}

/// Indica se o código representa um cancelamento do login pelo usuário.
bool isCancelledAuthCode(String code) => _cancelledAuthCodes.contains(code);
