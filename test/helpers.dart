import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timer_debate/app.dart';
import 'package:timer_debate/services/platform_services.dart';
import 'package:timer_debate/settings/settings_repository.dart';
import 'package:timer_debate/timer/time_source.dart';

/// Clock moved by hand.
class FakeTimeSource implements TimeSource {
  Duration _now = Duration.zero;

  @override
  Duration now() => _now;

  /// Moves the clock forward.
  void advance(Duration d) => _now += d;
}

/// Records the patterns it is asked to play.
class FakeVibrator implements Vibrator {
  final patterns = <List<int>>[];

  @override
  Future<void> vibrate(List<int> pattern) async => patterns.add(pattern);
}

/// Records the wake lock requests.
class FakeScreenAwake implements ScreenAwake {
  final calls = <bool>[];

  @override
  Future<void> keepOn(bool on) async => calls.add(on);
}

/// Fake device services.
PlatformServices fakeServices() =>
    PlatformServices(vibrator: FakeVibrator(), screenAwake: FakeScreenAwake());

/// A settings repository over empty (or [values]) mock preferences.
Future<SettingsRepository> fakeSettingsRepository([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SettingsRepository(await SharedPreferences.getInstance());
}

/// Pumps the whole app with fake services and empty settings (French UI).
Future<PlatformServices> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {'localeCode': 'fr'},
}) async {
  final services = fakeServices();
  final repository = await fakeSettingsRepository(prefs);
  await tester.pumpWidget(
    TimerDebateApp(settingsRepository: repository, services: services),
  );
  await tester.pumpAndSettle();
  return services;
}

/// Sets the test window to [size] logical pixels for the current test.
void setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
