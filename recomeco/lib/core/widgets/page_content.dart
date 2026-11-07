import 'package:flutter/material.dart';

/// Área rolável e centralizada que limita a largura do conteúdo da página.
class PageContent extends StatelessWidget {
  const PageContent({super.key, required this.child, this.maxWidth = 720});

  final Widget child;

  /// Largura máxima do conteúdo, em pixels lógicos.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
