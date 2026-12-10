# Recette 12-F (lot/12-f)

## Passage 1 - en cours (2026-12-10 16:20, commit teste b94ffa7)
- Harnais tests/recette/test_recette_finale.gd adapte : ecran de choix de l'objectif (TESTEUR_OBJ), journal THEMECHG, journal MOREL.
- Session interrompue une premiere fois pendant tests.ps1 -Recette -Delai 700 (relance).
- Verdict : a rendre.

- (2) tests.ps1 -Recette -Delai 700 : 68 etapes, 2332 verifications OK, 0 KO, 0 erreur de script, 2550 s, tout propre (sauvegarde et records du joueur inchanges). Seuls avertissements : fuites RID/ObjectDB a la sortie de test_interface (a comparer a main).

- (3) Parties de bout en bout (harnais test_recette_finale.gd, fenetre PC, passage de l'ecran de choix de l'objectif, balayage de tous les textes visibles toutes les 250 ms + relecture des historiques) : Gerard 1984->2003 (g7 actif, obj toit, 238 s, 88 interruptions, 63 998 EUR), depart 1989 (g11 passif, 176 s ; puis actif), 1994 (g19 actif, 129 s), 1999 (g5 actif, 85 s) : 7 OK / 0 KO chacune, 0 jeton `{x}` residuel a l'ecran (3 505, 2 555, 1 938, 1 263 textes vus), historique relu (79/79 en 1999), 0 SCRIPT ERROR / Parse Error ; seules lignes d'erreur = fuites de ressources a la sortie (artefact connu).
- (4) Reference re-gelee test_recette_rue 172 139,25 -> 169 947,55 F / 635,76 F / 12 interruptions : coherente avec `main`, qui porte deja 169 947,55 dans test_foyer.gd (REF_PATRIMOINE_F) et test_projets.gd (CA-L7, 635,76 F, 12) ; seul test_recette_rue.gd etait reste a l'ancienne valeur. Cause (pause de l'or R_or de la file d'accueil, D03 decale du mois 8 au 10) : OK.
- (6) Mme Morel : `chapitre.json` 1999 porte `banquier.relais` ; sonde en jeu reel (septembre 2002) : Noms.banquier = Mme Morel, Portrait.prefixe = morel, ville.banque.banquier = morel ; message daté « M. Lefranc part à la retraite » (03/2002, sans pause) reçu ; le carnet dit « Présenté par Mme Morel ». Aucun appel du banquier n'a lieu après 03/2002 dans les parties jouées, donc pas de capture du portrait morel_* à la fenêtre en jeu réel.
- (7) Écran de départ réel (`choix_depart`) à 4 chapitres aux 3 formats : lisible, rien hors écran, cibles 72-84 >= cible_min ; parcours de chapitre 1994 et 1999 (10 captures x 3 formats chacun) relus : rien hors écran, 0 débordement.
