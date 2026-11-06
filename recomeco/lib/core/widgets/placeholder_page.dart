import 'package:flutter/material.dart';

/// Página provisória exibida enquanto a funcionalidade não é implementada.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Esta área será implementada em breve.')),
    );
  }
}
