<p align="center"><img src="assets/logo/logo.svg" width="128" alt="Logo de Timer LiDUC : un chronomètre dont l'anneau montre le temps protégé et les questions permises"></p>

# Timer LiDUC

[![CI](https://github.com/lordyhas/timer_debate/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/lordyhas/timer_debate/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/lordyhas/timer_debate)](https://github.com/lordyhas/timer_debate/releases/latest)
[![Licence : GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-blue)](LICENSE)
[![Flutter 3.47](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter)](https://docs.flutter.dev)

Chronomètre pour le **débat parlementaire canadien** tel que pratiqué à la
LiDUC (Ligue de Débat Universitaire et Collégiale).
L'app connaît les règles de temps du *Guide du débat* de la LiDUC : elle enchaîne
les discours d'une ronde, indique quand les questions sont permises et signale
chaque changement de phase.

Elle fonctionne sur **Android, Windows, Linux et dans le navigateur** ; une
version iPhone, iPad et Mac est prévue (elle se compile déjà depuis les sources).

> *English summary below.*

## Télécharger

- **Dans le navigateur**, sans rien installer :
  [lordyhas.github.io/timer_debate](https://lordyhas.github.io/timer_debate/)
- **Android, Windows, Linux** : dans les
  [releases GitHub](https://github.com/lordyhas/timer_debate/releases/latest)
  - Android : le fichier `.apk` ;
  - Windows : l'installateur `…-windows-setup.exe` (recommandé), ou le zip
    portable `…-windows-portable.zip` à décompresser, sans installation ;
  - Linux : le `…-linux-x64.deb` (Ubuntu, Debian) ou l'`…-linux-x64.AppImage`
    (toutes distributions).

## Fonctionnalités

- **Ronde complète** : chaque équipe choisit son format, standard ou allongé
  (4 combinaisons). L'app génère l'ordre des discours, avec la préparation
  (15:00) en option, et passe d'un discours à l'autre.
- **Discours libre** : les presets LiDUC (PM 6:00, PM 7:00, 7:00, CO 10:00,
  clôtures 4:00 et 3:00, préparation) ou un discours aux durées personnalisées.
- **Phases visibles d'un coup d'œil** : le cadran est découpé en temps protégé
  (ambre) et en questions permises (vert). Le fond se teinte selon la phase.
  Après la fin viennent le temps de grâce (indigo), puis le dépassement (rouge),
  qui continue d'être compté.
- **Points d'information (POI)** : mini-chrono de 20 s, avec un repère à 10 s
  (question, puis réponse). Il n'est disponible que pendant les questions permises.
- **Alertes par vibration** (Android, iOS), avec un motif différent pour
  30 s / 10 s, l'ouverture ou la fermeture des questions, la fin du temps et
  la fin de la grâce.
- **Écran toujours allumé** pendant un discours.
- **Raccourcis clavier** (desktop et web) : `Espace` démarre ou met en pause,
  `R` réinitialise, `←` `→` changent de discours.
- Interface **française** par défaut (quelle que soit la langue de l'appareil)
  ou **anglaise**, thème **clair et sombre**, mise en page
  adaptée au téléphone (portrait et paysage), à la tablette et au desktop.
- Réglages : temps de grâce (0 à 30 s), alertes, thème, langue, écran allumé.
  Ils sont conservés entre les lancements.

## Les temps LiDUC

Chaque équipe choisit son format **indépendamment** de l'autre et parle
17:00 au total. Notation : durée (protégé au début / protégé à la fin).

| Discours            | Standard                    | Allongé                      |
|---------------------|-----------------------------|------------------------------|
| Ouverture du PM     | 6:00 (0:30 / 0:30)          | 7:00 (1:00 / 1:00)           |
| 1er de l'opposition | CO 7:00 (1:00 / 1:00)       | MO 7:00 (1:00 / 1:00)        |
| Réponse du MC       | 7:00 (1:00 / 1:00)          | 7:00 (1:00 / 1:00)           |
| 2e de l'opposition  | MO 7:00 (1:00 / 1:00)       | CO 10:00 (1:00 / 4:00)       |
| Clôture du CO       | 3:00, entièrement protégé   | comprise dans les 10:00      |
| Clôture du PM       | 4:00, entièrement protégé   | 3:00, entièrement protégé    |

Les détails et les sources sont dans [docs/regles-liduc.md](docs/regles-liduc.md).

## Captures d'écran

Sur Android (thème sombre) :

| Accueil | Configuration de la ronde | Temps protégé | Questions permises + POI |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/accueil.png" width="200" alt="Écran d'accueil : Ronde complète ou Discours libre"> | <img src="docs/screenshots/ronde.png" width="200" alt="Configuration de la ronde : format de chaque équipe et ordre des discours"> | <img src="docs/screenshots/temps-protege.png" width="200" alt="Chrono pendant le temps protégé, anneau et fond ambre"> | <img src="docs/screenshots/questions-poi.png" width="200" alt="Chrono pendant les questions permises, avec le mini-chrono POI"> |

## Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) **3.47.7** ou plus récent
  (Dart 3.13.5, la version que la CI utilise).
- Pour chaque plateforme, sa chaîne d'outils habituelle :
  - Android : Android Studio et un SDK Android ;
  - iOS et macOS : un Mac avec Xcode ;
  - Windows : Visual Studio avec « Desktop development with C++ » ;
  - Linux : `clang`, `cmake`, `ninja-build`, `pkg-config` et `libgtk-3-dev`.

## Démarrer

```bash
git clone https://github.com/lordyhas/timer_debate.git
cd timer_debate
flutter pub get
flutter run                 # sur l'appareil ou l'émulateur connecté
flutter run -d chrome       # web
flutter run -d windows      # ou macos, linux
```

## Tests et qualité

```bash
flutter analyze             # analyse statique (toute l'API publique est documentée)
flutter test                # tests unitaires et de widgets
```

Les tests utilisent une horloge factice : ils couvrent les règles, le moteur du
chrono, les alertes, les réglages et les écrans (dont plusieurs tailles
d'écran), sans rien attendre en temps réel.

## Compiler

```bash
flutter build apk --release        # Android (APK)
flutter build appbundle --release  # Android (Play Store)
flutter build ios --release        # iOS (sur un Mac)
flutter build macos --release      # macOS (sur un Mac)
flutter build windows --release    # Windows
flutter build linux --release      # Linux
flutter build web --release        # Web, dans build/web
```

### Signature Android

La clé de signature Android de release n'est jamais versionnée.

- **En local**, la clé est lue dans `android/key.properties` (ignoré par git) :

  ```properties
  storeFile=/chemin/vers/timer-debate-release.jks
  storePassword=...
  keyAlias=release
  keyPassword=...
  ```

- **En CI**, elle vient des secrets GitHub `KEYSTORE_BASE64`,
  `KEYSTORE_PASSWORD`, `KEY_ALIAS` et `KEY_PASSWORD`.

Sans ces valeurs, un build de release est signé avec la clé de debug, ce qui
convient pour tester mais pas pour publier.

## CI/CD et releases

Deux workflows GitHub Actions se trouvent dans `.github/workflows/` :

| Workflow | Déclencheur | Ce qu'il fait |
|---|---|---|
| `ci.yml` | chaque pull request, chaque push sur `main` ou `production` | vérifie les traductions générées, `flutter analyze`, `flutter test` |
| `release.yml` | merge (push) dans `production` | analyse et teste, compile toutes les plateformes, publie la release GitHub `v<version>` et déploie le web sur GitHub Pages |
| `release.yml` | pull request vers `production` | les mêmes builds, **sans rien publier**, pour vérifier la release avant de merger |

Les plateformes sont compilées en parallèle. Si l'une échoue, rien n'est
publié : ni la release, ni le site web.

| Plateforme | Fichiers de la release |
|---|---|
| Android | `timer-liduc-v<version>-android.apk` (signé) |
| Windows | `timer-liduc-v<version>-windows-setup.exe` (installateur), `timer-liduc-v<version>-windows-portable.zip` (sans installation) |
| Linux | `timer-liduc-v<version>-linux-x64.deb`, `timer-liduc-v<version>-linux-x64.AppImage`, `timer-liduc-v<version>-linux-x64.tar.gz` |
| Web | https://lordyhas.github.io/timer_debate/ (GitHub Pages) |

Chaque release commence par un tableau « Quel fichier télécharger ? » (modèle
dans `.github/release-notes.md`), suivi des changements générés par GitHub.

Les scripts d'empaquetage sont dans `packaging/` : Inno Setup pour l'installateur
Windows, et un script pour le `.deb`, l'AppImage et le `.tar.gz` Linux.

L'installateur Windows n'est pas signé. Au premier lancement, Windows SmartScreen
affiche « Windows a protégé votre ordinateur » : cliquez sur **Informations
complémentaires**, puis sur **Exécuter quand même**.

Pour publier une version :

1. Augmentez `version` dans `pubspec.yaml`, par exemple de `0.1.1+1` à
   `0.1.2+2`. Le nombre après `+` est le `versionCode` Android : il doit
   toujours augmenter.
2. Mergez ce changement dans `main`.
3. Ouvrez une pull request de `main` vers `production`. Attendez que les
   builds passent, puis mergez-la.

Si cette version a déjà été publiée, le workflow échoue volontairement au lieu
d'écraser l'ancienne release.

## Structure du projet

```text
timer_debate/
├── lib/
│   ├── main.dart                 # Point d'entrée : charge les réglages
│   ├── app.dart                  # Application : thème, langue, Cubits
│   ├── core/
│   │   ├── format.dart           # Format m:ss, arrondi du compte à rebours
│   │   └── theme.dart            # Couleurs des phases et des équipes
│   ├── models/
│   │   ├── speech_spec.dart      # Discours : rôle, durée, temps protégés
│   │   ├── round_format.dart     # Standard / allongé → ordre des discours
│   │   └── presets.dart          # Presets du mode « discours libre »
│   ├── timer/
│   │   ├── speech_phase.dart     # Phases et événements (fonctions pures)
│   │   ├── speech_timer_cubit.dart # Moteur du chrono (horloge monotone)
│   │   └── time_source.dart      # Horloge abstraite (factice en test)
│   ├── round/
│   │   └── round_cubit.dart      # Discours courant, suivant / précédent
│   ├── settings/                 # Réglages : modèle, sauvegarde, Cubit
│   ├── services/
│   │   ├── alert_service.dart    # Événements → motifs de vibration
│   │   └── platform_services.dart # Vibration et écran toujours allumé
│   ├── l10n/                     # Textes FR (modèle) et EN, code généré
│   └── ui/
│       ├── labels.dart           # Noms traduits des rôles, phases, etc.
│       ├── pages/                # Accueil, ronde, discours libre, chrono,
│       │                         #   réglages
│       └── widgets/              # Cadran, frise des discours, commandes, POI
├── test/                         # Tests unitaires et de widgets
├── assets/logo/                  # Logo (SVG et PNG), source des icônes
├── tool/generate_logo.py         # Dessine le logo et les icônes web
├── docs/                         # Règles LiDUC, architecture, logo, captures
├── packaging/                    # Installateur Windows, paquets Linux
├── .github/                      # CI, release, modèle des notes de release
├── android/  ios/                # Projets natifs mobiles
├── windows/  macos/  linux/      # Projets natifs desktop
├── web/                          # Page HTML, icônes et manifeste du web
├── l10n.yaml                     # Configuration de flutter gen-l10n
└── pubspec.yaml                  # Version de l'app et dépendances
```

L'architecture est décrite dans [docs/architecture.md](docs/architecture.md).

## Contribuer

1. Créez une branche à partir de `main`.
2. Gardez `flutter analyze` sans erreur et `flutter test` au vert. La CI le
   vérifie sur chaque pull request.
3. Documentez les API publiques (`///`). Pour toute règle de temps, citez le
   passage du guide LiDUC.
4. Les textes de l'interface vont dans `lib/l10n/app_fr.arb` (modèle) et
   `lib/l10n/app_en.arb`. Ensuite, lancez `flutter gen-l10n`.
5. Ouvrez une pull request.

## Licence

Timer LiDUC est un logiciel libre sous licence
[GNU GPL v3](LICENSE) : vous pouvez l'utiliser, l'étudier, le modifier et le
redistribuer, à condition que toute version redistribuée reste sous la même
licence, avec son code source.

---

## English summary

**LiDUC Timer** times Canadian parliamentary debates under the LiDUC rules. It
runs on Android, Windows, Linux and in the browser; an iPhone, iPad and Mac
version is planned (it already builds from source).

- **Full round**: each team picks the standard or extended format on its own.
  The app builds the speech order and steps through it, with optional 15-minute
  preparation.
- **Single speech**: LiDUC presets, or custom times.
- The dial shows protected time (amber) and question time (green), then grace
  and overtime, which keeps counting.
- POI stopwatch (10 s question, 20 s total), vibration alerts on Android and iOS,
  screen kept on, keyboard shortcuts (`Space`, `R`, `←` `→`), French by default
  (whatever the device language) or English,
  light and dark themes.

CI runs analysis and tests on every pull request. Merging into `production`
builds Android (signed APK), Windows (installer and portable zip) and Linux (.deb,
AppImage, tar.gz), publishes them as a GitHub Release tagged with the
`pubspec.yaml` version (bump it first), and deploys the web app to
https://lordyhas.github.io/timer_debate/.

Screenshots are in the [Captures d'écran](#captures-décran) section above.

Run it with `flutter pub get` and then `flutter run`. Test it with
`flutter analyze` and `flutter test`.

Licensed under the [GNU GPL v3](LICENSE).
