import 'app_theme_preference.dart';

/// Armazenamento local da aparência escolhida.
abstract class ThemePreferenceRepository {
  AppThemePreference load();
  Future<void> save(AppThemePreference preference);
}
