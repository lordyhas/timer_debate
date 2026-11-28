import '../models/speech_spec.dart';

/// Where a running speech stands at a given moment.
enum SpeechPhase {
  /// Preparation time (no speech, no questions).
  preparation,

  /// Protected time at the start of the speech: no questions.
  protectedStart,

  /// Questions (points of information) are allowed.
  open,

  /// Protected time at the end of the speech: no questions.
  protectedEnd,

  /// Speaking time is over; the speaker may finish within the grace period.
  grace,

  /// The grace period is over too.
  overtime;

  /// True for both protected phases.
  bool get isProtected => this == protectedStart || this == protectedEnd;

  /// True once the speaking time is over.
  bool get isOver => this == grace || this == overtime;
}

/// Things worth signalling to the judge and the speaker while a speech runs.
///
/// Listed from the least to the most important: when several happen in the
/// same tick, the alert layer keeps the last one.
enum TimerEvent {
  /// 30 seconds of speaking time left.
  thirtySecondsLeft,

  /// 10 seconds of speaking time left.
  tenSecondsLeft,

  /// Protected start is over: questions are now allowed.
  questionsOpen,

  /// Protected end begins: questions are no longer allowed.
  questionsClosed,

  /// Speaking time is over; the grace period starts.
  timeUp,

  /// The grace period is over.
  graceOver,
}

/// Phase of [spec] after [elapsed] of speaking, with a [grace] period.
SpeechPhase phaseAt(SpeechSpec spec, Duration grace, Duration elapsed) {
  final duration = spec.duration;
  if (elapsed >= duration) {
    return elapsed < duration + grace
        ? SpeechPhase.grace
        : SpeechPhase.overtime;
  }
  if (spec.kind == SpeechKind.preparation) return SpeechPhase.preparation;
  if (elapsed < spec.protectedStart) return SpeechPhase.protectedStart;
  if (elapsed >= duration - spec.protectedEnd) return SpeechPhase.protectedEnd;
  return SpeechPhase.open;
}

/// Events whose moment lies in `(previous, current]`, in chronological order.
///
/// Working on an interval instead of exact instants means no event is lost
/// when a tick is late or skipped.
List<TimerEvent> eventsBetween(
  SpeechSpec spec,
  Duration grace,
  Duration previous,
  Duration current,
) {
  bool crossed(Duration t) => previous < t && current >= t;

  final duration = spec.duration;
  final marks = <(Duration, TimerEvent)>[
    if (spec.hasOpenTime && spec.protectedStart > Duration.zero)
      (spec.protectedStart, TimerEvent.questionsOpen),
    if (spec.hasOpenTime && spec.protectedEnd > Duration.zero)
      (duration - spec.protectedEnd, TimerEvent.questionsClosed),
    if (duration > const Duration(seconds: 30))
      (duration - const Duration(seconds: 30), TimerEvent.thirtySecondsLeft),
    if (duration > const Duration(seconds: 10))
      (duration - const Duration(seconds: 10), TimerEvent.tenSecondsLeft),
    (duration, TimerEvent.timeUp),
    if (grace > Duration.zero) (duration + grace, TimerEvent.graceOver),
  ];
  final hits = marks.where((m) => crossed(m.$1)).toList()
    ..sort((a, b) {
      final byTime = a.$1.compareTo(b.$1);
      return byTime != 0 ? byTime : a.$2.index.compareTo(b.$2.index);
    });
  return [for (final hit in hits) hit.$2];
}
