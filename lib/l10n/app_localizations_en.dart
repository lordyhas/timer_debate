// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LiDUC Timer';

  @override
  String get homeSubtitle => 'Canadian parliamentary debate timer';

  @override
  String get roundModeTitle => 'Full round';

  @override
  String get roundModeDescription =>
      'Every speech in order, based on the format each team picked.';

  @override
  String get freeModeTitle => 'Single speech';

  @override
  String get freeModeDescription =>
      'One speech, from a preset or with custom times.';

  @override
  String get settings => 'Settings';

  @override
  String get government => 'Government';

  @override
  String get opposition => 'Opposition';

  @override
  String get formatStandard => 'Standard';

  @override
  String get formatExtended => 'Extended';

  @override
  String governmentFormatHint(String format) {
    String _temp0 = intl.Intl.selectLogic(format, {
      'extended': 'Opening 7:00, closing 3:00',
      'other': 'Opening 6:00, closing 4:00',
    });
    return '$_temp0';
  }

  @override
  String oppositionFormatHint(String format) {
    String _temp0 = intl.Intl.selectLogic(format, {
      'extended': 'MO opens, then LO speaks 10:00',
      'other': 'LO 7:00, MO 7:00, then LO closing 3:00',
    });
    return '$_temp0';
  }

  @override
  String get includePreparation => 'Include preparation';

  @override
  String get includePreparationHint => '15:00 after the motion is revealed';

  @override
  String get speechOrder => 'Speech order';

  @override
  String get teamTotals => '17:00 of speaking time per team';

  @override
  String get startRound => 'Start round';

  @override
  String get rolePrimeMinister => 'Prime Minister';

  @override
  String get roleLeaderOfOpposition => 'Leader of the Opposition';

  @override
  String get roleMinisterOfCrown => 'Minister of the Crown';

  @override
  String get roleMemberOfOpposition => 'Member of the Opposition';

  @override
  String get abbrPrimeMinister => 'PM';

  @override
  String get abbrLeaderOfOpposition => 'LO';

  @override
  String get abbrMinisterOfCrown => 'MC';

  @override
  String get abbrMemberOfOpposition => 'MO';

  @override
  String get kindPreparation => 'Preparation';

  @override
  String get kindOpening => 'Opening';

  @override
  String get kindReply => 'Reply';

  @override
  String get kindClosing => 'Closing';

  @override
  String get kindReplyAndClosing => 'Reply and closing';

  @override
  String get kindCustom => 'Custom speech';

  @override
  String get phasePreparation => 'Preparation';

  @override
  String get phaseProtected => 'Protected time';

  @override
  String get phaseOpen => 'Questions allowed';

  @override
  String get phaseGrace => 'Grace period';

  @override
  String get phaseOvertime => 'Overtime';

  @override
  String get phaseReady => 'Ready';

  @override
  String get phasePaused => 'Paused';

  @override
  String ofDuration(String time) {
    return 'of $time';
  }

  @override
  String get fullyProtected => 'Fully protected';

  @override
  String get noProtectedTime => 'No protected time';

  @override
  String protectedSummary(String start, String end) {
    return 'Protected: $start at start, $end at end';
  }

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get reset => 'Reset';

  @override
  String get nextSpeech => 'Next speech';

  @override
  String get previousSpeech => 'Previous speech';

  @override
  String get speechList => 'Speeches in this round';

  @override
  String get roundFinished => 'Round complete';

  @override
  String get keyboardHint => 'Space: start / pause · R: reset · ← →: speeches';

  @override
  String get poi => 'POI';

  @override
  String get poiTooltip => 'Time a point of information';

  @override
  String get poiQuestion => 'Question';

  @override
  String get poiAnswer => 'Answer';

  @override
  String get poiDone => 'Done';

  @override
  String get close => 'Close';

  @override
  String get switchSpeechTitle => 'Switch speech?';

  @override
  String get switchSpeechBody => 'The running timer will be reset.';

  @override
  String get cancel => 'Cancel';

  @override
  String get switchSpeechConfirm => 'Switch';

  @override
  String get leaveTitle => 'Leave the timer?';

  @override
  String get leaveBody => 'The running timer will be stopped.';

  @override
  String get leaveConfirm => 'Leave';

  @override
  String get presets => 'Presets';

  @override
  String get presetSevenMinutes => 'Opening or reply';

  @override
  String get customSpeech => 'Custom';

  @override
  String get customSpeechHint => 'Set the duration and protected times.';

  @override
  String get duration => 'Duration';

  @override
  String get protectedStart => 'Protected time at start';

  @override
  String get protectedEnd => 'Protected time at end';

  @override
  String get startSpeech => 'Start this speech';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get graceLabel => 'Grace period';

  @override
  String get graceHint => 'After the speaking time, before overtime.';

  @override
  String secondsShort(int count) {
    return '$count s';
  }

  @override
  String get settingsAlerts => 'Alerts';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationHint =>
      'Android and iOS. A different pattern for each alert.';

  @override
  String get warnThirty => 'Alert at 30 seconds';

  @override
  String get warnTen => 'Alert at 10 seconds';

  @override
  String get settingsDisplay => 'Display';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Device';

  @override
  String get keepScreenOn => 'Keep screen on';

  @override
  String get keepScreenOnHint => 'While a speech is running.';

  @override
  String get about => 'About';

  @override
  String get rulesSource =>
      'Rules: LiDUC debate guide (version of May 27, 2020).';

  @override
  String remainingSemantics(String time) {
    return 'Time left: $time';
  }

  @override
  String overtimeSemantics(String time) {
    return 'Time over: $time';
  }
}
