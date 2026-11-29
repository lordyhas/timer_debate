import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timer_debate/models/round_format.dart';
import 'package:timer_debate/round/round_cubit.dart';
import 'package:timer_debate/services/alert_service.dart';
import 'package:timer_debate/settings/app_settings.dart';
import 'package:timer_debate/settings/settings_cubit.dart';
import 'package:timer_debate/timer/speech_phase.dart';

import 'helpers.dart';

void main() {
  group('AlertService', () {
    late FakeVibrator vibrator;
    late AppSettings settings;
    late DateTime now;
    late AlertService service;

    setUp(() {
      vibrator = FakeVibrator();
      settings = const AppSettings();
      now = DateTime(2026);
      service = AlertService(
        vibrator: vibrator,
        settings: () => settings,
        now: () => now,
      );
    });

    void later() => now = now.add(const Duration(seconds: 5));

    test('plays a distinct pattern for each kind of event', () {
      for (final event in TimerEvent.values) {
        service.handle(event);
        later();
      }
      expect(vibrator.patterns, hasLength(TimerEvent.values.length));
      expect(
        vibrator.patterns.last,
        AlertService.patterns[TimerEvent.graceOver],
      );
    });

    test('does nothing when vibration is off', () {
      settings = const AppSettings(vibration: false);
      service.handle(TimerEvent.timeUp);
      expect(vibrator.patterns, isEmpty);
    });

    test('respects the 30 s and 10 s switches', () {
      settings = const AppSettings(
        warnThirtySeconds: false,
        warnTenSeconds: false,
      );
      service.handle(TimerEvent.thirtySecondsLeft);
      later();
      service.handle(TimerEvent.tenSecondsLeft);
      expect(vibrator.patterns, isEmpty);
    });

    test('simultaneous events vibrate once unless more important', () {
      service.handle(TimerEvent.questionsClosed);
      service.handle(TimerEvent.thirtySecondsLeft); // less important: skipped
      expect(vibrator.patterns, hasLength(1));
      service.handle(TimerEvent.timeUp); // more important: plays
      expect(vibrator.patterns, hasLength(2));
    });
  });

  group('SettingsRepository and SettingsCubit', () {
    test('defaults on first launch', () async {
      final repository = await fakeSettingsRepository();
      expect(repository.load(), const AppSettings());
    });

    test('saves and reloads every setting', () async {
      final repository = await fakeSettingsRepository();
      final cubit = SettingsCubit(repository);
      await cubit.update(
        (s) => s.copyWith(
          graceSeconds: 20,
          vibration: false,
          warnTenSeconds: false,
          themeMode: ThemeMode.dark,
          localeCode: () => 'en',
          keepScreenOn: false,
          lastFormat: const RoundFormat(
            oppositionExtended: true,
            includePreparation: true,
          ),
        ),
      );
      expect(repository.load(), cubit.state);

      await cubit.update((s) => s.copyWith(localeCode: () => null));
      expect(repository.load().localeCode, isNull);
      await cubit.close();
    });

    test('ignores invalid stored values', () async {
      final repository = await fakeSettingsRepository({
        'graceSeconds': 999,
        'themeMode': 'neon',
        'localeCode': 'de',
      });
      final settings = repository.load();
      expect(settings.graceSeconds, AppSettings.maxGraceSeconds);
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.localeCode, AppSettings.defaultLocaleCode);
    });

    test('French by default, device language kept once chosen', () async {
      final repository = await fakeSettingsRepository();
      expect(repository.load().localeCode, 'fr');

      final cubit = SettingsCubit(repository);
      await cubit.update((s) => s.copyWith(localeCode: () => null));
      expect(repository.load().localeCode, isNull);
      await cubit.close();
    });
  });

  group('RoundCubit', () {
    test('moves through the speeches and marks the ones left as done', () {
      final cubit = RoundCubit(const RoundFormat().speeches());
      expect(cubit.state.hasPrevious, isFalse);

      cubit.next();
      expect(cubit.state.index, 1);
      expect(cubit.state.done, {0});

      cubit.previous();
      expect(cubit.state.index, 0);
      expect(cubit.state.done, {0});

      cubit.goTo(5);
      expect(cubit.state.hasNext, isFalse);
      cubit.next(); // past the end: ignored
      expect(cubit.state.index, 5);
      cubit.close();
    });
  });
}
