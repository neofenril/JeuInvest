# Base de connaissances dev-logique B' : chapitre 2004-2008 (lot 13)

## Faits vérifiés
- Données dans `godot/data/chapitres/2004/` (12 fichiers, aucun catalogue) ; test `godot/tests/test_chapitre_2004.gd` (lourd : `tests.ps1 -Filtre test_chapitre_2004 -Niveau branche -Chapitre 2004`, 12 graines ~55 s ; niveau complet = 200 graines).
- `titres.json` doit garder le bloc `objectif` (atteint / non_atteint) : `Bilan` le lit ; l'oublier donne des SCRIPT ERROR dans les parties. `golden_boy_eteint: true` dans `parametres` éteint golden_boy (moteur lot 13).
- Série de marché : case k d'une série = `Dates.lire(mois) - mk.ab_debut + 1` (ab0 = ab_debut - 1).
- Mesures : indice 12/2003 3557,9 ; 12/2007 5614,1 ; 12/2008 3218,0 (-42,7 %) ; `banque_cachee` 113,77 (12/2006) -> 67,39 -> 31,23 (12/2008). Variations : -1,5 % (08/2007), -13,3 % (01/2008), -10,0 % (09/2008).
- Moteur lot 13 en place : contrat v2 accepte `a_charge`, `sans_suite`, `sobre` (kiosque), `titre.qui` (jeton {age}) ; le bilan lit `sans_suite` quand il n'y a pas de « un an après ».

## Calibrage retenu (phase 2)
- Créneaux de cartes : les fenêtres étroites de 2004-2006 étaient abandonnées (« fenetre ») car la file d'accueil des présentations occupe les premiers mois. Élargies : UT1 05/2004-11/2004, UT2 10/2004-03/2005, UT3 04-09/2005, UT5 02-06/2006. Résultat : Gérard 18,1 pauses / 9,9 cartes, Christine 22,5 pauses / 6,75 cartes (12 graines).
- Projet P2C (apport « toit ») : échéance 2008-08 (et non 12/2008 : une carte « jour J » en file au dernier mois, après la pause du krach en 10/2008, n'est jamais ouverte et le projet reste en « echeance » : 50 % de réussite quel que soit le montant). Montant 23 500 € (154 150 F) : 100 % sur 12 graines.
- Départ de Christine : livret 70 000 F (≈ 10 670 €), compte courant 12 200 F ; R-MIROIR 0,18 point (cible 0,25), Tonton Matelas bien miroir.
- Textes C : plafond de garantie des dépôts 2008 = 70 000 € (message 2008-10, certitude C) ; TAEG du crédit renouvelable ≈ 18 % (U04, C).

## Pièges
- `niveaux.txt` : test lourd absent en niveau branche sans `-Chapitre 2004`.
- Le test installe un index d'essai seulement si `index.json` n'a pas 2004 (c'est le cas dans main depuis le socle).
- PowerShell : jamais de fonction nommée `Rp` ; WriteAllLines ajoute du CRLF ; UTF-8 sans BOM. Remplacer « == "2008-11" » globalement a touché un autre contrôle : cibler la chaîne complète.
- La banque de Jean-Mi n'est jamais nommée ; l'identifiant interne `banque_cachee` est permis dans `temoins.json`.