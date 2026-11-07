import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/features/profile/domain/profile_validators.dart';

void main() {
  group('validateDisplayName', () {
    test('aceita nome válido', () {
      expect(validateDisplayName('Ana'), isNull);
    });

    test('ignora espaços nas pontas', () {
      expect(validateDisplayName('  Ana  '), isNull);
    });

    test('rejeita valor vazio', () {
      expect(validateDisplayName(''), isNotNull);
      expect(validateDisplayName(null), isNotNull);
      expect(validateDisplayName('   '), isNotNull);
    });

    test('rejeita nome com mais de 100 caracteres', () {
      expect(validateDisplayName('a' * 101), isNotNull);
      expect(validateDisplayName('a' * 100), isNull);
    });
  });

  group('validateCigarettesPerDay', () {
    test('aceita inteiro de 1 a 200', () {
      expect(validateCigarettesPerDay('1'), isNull);
      expect(validateCigarettesPerDay('200'), isNull);
    });

    test('rejeita valor vazio', () {
      expect(validateCigarettesPerDay(''), isNotNull);
      expect(validateCigarettesPerDay(null), isNotNull);
    });

    test('rejeita fora do intervalo', () {
      expect(validateCigarettesPerDay('0'), isNotNull);
      expect(validateCigarettesPerDay('201'), isNotNull);
    });

    test('rejeita valor não inteiro', () {
      expect(validateCigarettesPerDay('10,5'), isNotNull);
      expect(validateCigarettesPerDay('dez'), isNotNull);
    });
  });

  group('validateCigarettesPerPack', () {
    test('aceita inteiro de 1 a 100', () {
      expect(validateCigarettesPerPack('1'), isNull);
      expect(validateCigarettesPerPack('100'), isNull);
    });

    test('rejeita valor vazio', () {
      expect(validateCigarettesPerPack(''), isNotNull);
      expect(validateCigarettesPerPack(null), isNotNull);
    });

    test('rejeita fora do intervalo', () {
      expect(validateCigarettesPerPack('0'), isNotNull);
      expect(validateCigarettesPerPack('101'), isNotNull);
    });

    test('rejeita valor não inteiro', () {
      expect(validateCigarettesPerPack('20.5'), isNotNull);
    });
  });

  group('parsePrice', () {
    test('aceita vírgula como separador decimal', () {
      expect(parsePrice('12,50'), 12.5);
    });

    test('aceita ponto como separador decimal', () {
      expect(parsePrice('12.50'), 12.5);
    });

    test('ignora espaços nas pontas', () {
      expect(parsePrice(' 8 '), 8.0);
    });

    test('devolve null para valor inválido', () {
      expect(parsePrice(''), isNull);
      expect(parsePrice(null), isNull);
      expect(parsePrice('abc'), isNull);
    });
  });

  group('validatePrice', () {
    test('aceita preço maior que zero e no máximo 1000', () {
      expect(validatePrice('0,01'), isNull);
      expect(validatePrice('1000'), isNull);
    });

    test('rejeita valor vazio', () {
      expect(validatePrice(''), isNotNull);
      expect(validatePrice(null), isNotNull);
    });

    test('rejeita preço inválido', () {
      expect(validatePrice('abc'), isNotNull);
    });

    test('rejeita preço zero ou negativo', () {
      expect(validatePrice('0'), isNotNull);
      expect(validatePrice('-1'), isNotNull);
    });

    test('rejeita preço acima de 1000', () {
      expect(validatePrice('1000,01'), isNotNull);
    });
  });

  group('validateQuitDate', () {
    final today = DateTime(2026, 11, 6);

    test('rejeita data ausente', () {
      expect(validateQuitDate(null, today), isNotNull);
    });

    test('aceita hoje', () {
      expect(validateQuitDate(DateTime(2026, 11, 6), today), isNull);
    });

    test('aceita data passada', () {
      expect(validateQuitDate(DateTime(2020, 1, 12), today), isNull);
    });

    test('rejeita data futura', () {
      expect(validateQuitDate(DateTime(2026, 11, 7), today), isNotNull);
    });

    test('compara apenas a data, ignorando o horário', () {
      expect(validateQuitDate(DateTime(2026, 11, 6, 23, 59), today), isNull);
    });
  });
}
