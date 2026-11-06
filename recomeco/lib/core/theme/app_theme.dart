import 'package:flutter/material.dart';

/// Define os temas claro e escuro do aplicativo.
class AppTheme {
  const AppTheme._();

  static const Color _seedColor = Color(0xFF2E7D6B);

  /// Tema claro baseado na cor semente do aplicativo.
  static ThemeData get light => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
    useMaterial3: true,
  );

  /// Tema escuro baseado na cor semente do aplicativo.
  static ThemeData get dark => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  );
}
