import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/currency_format.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/page_content.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/user_profile.dart';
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
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configurações',
          ),
        ],
      ),
      body: SafeArea(
        child: PageContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (profile != null) ...[
                _ProfileHeader(profile: profile),
                const SizedBox(height: 24),
                _ProfileDetailsCard(profile: profile),
                const SizedBox(height: 24),
              ],
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.profileEdit),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Editar perfil'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: isLoading
                    ? null
                    : () => ref.read(authControllerProvider.notifier).signOut(),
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
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = profile.displayName.trim();
    final initial = name.isEmpty ? '' : name.substring(0, 1).toUpperCase();

    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: colors.primaryContainer,
          child: Text(
            initial,
            style: theme.textTheme.displaySmall?.copyWith(
              color: colors.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          profile.displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          profile.email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ProfileDetailsCard extends StatelessWidget {
  const _ProfileDetailsCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final details = <_ProfileDetailData>[
      if (profile.quitDate != null)
        _ProfileDetailData(
          icon: Icons.event_available_outlined,
          label: 'Data de parada',
          value: MaterialLocalizations.of(context)
              .formatCompactDate(profile.quitDate!),
        ),
      if (profile.cigarettesPerDay != null)
        _ProfileDetailData(
          icon: Icons.smoke_free,
          label: 'Cigarros por dia',
          value: '${profile.cigarettesPerDay}',
        ),
      if (profile.cigarettesPerPack != null)
        _ProfileDetailData(
          icon: Icons.inventory_2_outlined,
          label: 'Cigarros por maço',
          value: '${profile.cigarettesPerPack}',
        ),
      if (profile.pricePerPack != null)
        _ProfileDetailData(
          icon: Icons.payments_outlined,
          label: 'Preço do maço',
          value: formatCurrency(profile.pricePerPack!),
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            for (var index = 0; index < details.length; index++) ...[
              if (index > 0) const Divider(),
              _ProfileDetailRow(data: details[index]),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileDetailData {
  const _ProfileDetailData({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({required this.data});

  final _ProfileDetailData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(data.icon, size: 20, color: colors.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              data.label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              data.value,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
