import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Makes the device vibrate.
abstract interface class Vibrator {
  /// Plays [pattern]: alternating wait and vibrate durations in milliseconds,
  /// starting with a wait.
  Future<void> vibrate(List<int> pattern);
}

/// Keeps the screen from turning off.
abstract interface class ScreenAwake {
  /// Keeps the screen on when [on] is true; restores the default otherwise.
  Future<void> keepOn(bool on);
}

/// Device features the app uses, grouped so tests can replace them.
class PlatformServices {
  /// Creates the services from their parts.
  const PlatformServices({required this.vibrator, required this.screenAwake});

  /// The real device implementations.
  factory PlatformServices.device() => PlatformServices(
    vibrator: DeviceVibrator(),
    screenAwake: DeviceScreenAwake(),
  );

  /// Vibration motor.
  final Vibrator vibrator;

  /// Screen wake lock.
  final ScreenAwake screenAwake;
}

/// [Vibrator] using the `vibration` plugin, which supports Android and iOS.
/// On other platforms it does nothing.
class DeviceVibrator implements Vibrator {
  bool? _hasVibrator;

  static bool get _platformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> vibrate(List<int> pattern) async {
    if (!_platformSupported) return;
    try {
      _hasVibrator ??= await Vibration.hasVibrator();
      if (_hasVibrator != true) return;
      await Vibration.vibrate(pattern: pattern);
    } catch (error) {
      // A missing motor or plugin must never break the timer.
      debugPrint('Vibration unavailable: $error');
      _hasVibrator = false;
    }
  }
}

/// [ScreenAwake] using `wakelock_plus` (all platforms).
class DeviceScreenAwake implements ScreenAwake {
  @override
  Future<void> keepOn(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (error) {
      debugPrint('Wake lock unavailable: $error');
    }
  }
}
