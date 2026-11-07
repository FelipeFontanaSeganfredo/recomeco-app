import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_theme_preference.dart';
import '../domain/theme_preference_repository.dart';

/// Repositório da preferência de aparência, substituído em `main.dart`.
final themePreferenceRepositoryProvider = Provider<ThemePreferenceRepository>((
  ref,
) {
  throw UnimplementedError('themePreferenceRepositoryProvider não configurado');
});

/// Aparência escolhida para o aplicativo neste aparelho.
final themePreferenceProvider =
    NotifierProvider<ThemePreferenceController, AppThemePreference>(
      ThemePreferenceController.new,
    );

class ThemePreferenceController extends Notifier<AppThemePreference> {
  ThemePreferenceRepository get _repository =>
      ref.read(themePreferenceRepositoryProvider);

  @override
  AppThemePreference build() => _repository.load();

  Future<void> select(AppThemePreference preference) async {
    state = preference;
    try {
      await _repository.save(preference);
    } catch (_) {
      // A escolha continua valendo na sessão atual mesmo sem salvar.
    }
  }
}
