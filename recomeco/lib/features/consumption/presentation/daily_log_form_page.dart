import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/form_page_layout.dart';
import '../../../core/widgets/submit_button.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../relapses/domain/relapse.dart';
import '../../relapses/domain/relapse_suggestion.dart';
import '../../relapses/presentation/relapse_providers.dart';
import '../domain/daily_log.dart';
import '../domain/daily_log_validators.dart';
import 'daily_log_controller.dart';
import 'daily_log_providers.dart';

/// Formulário de criação e edição de um registro diário.
class DailyLogFormPage extends ConsumerStatefulWidget {
  const DailyLogFormPage({super.key, this.date});

  /// Data do registro em edição, ou `null` na criação.
  final String? date;

  @override
  ConsumerState<DailyLogFormPage> createState() => _DailyLogFormPageState();
}

class _DailyLogFormPageState extends ConsumerState<DailyLogFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dateController;
  late final TextEditingController _cigarettesController;
  late final TextEditingController _noteController;

  DailyLog? _initialLog;
  DateTime? _date;
  int? _cravingLevel;
  String? _dateError;
  bool _dateTextInitialized = false;

  bool get _isEditing => widget.date != null;

  @override
  void initState() {
    super.initState();
    final logs = ref.read(dailyLogsProvider).value ?? const <DailyLog>[];
    if (_isEditing) {
      for (final log in logs) {
        if (log.date == widget.date) {
          _initialLog = log;
          break;
        }
      }
    }

    final today = DateTime.now();
    _date = _isEditing
        ? DailyLog.dateFromKey(widget.date!)
        : DateTime(today.year, today.month, today.day);

    _dateController = TextEditingController();
    _cigarettesController = TextEditingController(
      text: _initialLog?.cigarettesSmoked.toString() ?? '',
    );
    _noteController = TextEditingController(text: _initialLog?.note ?? '');
    _cravingLevel = _initialLog?.cravingLevel;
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
    _noteController.dispose();
    super.dispose();
  }

  Iterable<String> _existingDates() {
    final logs = ref.read(dailyLogsProvider).value ?? const <DailyLog>[];
    return logs.map((log) => log.date);
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final lastDate = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? lastDate,
      firstDate: DateTime(2000),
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
      _dateError = validateLogDate(date, DateTime.now(), _existingDates());
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    String? dateError;
    if (!_isEditing) {
      dateError = validateLogDate(_date, DateTime.now(), _existingDates());
      setState(() => _dateError = dateError);
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || dateError != null) {
      return;
    }

    final note = _noteController.text.trim();
    final log = DailyLog(
      date: _isEditing ? widget.date! : DailyLog.dateKeyFor(_date!),
      cigarettesSmoked: int.parse(_cigarettesController.text.trim()),
      cravingLevel: _cravingLevel,
      note: note.isEmpty ? null : note,
    );

    final controller = ref.read(dailyLogControllerProvider.notifier);
    if (_isEditing) {
      await controller.save(log);
    } else {
      await controller.create(log);
    }
    if (!mounted) {
      return;
    }
    if (ref.read(dailyLogControllerProvider).hasError) {
      return;
    }

    final shouldSuggest = await _shouldSuggestRelapse(log);
    if (!mounted) {
      return;
    }
    if (shouldSuggest) {
      await _showRelapseSuggestion(log);
      return;
    }

    context.pop();
  }

  /// Decide se o registro salvo deve sugerir uma recaída.
  ///
  /// Na edição, só verifica quando o registro anterior não tinha cigarros.
  /// Falhas ao ler as recaídas não impedem a volta para a lista.
  Future<bool> _shouldSuggestRelapse(DailyLog log) async {
    if (_isEditing && _initialLog?.cigarettesSmoked != 0) {
      return false;
    }

    final List<Relapse> relapses;
    try {
      // A espera tem limite para o formulario nunca ficar preso sem resposta.
      relapses = await ref
          .read(relapsesProvider.future)
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      return false;
    }
    if (!mounted) {
      return false;
    }

    return shouldSuggestRelapse(
      logDate: log.date,
      cigarettesSmoked: log.cigarettesSmoked,
      quitDate: ref.read(currentProfileProvider).value?.quitDate,
      relapses: relapses,
    );
  }

  Future<void> _showRelapseSuggestion(DailyLog log) async {
    final register = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Registrar como recaída?'),
          content: const Text(
            'Registrar um dia com cigarros não zera sua contagem. '
            'Se você considera este dia uma recaída, pode registrá-lo agora.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Agora não'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Registrar recaída'),
            ),
          ],
        );
      },
    );
    if (!mounted) {
      return;
    }

    if (register == true) {
      context.pushReplacement(
        AppRoutes.relapseNewFromLog(
          date: log.date,
          cigarettes: log.cigarettesSmoked,
        ),
      );
      return;
    }

    context.pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir registro?'),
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

    await ref.read(dailyLogControllerProvider.notifier).delete(widget.date!);
    if (!mounted) {
      return;
    }
    if (ref.read(dailyLogControllerProvider).hasError) {
      return;
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenAsyncErrors(context, ref, dailyLogControllerProvider);
    // Mantem as recaidas ativas: sem um ouvinte, o Riverpod pausa o stream e
    // `relapsesProvider.future` poderia nunca terminar ao salvar o registro.
    ref.watch(relapsesProvider);
    final isLoading = ref.watch(dailyLogControllerProvider).isLoading;
    final title = _isEditing ? 'Editar registro' : 'Novo registro';

    if (_isEditing && _initialLog == null) {
      return FormPageLayout(
        appBar: AppBar(title: Text(title)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Registro não encontrado.', textAlign: TextAlign.center),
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
                suffixIcon: _isEditing
                    ? null
                    : const Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: _isEditing ? null : _pickDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cigarettesController,
              decoration: const InputDecoration(labelText: 'Cigarros fumados'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: validateCigarettesSmoked,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int?>(
              initialValue: _cravingLevel,
              decoration: const InputDecoration(labelText: 'Vontade de fumar'),
              items: const [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Não informar'),
                ),
                DropdownMenuItem<int?>(value: 1, child: Text('1')),
                DropdownMenuItem<int?>(value: 2, child: Text('2')),
                DropdownMenuItem<int?>(value: 3, child: Text('3')),
                DropdownMenuItem<int?>(value: 4, child: Text('4')),
                DropdownMenuItem<int?>(value: 5, child: Text('5')),
              ],
              onChanged: (value) => setState(() => _cravingLevel = value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Observação'),
              keyboardType: TextInputType.multiline,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              validator: validateLogNote,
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
                child: const Text('Excluir registro'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
