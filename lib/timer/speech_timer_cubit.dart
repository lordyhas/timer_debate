import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/speech_spec.dart';
import 'speech_phase.dart';
import 'time_source.dart';

/// Whether the timer is counting.
enum TimerStatus {
  /// Never started since the last reset.
  idle,

  /// Counting.
  running,

  /// Started, then paused.
  paused,
}

/// Immutable snapshot of the speech timer.
class SpeechTimerState extends Equatable {
  /// Creates a snapshot.
  const SpeechTimerState({
    required this.spec,
    required this.grace,
    this.status = TimerStatus.idle,
    this.elapsed = Duration.zero,
  });

  /// The speech being timed.
  final SpeechSpec spec;

  /// Grace period allowed after the speaking time.
  final Duration grace;

  /// Whether the timer is counting.
  final TimerStatus status;

  /// Speaking time used so far. Keeps growing past the speech duration.
  final Duration elapsed;

  /// Current phase of the speech.
  SpeechPhase get phase => phaseAt(spec, grace, elapsed);

  /// Speaking time left; zero once the time is up.
  Duration get remaining {
    final left = spec.duration - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// Time spent past the speech duration (grace and overtime).
  Duration get overtime {
    final over = elapsed - spec.duration;
    return over.isNegative ? Duration.zero : over;
  }

  /// Whether the timer is counting.
  bool get isRunning => status == TimerStatus.running;

  /// Whether points of information may be asked right now.
  bool get questionsAllowed => phase == SpeechPhase.open;

  /// Returns a copy with the given fields replaced.
  SpeechTimerState copyWith({
    SpeechSpec? spec,
    Duration? grace,
    TimerStatus? status,
    Duration? elapsed,
  }) {
    return SpeechTimerState(
      spec: spec ?? this.spec,
      grace: grace ?? this.grace,
      status: status ?? this.status,
      elapsed: elapsed ?? this.elapsed,
    );
  }

  @override
  List<Object?> get props => [spec, grace, status, elapsed];
}

/// Times one speech: start, pause, reset, and phase events.
///
/// Elapsed time is measured from a monotonic [TimeSource], never by adding up
/// ticks, so a late or dropped tick only delays the display: it never makes the
/// timer drift. Ticks only refresh [state] and emit [events].
class SpeechTimerCubit extends Cubit<SpeechTimerState> {
  /// Creates a timer for [spec].
  ///
  /// `tickInterval` is how often the display refreshes while running; pass
  /// `null` in tests and call [tick] by hand.
  SpeechTimerCubit({
    required SpeechSpec spec,
    Duration grace = const Duration(seconds: 15),
    TimeSource? timeSource,
    this._tickInterval = const Duration(milliseconds: 100),
  }) : _timeSource = timeSource ?? StopwatchTimeSource(),
       super(SpeechTimerState(spec: spec, grace: _graceFor(spec, grace)));

  final TimeSource _timeSource;
  final Duration? _tickInterval;
  final _events = StreamController<TimerEvent>.broadcast();

  /// Time accumulated before the current run.
  Duration _accumulated = Duration.zero;

  /// Time-source reading when the current run started; null when not running.
  Duration? _runningSince;
  Timer? _ticker;

  /// Phase events, emitted when the timer crosses their moment.
  Stream<TimerEvent> get events => _events.stream;

  // Preparation has no grace period: the time is simply over.
  static Duration _graceFor(SpeechSpec spec, Duration grace) =>
      spec.kind == SpeechKind.preparation ? Duration.zero : grace;

  Duration get _elapsedNow {
    final since = _runningSince;
    return since == null
        ? _accumulated
        : _accumulated + (_timeSource.now() - since);
  }

  /// Starts or resumes counting.
  void start() {
    if (state.isRunning || isClosed) return;
    _runningSince = _timeSource.now();
    final interval = _tickInterval;
    if (interval != null) {
      _ticker = Timer.periodic(interval, (_) => tick());
    }
    emit(state.copyWith(status: TimerStatus.running));
  }

  /// Pauses counting, keeping the elapsed time.
  void pause() {
    if (!state.isRunning || isClosed) return;
    final elapsed = _elapsedNow;
    _accumulated = elapsed;
    _runningSince = null;
    _stopTicker();
    _update(elapsed, TimerStatus.paused);
  }

  /// Starts when stopped, pauses when running.
  void toggle() => state.isRunning ? pause() : start();

  /// Stops and goes back to the start of the speech.
  void reset() {
    if (isClosed) return;
    _stopTicker();
    _accumulated = Duration.zero;
    _runningSince = null;
    emit(state.copyWith(status: TimerStatus.idle, elapsed: Duration.zero));
  }

  /// Replaces the timed speech and resets the timer.
  void load(SpeechSpec spec, {Duration? grace}) {
    if (isClosed) return;
    reset();
    emit(
      SpeechTimerState(
        spec: spec,
        grace: _graceFor(spec, grace ?? state.grace),
      ),
    );
  }

  /// Changes the grace period, for example when the settings change.
  void setGrace(Duration grace) {
    if (isClosed) return;
    emit(state.copyWith(grace: _graceFor(state.spec, grace)));
  }

  /// Refreshes the elapsed time and emits the events crossed since last time.
  @visibleForTesting
  void tick() {
    if (!state.isRunning || isClosed) return;
    _update(_elapsedNow, TimerStatus.running);
  }

  void _update(Duration elapsed, TimerStatus status) {
    for (final event in eventsBetween(
      state.spec,
      state.grace,
      state.elapsed,
      elapsed,
    )) {
      _events.add(event);
    }
    emit(state.copyWith(elapsed: elapsed, status: status));
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  Future<void> close() {
    _stopTicker();
    _events.close();
    return super.close();
  }
}
