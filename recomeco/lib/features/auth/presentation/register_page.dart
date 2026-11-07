import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/async_error_listener.dart';
import '../../../core/widgets/form_page_layout.dart';
import '../../../core/widgets/submit_button.dart';
import '../domain/auth_validators.dart';
import 'auth_controller.dart';

/// Tela de cadastro com e-mail e senha.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    await ref
        .read(authControllerProvider.notifier)
        .registerWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    listenAsyncErrors(context, ref, authControllerProvider);
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return FormPageLayout(
      appBar: AppBar(title: const Text('Criar conta')),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'E-mail'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: validateEmail,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Senha'),
              obscureText: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: validatePassword,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmationController,
              decoration: const InputDecoration(labelText: 'Confirmar senha'),
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (value) =>
                  validatePasswordConfirmation(value, _passwordController.text),
            ),
            const SizedBox(height: 24),
            SubmitButton(
              label: 'Criar conta',
              isLoading: isLoading,
              onPressed: _register,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: isLoading ? null : () => context.go(AppRoutes.login),
              child: const Text('Já tenho conta'),
            ),
          ],
        ),
      ),
    );
  }
}
