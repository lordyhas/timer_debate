import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Timer LiDUC'**
  String get appTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Chronomètre de débat parlementaire canadien'**
  String get homeSubtitle;

  /// No description provided for @roundModeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ronde complète'**
  String get roundModeTitle;

  /// No description provided for @roundModeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Tous les discours dans l\'ordre, selon le format choisi par chaque équipe.'**
  String get roundModeDescription;

  /// No description provided for @freeModeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Discours libre'**
  String get freeModeTitle;

  /// No description provided for @freeModeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Un seul discours, à partir d\'un preset ou de durées personnalisées.'**
  String get freeModeDescription;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settings;

  /// No description provided for @government.
  ///
  /// In fr, this message translates to:
  /// **'Gouvernement'**
  String get government;

  /// No description provided for @opposition.
  ///
  /// In fr, this message translates to:
  /// **'Opposition'**
  String get opposition;

  /// No description provided for @formatStandard.
  ///
  /// In fr, this message translates to:
  /// **'Standard'**
  String get formatStandard;

  /// No description provided for @formatExtended.
  ///
  /// In fr, this message translates to:
  /// **'Allongé'**
  String get formatExtended;

  /// No description provided for @governmentFormatHint.
  ///
  /// In fr, this message translates to:
  /// **'{format, select, extended{Ouverture 7:00, clôture 3:00} other{Ouverture 6:00, clôture 4:00}}'**
  String governmentFormatHint(String format);

  /// No description provided for @oppositionFormatHint.
  ///
  /// In fr, this message translates to:
  /// **'{format, select, extended{Le MO ouvre, puis le CO parle 10:00} other{CO 7:00, MO 7:00, puis clôture du CO 3:00}}'**
  String oppositionFormatHint(String format);

  /// No description provided for @includePreparation.
  ///
  /// In fr, this message translates to:
  /// **'Inclure la préparation'**
  String get includePreparation;

  /// No description provided for @includePreparationHint.
  ///
  /// In fr, this message translates to:
  /// **'15:00 après le dévoilement de la motion'**
  String get includePreparationHint;

  /// No description provided for @speechOrder.
  ///
  /// In fr, this message translates to:
  /// **'Ordre des discours'**
  String get speechOrder;

  /// No description provided for @teamTotals.
  ///
  /// In fr, this message translates to:
  /// **'17:00 de parole par équipe'**
  String get teamTotals;

  /// No description provided for @startRound.
  ///
  /// In fr, this message translates to:
  /// **'Commencer la ronde'**
  String get startRound;

  /// No description provided for @rolePrimeMinister.
  ///
  /// In fr, this message translates to:
  /// **'Premier ministre'**
  String get rolePrimeMinister;

  /// No description provided for @roleLeaderOfOpposition.
  ///
  /// In fr, this message translates to:
  /// **'Chef de l\'opposition'**
  String get roleLeaderOfOpposition;

  /// No description provided for @roleMinisterOfCrown.
  ///
  /// In fr, this message translates to:
  /// **'Ministre de la Couronne'**
  String get roleMinisterOfCrown;

  /// No description provided for @roleMemberOfOpposition.
  ///
  /// In fr, this message translates to:
  /// **'Membre de l\'opposition'**
  String get roleMemberOfOpposition;

  /// No description provided for @abbrPrimeMinister.
  ///
  /// In fr, this message translates to:
  /// **'PM'**
  String get abbrPrimeMinister;

  /// No description provided for @abbrLeaderOfOpposition.
  ///
  /// In fr, this message translates to:
  /// **'CO'**
  String get abbrLeaderOfOpposition;

  /// No description provided for @abbrMinisterOfCrown.
  ///
  /// In fr, this message translates to:
  /// **'MC'**
  String get abbrMinisterOfCrown;

  /// No description provided for @abbrMemberOfOpposition.
  ///
  /// In fr, this message translates to:
  /// **'MO'**
  String get abbrMemberOfOpposition;

  /// No description provided for @kindPreparation.
  ///
  /// In fr, this message translates to:
  /// **'Préparation'**
  String get kindPreparation;

  /// No description provided for @kindOpening.
  ///
  /// In fr, this message translates to:
  /// **'Ouverture'**
  String get kindOpening;

  /// No description provided for @kindReply.
  ///
  /// In fr, this message translates to:
  /// **'Réponse'**
  String get kindReply;

  /// No description provided for @kindClosing.
  ///
  /// In fr, this message translates to:
  /// **'Clôture'**
  String get kindClosing;

  /// No description provided for @kindReplyAndClosing.
  ///
  /// In fr, this message translates to:
  /// **'Réponse et clôture'**
  String get kindReplyAndClosing;

  /// No description provided for @kindCustom.
  ///
  /// In fr, this message translates to:
  /// **'Discours personnalisé'**
  String get kindCustom;

  /// No description provided for @phasePreparation.
  ///
  /// In fr, this message translates to:
  /// **'Préparation'**
  String get phasePreparation;

  /// No description provided for @phaseProtected.
  ///
  /// In fr, this message translates to:
  /// **'Temps protégé'**
  String get phaseProtected;

  /// No description provided for @phaseOpen.
  ///
  /// In fr, this message translates to:
  /// **'Questions permises'**
  String get phaseOpen;

  /// No description provided for @phaseGrace.
  ///
  /// In fr, this message translates to:
  /// **'Temps de grâce'**
  String get phaseGrace;

  /// No description provided for @phaseOvertime.
  ///
  /// In fr, this message translates to:
  /// **'Dépassement'**
  String get phaseOvertime;

  /// No description provided for @phaseReady.
  ///
  /// In fr, this message translates to:
  /// **'Prêt'**
  String get phaseReady;

  /// No description provided for @phasePaused.
  ///
  /// In fr, this message translates to:
  /// **'En pause'**
  String get phasePaused;

  /// No description provided for @ofDuration.
  ///
  /// In fr, this message translates to:
  /// **'sur {time}'**
  String ofDuration(String time);

  /// No description provided for @fullyProtected.
  ///
  /// In fr, this message translates to:
  /// **'Entièrement protégé'**
  String get fullyProtected;

  /// No description provided for @noProtectedTime.
  ///
  /// In fr, this message translates to:
  /// **'Aucun temps protégé'**
  String get noProtectedTime;

  /// No description provided for @protectedSummary.
  ///
  /// In fr, this message translates to:
  /// **'Protégé : {start} au début, {end} à la fin'**
  String protectedSummary(String start, String end);

  /// No description provided for @start.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get resume;

  /// No description provided for @reset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get reset;

  /// No description provided for @nextSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Discours suivant'**
  String get nextSpeech;

  /// No description provided for @previousSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Discours précédent'**
  String get previousSpeech;

  /// No description provided for @speechList.
  ///
  /// In fr, this message translates to:
  /// **'Discours de la ronde'**
  String get speechList;

  /// No description provided for @roundFinished.
  ///
  /// In fr, this message translates to:
  /// **'Ronde terminée'**
  String get roundFinished;

  /// No description provided for @keyboardHint.
  ///
  /// In fr, this message translates to:
  /// **'Espace : démarrer / pause · R : réinitialiser · ← → : discours'**
  String get keyboardHint;

  /// No description provided for @poi.
  ///
  /// In fr, this message translates to:
  /// **'POI'**
  String get poi;

  /// No description provided for @poiTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Chronométrer un point d\'information'**
  String get poiTooltip;

  /// No description provided for @poiQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Question'**
  String get poiQuestion;

  /// No description provided for @poiAnswer.
  ///
  /// In fr, this message translates to:
  /// **'Réponse'**
  String get poiAnswer;

  /// No description provided for @poiDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get poiDone;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @switchSpeechTitle.
  ///
  /// In fr, this message translates to:
  /// **'Changer de discours ?'**
  String get switchSpeechTitle;

  /// No description provided for @switchSpeechBody.
  ///
  /// In fr, this message translates to:
  /// **'Le chronomètre en cours sera remis à zéro.'**
  String get switchSpeechBody;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @switchSpeechConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get switchSpeechConfirm;

  /// No description provided for @leaveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le chronomètre ?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In fr, this message translates to:
  /// **'Le chronomètre en cours sera arrêté.'**
  String get leaveBody;

  /// No description provided for @leaveConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get leaveConfirm;

  /// No description provided for @presets.
  ///
  /// In fr, this message translates to:
  /// **'Presets'**
  String get presets;

  /// No description provided for @presetSevenMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Ouverture ou réponse'**
  String get presetSevenMinutes;

  /// No description provided for @customSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Personnalisé'**
  String get customSpeech;

  /// No description provided for @customSpeechHint.
  ///
  /// In fr, this message translates to:
  /// **'Réglez la durée et les temps protégés.'**
  String get customSpeechHint;

  /// No description provided for @duration.
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get duration;

  /// No description provided for @protectedStart.
  ///
  /// In fr, this message translates to:
  /// **'Temps protégé au début'**
  String get protectedStart;

  /// No description provided for @protectedEnd.
  ///
  /// In fr, this message translates to:
  /// **'Temps protégé à la fin'**
  String get protectedEnd;

  /// No description provided for @startSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer ce discours'**
  String get startSpeech;

  /// No description provided for @settingsTimer.
  ///
  /// In fr, this message translates to:
  /// **'Chronomètre'**
  String get settingsTimer;

  /// No description provided for @graceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Temps de grâce'**
  String get graceLabel;

  /// No description provided for @graceHint.
  ///
  /// In fr, this message translates to:
  /// **'Après la fin du temps de parole, avant le dépassement.'**
  String get graceHint;

  /// No description provided for @secondsShort.
  ///
  /// In fr, this message translates to:
  /// **'{count} s'**
  String secondsShort(int count);

  /// No description provided for @settingsAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get settingsAlerts;

  /// No description provided for @vibration.
  ///
  /// In fr, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @vibrationHint.
  ///
  /// In fr, this message translates to:
  /// **'Android et iOS. Un motif différent par alerte.'**
  String get vibrationHint;

  /// No description provided for @warnThirty.
  ///
  /// In fr, this message translates to:
  /// **'Alerte à 30 secondes'**
  String get warnThirty;

  /// No description provided for @warnTen.
  ///
  /// In fr, this message translates to:
  /// **'Alerte à 10 secondes'**
  String get warnTen;

  /// No description provided for @settingsDisplay.
  ///
  /// In fr, this message translates to:
  /// **'Affichage'**
  String get settingsDisplay;

  /// No description provided for @theme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Appareil'**
  String get languageSystem;

  /// No description provided for @keepScreenOn.
  ///
  /// In fr, this message translates to:
  /// **'Garder l\'écran allumé'**
  String get keepScreenOn;

  /// No description provided for @keepScreenOnHint.
  ///
  /// In fr, this message translates to:
  /// **'Pendant qu\'un discours est en cours.'**
  String get keepScreenOnHint;

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @rulesSource.
  ///
  /// In fr, this message translates to:
  /// **'Règles : Guide du débat de la LiDUC (version du 27 mai 2020).'**
  String get rulesSource;

  /// No description provided for @remainingSemantics.
  ///
  /// In fr, this message translates to:
  /// **'Temps restant : {time}'**
  String remainingSemantics(String time);

  /// No description provided for @overtimeSemantics.
  ///
  /// In fr, this message translates to:
  /// **'Temps dépassé : {time}'**
  String overtimeSemantics(String time);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
