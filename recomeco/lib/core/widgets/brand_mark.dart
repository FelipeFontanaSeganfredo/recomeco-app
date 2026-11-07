import 'package:flutter/material.dart';

/// Logotipo do Recomeço.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 96});

  /// Lado da imagem, em pixels lógicos.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/brand_mark.png',
      width: size,
      height: size,
      semanticLabel: 'Recomeço',
    );
  }
}
