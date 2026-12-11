# Lot 13, chapitre 1977-1983 (A') : recette courte du testeur

## Passage 1 (2026-12-11) : branche `lot/13-1977`, commit testé 22d1561 (correctif etat_partie.gd 5499498 inclus)

**Verdict : OK.**

- **Tests** : `tests.ps1 -Niveau branche -Chapitre 1977 -Delai 700` : 44 étapes, **1 802 vérifications OK, 0 KO, 0 erreur de script**, 421 s (un autre agent faisait tourner des captures et un Godot `_dbg.gd` orphelin pendant la mesure). `test_chapitre_1977` 48 OK, `test_traversee_13` 20 OK, `test_reference_1984` 35 OK. Sauvegarde et records du joueur inchangés (absents).
- **Cours, identité au bit** : empreinte md5 des 12 séries 1978-2003 = `fc3cd934b66d675890965b3099b0413f` en P1 et en P0, chapitres 1977 et 2004 fermés ou ouverts : identique à main. Aucun cours de 1978 à 2003 ne bouge.
- **Parties jouées** (`recette_parties13.gd`, `recette_moteur13.gd`, graines 1 à 3, départs 1977 puis 2004, chapitres ouverts pour test) : toutes vont en 12/2008, sauvegarde relue à l'identique, bilan (36 clés) et titres calculés, 0 erreur de script, aucun jeton `{...}` non résolu (hors `{mise}`, jeton d'affichage des krach.json), aucun « squelette ». Rampe de salaire active (départ 297,46 = 0,55 x 540,83).
- **Correctif 5499498** : le départ 1977 n'échoue plus au passage de 1984 (3 graines vont jusqu'en 2008).
- **A2 du socle résolu** : un départ 1977 voit 7 cartes de dilemme en 1984-1988 (ids C), contre 0 avant ; 11 en 1977-1983 (ids E, propres au chapitre). Aucun produit présenté deux fois (hors D08, rappel présent aussi sur main).
- **Textes (cohérence historique, docs/56 à 59)** : relus (banque, événements de vie, foyer, intro, krach, projets, rue, titres, vitrine). Aucun anachronisme repéré : Livret A 6,5 / 7,5 / 8,5 % aux bonnes dates (docs/56 §2.1), nationalisations 02/1982, LEP, CODEVI, plafond 58 000 F, loi Monory, TGV, Roland-Garros 1983, Mundial 1982, blocage des prix 1982, contrôle des changes. Écarts acceptés par le coordinateur : mai 1981 à -17,1 % (cours P1 inchangés) et service militaire -20 %.
- **Périmètre** : 15 fichiers : données `chapitres/1977/**`, `etat_partie.gd` (1 ligne), `test_chapitre_1977.gd`, `dev-logique_1977.md`. Rien dans `outils/`, aucun secret.

### Mineures
- M1 : 1ère carte de dilemme après le passage en 1984 en juillet 1984 (pas de carte entre 01 et 06/1984) : sans gravité.
- M2 : `test_chapitre_1977.gd.uid` et `recette_moteur13.gd.uid` non suivis dans le worktree (hygiène).

### Non vérifié
Rendu et captures (non demandés), ressenti, calibrage à 200 graines (mesures du développeur non refaites).