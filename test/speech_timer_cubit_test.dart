import 'package:flutter_test/flutter_test.dart';
import 'package:timer_debate/models/presets.dart';
import 'package:timer_debate/timer/speech_phase.dart';
import 'package:timer_debate/timer/speech_timer_cubit.dart';

import 'helpers.dart';

void main() {
  late FakeTimeSource clock;
  late SpeechTimerCubit cubit;
  late List<TimerEvent> events;

  Duration s(int seconds) => Duration(seconds: seconds);

  setUp(() {
    clock = FakeTimeSource();
    cubit = SpeechTimerCubit(
      spec: SpeechPresets.pmOpeningStandard,
      timeSource: clock,
      tickInterval: null,
    );
    events = [];
    cubit.events.listen(events.add);
  });

  tearDown(() => cubit.close());

  void runFor(Duration d) {
    clock.advance(d);
    cubit.tick();
  }

  test('starts idle at zero', () {
    expect(cubit.state.status, TimerStatus.idle);
    expect(cubit.state.elapsed, Duration.zero);
    expect(cubit.state.remaining, s(360));
  });

  test('counts only while running', () {
    clock.advance(s(5)); // before start: ignored
    cubit.start();
    runFor(s(10));
    expect(cubit.state.elapsed, s(10));

    cubit.pause();
    clock.advance(s(30)); // paused: ignored
    cubit.tick();
    expect(cubit.state.elapsed, s(10));
    expect(cubit.state.status, TimerStatus.paused);

    cubit.start();
    runFor(s(5));
    expect(cubit.state.elapsed, s(15));
  });

  test('elapsed time comes from the clock, not from the number of ticks', () {
    cubit.start();
    clock.advance(const Duration(milliseconds: 2500));
    // One late tick after 2.5 s still shows 2.5 s.
    cubit.tick();
    expect(cubit.state.elapsed, const Duration(milliseconds: 2500));
  });

  test('pause keeps the time spoken up to the pause', () {
    cubit.start();
    clock.advance(s(42));
    cubit.pause(); // no tick in between
    expect(cubit.state.elapsed, s(42));
  });

  test('toggle starts then pauses', () {
    cubit.toggle();
    expect(cubit.state.isRunning, isTrue);
    cubit.toggle();
    expect(cubit.state.status, TimerStatus.paused);
  });

  test('reset goes back to idle at zero', () {
    cubit.start();
    runFor(s(100));
    cubit.reset();
    expect(cubit.state.status, TimerStatus.idle);
    expect(cubit.state.elapsed, Duration.zero);
    runFor(s(10));
    expect(cubit.state.elapsed, Duration.zero);
  });

  test('keeps counting past the end: grace then overtime', () {
    cubit.start();
    runFor(s(365));
    expect(cubit.state.phase, SpeechPhase.grace);
    expect(cubit.state.remaining, Duration.zero);
    expect(cubit.state.overtime, s(5));
    runFor(s(20));
    expect(cubit.state.phase, SpeechPhase.overtime);
    expect(cubit.state.overtime, s(25));
  });

  test('emits each event once, at its moment', () async {
    cubit.start();
    for (var i = 0; i < 400; i++) {
      runFor(s(1));
    }
    await Future<void>.delayed(Duration.zero);
    expect(events, [
      TimerEvent.questionsOpen,
      TimerEvent.thirtySecondsLeft,
      TimerEvent.questionsClosed,
      TimerEvent.tenSecondsLeft,
      TimerEvent.timeUp,
      TimerEvent.graceOver,
    ]);
  });

  test('questions are allowed only in the open phase', () {
    cubit.start();
    expect(cubit.state.questionsAllowed, isFalse);
    runFor(s(30));
    expect(cubit.state.questionsAllowed, isTrue);
    runFor(s(300));
    expect(cubit.state.questionsAllowed, isFalse);
  });

  test('load replaces the speech and resets', () {
    cubit.start();
    runFor(s(50));
    cubit.load(SpeechPresets.coReplyAndClosing);
    expect(cubit.state.spec, SpeechPresets.coReplyAndClosing);
    expect(cubit.state.status, TimerStatus.idle);
    expect(cubit.state.elapsed, Duration.zero);
  });

  test('preparation has no grace period', () {
    cubit.load(SpeechPresets.preparation, grace: s(15));
    expect(cubit.state.grace, Duration.zero);
    cubit.setGrace(s(20));
    expect(cubit.state.grace, Duration.zero);
  });

  test('setGrace applies to the current speech', () {
    cubit.setGrace(s(30));
    cubit.start();
    runFor(s(380));
    expect(cubit.state.phase, SpeechPhase.grace);
  });
}
