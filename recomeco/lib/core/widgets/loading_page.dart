import 'package:flutter/material.dart';

/// Página exibida enquanto o estado da sessão é carregado.
class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
