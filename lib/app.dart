import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'services/platform_services.dart';
import 'settings/app_settings.dart';
import 'settings/settings_cubit.dart';
import 'settings/settings_repository.dart';
import 'ui/pages/home_page.dart';

/// Root widget: provides the settings and device services, and applies the
/// chosen theme and language.
class TimerDebateApp extends StatelessWidget {
  /// Creates the app.
  const TimerDebateApp({
    super.key,
    required this.settingsRepository,
    required this.services,
  });

  /// Where the settings are stored.
  final SettingsRepository settingsRepository;

  /// Vibration and wake lock.
  final PlatformServices services;

  /// Supported languages; French first, so it is the fallback.
  static const supportedLocales = [Locale('fr'), Locale('en')];

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: services,
      child: BlocProvider(
        create: (_) => SettingsCubit(settingsRepository),
        child: BlocBuilder<SettingsCubit, AppSettings>(
          buildWhen: (a, b) =>
              a.themeMode != b.themeMode || a.localeCode != b.localeCode,
          builder: (context, settings) => MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const HomePage(),
          ),
        ),
      ),
    );
  }
}
