import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/features/auth/data/auth_failure_mapper.dart';

void main() {
  group('authFailureFromCode', () {
    const messagesByCode = {
      'invalid-email': 'E-mail inválido.',
      'invalid-credential': 'E-mail ou senha incorretos.',
      'user-not-found': 'E-mail ou senha incorretos.',
      'wrong-password': 'E-mail ou senha incorretos.',
      'user-disabled': 'Esta conta foi desativada.',
      'email-already-in-use': 'Já existe uma conta com este e-mail.',
      'weak-password': 'A senha é muito fraca. Use pelo menos 6 caracteres.',
      'account-exists-with-different-credential':
          'Este e-mail já está cadastrado com outra forma de login.',
      'operation-not-allowed':
          'Esta forma de login não está disponível no momento.',
      'network-request-failed':
          'Sem conexão. Verifique sua internet e tente novamente.',
      'too-many-requests':
          'Muitas tentativas. Aguarde um pouco e tente novamente.',
      'popup-blocked': 'O navegador bloqueou a janela de login. Permita pop-ups e tente novamente.',
    };

    for (final entry in messagesByCode.entries) {
      test('converte ${entry.key}', () {
        expect(authFailureFromCode(entry.key).message, entry.value);
      });
    }

    test('usa a mensagem genérica para códigos desconhecidos', () {
      expect(
        authFailureFromCode('unexpected-error').message,
        'Não foi possível concluir a operação. Tente novamente.',
      );
    });
  });

  group('isCancelledAuthCode', () {
    test('reconhece os códigos de cancelamento', () {
      for (final code in [
        'canceled',
        'web-context-canceled',
        'popup-closed-by-user',
        'cancelled-popup-request',
      ]) {
        expect(isCancelledAuthCode(code), isTrue, reason: code);
      }
    });

    test('não reconhece outros códigos', () {
      expect(isCancelledAuthCode('invalid-email'), isFalse);
      expect(isCancelledAuthCode('network-request-failed'), isFalse);
    });
  });
}
