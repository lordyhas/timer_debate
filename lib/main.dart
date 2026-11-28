import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'services/platform_services.dart';
import 'settings/settings_repository.dart';

/// Loads the saved settings, then starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    TimerDebateApp(
      settingsRepository: SettingsRepository(prefs),
      services: PlatformServices.device(),
    ),
  );
}
