// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Timer LiDUC';

  @override
  String get homeSubtitle => 'Chronomètre de débat parlementaire canadien';

  @override
  String get roundModeTitle => 'Ronde complète';

  @override
  String get roundModeDescription =>
      'Tous les discours dans l\'ordre, selon le format choisi par chaque équipe.';

  @override
  String get freeModeTitle => 'Discours libre';

  @override
  String get freeModeDescription =>
      'Un seul discours, à partir d\'un preset ou de durées personnalisées.';

  @override
  String get settings => 'Réglages';

  @override
  String get government => 'Gouvernement';

  @override
  String get opposition => 'Opposition';

  @override
  String get formatStandard => 'Standard';

  @override
  String get formatExtended => 'Allongé';

  @override
  String governmentFormatHint(String format) {
    String _temp0 = intl.Intl.selectLogic(format, {
      'extended': 'Ouverture 7:00, clôture 3:00',
      'other': 'Ouverture 6:00, clôture 4:00',
    });
    return '$_temp0';
  }

  @override
  String oppositionFormatHint(String format) {
    String _temp0 = intl.Intl.selectLogic(format, {
      'extended': 'Le MO ouvre, puis le CO parle 10:00',
      'other': 'CO 7:00, MO 7:00, puis clôture du CO 3:00',
    });
    return '$_temp0';
  }

  @override
  String get includePreparation => 'Inclure la préparation';

  @override
  String get includePreparationHint =>
      '15:00 après le dévoilement de la motion';

  @override
  String get speechOrder => 'Ordre des discours';

  @override
  String get teamTotals => '17:00 de parole par équipe';

  @override
  String get startRound => 'Commencer la ronde';

  @override
  String get rolePrimeMinister => 'Premier ministre';

  @override
  String get roleLeaderOfOpposition => 'Chef de l\'opposition';

  @override
  String get roleMinisterOfCrown => 'Ministre de la Couronne';

  @override
  String get roleMemberOfOpposition => 'Membre de l\'opposition';

  @override
  String get abbrPrimeMinister => 'PM';

  @override
  String get abbrLeaderOfOpposition => 'CO';

  @override
  String get abbrMinisterOfCrown => 'MC';

  @override
  String get abbrMemberOfOpposition => 'MO';

  @override
  String get kindPreparation => 'Préparation';

  @override
  String get kindOpening => 'Ouverture';

  @override
  String get kindReply => 'Réponse';

  @override
  String get kindClosing => 'Clôture';

  @override
  String get kindReplyAndClosing => 'Réponse et clôture';

  @override
  String get kindCustom => 'Discours personnalisé';

  @override
  String get phasePreparation => 'Préparation';

  @override
  String get phaseProtected => 'Temps protégé';

  @override
  String get phaseOpen => 'Questions permises';

  @override
  String get phaseGrace => 'Temps de grâce';

  @override
  String get phaseOvertime => 'Dépassement';

  @override
  String get phaseReady => 'Prêt';

  @override
  String get phasePaused => 'En pause';

  @override
  String ofDuration(String time) {
    return 'sur $time';
  }

  @override
  String get fullyProtected => 'Entièrement protégé';

  @override
  String get noProtectedTime => 'Aucun temps protégé';

  @override
  String protectedSummary(String start, String end) {
    return 'Protégé : $start au début, $end à la fin';
  }

  @override
  String get start => 'Démarrer';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get nextSpeech => 'Discours suivant';

  @override
  String get previousSpeech => 'Discours précédent';

  @override
  String get speechList => 'Discours de la ronde';

  @override
  String get roundFinished => 'Ronde terminée';

  @override
  String get keyboardHint =>
      'Espace : démarrer / pause · R : réinitialiser · ← → : discours';

  @override
  String get poi => 'POI';

  @override
  String get poiTooltip => 'Chronométrer un point d\'information';

  @override
  String get poiQuestion => 'Question';

  @override
  String get poiAnswer => 'Réponse';

  @override
  String get poiDone => 'Terminé';

  @override
  String get close => 'Fermer';

  @override
  String get switchSpeechTitle => 'Changer de discours ?';

  @override
  String get switchSpeechBody => 'Le chronomètre en cours sera remis à zéro.';

  @override
  String get cancel => 'Annuler';

  @override
  String get switchSpeechConfirm => 'Changer';

  @override
  String get leaveTitle => 'Quitter le chronomètre ?';

  @override
  String get leaveBody => 'Le chronomètre en cours sera arrêté.';

  @override
  String get leaveConfirm => 'Quitter';

  @override
  String get presets => 'Presets';

  @override
  String get presetSevenMinutes => 'Ouverture ou réponse';

  @override
  String get customSpeech => 'Personnalisé';

  @override
  String get customSpeechHint => 'Réglez la durée et les temps protégés.';

  @override
  String get duration => 'Durée';

  @override
  String get protectedStart => 'Temps protégé au début';

  @override
  String get protectedEnd => 'Temps protégé à la fin';

  @override
  String get startSpeech => 'Démarrer ce discours';

  @override
  String get settingsTimer => 'Chronomètre';

  @override
  String get graceLabel => 'Temps de grâce';

  @override
  String get graceHint =>
      'Après la fin du temps de parole, avant le dépassement.';

  @override
  String secondsShort(int count) {
    return '$count s';
  }

  @override
  String get settingsAlerts => 'Alertes';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationHint => 'Android et iOS. Un motif différent par alerte.';

  @override
  String get warnThirty => 'Alerte à 30 secondes';

  @override
  String get warnTen => 'Alerte à 10 secondes';

  @override
  String get settingsDisplay => 'Affichage';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Appareil';

  @override
  String get keepScreenOn => 'Garder l\'écran allumé';

  @override
  String get keepScreenOnHint => 'Pendant qu\'un discours est en cours.';

  @override
  String get about => 'À propos';

  @override
  String get rulesSource =>
      'Règles : Guide du débat de la LiDUC (version du 27 mai 2020).';

  @override
  String remainingSemantics(String time) {
    return 'Temps restant : $time';
  }

  @override
  String overtimeSemantics(String time) {
    return 'Temps dépassé : $time';
  }
}
