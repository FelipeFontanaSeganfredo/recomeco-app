/// Valida a quantidade de cigarros fumados na recaída.
String? validateRelapseCigarettes(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return 'Informe quantos cigarros você fumou.';
  }

  final amount = int.tryParse(text);
  if (amount == null || amount < 1 || amount > 200) {
    return 'Informe um número entre 1 e 200.';
  }
  return null;
}

/// Valida o gatilho da recaída, ignorando espaços nas pontas.
String? validateRelapseTrigger(String? value) {
  final text = value?.trim() ?? '';
  if (text.length > 100) {
    return 'Use no máximo 100 caracteres.';
  }
  return null;
}

/// Valida a observação da recaída, ignorando espaços nas pontas.
String? validateRelapseNote(String? value) {
  final text = value?.trim() ?? '';
  if (text.length > 500) {
    return 'Use no máximo 500 caracteres.';
  }
  return null;
}

/// Valida a data da recaída, comparando apenas a data.
String? validateRelapseDate(
  DateTime? value,
  DateTime today,
  DateTime? quitDate,
) {
  if (value == null) {
    return 'Informe a data da recaída.';
  }

  final date = DateTime(value.year, value.month, value.day);
  final limit = DateTime(today.year, today.month, today.day);
  if (date.isAfter(limit)) {
    return 'A data não pode ser posterior a hoje.';
  }

  if (quitDate != null) {
    final start = DateTime(quitDate.year, quitDate.month, quitDate.day);
    if (date.isBefore(start)) {
      return 'A recaída não pode ser anterior à data em que você parou de fumar.';
    }
  }
  return null;
}
