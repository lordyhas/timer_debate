import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/round_format.dart';
import 'app_settings.dart';

/// Reads and writes [AppSettings] with shared_preferences.
class SettingsRepository {
  /// Creates a repository over an already loaded [SharedPreferences].
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _grace = 'graceSeconds';
  static const _vibration = 'vibration';
  static const _warn30 = 'warnThirtySeconds';
  static const _warn10 = 'warnTenSeconds';
  static const _theme = 'themeMode';
  static const _locale = 'localeCode';

  // Stored when the user picks the device language, so it is not confused
  // with "nothing stored yet" (which means the French default).
  static const _systemLocale = 'system';
  static const _keepOn = 'keepScreenOn';
  static const _govExtended = 'governmentExtended';
  static const _oppExtended = 'oppositionExtended';
  static const _preparation = 'includePreparation';

  /// Loads the saved settings, falling back to defaults for missing or
  /// invalid values.
  AppSettings load() {
    const defaults = AppSettings();
    final theme = _prefs.getString(_theme);
    final locale = _prefs.getString(_locale);
    return AppSettings(
      graceSeconds: (_prefs.getInt(_grace) ?? defaults.graceSeconds).clamp(
        AppSettings.minGraceSeconds,
        AppSettings.maxGraceSeconds,
      ),
      vibration: _prefs.getBool(_vibration) ?? defaults.vibration,
      warnThirtySeconds: _prefs.getBool(_warn30) ?? defaults.warnThirtySeconds,
      warnTenSeconds: _prefs.getBool(_warn10) ?? defaults.warnTenSeconds,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => defaults.themeMode,
      ),
      localeCode: switch (locale) {
        'fr' || 'en' => locale,
        _systemLocale => null,
        _ => defaults.localeCode,
      },
      keepScreenOn: _prefs.getBool(_keepOn) ?? defaults.keepScreenOn,
      lastFormat: RoundFormat(
        governmentExtended: _prefs.getBool(_govExtended) ?? false,
        oppositionExtended: _prefs.getBool(_oppExtended) ?? false,
        includePreparation: _prefs.getBool(_preparation) ?? false,
      ),
    );
  }

  /// Saves every setting.
  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _prefs.setInt(_grace, settings.graceSeconds),
      _prefs.setBool(_vibration, settings.vibration),
      _prefs.setBool(_warn30, settings.warnThirtySeconds),
      _prefs.setBool(_warn10, settings.warnTenSeconds),
      _prefs.setString(_theme, settings.themeMode.name),
      _prefs.setString(_locale, settings.localeCode ?? _systemLocale),
      _prefs.setBool(_keepOn, settings.keepScreenOn),
      _prefs.setBool(_govExtended, settings.lastFormat.governmentExtended),
      _prefs.setBool(_oppExtended, settings.lastFormat.oppositionExtended),
      _prefs.setBool(_preparation, settings.lastFormat.includePreparation),
    ]);
  }
}
