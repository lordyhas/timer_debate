import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../../settings/app_settings.dart';
import '../../settings/settings_cubit.dart';

/// Timer, alert and display preferences. Changes apply and save at once.
class SettingsPage extends StatelessWidget {
  /// Creates the settings page.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SettingsCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, s) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
              children: [
                _SectionTitle(l10n.settingsTimer),
                ListTile(
                  title: Text(l10n.graceLabel),
                  subtitle: Text(l10n.graceHint),
                  trailing: Text(
                    l10n.secondsShort(s.graceSeconds),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Slider(
                  value: s.graceSeconds.toDouble(),
                  min: AppSettings.minGraceSeconds.toDouble(),
                  max: AppSettings.maxGraceSeconds.toDouble(),
                  divisions: 6,
                  label: l10n.secondsShort(s.graceSeconds),
                  onChanged: (v) =>
                      cubit.update((s) => s.copyWith(graceSeconds: v.round())),
                ),
                _SectionTitle(l10n.settingsAlerts),
                SwitchListTile(
                  title: Text(l10n.vibration),
                  subtitle: Text(l10n.vibrationHint),
                  value: s.vibration,
                  onChanged: (v) =>
                      cubit.update((s) => s.copyWith(vibration: v)),
                ),
                SwitchListTile(
                  title: Text(l10n.warnThirty),
                  value: s.warnThirtySeconds,
                  onChanged: s.vibration
                      ? (v) => cubit.update(
                          (s) => s.copyWith(warnThirtySeconds: v),
                        )
                      : null,
                ),
                SwitchListTile(
                  title: Text(l10n.warnTen),
                  value: s.warnTenSeconds,
                  onChanged: s.vibration
                      ? (v) =>
                            cubit.update((s) => s.copyWith(warnTenSeconds: v))
                      : null,
                ),
                _SectionTitle(l10n.settingsDisplay),
                ListTile(title: Text(l10n.theme)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(l10n.themeSystem),
                        icon: const Icon(Icons.brightness_auto_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(l10n.themeLight),
                        icon: const Icon(Icons.light_mode_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(l10n.themeDark),
                        icon: const Icon(Icons.dark_mode_rounded),
                      ),
                    ],
                    selected: {s.themeMode},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) =>
                        cubit.update((s) => s.copyWith(themeMode: v.single)),
                  ),
                ),
                ListTile(title: Text(l10n.language)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'system',
                        label: Text(l10n.languageSystem),
                      ),
                      const ButtonSegment(value: 'fr', label: Text('Français')),
                      const ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {s.localeCode ?? 'system'},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) => cubit.update(
                      (s) => s.copyWith(
                        localeCode: () =>
                            v.single == 'system' ? null : v.single,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: Text(l10n.keepScreenOn),
                  subtitle: Text(l10n.keepScreenOnHint),
                  value: s.keepScreenOn,
                  onChanged: (v) =>
                      cubit.update((s) => s.copyWith(keepScreenOn: v)),
                ),
                _SectionTitle(l10n.about),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(l10n.appTitle),
                  subtitle: Text(l10n.rulesSource),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
