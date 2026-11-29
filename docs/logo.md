# Logo et icônes

Le logo est un chronomètre blanc sur le teal de l'app (`#0097A7`). Son anneau
reprend le cadran du chrono : temps protégé en ambre au début et à la fin,
questions permises en vert entre les deux. L'aiguille pointe dans la période
des questions.

## Fichiers

| Fichier                         | Usage                                               |
|---------------------------------|-----------------------------------------------------|
| `assets/logo/logo.svg`          | Version vectorielle (README, docs)                  |
| `assets/logo/logo.png`          | Carré arrondi : écran d'accueil, Windows, macOS, web |
| `assets/logo/icon.png`          | Carré plein, sans transparence : iOS, ancien Android |
| `assets/logo/foreground.png`    | Pictogramme seul pour l'icône adaptative Android    |
| `web/favicon.png`, `web/icons/` | Favicon et icônes du manifeste web (dont maskable)  |

Linux réutilise `web/icons/Icon-512.png` (voir `packaging/linux/build-packages.sh`).

## Modifier le logo

Le dessin est défini dans [`tool/generate_logo.py`](../tool/generate_logo.py)
(géométrie et couleurs, à garder en phase avec `lib/core/theme.dart`). Après une
modification, depuis la racine du projet :

```sh
pip install pillow                 # une seule fois
python tool/generate_logo.py       # assets/logo/* et web/*
dart run flutter_launcher_icons    # icônes Android, iOS, Windows, macOS
```

La configuration de `flutter_launcher_icons` est dans `pubspec.yaml`.

> `flutter_launcher_icons` remplace à tort `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`
> par `AppIcon` dans `ios/Runner.xcodeproj/project.pbxproj` : annulez ce changement
> (`git checkout ios/Runner.xcodeproj/project.pbxproj`), l'icône iOS s'appelle déjà `AppIcon`.
