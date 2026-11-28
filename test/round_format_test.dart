import 'package:flutter_test/flutter_test.dart';
import 'package:timer_debate/models/presets.dart';
import 'package:timer_debate/models/round_format.dart';
import 'package:timer_debate/models/speech_spec.dart';

void main() {
  List<String> ids(RoundFormat f) => [for (final s in f.speeches()) s.id];
  Duration minutes(int m) => Duration(minutes: m);

  group('RoundFormat speech order', () {
    test('standard / standard', () {
      expect(ids(const RoundFormat()), [
        'pm-opening',
        'co-opening',
        'mc-reply',
        'mo-reply',
        'co-closing',
        'pm-closing',
      ]);
    });

    test('extended opposition: MO opens, CO gives one 10-minute speech', () {
      expect(ids(const RoundFormat(oppositionExtended: true)), [
        'pm-opening',
        'mo-opening',
        'mc-reply',
        'co-reply-closing',
        'pm-closing',
      ]);
    });

    test('preparation comes first when included', () {
      final speeches = const RoundFormat(includePreparation: true).speeches();
      expect(speeches.first.kind, SpeechKind.preparation);
      expect(speeches.first.duration, RoundFormat.preparationTime);
      expect(speeches, hasLength(7));
    });
  });

  group('RoundFormat timings', () {
    test('standard PM opening is 6:00 with 30 s protected at each end', () {
      final pm = const RoundFormat().speeches().first;
      expect(pm.duration, minutes(6));
      expect(pm.protectedStart, const Duration(seconds: 30));
      expect(pm.protectedEnd, const Duration(seconds: 30));
    });

    test('extended PM opening is 7:00 with 1:00 protected at each end', () {
      final pm = const RoundFormat(governmentExtended: true).speeches().first;
      expect(pm.duration, minutes(7));
      expect(pm.protectedStart, minutes(1));
      expect(pm.protectedEnd, minutes(1));
    });

    test('PM closing is 4:00 standard, 3:00 extended, fully protected', () {
      final standard = const RoundFormat().speeches().last;
      final extended = const RoundFormat(governmentExtended: true)
          .speeches()
          .last;
      expect(standard.duration, minutes(4));
      expect(extended.duration, minutes(3));
      expect(standard.isFullyProtected, isTrue);
      expect(extended.isFullyProtected, isTrue);
    });

    test('extended CO speech is 10:00 with 1:00 then 4:00 protected', () {
      final co = const RoundFormat(oppositionExtended: true)
          .speeches()
          .singleWhere((s) => s.id == 'co-reply-closing');
      expect(co.duration, minutes(10));
      expect(co.protectedStart, minutes(1));
      expect(co.protectedEnd, minutes(4));
      expect(co.hasOpenTime, isTrue);
    });

    for (final gov in [false, true]) {
      for (final opp in [false, true]) {
        test('each team speaks 17:00 (gov extended: $gov, opp: $opp)', () {
          final format = RoundFormat(
            governmentExtended: gov,
            oppositionExtended: opp,
            includePreparation: true,
          );
          expect(format.speakingTime(Team.government), minutes(17));
          expect(format.speakingTime(Team.opposition), minutes(17));
          final idList = ids(format);
          expect(idList.toSet(), hasLength(idList.length), reason: 'unique');
        });
      }
    }
  });

  group('SpeechSpec', () {
    test('team is derived from the roles', () {
      expect(SpeechPresets.pmOpeningStandard.team, Team.government);
      expect(SpeechPresets.coReplyAndClosing.team, Team.opposition);
      expect(SpeechPresets.sevenMinutes.team, isNull, reason: 'mixed teams');
      expect(SpeechPresets.preparation.team, isNull);
    });

    test('preparation has no open time and is not "fully protected"', () {
      expect(SpeechPresets.preparation.hasOpenTime, isFalse);
      expect(SpeechPresets.preparation.isFullyProtected, isFalse);
    });

    test('every preset keeps protected times within its duration', () {
      for (final spec in SpeechPresets.all) {
        expect(
          spec.protectedStart + spec.protectedEnd <= spec.duration,
          isTrue,
          reason: spec.id,
        );
      }
    });
  });
}
