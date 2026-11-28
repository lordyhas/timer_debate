/// Formats [duration] as `m:ss` (`6:00`, `0:30`, `15:00`), whole seconds
/// rounded down.
String formatClock(Duration duration) {
  final total = duration.isNegative ? 0 : duration.inSeconds;
  final minutes = total ~/ 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// Rounds [duration] up to the next whole second.
///
/// Used for the countdown: a speech shows `6:00` until a full second has gone,
/// and `0:00` only once the time is really up.
Duration ceilToSecond(Duration duration) {
  final ms = duration.inMilliseconds;
  return Duration(seconds: (ms + 999) ~/ 1000);
}
