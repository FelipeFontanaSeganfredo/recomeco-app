import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recomeco/features/settings/data/shared_preferences_theme_repository.dart';
import 'package:recomeco/features/settings/domain/app_theme_preference.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferencesThemeRepository> repositoryWith(
    Map<String, Object> values,
  ) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferencesThemeRepository(
      await SharedPreferences.getInstance(),
    );
  }

  test('sem valor salvo devolve system', () async {
    final repository = await repositoryWith({});

    expect(repository.load(), AppThemePreference.system);
  });

  test('valor desconhecido devolve system', () async {
    final repository = await repositoryWith({'theme_preference': 'sepia'});

    expect(repository.load(), AppThemePreference.system);
  });

  for (final preference in AppThemePreference.values) {
    test('salvar e carregar de novo devolve ${preference.name}', () async {
      final repository = await repositoryWith({});
      await repository.save(preference);

      SharedPreferences.resetStatic();
      final reloaded = SharedPreferencesThemeRepository(
        await SharedPreferences.getInstance(),
      );

      expect(reloaded.load(), preference);
    });
  }
}
