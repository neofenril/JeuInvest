# Lot 13, interface : recette du testeur

## Passage 1 (2026-12-11) : branche `lot/13-interface`, commit testé d1b0ead (contient `lot/13-generique` fusionnée)

**Verdict : KO** (1 majeure, propriétaire dev-interface). Tout le reste est conforme.

### Tests
`tests.ps1 -Recette -Delai 700` : 73 étapes, **2 542 vérifications OK, 0 KO, 0 erreur de script, 0 échec**, 3 565 s : entièrement vert (les 3 KO de `test_interface` sont corrigés). Sauvegarde et records du joueur inchangés (absents).

### Captures ciblées (relues)
`capture_interface.ps1 -Etape depart_n | frise_84 | fiche_actions` aux 3 formats (PC 1920x1080, 1440x648, 1280x720), 9 lancements, 96 s, tous code 0.
- `depart_n` : 6 cartes en grille 3 x 2 dans l'ordre 1977, 1984, 1989, 1994, 1999, 2004 ; PC cible_min 48 (plus petite carte 196 px), tel1 cible_min 72, tel2 cible_min 84 ; `dans_ecran=oui`, `debordements=0`, `hors_ecran=0`, `sous_seuil=0`, `incoherences=0`. Images : titre, sous-titres « Gérard, 19 ans, et Sylvie », durée (« 32 ans de jeu, jusqu'en décembre 2008 » au PC, « 32 ans · jusqu'à fin 2008 » au téléphone), record (« Record + 12 % » vert, « Record – 3 % » rouge), RETOUR lisible, rien ne déborde, aucun chevauchement.
- `frise_84` (partie de 1977, frise 1977 à 1983 de 84 mois) : coupures=0, cibles >= 84, rien hors écran. Le salaire de janvier 1977 affiché (+1 951 F) vaut 0,55 de la table : la rampe est visible.
- `fiche_actions` : « Par exemple : Peugeot, L'Oréal, Michelin... » présent aux 3 formats, texte non coupé, boutons ACHETER / VENDRE / CHAQUE MOIS dans l'écran, cibles >= 60 (PC) / 72 / 84.
- Panneau PEL d'un départ 1977 (mon harnais fenêtré, août 1977, `test_recette_finale.gd` + `TESTEUR_OUVRIR`/`TESTEUR_PANNEAU`) : fiche rendue sans débordement.

### Anomalie
**A1 (majeure, dev-interface)** : l'écran « Versement automatique » du PEL d'un départ 1977 affiche encore « au moins 300 F par mois, 3 600 F par an » (`panneau_banque.gd:663`) et « le PEL doit avoir reçu 3 600 F dans l'année » (ligne 707), textes écrits en dur, alors que la mécanique (rampe de salaire) exige 170 F par mois et 2 000 F par an en 08/1977 (mesuré : `Versements.minimum("pel")` = 170 F, `Produits.suivre_rampe(3600)` = 2 000 F). Le joueur de 1977 lit donc un montant faux. Attendu : valeurs lues dans `Versements.minimum` / `Produits.suivre_rampe`. Reproduire : `TESTEUR_CH=1977 TESTEUR_INSTANTS=1977-08 TESTEUR_PANNEAU=pel TESTEUR_AUTO=1` ou ouvrir le PEL en 1977 puis CHAQUE MOIS. Capture : `img_lot13-interface_1977_g7_pc/pc_auto_pel_août_1977.png` (scratchpad).

### Mineures
- La fiche PEL (« Vous avez : rien pour l'instant ») n'affiche pas le plancher du plan : le plancher n'apparaît qu'à l'ouverture (message de refus).
- Panneau de la banque : un fond de HUD d'une autre date reste visible derrière la modale dans la capture `fiche_actions` (artefact de capture).

### Non vérifié
Téléphone réel, panneau PEL de 1977 aux formats téléphone (texte identique, non rejoué), série complète de captures (non demandée).