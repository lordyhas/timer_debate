import 'package:flutter_test/flutter_test.dart';
import 'package:timer_debate/models/presets.dart';
import 'package:timer_debate/models/speech_spec.dart';
import 'package:timer_debate/timer/speech_phase.dart';

void main() {
  const grace = Duration(seconds: 15);
  Duration s(int seconds) => Duration(seconds: seconds);

  group('phaseAt', () {
    const pm = SpeechPresets.pmOpeningStandard; // 6:00, 0:30 / 0:30

    test('follows protected start, open, protected end, grace, overtime', () {
      expect(phaseAt(pm, grace, Duration.zero), SpeechPhase.protectedStart);
      expect(phaseAt(pm, grace, s(29)), SpeechPhase.protectedStart);
      expect(phaseAt(pm, grace, s(30)), SpeechPhase.open);
      expect(phaseAt(pm, grace, s(329)), SpeechPhase.open);
      expect(phaseAt(pm, grace, s(330)), SpeechPhase.protectedEnd);
      expect(phaseAt(pm, grace, s(359)), SpeechPhase.protectedEnd);
      expect(phaseAt(pm, grace, s(360)), SpeechPhase.grace);
      expect(phaseAt(pm, grace, s(374)), SpeechPhase.grace);
      expect(phaseAt(pm, grace, s(375)), SpeechPhase.overtime);
    });

    test('a closing speech is protected all along', () {
      const closing = SpeechPresets.pmClosingStandard;
      for (final t in [0, 60, 120, 239]) {
        expect(phaseAt(closing, grace, s(t)).isProtected, isTrue);
      }
    });

    test('without grace, the time goes straight to overtime', () {
      expect(phaseAt(pm, Duration.zero, s(360)), SpeechPhase.overtime);
    });

    test('preparation has its own phase', () {
      expect(
        phaseAt(SpeechPresets.preparation, Duration.zero, s(10)),
        SpeechPhase.preparation,
      );
    });
  });

  group('eventsBetween', () {
    List<TimerEvent> replay(SpeechSpec spec, Duration until) {
      final events = <TimerEvent>[];
      var previous = Duration.zero;
      for (
        var t = Duration.zero;
        t <= until;
        t += const Duration(milliseconds: 100)
      ) {
        events.addAll(eventsBetween(spec, grace, previous, t));
        previous = t;
      }
      return events;
    }

    test('standard PM opening, in order and each once', () {
      expect(replay(SpeechPresets.pmOpeningStandard, s(400)), [
        TimerEvent.questionsOpen,
        // 30 s left and the end of questions fall on the same instant.
        TimerEvent.thirtySecondsLeft,
        TimerEvent.questionsClosed,
        TimerEvent.tenSecondsLeft,
        TimerEvent.timeUp,
        TimerEvent.graceOver,
      ]);
    });

    test('a closing speech has no question events', () {
      expect(replay(SpeechPresets.pmClosingStandard, s(300)), [
        TimerEvent.thirtySecondsLeft,
        TimerEvent.tenSecondsLeft,
        TimerEvent.timeUp,
        TimerEvent.graceOver,
      ]);
    });

    test('a long skipped interval still reports every event', () {
      expect(
        eventsBetween(
          SpeechPresets.sevenMinutes,
          grace,
          Duration.zero,
          s(1000),
        ),
        [
          TimerEvent.questionsOpen,
          TimerEvent.questionsClosed,
          TimerEvent.thirtySecondsLeft,
          TimerEvent.tenSecondsLeft,
          TimerEvent.timeUp,
          TimerEvent.graceOver,
        ],
      );
    });

    test('nothing happens on an empty interval', () {
      expect(
        eventsBetween(SpeechPresets.sevenMinutes, grace, s(60), s(60)),
        isEmpty,
      );
    });
  });
}
