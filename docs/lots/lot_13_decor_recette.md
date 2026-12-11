# Lot 13, décor : recette du testeur

## Passage 1 (2026-12-11) : branche `lot/13-decor`, commit testé bda3a5b (base main c5689ca)

**Verdict : OK.**

### Périmètre
14 fichiers, tous du propriétaire « ville » (thèmes `data/themes/`, `data/chapitres/index.json`, `scripts/pixel/decor_*`, `edifices/facades/vehicules.gd`, `rue.gd`, `variantes_datees.gd`, `tests/test_rue.gd`, base de connaissances dev-ville). Rien d'inattendu.

### Tests
`tests.ps1 -Filtre test_rue` : test_rue 134 OK, test_rue_mesures 28 OK, test_rue_moteur 36 OK ; 198 vérifications, 0 KO, 0 erreur de script, sauvegarde et records du joueur inchangés (138 s).

### Captures (capture_ville.ps1 -Etape rue_decor -Controle ; PC 1920x1080 et téléphone 1440x648)
Tous les lancements : code 0, `couleurs_hors_palette=0`, `hors_palette=0`, `ancres_identiques=oui`.
- 1978-03 (thème 1980) : variantes `avant_205,pub_fraiche,panneaux_election` ; panneaux d'élection 1, 3, 4 devant l'épicerie, R5 orange, affiche « Chocolat au lait ». Téléphone idem.
- 1982-06 (1980) : variante `avant_205`.
- 2005-05 (thème 2000) : superette, panneaux de vote, pub TNT, citadines récentes.
- 2007-03 (2000) : panneau GPS lisible sur la pignon, variante `immobilier`. Téléphone : GPS lisible, rien coupé.
- 2007-04 et 2008-03 : panneaux d'élection + pub tactile (« TACTILE ») lisibles, véhicules d'époque.
- Retour aux thèmes antérieurs : 1990-06 octet pour octet identique à `main` (md5 identique) ; 1982-06, 1995-06 et 2002-06 : bâtiments, enseignes, affiches identiques à `main` (zone y < 680), seuls les piétons et voitures en mouvement diffèrent de quelques pixels selon l'instant de la capture (acteurs animés en temps réel, non figés). Thèmes 1980 et 1990 donc inchangés au pixel près pour le décor fixe.

### Partie jouée, départ 1999 (harnais fenêtré plein écran 1920x1080, graine 7, 109 s, 7 OK, 0 KO, 0 erreur de script, 0 jeton non résolu sur 1 495 textes)
`THEMECHG  -> 1990 a janvier 1999`, puis `THEMECHG 1990 -> 2000 a janvier 2004 (kind=passage)` : la bascule a lieu 7 ms avant l'apparition de la carte de passage « JANVIER 2004 » (`THEMEPROC 2000 ... modale_moteur=passage ouverte=true`) ; la capture `pc_passage.png` montre le décor hivernal 2000 derrière la carte. Le joueur ne voit jamais l'ancien thème après la carte.

### Anomalies
Aucune bloquante ni majeure.

### Mineures / remarques
1. (information, hors décor) dans cette partie, jouée sur la base de `main` c5689ca, le chapitre 2004 imprime « M. Lefranc part à la retraite » en mars 2007 et le portrait `lefranc` reste en 2005 alors que Mme Morel est apparue dès mars 2002 : texte du squelette 2004 de cette base, déjà corrigé dans `lot/13-2004` (recette OK) ; à confirmer après fusion.
2. Les captures du décor à une date donnée ne sont pas bit à bit reproductibles pour les personnages et voitures mobiles (md5 différents d'une exécution à l'autre) : comparer le décor fixe.

### Non vérifié
Format téléphone 1280x720, thème 2000 de nuit et par temps de pluie, ressenti en mouvement, vrai téléphone.