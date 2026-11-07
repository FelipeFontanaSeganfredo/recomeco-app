import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/form_page_layout.dart';
import '../../../core/widgets/submit_button.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/relapse.dart';
import '../domain/relapse_validators.dart';
import 'relapse_controller.dart';
import 'relapse_providers.dart';

/// Formulário de criação e edição de uma recaída.
class RelapseFormPage extends ConsumerStatefulWidget {
  const RelapseFormPage({
    super.key,
    this.id,
    this.initialDate,
    this.initialCigarettes,
  });

  /// Identificador da recaída em edição, ou `null` na criação.
  final String? id;

  /// Data inicial sugerida, como `yyyy-MM-dd`, na criação.
  final String? initialDate;

  /// Quantidade de cigarros sugerida, na criação.
  final String? initialCigarettes;

  @override
  ConsumerState<RelapseFormPage> createState() => _RelapseFormPageState();
}

class _RelapseFormPageState extends ConsumerState<RelapseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dateController;
  late final TextEditingController _cigarettesController;
  late final TextEditingController _triggerController;
  late final TextEditingController _noteController;

  Relapse? _initialRelapse;
  DateTime? _date;
  String? _dateError;
  bool _dateTextInitialized = false;

  bool get _isEditing => widget.id != null;

  @override
  void initState() {
    super.initState();
    final relapses = ref.read(relapsesProvider).value ?? const <Relapse>[];
    if (_isEditing) {
      for (final relapse in relapses) {
        if (relapse.id == widget.id) {
          _initialRelapse = relapse;
          break;
        }
      }
    }

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final quitDate = ref.read(currentProfileProvider).value?.quitDate;

    if (_isEditing) {
      final occurredAt = _initialRelapse?.occurredAt;
      _date = occurredAt == null
          ? todayDate
          : DateTime(occurredAt.year, occurredAt.month, occurredAt.day);
    } else {
      _date = _suggestedDate(today, todayDate, quitDate);
    }

    _dateController = TextEditingController();
    _cigarettesController = TextEditingController(
      text: _initialCigarettesText(),
    );
    _triggerController = TextEditingController(
      text: _initialRelapse?.trigger ?? '',
    );
    _noteController = TextEditingController(text: _initialRelapse?.note ?? '');
  }

  DateTime _suggestedDate(DateTime today, DateTime todayDate, DateTime? quit) {
    final initialDate = widget.initialDate;
    if (initialDate == null) {
      return todayDate;
    }

    final parsed = DateTime.tryParse(initialDate);
    if (parsed == null || validateRelapseDate(parsed, today, quit) != null) {
      return todayDate;
    }
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  String _initialCigarettesText() {
    final initial = _initialRelapse;
    if (initial != null) {
      return initial.cigarettesSmoked.toString();
    }

    final suggested = widget.initialCigarettes;
    if (suggested != null && validateRelapseCigarettes(suggested) == null) {
      return suggested.trim();
    }
    return '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dateTextInitialized) {
      return;
    }
    _dateTextInitialized = true;

    final date = _date;
    if (date != null) {
      _dateController.text = MaterialLocalizations.of(context)
          .formatCompactDate(date);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _cigarettesController.dispose();
    _triggerController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final lastDate = DateTime(today.year, today.month, today.day);
    final quitDate = ref.read(currentProfileProvider).value?.quitDate;
    final firstDate = quitDate == null
        ? DateTime(2000)
        : DateTime(quitDate.year, quitDate.month, quitDate.day);

    var initialDate = _date ?? lastDate;
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null || !mounted) {
      return;
    }

    final date = DateTime(picked.year, picked.month, picked.day);
    setState(() {
      _date = date;
      _dateController.text = MaterialLocalizations.of(context)
          .formatCompactDate(date);
      _dateError = validateRelapseDate(date, DateTime.now(), quitDate);
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final quitDate = ref.read(currentProfileProvider).value?.quitDate;
    final dateError = validateRelapseDate(_date, DateTime.now(), quitDate);
    setState(() => _dateError = dateError);

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || dateError != null) {
      return;
    }

    final trigger = _triggerController.text.trim();
    final note = _noteController.text.trim();
    final relapse = Relapse(
      id: _isEditing ? widget.id! : '',
      occurredAt: _date!,
      cigarettesSmoked: int.parse(_cigarettesController.text.trim()),
      trigger: trigger.isEmpty ? null : trigger,
      note: note.isEmpty ? null : note,
      createdAt: _initialRelapse?.createdAt,
      updatedAt: _initialRelapse?.updatedAt,
    );

    final controller = ref.read(relapseControllerProvider.notifier);
    if (_isEditing) {
      await controller.save(relapse);
    } else {
      await controller.create(relapse);
    }
    if (!mounted) {
      return;
    }
    if (ref.read(relapseControllerProvider).hasError) {
      return;
    }

    context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir recaída?'),
          content: const Text('Esta ação não pode ser desfeita.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }

    await ref.read(relapseControllerProvider.notifier).delete(widget.id!);
    if (!mounted) {
      return;
    }
    if (ref.read(relapseControllerProvider).hasError) {
      return;
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenAsyncErrors(context, ref, relapseControllerProvider);
    final isLoading = ref.watch(relapseControllerProvider).isLoading;
    final title = _isEditing ? 'Editar recaída' : 'Nova recaída';

    if (_isEditing && _initialRelapse == null) {
      return FormPageLayout(
        appBar: AppBar(title: Text(title)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Recaída não encontrada.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.pop(),
              child: const Text('Voltar'),
            ),
          ],
        ),
      );
    }

    return FormPageLayout(
      appBar: AppBar(title: Text(title)),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: 'Data',
                errorText: _dateError,
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cigarettesController,
              decoration: const InputDecoration(labelText: 'Cigarros fumados'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: validateRelapseCigarettes,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _triggerController,
              decoration: const InputDecoration(labelText: 'O que motivou'),
              textInputAction: TextInputAction.next,
              validator: validateRelapseTrigger,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Observação'),
              keyboardType: TextInputType.multiline,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              validator: validateRelapseNote,
            ),
            const SizedBox(height: 24),
            SubmitButton(
              label: 'Salvar',
              isLoading: isLoading,
              onPressed: _save,
            ),
            if (_isEditing) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: isLoading ? null : _delete,
                child: const Text('Excluir recaída'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
