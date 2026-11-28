/// A monotonic clock, abstracted so the timer can be tested without waiting.
abstract interface class TimeSource {
  /// Time elapsed since an arbitrary, fixed origin.
  Duration now();
}

/// [TimeSource] backed by a [Stopwatch], which is monotonic: it does not jump
/// when the wall clock changes.
class StopwatchTimeSource implements TimeSource {
  /// Creates and starts the underlying stopwatch.
  StopwatchTimeSource() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  @override
  Duration now() => _stopwatch.elapsed;
}
