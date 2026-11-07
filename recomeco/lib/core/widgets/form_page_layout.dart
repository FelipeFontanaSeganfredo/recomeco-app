import 'package:flutter/material.dart';

/// Estrutura comum das telas de formulário.
class FormPageLayout extends StatelessWidget {
  const FormPageLayout({
    super.key,
    this.appBar,
    this.title,
    required this.child,
  });

  final PreferredSizeWidget? appBar;
  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final title = this.title;

    return Scaffold(
      appBar: appBar,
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
                  if (title != null) ...[
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                  ],
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
