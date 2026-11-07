import 'package:flutter_test/flutter_test.dart';

import 'package:recomeco/core/formatting/currency_format.dart';

void main() {
  test('formata um valor simples', () {
    expect(formatCurrency(12.5), 'R\$ 12,50');
  });

  test('separa milhares com ponto', () {
    expect(formatCurrency(1234.5), 'R\$ 1.234,50');
    expect(formatCurrency(1234567.89), 'R\$ 1.234.567,89');
  });

  test('formata zero', () {
    expect(formatCurrency(0), 'R\$ 0,00');
  });

  test('arredonda para duas casas decimais', () {
    expect(formatCurrency(12.999), 'R\$ 13,00');
    expect(formatCurrency(0.005), 'R\$ 0,01');
  });
}
