import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fornece a data e a hora atuais para as funcionalidades que dependem do
/// relógio, permitindo substituí-las nos testes.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
