import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/firebase/app_check_setup.dart';
import 'features/settings/data/shared_preferences_theme_repository.dart';
import 'features/settings/presentation/theme_preference_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await activateAppCheck();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        themePreferenceRepositoryProvider.overrideWithValue(
          SharedPreferencesThemeRepository(preferences),
        ),
      ],
      child: const RecomecoApp(),
    ),
  );
}
