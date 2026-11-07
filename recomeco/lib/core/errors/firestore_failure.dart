import 'app_failure.dart';

/// Converte um código de erro do Cloud Firestore em [AppFailure].
AppFailure firestoreFailureFromCode(String code) {
  final message = switch (code) {
    'permission-denied' => 'Você não tem permissão para acessar estes dados.',
    'unavailable' || 'deadline-exceeded' =>
      'Sem conexão com o servidor. Verifique sua internet e tente novamente.',
    _ => 'Não foi possível acessar seus dados. Tente novamente.',
  };

  return AppFailure(message);
}
