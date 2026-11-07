import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/app_theme_preference.dart';
import 'theme_preference_controller.dart';

/// Seletor de aparência com as opções Sistema, Claro e Escuro.
class AppearanceSelector extends ConsumerWidget {
  const AppearanceSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final selected = ref.watch(themePreferenceProvider);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in _AppearanceOption.values)
              Expanded(
                child: _AppearanceOptionButton(
                  option: option,
                  isSelected: selected == option.preference,
                  onTap: () => ref
                      .read(themePreferenceProvider.notifier)
                      .select(option.preference),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppearanceOption {
  const _AppearanceOption({
    required this.label,
    required this.icon,
    required this.preference,
  });

  static const List<_AppearanceOption> values = [
    _AppearanceOption(
      label: 'Sistema',
      icon: Icons.brightness_auto_outlined,
      preference: AppThemePreference.system,
    ),
    _AppearanceOption(
      label: 'Claro',
      icon: Icons.light_mode_outlined,
      preference: AppThemePreference.light,
    ),
    _AppearanceOption(
      label: 'Escuro',
      icon: Icons.dark_mode_outlined,
      preference: AppThemePreference.dark,
    ),
  ];

  final String label;
  final IconData icon;
  final AppThemePreference preference;
}

class _AppearanceOptionButton extends StatelessWidget {
  const _AppearanceOptionButton({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _AppearanceOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = isSelected ? colors.onPrimary : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: option.label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius - 4),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? colors.primary : null,
              borderRadius: BorderRadius.circular(AppTheme.controlRadius - 4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(option.icon, color: foreground),
                const SizedBox(height: 6),
                Text(
                  option.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
