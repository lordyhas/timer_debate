# Règles de temps LiDUC

Ce résumé reprend les règles du chronomètre telles que l'app les applique.

**Source** : *Guide du débat*, Ligue de Débat Universitaire et Collégiale (LiDUC),
version du 27 mai 2020. Voir surtout la section 1, « Structure et rôles », et
la section 6, « Point d'information ».

Ces règles sont codées à un seul endroit : `RoundFormat.speeches()` dans
`lib/models/round_format.dart`. Les tests de `test/round_format_test.dart` les
vérifient.

## Format général

- Style **parlementaire canadien (CP)** : 2 équipes de 2 orateurs.
- **Gouvernement** : Premier ministre (PM) et Ministre de la Couronne (MC).
- **Opposition** : Chef de l'opposition (CO) et Membre de l'opposition (MO).
- Chaque équipe parle **17 minutes**, soit 34 minutes de discours. Avec les
  transitions, une ronde dure environ 40 minutes.
- La motion est dévoilée **15 minutes** avant la ronde, pour la préparation.

## Temps standard ou allongé

Chaque équipe choisit son format, **sans dépendre de l'autre équipe**.

### Gouvernement

| Format   | Ouverture du PM                 | Clôture du PM               |
|----------|---------------------------------|-----------------------------|
| Standard | 6:00, protégé 0:30 / 0:30       | 4:00, entièrement protégé   |
| Allongé  | 7:00, protégé 1:00 / 1:00       | 3:00, entièrement protégé   |

### Opposition

| Format   | Discours                                                                   |
|----------|----------------------------------------------------------------------------|
| Standard | CO 7:00 (ouverture), MO 7:00 (réponse), CO 3:00 (clôture, entièrement protégée) |
| Allongé  | MO 7:00 (ouverture), puis **CO 10:00** : protégé 1:00 au début et **4:00 à la fin** |

Le MC parle toujours 7:00 (protégé 1:00 / 1:00).

### Ordre des discours

- Opposition standard : PM → CO → MC → MO → CO (clôture) → PM (clôture)
- Opposition allongée : PM → MO → MC → CO (10:00) → PM (clôture)

## Temps protégé et points d'information

- Au début et à la fin des discours d'ouverture et de réponse, une période est
  **protégée** : on ne peut pas poser de question. Elle dure 1:00, sauf pour
  l'ouverture standard du PM, où elle dure 0:30.
- Les discours de **clôture** sont **entièrement protégés**.
- Les juges marquaient le début et la fin de la période de questions en tapant
  sur la table. L'app l'affiche (couleur et texte) et vibre.
- Une **question** dure 10 secondes au plus. La **réponse** dure de 10 à
  20 secondes. Le mini-chrono POI de l'app suit ces repères.
- Un *point d'ordre*, pour clarifier les balises, ne peut être soulevé que
  pendant les 2 premières minutes du discours du PM. L'app ne le chronomètre pas.

## Temps de grâce et dépassement

Le guide ne fixe pas de temps de grâce. L'app reprend les **15 secondes** de
l'ancien chronomètre web, et la durée est réglable de 0 à 30 s. Après la grâce,
l'app **continue de compter** le dépassement au lieu de s'arrêter. Le juge sait
ainsi de combien l'orateur a dépassé.

La préparation n'a pas de temps de grâce.
