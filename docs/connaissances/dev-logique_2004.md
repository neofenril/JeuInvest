# Base de connaissances dev-logique B' : chapitre 2004-2008 (lot 13)

## Faits vérifiés
- Données dans `godot/data/chapitres/2004/` (12 fichiers, aucun catalogue) ; test `godot/tests/test_chapitre_2004.gd` (31 vérifications données/gabarits/marché au vert en phase 1).
- `titres.json` doit garder le bloc `objectif` (atteint / non_atteint) : `Bilan` le lit (`Titres.donnees()["objectif"]`) ; l'oublier donne des SCRIPT ERROR dans les parties.
- Série de marché : la case k d'une série = `Dates.lire(mois) - mk.ab_debut + 1` (ab0 = ab_debut - 1) ; sans le +1 les valeurs sont décalées d'un mois.
- Mesures : indice 12/2003 3557,9 ; 12/2007 5614,1 ; 12/2008 3218,0 (-42,7 %) ; `banque_cachee` 113,77 (12/2006) -> 67,39 -> 31,23 (12/2008). Variations : -1,5 % (08/2007), -13,3 % (01/2008), -10,0 % (09/2008, texte du doc dit -10,1 : à vérifier par le moteur), vitrine 10/2008 6104 / 4032 / 3487.
- Phase 1, 12 graines : Gérard 17,1 pauses (cible 18-23), 8,9 cartes ; Christine 21,5 pauses (22-27), 5,75 cartes (cible 6,5-10) ; apport P2C 8 % sans P1C (repère 60 %) : calibrage de la phase 2 (depart_F, UT3/UT4).

## Pièges
- Le contrat refuse `a_charge` et `sans_suite` tant que le moteur ne les autorise pas ; le moteur lit encore `mois_un_an_apres` sans garde (`etat_partie.gd` mois_gazette) : le test installe une copie de `krach.json` avec « un an après » factice dans `user://essai_2004` (rien dans `res://`).
- `index.json` ne contient pas 2004 : le test installe un index d'essai dans `user://essai_2004` ; l'édition de `index.json` appartient au socle.
- PowerShell : jamais de fonction nommée `Rp` ; WriteAllLines ajoute du CRLF ; écrire en UTF-8 sans BOM.
- La banque de Jean-Mi n'est jamais nommée ; l'identifiant interne `banque_cachee` est permis dans `temoins.json`.

## Demandes au moteur (voir compte rendu)
`a_charge` (M9), `sans_suite` + `mois_un_an_apres` facultatif (M5), `series.json` or_mensuel et recessions 2008, `regles.json` impôts/frais 2005-2008, entrée `2004` dans index.json, miroir R-MIROIR des témoins, kiosque « sobre » UK01.