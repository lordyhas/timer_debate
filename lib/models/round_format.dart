import 'package:equatable/equatable.dart';

import 'speech_spec.dart';

/// Format chosen by each team for a round, and the speech order it implies.
///
/// From the LiDUC guide (section 1, "Temps standards et allongés"): each team
/// picks the standard or the extended format on its own, so there are four
/// possible rounds. Every team always speaks 17 minutes in total.
///
/// | Speech              | Standard                 | Extended                    |
/// |---------------------|--------------------------|-----------------------------|
/// | PM opening          | 6:00 (0:30 / 0:30)       | 7:00 (1:00 / 1:00)          |
/// | 1st opposition      | CO 7:00 (1:00 / 1:00)    | MO 7:00 (1:00 / 1:00)       |
/// | MC reply            | 7:00 (1:00 / 1:00)       | 7:00 (1:00 / 1:00)          |
/// | 2nd opposition      | MO 7:00 (1:00 / 1:00)    | CO 10:00 (1:00 / 4:00)      |
/// | CO closing          | 3:00, fully protected    | (inside the CO 10:00)       |
/// | PM closing          | 4:00, fully protected    | 3:00, fully protected       |
class RoundFormat extends Equatable {
  /// Creates a round format. Both teams default to the standard format.
  const RoundFormat({
    this.governmentExtended = false,
    this.oppositionExtended = false,
    this.includePreparation = false,
  });

  /// Whether the government uses the extended format (7:00 + 3:00).
  final bool governmentExtended;

  /// Whether the opposition uses the extended format (MO opens, CO 10:00).
  final bool oppositionExtended;

  /// Whether the round starts with the 15 minutes of preparation.
  final bool includePreparation;

  /// Preparation time between the motion reveal and the round.
  static const preparationTime = Duration(minutes: 15);

  /// Speaking time of each team, whatever the format.
  static const teamSpeakingTime = Duration(minutes: 17);

  static const _oneMinute = Duration(minutes: 1);

  /// Returns a copy with the given fields replaced.
  RoundFormat copyWith({
    bool? governmentExtended,
    bool? oppositionExtended,
    bool? includePreparation,
  }) {
    return RoundFormat(
      governmentExtended: governmentExtended ?? this.governmentExtended,
      oppositionExtended: oppositionExtended ?? this.oppositionExtended,
      includePreparation: includePreparation ?? this.includePreparation,
    );
  }

  /// The speeches of the round, in speaking order.
  List<SpeechSpec> speeches() {
    return [
      if (includePreparation)
        const SpeechSpec(
          id: 'preparation',
          kind: SpeechKind.preparation,
          duration: preparationTime,
        ),
      // Standard PM opening is the only speech with 30 s protected times.
      governmentExtended
          ? const SpeechSpec(
              id: 'pm-opening',
              kind: SpeechKind.opening,
              roles: [Role.primeMinister],
              duration: Duration(minutes: 7),
              protectedStart: _oneMinute,
              protectedEnd: _oneMinute,
            )
          : const SpeechSpec(
              id: 'pm-opening',
              kind: SpeechKind.opening,
              roles: [Role.primeMinister],
              duration: Duration(minutes: 6),
              protectedStart: Duration(seconds: 30),
              protectedEnd: Duration(seconds: 30),
            ),
      if (!oppositionExtended) ...const [
        SpeechSpec(
          id: 'co-opening',
          kind: SpeechKind.opening,
          roles: [Role.leaderOfOpposition],
          duration: Duration(minutes: 7),
          protectedStart: _oneMinute,
          protectedEnd: _oneMinute,
        ),
        SpeechSpec(
          id: 'mc-reply',
          kind: SpeechKind.reply,
          roles: [Role.ministerOfCrown],
          duration: Duration(minutes: 7),
          protectedStart: _oneMinute,
          protectedEnd: _oneMinute,
        ),
        SpeechSpec(
          id: 'mo-reply',
          kind: SpeechKind.reply,
          roles: [Role.memberOfOpposition],
          duration: Duration(minutes: 7),
          protectedStart: _oneMinute,
          protectedEnd: _oneMinute,
        ),
        SpeechSpec.fullyProtected(
          id: 'co-closing',
          kind: SpeechKind.closing,
          roles: [Role.leaderOfOpposition],
          duration: Duration(minutes: 3),
        ),
      ] else ...const [
        // Extended opposition: the MO gives the first opposition speech.
        SpeechSpec(
          id: 'mo-opening',
          kind: SpeechKind.opening,
          roles: [Role.memberOfOpposition],
          duration: Duration(minutes: 7),
          protectedStart: _oneMinute,
          protectedEnd: _oneMinute,
        ),
        SpeechSpec(
          id: 'mc-reply',
          kind: SpeechKind.reply,
          roles: [Role.ministerOfCrown],
          duration: Duration(minutes: 7),
          protectedStart: _oneMinute,
          protectedEnd: _oneMinute,
        ),
        // One 10-minute CO speech: the last 4 minutes (crystallisation) are
        // protected.
        SpeechSpec(
          id: 'co-reply-closing',
          kind: SpeechKind.replyAndClosing,
          roles: [Role.leaderOfOpposition],
          duration: Duration(minutes: 10),
          protectedStart: _oneMinute,
          protectedEnd: Duration(minutes: 4),
        ),
      ],
      governmentExtended
          ? const SpeechSpec.fullyProtected(
              id: 'pm-closing',
              kind: SpeechKind.closing,
              roles: [Role.primeMinister],
              duration: Duration(minutes: 3),
            )
          : const SpeechSpec.fullyProtected(
              id: 'pm-closing',
              kind: SpeechKind.closing,
              roles: [Role.primeMinister],
              duration: Duration(minutes: 4),
            ),
    ];
  }

  /// Total speaking time of [team] in this format (17:00 by the rules).
  Duration speakingTime(Team team) => speeches()
      .where((s) => s.team == team)
      .fold(Duration.zero, (sum, s) => sum + s.duration);

  @override
  List<Object?> get props => [
    governmentExtended,
    oppositionExtended,
    includePreparation,
  ];
}
