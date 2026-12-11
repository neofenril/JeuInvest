# Lot 13, chapitre 2004-2008 (B') : recette courte du testeur

## Passage 1 (2026-12-11) : branche `lot/13-2004`, commit testé 7be3242

**Verdict : KO** (1 majeure : suite de tests rouge, propriétaire dev-logique ; le jeu lui-même est conforme).

- **Tests** : `tests.ps1 -Niveau branche -Chapitre 2004 -Delai 700` : 44 étapes, 1 788 OK, **3 KO, 2 erreurs de script, 1 échec**, 432 s. Tout est vert sauf `test_moteur_13` (44 OK, 3 KO). `test_chapitre_2004` 37 OK, `test_traversee_13` 20 OK, `test_reference_1984` 35 OK. Sauvegarde et records du joueur inchangés (absents).
- **A1 (majeure, dev-logique, tests)** : `test_moteur_13.gd` (test du moteur, fusionné dans main, vert sur main) suppose encore le squelette 2004 et n'a pas été mis à jour :
  1. « Empreintes md5 identiques à main avec 1977 et 2004 ouverts » : le dictionnaire comparé contient maintenant la 13e série `banque_cachee` (l'action de sa banque, nouvelle) absente de la référence. Vérifié à la main : les **12 séries existantes sont identiques à main** (voir ci-dessous) ; seule la clé en plus fait échouer le test.
  2. « Chapitre sans titre.qui : ligne masquée » : le chapitre 2004 porte maintenant titre.qui.
  3. « golden_boy ... golden_boy_eteint: true jamais attribué » : dépend des données du squelette 2004.
  4. 2 `SCRIPT ERROR` : `krach.gd:19` (`d["jours"]`), levés par `_sans_suite` (test_moteur_13.gd:281) qui injecte un krach.json sans clé `jours` : fixture périmée ; le vrai `2004/krach.json` porte `"jours": []` et les parties jouées n'ont aucune erreur. Un `d.get("jours", [])` rendrait `Krach.jours` robuste.
  Attendu : `test_moteur_13` mis à jour à la nouvelle donnée 2004 (tests au vert avant commit).
- **Cours, identité au bit** : chapitres 1977 et 2004 fermés : md5 des 12 séries 1978-2003 = `fc3cd934b66d675890965b3099b0413f` (P1 et P0), identique à main. Ouverts : les 12 séries sont identiques ; une 13e série `banque_cachee` s'ajoute (nouveau produit, voulu) et change le md5 d'ensemble (`dd03544b...`). Conforme.
- **Parties jouées** (graines 1 à 3, départs 1977 puis 2004, jusqu'en 12/2008) : toutes en 12/2008, sauvegarde relue à l'identique, bilan (36 clés), titres (4), 0 erreur de script, aucun jeton non résolu. Passage 01/2004 : « Cinq ans de plus : les enfants prennent leur envol, les parents vieillissent. » (M1 du socle résolue).
- **Textes (docs/56 à 59)** : relus (banque, événements, foyer, intro, krach, projets, rue, titres, vitrine). Aucun anachronisme : Livret A 2 / 2,25 / 2,75 / 3 / 3,5 / 4 % aux dates de docs/56 §2.1 (08/2005 à 2 % : baisse non signalée, simple), LDD 01/2007 et plafond 6 000 €, PERP, prélèvements sociaux 11 %, succession conjoint exonéré 08/2007, garantie 70 000 €, Livret A partout 01/2009, tsunami 2004, référendum 2005, EDF 2005, Coupe du monde 2006, iPhone 2007, Kerviel 01/2008, fonds gelés 08/2007, Lehman 15/09/2008, Madoff 12/2008. Fin sans « un an après » avec le texte « LA CRISE, ET APRÈS ? » (sans chiffre, sans prédiction).
- **Périmètre** : 15 fichiers : `chapitres/2004/**`, `test_chapitre_2004.gd(.uid)`, `dev-logique_2004.md`. Rien dans `outils/`, aucun secret.

### Mineures
- M1 : première carte de dilemme en décembre 2005 (aucune en 2004 et la majeure partie de 2005, 7 cartes sur 5 ans) : à confirmer par le chef de projet avec les repères de rythme.
- M2 : `recette_moteur13.gd.uid` non suivi.

### Non vérifié
Rendu et captures (non demandés) ; calibrage à 200 graines du développeur.
## Passage 2 (2026-12-11) : branche `lot/13-2004`, commit testé bbc5d7a

**Verdict : OK.**

- `tests.ps1 -Niveau branche -Chapitre 2004 -Delai 700` : 44 étapes, **1 791 vérifications OK, 0 KO, 0 erreur de script, 0 échec**, 436,7 s (autres Godot en parallèle). `test_moteur_13` vert (A1 corrigé), `test_chapitre_2004`, `test_traversee_13` (20 OK) et `test_reference_1984` (35 OK) verts. Sauvegarde et records du joueur inchangés (absents).
- Diff de `krach.gd` entre 7be3242 et bbc5d7a : une seule ligne (`d["jours"]` devient `d.get("jours", [])`). Le reste du diff : `test_moteur_13.gd` (6 lignes) et ce rapport.
- Mineure « première carte de dilemme en 12/2005 » : acceptée par le coordinateur (cause moteur : pauses de présentation en file d'accueil), au backlog.