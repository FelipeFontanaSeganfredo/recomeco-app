/// Valida o e-mail informado, ignorando espaços nas pontas.
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) {
    return 'Informe o e-mail.';
  }

  final isValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return isValid ? null : 'Informe um e-mail válido.';
}

/// Valida a senha informada.
String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) {
    return 'Informe a senha.';
  }
  if (password.length < 6) {
    return 'A senha deve ter pelo menos 6 caracteres.';
  }
  return null;
}

/// Valida a confirmação de senha comparando com a senha informada.
String? validatePasswordConfirmation(String? value, String password) {
  final confirmation = value ?? '';
  if (confirmation.isEmpty) {
    return 'Confirme a senha.';
  }
  if (confirmation != password) {
    return 'As senhas não coincidem.';
  }
  return null;
}
