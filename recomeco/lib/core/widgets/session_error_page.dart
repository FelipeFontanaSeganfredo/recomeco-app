import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/profile/presentation/profile_providers.dart';
import 'async_error_listener.dart';

/// Página exibida quando o perfil não pôde ser carregado.
class SessionErrorPage extends ConsumerWidget {
  const SessionErrorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenAsyncErrors(context, ref, authControllerProvider);
    final error = ref.watch(currentProfileProvider).error;
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Erro')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    error == null
                        ? 'Não foi possível carregar seu perfil.'
                        : errorMessageFor(error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => ref.invalidate(currentProfileProvider),
                    child: const Text('Tentar novamente'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: isLoading
                        ? null
                        : () => ref
                              .read(authControllerProvider.notifier)
                              .signOut(),
                    child: const Text('Sair'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
