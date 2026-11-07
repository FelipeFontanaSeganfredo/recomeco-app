import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../auth/presentation/auth_controller.dart';
import 'profile_providers.dart';

/// Aba de perfil do usuário.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenAsyncErrors(context, ref, authControllerProvider);
    final profile = ref.watch(currentProfileProvider).value;
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (profile != null) ...[
                    _ProfileDetail(label: 'Nome', value: profile.displayName),
                    _ProfileDetail(label: 'E-mail', value: profile.email),
                    if (profile.quitDate != null)
                      _ProfileDetail(
                        label: 'Data de parada',
                        value: MaterialLocalizations.of(context)
                            .formatCompactDate(profile.quitDate!),
                      ),
                    if (profile.cigarettesPerDay != null)
                      _ProfileDetail(
                        label: 'Cigarros por dia',
                        value: '${profile.cigarettesPerDay}',
                      ),
                    if (profile.cigarettesPerPack != null)
                      _ProfileDetail(
                        label: 'Cigarros por maço',
                        value: '${profile.cigarettesPerPack}',
                      ),
                    if (profile.pricePerPack != null)
                      _ProfileDetail(
                        label: 'Preço do maço',
                        value: _formatPrice(profile.pricePerPack!),
                      ),
                    const SizedBox(height: 24),
                  ],
                  OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.profileEdit),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Editar perfil'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: isLoading
                        ? null
                        : () => ref
                              .read(authControllerProvider.notifier)
                              .signOut(),
                    child: isLoading
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Sair'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    return 'R\$ ${price.toStringAsFixed(2).replaceAll('.', ',')}';
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
