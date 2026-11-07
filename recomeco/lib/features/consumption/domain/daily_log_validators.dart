import 'daily_log.dart';

/// Valida a quantidade de cigarros fumados no dia.
String? validateCigarettesSmoked(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return 'Informe quantos cigarros você fumou.';
  }

  final amount = int.tryParse(text);
  if (amount == null || amount < 0 || amount > 200) {
    return 'Informe um número entre 0 e 200.';
  }
  return null;
}

/// Valida a observação do registro, ignorando espaços nas pontas.
String? validateLogNote(String? value) {
  final text = value?.trim() ?? '';
  if (text.length > 500) {
    return 'Use no máximo 500 caracteres.';
  }
  return null;
}

/// Valida a data do registro, comparando apenas a data.
String? validateLogDate(
  DateTime? value,
  DateTime today,
  Iterable<String> existingDates,
) {
  if (value == null) {
    return 'Informe a data do registro.';
  }

  final date = DateTime(value.year, value.month, value.day);
  final limit = DateTime(today.year, today.month, today.day);
  if (date.isAfter(limit)) {
    return 'A data não pode ser posterior a hoje.';
  }

  if (existingDates.contains(DailyLog.dateKeyFor(date))) {
    return 'Já existe um registro nesta data. Abra-o na lista para editar.';
  }
  return null;
}
