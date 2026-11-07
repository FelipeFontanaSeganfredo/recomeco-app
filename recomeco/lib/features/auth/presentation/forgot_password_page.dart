import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/form_page_layout.dart';
import '../../../core/widgets/submit_button.dart';
import '../domain/auth_validators.dart';
import 'auth_controller.dart';

/// Tela de recuperação de senha por e-mail.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _linkSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _linkSent = false);
    await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email: _emailController.text);
    if (!mounted) {
      return;
    }
    if (ref.read(authControllerProvider).hasError) {
      return;
    }
    setState(() => _linkSent = true);
  }

  @override
  Widget build(BuildContext context) {
    listenAsyncErrors(context, ref, authControllerProvider);
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return FormPageLayout(
      appBar: AppBar(title: const Text('Recuperar senha')),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'E-mail'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: validateEmail,
            ),
            const SizedBox(height: 24),
            SubmitButton(
              label: 'Enviar link',
              isLoading: isLoading,
              onPressed: _sendLink,
            ),
            if (_linkSent) ...[
              const SizedBox(height: 24),
              const Text(
                'Se houver uma conta com este e-mail, enviamos um link para '
                'redefinir a senha.',
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
