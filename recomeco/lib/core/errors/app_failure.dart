/// Falha de aplicação com uma mensagem pronta para ser exibida ao usuário.
class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
