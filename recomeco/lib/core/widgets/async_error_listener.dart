import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../errors/app_failure.dart';

/// Devolve a mensagem a ser exibida para um erro assíncrono.
String errorMessageFor(Object error) {
  if (error is AppFailure) {
    return error.message;
  }
  return 'Não foi possível concluir a operação. Tente novamente.';
}

/// Exibe em um [SnackBar] os erros produzidos por [provider].
void listenAsyncErrors(
  BuildContext context,
  WidgetRef ref,
  ProviderListenable<AsyncValue<void>> provider,
) {
  ref.listen<AsyncValue<void>>(provider, (previous, next) {
    final error = next.error;
    if (error == null || next.isLoading) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(errorMessageFor(error))));
  });
}
