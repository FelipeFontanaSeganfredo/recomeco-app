import 'package:recomeco/features/settings/domain/app_theme_preference.dart';
import 'package:recomeco/features/settings/domain/theme_preference_repository.dart';

/// Repositório de preferência de aparência em memória usado nos testes.
class FakeThemePreferenceRepository implements ThemePreferenceRepository {
  FakeThemePreferenceRepository({
    this.initialPreference = AppThemePreference.system,
  });

  final AppThemePreference initialPreference;

  /// Quando verdadeiro, [save] lança uma exceção.
  bool failOnSave = false;

  /// Preferências gravadas, na ordem em que foram salvas.
  final List<AppThemePreference> saved = <AppThemePreference>[];

  @override
  AppThemePreference load() => initialPreference;

  @override
  Future<void> save(AppThemePreference preference) async {
    if (failOnSave) {
      throw StateError('Falha ao salvar a preferência de aparência.');
    }
    saved.add(preference);
  }
}
