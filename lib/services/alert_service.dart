import 'dart:async';

import '../settings/app_settings.dart';
import '../timer/speech_phase.dart';
import 'platform_services.dart';

/// Turns [TimerEvent]s into vibrations, following the user's settings.
///
/// Each kind of event has its own pattern, so the judge can tell them apart
/// without looking: one short pulse for 30 s and 10 s, two pulses when
/// questions open or close, one long pulse when the time is up, three pulses
/// when the grace period is over.
class AlertService {
  /// Creates the service. [settings] is read at each event, so changes apply
  /// right away.
  AlertService({
    required this._vibrator,
    required this._settings,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Vibrator _vibrator;
  final AppSettings Function() _settings;
  final DateTime Function() _now;

  DateTime? _lastAt;
  TimerEvent? _lastEvent;

  /// Events closer than this are treated as simultaneous: only the most
  /// important one vibrates.
  static const coalesceWindow = Duration(milliseconds: 400);

  /// Vibration pattern for each event (wait, vibrate, wait, vibrate... in ms).
  static const patterns = <TimerEvent, List<int>>{
    TimerEvent.thirtySecondsLeft: [0, 150],
    TimerEvent.tenSecondsLeft: [0, 150],
    TimerEvent.questionsOpen: [0, 150, 120, 150],
    TimerEvent.questionsClosed: [0, 150, 120, 150],
    TimerEvent.timeUp: [0, 600],
    TimerEvent.graceOver: [0, 250, 150, 250, 150, 250],
  };

  /// Listens to [events] until the returned subscription is cancelled.
  StreamSubscription<TimerEvent> listen(Stream<TimerEvent> events) =>
      events.listen(handle);

  /// Vibrates for [event] if the settings allow it.
  void handle(TimerEvent event) {
    final settings = _settings();
    if (!settings.vibration) return;
    if (event == TimerEvent.thirtySecondsLeft && !settings.warnThirtySeconds) {
      return;
    }
    if (event == TimerEvent.tenSecondsLeft && !settings.warnTenSeconds) return;

    // The standard PM opening closes questions exactly at 30 s left: both
    // events arrive together and only the more important one should vibrate.
    final now = _now();
    final last = _lastAt;
    final lastEvent = _lastEvent;
    if (last != null &&
        lastEvent != null &&
        now.difference(last) < coalesceWindow &&
        event.index <= lastEvent.index) {
      return;
    }
    _lastAt = now;
    _lastEvent = event;
    unawaited(_vibrator.vibrate(patterns[event]!));
  }
}
