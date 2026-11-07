import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_theme_preference.dart';
import '../domain/theme_preference_repository.dart';

/// Implementação de [ThemePreferenceRepository] baseada em [SharedPreferences].
class SharedPreferencesThemeRepository implements ThemePreferenceRepository {
  SharedPreferencesThemeRepository(this._preferences);

  static const String _key = 'theme_preference';

  final SharedPreferences _preferences;

  @override
  AppThemePreference load() {
    final stored = _preferences.getString(_key);
    return AppThemePreference.values.firstWhere(
      (preference) => preference.name == stored,
      orElse: () => AppThemePreference.system,
    );
  }

  @override
  Future<void> save(AppThemePreference preference) async {
    await _preferences.setString(_key, preference.name);
  }
}
