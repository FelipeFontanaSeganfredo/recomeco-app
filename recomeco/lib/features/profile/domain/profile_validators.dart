/// Valida o nome de exibição, ignorando espaços nas pontas.
String? validateDisplayName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) {
    return 'Informe como você quer ser chamado.';
  }
  if (name.length > 100) {
    return 'Use no máximo 100 caracteres.';
  }
  return null;
}

/// Valida a quantidade de cigarros fumados por dia.
String? validateCigarettesPerDay(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return 'Informe os cigarros por dia.';
  }

  final amount = int.tryParse(text);
  if (amount == null || amount < 1 || amount > 200) {
    return 'Informe um número entre 1 e 200.';
  }
  return null;
}

/// Valida a quantidade de cigarros em um maço.
String? validateCigarettesPerPack(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return 'Informe os cigarros por maço.';
  }

  final amount = int.tryParse(text);
  if (amount == null || amount < 1 || amount > 100) {
    return 'Informe um número entre 1 e 100.';
  }
  return null;
}

/// Interpreta um preço aceitando vírgula ou ponto como separador decimal.
double? parsePrice(String? value) {
  final text = value?.trim().replaceAll(',', '.') ?? '';
  if (text.isEmpty) {
    return null;
  }
  return double.tryParse(text);
}

/// Valida o preço do maço.
String? validatePrice(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return 'Informe o preço do maço.';
  }

  final price = parsePrice(text);
  if (price == null) {
    return 'Informe um preço válido.';
  }
  if (price <= 0) {
    return 'O preço deve ser maior que zero.';
  }
  if (price > 1000) {
    return 'O preço deve ser no máximo R\$ 1000,00.';
  }
  return null;
}

/// Valida a data em que o usuário parou de fumar.
String? validateQuitDate(DateTime? value, DateTime today) {
  if (value == null) {
    return 'Informe a data em que parou de fumar.';
  }

  final date = DateTime(value.year, value.month, value.day);
  final limit = DateTime(today.year, today.month, today.day);
  if (date.isAfter(limit)) {
    return 'A data não pode ser posterior a hoje.';
  }
  return null;
}
