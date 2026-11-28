# Architecture

L'app sépare trois couches :
- les **règles** : modèles immuables et fonctions pures ;
- l'**état** : Cubits de `flutter_bloc` ;
- l'**interface** : widgets.

Les règles et le moteur se testent sans interface ni attente réelle.

```text
RoundFormat ──speeches()──► RoundCubit ──discours courant──► SpeechTimerCubit
                                                                   │
                          TimeSource (horloge monotone) ──────────►│ tick()
                                                                   │
                     ┌──────────── état (SpeechTimerState) ◄───────┤
                     ▼                                             │ events
             TimerDial, contrôles, POI                             ▼
                                                    AlertService ──► Vibrator
                                                    (selon AppSettings)
```

## Règles (`lib/models`, `lib/timer/speech_phase.dart`)

- `SpeechSpec` décrit un discours : rôle(s), type, durée, temps protégés au
  début et à la fin. Un discours dont le temps protégé couvre toute la durée
  est entièrement protégé.
- `RoundFormat` est la **seule source** des règles LiDUC. À partir des formats
  des deux équipes, il produit la liste ordonnée des discours.
- `phaseAt(spec, grace, elapsed)` donne la phase à un instant donné :
  - temps protégé (début) ;
  - questions permises ;
  - temps protégé (fin) ;
  - grâce ;
  - dépassement ;
  - préparation.
- `eventsBetween(spec, grace, previous, current)` liste les événements dont
  l'instant tombe dans l'intervalle `(previous, current]` :
  - ouverture et fermeture des questions ;
  - 30 s et 10 s restantes ;
  - fin du temps ;
  - fin de la grâce.

  Comme le calcul porte sur un intervalle, aucun événement n'est perdu si un
  tick arrive en retard.

## Moteur du chrono (`SpeechTimerCubit`)

- Le temps écoulé vient d'une **horloge monotone** (`TimeSource`, un
  `Stopwatch` en production) : on cumule le temps des runs précédents et on y
  ajoute le temps du run en cours. On n'additionne jamais des ticks. Un tick
  tardif retarde donc seulement l'affichage, sans faire dériver le chrono.
- Les ticks (toutes les 100 ms) ne servent qu'à rafraîchir l'état et à émettre
  les `TimerEvent` sur le flux `events`.
- Le chrono continue de compter après la fin du discours (grâce, puis
  dépassement).
- Dans les tests, une `FakeTimeSource` remplace l'horloge, `tickInterval: null`
  désactive le minuteur, et on appelle `tick()` à la main.

## Ronde (`RoundCubit`)

Ce Cubit garde le discours courant et les discours déjà faits. Il ne démarre
jamais le chrono tout seul. La page charge le nouveau discours dans
`SpeechTimerCubit`, puis le juge démarre quand l'orateur est prêt. Si on
change de discours pendant que le chrono tourne, l'app demande confirmation.

## Réglages (`lib/settings`)

- `AppSettings` est immuable.
- `SettingsRepository` le stocke avec `shared_preferences` et ignore les
  valeurs invalides.
- `SettingsCubit` émet chaque changement, puis l'enregistre.
- Le dernier format de ronde est aussi enregistré.

## Services de plateforme (`lib/services`)

- `PlatformServices` regroupe `Vibrator` et `ScreenAwake`. Les tests les
  remplacent par des faux.
- `DeviceVibrator` (plugin `vibration`) ne fait quelque chose que sur Android
  et iOS. Ailleurs, et en cas d'erreur, il ne fait rien : une vibration absente
  ne doit jamais casser le chrono.
- `AlertService` associe chaque événement à un motif de vibration, en
  respectant les réglages. Si plusieurs événements arrivent en même temps, seul
  le plus important vibre.
- `DeviceScreenAwake` (`wakelock_plus`) garde l'écran allumé tant qu'un
  discours tourne.

## Interface (`lib/ui`)

- `TimerPage` sert aux deux modes (une ronde ou un seul discours). Elle choisit
  sa mise en page selon l'espace disponible :
  - colonne en portrait ;
  - cadran à gauche et frise à droite sur grand écran ;
  - cadran et colonne défilante pour un téléphone en paysage.
- `TimerDial` est un `CustomPainter`. L'anneau est découpé en phases, la partie
  déjà parlée est en couleur pleine, et un anneau fin extérieur montre la grâce
  et le dépassement.
- `labels.dart` regroupe les noms traduits des types du domaine, pour que les
  modèles ne contiennent aucun texte d'interface.

## Ajouter un preset ou une règle

- **Nouveau preset** : ajoutez un `SpeechSpec` dans `SpeechPresets` et dans la
  liste `all`. Si son titre doit être particulier, adaptez `FreeSpeechPage`.
- **Changer une règle de temps** : modifiez `RoundFormat.speeches()` et le
  tableau de sa documentation, puis mettez à jour `docs/regles-liduc.md` et
  `test/round_format_test.dart`.
- **Nouveau texte d'interface** : ajoutez la clé dans `app_fr.arb` (avec ses
  métadonnées) et dans `app_en.arb`, puis lancez `flutter gen-l10n`.
