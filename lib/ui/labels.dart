import '../core/format.dart';
import '../l10n/app_localizations.dart';
import '../models/speech_spec.dart';
import '../timer/speech_phase.dart';

/// Localized names for the domain types, kept in one place.
extension DomainLabels on AppLocalizations {
  /// Full name of [role].
  String roleName(Role role) => switch (role) {
    Role.primeMinister => rolePrimeMinister,
    Role.leaderOfOpposition => roleLeaderOfOpposition,
    Role.ministerOfCrown => roleMinisterOfCrown,
    Role.memberOfOpposition => roleMemberOfOpposition,
  };

  /// Abbreviation of [role] (PM, CO, MC, MO).
  String roleAbbr(Role role) => switch (role) {
    Role.primeMinister => abbrPrimeMinister,
    Role.leaderOfOpposition => abbrLeaderOfOpposition,
    Role.ministerOfCrown => abbrMinisterOfCrown,
    Role.memberOfOpposition => abbrMemberOfOpposition,
  };

  /// Name of [kind].
  String kindName(SpeechKind kind) => switch (kind) {
    SpeechKind.preparation => kindPreparation,
    SpeechKind.opening => kindOpening,
    SpeechKind.reply => kindReply,
    SpeechKind.closing => kindClosing,
    SpeechKind.replyAndClosing => kindReplyAndClosing,
    SpeechKind.custom => kindCustom,
  };

  /// Name of [team].
  String teamName(Team team) =>
      team == Team.government ? government : opposition;

  /// Name of [phase].
  String phaseName(SpeechPhase phase) => switch (phase) {
    SpeechPhase.preparation => phasePreparation,
    SpeechPhase.protectedStart || SpeechPhase.protectedEnd => phaseProtected,
    SpeechPhase.open => phaseOpen,
    SpeechPhase.grace => phaseGrace,
    SpeechPhase.overtime => phaseOvertime,
  };

  /// Main title of [spec]: the speaker, or the kind of speech.
  String speechTitle(SpeechSpec spec) {
    if (spec.roles.length == 1) return roleName(spec.roles.single);
    if (spec.roles.isNotEmpty) return spec.roles.map(roleAbbr).join(' / ');
    return kindName(spec.kind);
  }

  /// Short badge for [spec]: the role abbreviation, or a symbol.
  String speechBadge(SpeechSpec spec) {
    if (spec.roles.length == 1) return roleAbbr(spec.roles.single);
    if (spec.kind == SpeechKind.preparation) return '15';
    return '•';
  }

  /// One-line summary of the protected times of [spec].
  String protectedLabel(SpeechSpec spec) {
    if (spec.kind == SpeechKind.preparation) return kindPreparation;
    if (spec.isFullyProtected) return fullyProtected;
    if (spec.protectedStart == Duration.zero &&
        spec.protectedEnd == Duration.zero) {
      return noProtectedTime;
    }
    return protectedSummary(
      formatClock(spec.protectedStart),
      formatClock(spec.protectedEnd),
    );
  }
}
