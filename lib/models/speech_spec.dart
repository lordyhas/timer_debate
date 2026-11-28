import 'package:equatable/equatable.dart';

/// The two sides of a Canadian parliamentary (CP) round.
enum Team {
  /// Defends the world where the motion is applied (PM and MC).
  government,

  /// Defends the world where the motion is not applied (CO and MO).
  opposition,
}

/// Speaker roles defined by the LiDUC debate guide (section 1, "Rôles").
enum Role {
  /// Premier ministre: opens and closes the round for the government.
  primeMinister(Team.government),

  /// Chef(fe) de l'opposition: opens (standard) and closes for the opposition.
  leaderOfOpposition(Team.opposition),

  /// Ministre de la Couronne: government reply speech.
  ministerOfCrown(Team.government),

  /// Membre de l'opposition: opposition reply speech (or opening in extended).
  memberOfOpposition(Team.opposition);

  const Role(this.team);

  /// Team this role speaks for.
  final Team team;
}

/// What a speech is for in the round. It drives labels and timing rules.
enum SpeechKind {
  /// The 15 minutes of preparation after the motion is revealed.
  preparation,

  /// First speech of a team.
  opening,

  /// Second speech of a team (refutation and reconstruction).
  reply,

  /// Closing speech, fully protected (crystallisation).
  closing,

  /// The 10-minute CO speech of an extended opposition (reply + closing).
  replyAndClosing,

  /// A speech whose times were set by hand.
  custom,
}

/// Immutable description of one timed speech: its length and protected times.
///
/// Points of information (POI) may only be asked outside protected time, so a
/// speech is split into: protected start, open time, protected end. A speech
/// whose [protectedStart] covers its whole [duration] is fully protected
/// (closing speeches).
class SpeechSpec extends Equatable {
  /// Creates a speech description.
  ///
  /// [duration] must be positive, and [protectedStart] + [protectedEnd] must
  /// not exceed it.
  const SpeechSpec({
    required this.id,
    required this.kind,
    required this.duration,
    this.roles = const [],
    this.protectedStart = Duration.zero,
    this.protectedEnd = Duration.zero,
  });

  /// A fully protected speech, such as a closing speech.
  const SpeechSpec.fullyProtected({
    required this.id,
    required this.kind,
    required this.duration,
    this.roles = const [],
  }) : protectedStart = duration,
       protectedEnd = Duration.zero;

  /// Stable identifier, unique within a round.
  final String id;

  /// What the speech is for.
  final SpeechKind kind;

  /// Speaking time.
  final Duration duration;

  /// Roles that give this speech. One role in a round; a free preset may list
  /// several (for example CO / MC / MO for every 7-minute speech).
  final List<Role> roles;

  /// Protected time at the start of the speech (no questions).
  final Duration protectedStart;

  /// Protected time at the end of the speech (no questions).
  final Duration protectedEnd;

  /// Team giving the speech, when all its roles belong to one team.
  Team? get team {
    if (roles.isEmpty) return null;
    final first = roles.first.team;
    return roles.every((r) => r.team == first) ? first : null;
  }

  /// True when no question can be asked at any point of the speech.
  bool get isFullyProtected =>
      kind != SpeechKind.preparation &&
      protectedStart + protectedEnd >= duration;

  /// True when the speech has a period where questions are allowed.
  bool get hasOpenTime => kind != SpeechKind.preparation && !isFullyProtected;

  @override
  List<Object?> get props => [
    id,
    kind,
    duration,
    roles,
    protectedStart,
    protectedEnd,
  ];
}
