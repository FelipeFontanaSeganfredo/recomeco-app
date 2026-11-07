/// Formata um valor monetário no padrão brasileiro.
///
/// Usa ponto como separador de milhar e vírgula para as casas decimais,
/// sempre com duas casas: `R$ 12,50` e `R$ 1.234,50`.
String formatCurrency(double value) {
  final fixed = value.abs().toStringAsFixed(2);
  final separatorIndex = fixed.indexOf('.');
  final integerDigits = fixed.substring(0, separatorIndex);
  final decimals = fixed.substring(separatorIndex + 1);

  final grouped = StringBuffer();
  for (var index = 0; index < integerDigits.length; index++) {
    if (index > 0 && (integerDigits.length - index) % 3 == 0) {
      grouped.write('.');
    }
    grouped.write(integerDigits[index]);
  }

  final isNegative = value < 0 && fixed != '0.00';
  final sign = isNegative ? '-' : '';
  return '${sign}R\$ $grouped,$decimals';
}
