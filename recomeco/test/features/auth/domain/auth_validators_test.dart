import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/features/auth/domain/auth_validators.dart';

void main() {
  group('validateEmail', () {
    test('aceita e-mail válido', () {
      expect(validateEmail('usuario@exemplo.com'), isNull);
    });

    test('ignora espaços nas pontas', () {
      expect(validateEmail('  usuario@exemplo.com  '), isNull);
    });

    test('rejeita valor vazio', () {
      expect(validateEmail(''), 'Informe o e-mail.');
      expect(validateEmail(null), 'Informe o e-mail.');
      expect(validateEmail('   '), 'Informe o e-mail.');
    });

    test('rejeita e-mail sem arroba', () {
      expect(validateEmail('usuario.exemplo.com'), isNotNull);
    });

    test('rejeita domínio sem ponto', () {
      expect(validateEmail('usuario@exemplo'), isNotNull);
    });
  });

  group('validatePassword', () {
    test('aceita senha com seis caracteres ou mais', () {
      expect(validatePassword('senha123'), isNull);
    });

    test('rejeita valor vazio', () {
      expect(validatePassword(''), 'Informe a senha.');
      expect(validatePassword(null), 'Informe a senha.');
    });

    test('rejeita senha curta', () {
      expect(
        validatePassword('12345'),
        'A senha deve ter pelo menos 6 caracteres.',
      );
    });
  });

  group('validatePasswordConfirmation', () {
    test('aceita confirmação igual à senha', () {
      expect(validatePasswordConfirmation('senha123', 'senha123'), isNull);
    });

    test('rejeita confirmação vazia', () {
      expect(validatePasswordConfirmation('', 'senha123'), 'Confirme a senha.');
    });

    test('rejeita confirmação diferente', () {
      expect(
        validatePasswordConfirmation('senha456', 'senha123'),
        'As senhas não coincidem.',
      );
    });
  });
}
