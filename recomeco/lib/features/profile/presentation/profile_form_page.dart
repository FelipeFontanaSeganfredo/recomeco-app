import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/form_page_layout.dart';
import '../../../core/widgets/submit_button.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/profile_validators.dart';
import 'profile_controller.dart';
import 'profile_providers.dart';

/// Modo de exibição do formulário de perfil.
enum ProfileFormMode { onboarding, edit }

/// Formulário de configuração inicial e edição do perfil.
class ProfileFormPage extends ConsumerStatefulWidget {
  const ProfileFormPage({super.key, required this.mode});

  final ProfileFormMode mode;

  @override
  ConsumerState<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends ConsumerState<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _displayNameController;
  late final TextEditingController _quitDateController;
  late final TextEditingController _cigarettesPerDayController;
  late final TextEditingController _cigarettesPerPackController;
  late final TextEditingController _pricePerPackController;

  DateTime? _quitDate;
  String? _quitDateError;
  bool _quitDateTextInitialized = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentProfileProvider).value;

    _displayNameController = TextEditingController(
      text: profile?.displayName ?? '',
    );
    _quitDateController = TextEditingController();
    _cigarettesPerDayController = TextEditingController(
      text: profile?.cigarettesPerDay?.toString() ?? '',
    );
    _cigarettesPerPackController = TextEditingController(
      text:
          profile?.cigarettesPerPack?.toString() ??
          (widget.mode == ProfileFormMode.onboarding ? '20' : ''),
    );
    _pricePerPackController = TextEditingController(
      text: _formatPrice(profile?.pricePerPack),
    );

    final quitDate = profile?.quitDate;
    if (quitDate != null) {
      _quitDate = DateTime(quitDate.year, quitDate.month, quitDate.day);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_quitDateTextInitialized) {
      return;
    }
    _quitDateTextInitialized = true;

    final quitDate = _quitDate;
    if (quitDate != null) {
      _quitDateController.text = MaterialLocalizations.of(context)
          .formatCompactDate(quitDate);
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _quitDateController.dispose();
    _cigarettesPerDayController.dispose();
    _cigarettesPerPackController.dispose();
    _pricePerPackController.dispose();
    super.dispose();
  }

  String _formatPrice(double? price) {
    if (price == null) {
      return '';
    }
    return price.toStringAsFixed(2).replaceAll('.', ',');
  }

  Future<void> _pickQuitDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _quitDate ?? DateTime(today.year, today.month, today.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked == null || !mounted) {
      return;
    }

    final date = DateTime(picked.year, picked.month, picked.day);
    setState(() {
      _quitDate = date;
      _quitDateController.text = MaterialLocalizations.of(context)
          .formatCompactDate(date);
      _quitDateError = validateQuitDate(date, DateTime.now());
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final quitDateError = validateQuitDate(_quitDate, DateTime.now());
    setState(() => _quitDateError = quitDateError);

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || quitDateError != null) {
      return;
    }

    final current = ref.read(currentProfileProvider).value;
    if (current == null) {
      return;
    }

    final profile = current.copyWith(
      displayName: _displayNameController.text.trim(),
      quitDate: _quitDate,
      cigarettesPerDay: int.parse(_cigarettesPerDayController.text.trim()),
      cigarettesPerPack: int.parse(_cigarettesPerPackController.text.trim()),
      pricePerPack: parsePrice(_pricePerPackController.text),
    );

    await ref.read(profileControllerProvider.notifier).save(profile);
    if (!mounted) {
      return;
    }
    if (ref.read(profileControllerProvider).hasError) {
      return;
    }

    if (widget.mode == ProfileFormMode.edit) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    listenAsyncErrors(context, ref, profileControllerProvider);
    final isLoading = ref.watch(profileControllerProvider).isLoading;
    final isOnboarding = widget.mode == ProfileFormMode.onboarding;
    if (isOnboarding) {
      listenAsyncErrors(context, ref, authControllerProvider);
    }
    final theme = Theme.of(context);

    return FormPageLayout(
      appBar: AppBar(
        title: Text(isOnboarding ? 'Configuração inicial' : 'Editar perfil'),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isOnboarding) ...[
              const Center(child: BrandMark(size: 72)),
              const SizedBox(height: 16),
              Text(
                'Vamos preparar o seu recomeço',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Com estes dados, calculamos seu progresso e sua economia. '
                'Você pode alterá-los depois no perfil.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
            ],
            TextFormField(
              controller: _displayNameController,
              decoration: const InputDecoration(
                labelText: 'Como quer ser chamado',
              ),
              textInputAction: TextInputAction.next,
              validator: validateDisplayName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quitDateController,
              decoration: InputDecoration(
                labelText: 'Data em que parou de fumar',
                errorText: _quitDateError,
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: _pickQuitDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cigarettesPerDayController,
              decoration: const InputDecoration(labelText: 'Cigarros por dia'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: validateCigarettesPerDay,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cigarettesPerPackController,
              decoration: const InputDecoration(labelText: 'Cigarros por maço'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: validateCigarettesPerPack,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _pricePerPackController,
              decoration: const InputDecoration(
                labelText: 'Preço do maço (R\$)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              validator: validatePrice,
            ),
            const SizedBox(height: 24),
            SubmitButton(
              label: isOnboarding ? 'Começar' : 'Salvar',
              isLoading: isLoading,
              onPressed: _save,
            ),
            if (isOnboarding) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: isLoading
                    ? null
                    : () => ref.read(authControllerProvider.notifier).signOut(),
                child: const Text('Sair'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
