import 'round_format.dart';
import 'speech_spec.dart';

/// Ready-made speeches for the single-speech mode, one per distinct timing of
/// the LiDUC rules (see [RoundFormat] for where each one is used).
abstract final class SpeechPresets {
  static const _oneMinute = Duration(minutes: 1);

  /// PM opening, standard format: 6:00 with 30 s protected at each end.
  static const pmOpeningStandard = SpeechSpec(
    id: 'preset-pm-standard',
    kind: SpeechKind.opening,
    roles: [Role.primeMinister],
    duration: Duration(minutes: 6),
    protectedStart: Duration(seconds: 30),
    protectedEnd: Duration(seconds: 30),
  );

  /// PM opening, extended format: 7:00 with 1:00 protected at each end.
  static const pmOpeningExtended = SpeechSpec(
    id: 'preset-pm-extended',
    kind: SpeechKind.opening,
    roles: [Role.primeMinister],
    duration: Duration(minutes: 7),
    protectedStart: _oneMinute,
    protectedEnd: _oneMinute,
  );

  /// Any other 7:00 opening or reply speech (CO, MC, MO).
  static const sevenMinutes = SpeechSpec(
    id: 'preset-7min',
    kind: SpeechKind.reply,
    roles: [
      Role.leaderOfOpposition,
      Role.ministerOfCrown,
      Role.memberOfOpposition,
    ],
    duration: Duration(minutes: 7),
    protectedStart: _oneMinute,
    protectedEnd: _oneMinute,
  );

  /// Extended opposition CO speech: 10:00, 1:00 then 4:00 protected.
  static const coReplyAndClosing = SpeechSpec(
    id: 'preset-co-extended',
    kind: SpeechKind.replyAndClosing,
    roles: [Role.leaderOfOpposition],
    duration: Duration(minutes: 10),
    protectedStart: _oneMinute,
    protectedEnd: Duration(minutes: 4),
  );

  /// PM closing, standard government: 4:00 fully protected.
  static const pmClosingStandard = SpeechSpec.fullyProtected(
    id: 'preset-pm-closing-4',
    kind: SpeechKind.closing,
    roles: [Role.primeMinister],
    duration: Duration(minutes: 4),
  );

  /// 3:00 closing, fully protected: CO (standard) or PM (extended).
  static const closingThreeMinutes = SpeechSpec.fullyProtected(
    id: 'preset-closing-3',
    kind: SpeechKind.closing,
    roles: [Role.leaderOfOpposition, Role.primeMinister],
    duration: Duration(minutes: 3),
  );

  /// The 15 minutes of preparation.
  static const preparation = SpeechSpec(
    id: 'preset-preparation',
    kind: SpeechKind.preparation,
    duration: RoundFormat.preparationTime,
  );

  /// All presets, in the order they are listed in the app.
  static const all = [
    pmOpeningStandard,
    pmOpeningExtended,
    sevenMinutes,
    coReplyAndClosing,
    pmClosingStandard,
    closingThreeMinutes,
    preparation,
  ];
}
