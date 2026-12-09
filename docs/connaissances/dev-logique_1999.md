# Base de connaissances dev-logique, équipe B (chapitre 1999-2003, lot 12)

> Complète `dev-logique.md` et `developpeur.md` (à lire d'abord). Branche `lot/12-b`. Concise.

## Faits vérifiés (phase 1, 2026-12-09)
- Fichiers du chapitre : `godot/data/chapitres/1999/` (11 du contrat + `catalogue.json` + `marche.json`), `ouvert: false` jusqu'à 12-F. Test : `godot/tests/test_chapitre_1999.gd` (ouvre 1994 et 1999 par `Donnees.ouvrir_pour_test`).
- Un événement positif sans pause ne passe pas par `vitrine.json` (un pas sans pause = notification rouge `-silencieux`) : utiliser `marche.json > contexte` (notification « info »). `{variation}` est absolu, le verbe porte le signe.
- Prix stockés en francs (euros × 6,55957) pour que les montants 2002-2003 s'affichent ronds en euros (1 100 €, 750 €, 3 000 €, 22 000 €).
- Un fonds (ETF) = produit `sicav` avec `entree`, `gestion`, `courtage`, `pea` dans `catalogue.json` ; dans `marche.json` seuls `type, nom, court, dispo, vl0, devise` sont permis (la gestion vient du catalogue). `nom`/`court` datés : liste de paires `[date, texte]`, la date de 2005 sort de la tranche (règle C2 du contrat) tant que le socle ne l'autorise pas.
- Le fonds suit l'indice, moins 0,25 %/an, plus les dividendes réinvestis (+9 % sur 35 mois) : ne pas tester « indice × frais » à 1 % près.
- Espaces insécables (U+00A0) : à écrire avec `[IO.File]::WriteAllText` en UTF-8 sans BOM ; l'outil Edit les remplace par des espaces normales.
- Pièges PowerShell : jamais de fonction nommée `R` ; `Replace` échoue en silence si le texte diffère ; `tests.ps1` sans `-Filtre` lance toute la suite (4 min).
- Mesures phase 1 (Christine 1999, 200 graines passives) : 19,7 pauses (cible 25-27, les présentations de l'accueil et AB1/AB6 manquent encore), 8,98 cartes, R-MIROIR 0,46 point face à Tata (cible 0,25). Marché : indice 6 625 (08/2000), 4 079 (09/2001), 2 777 (09/2002), creux 2 618 (03/2003), 3 135 (09/2003).

## Décisions
- Vitrine = bulle internet (§5.3) ; 11 septembre en notification sans pause, rien dans la rue en 2001-09/10 ; docs/55 prime sur docs/51 (texte « un an après » citant le creux de mars 2003).
- Plus de bloc `rattrapage` ni de présentation de l'or : la file d'accueil du monde (lot 12 §0.6) s'en charge ; AB1 à AB4 restent comme textes, seul AB5 (tracker, 2001) garde un `quand` utile.
- Clés du contrat v2 (relais de Mme Morel, `prix_dates`, `sobre`, `plan.titre`, `cache`, `gel_35h`, `indemnite_mois`) laissées hors des fichiers en phase 1 : le contrat v1 les refuse.

## Erreurs à ne pas refaire
- Un fragment `marche.json` d'un chapitre ouvert est fusionné dans le marché de tous les chapitres : un produit à `dispo` après 1993 fait échouer `test_traversee._periode_sans_segments` (index hors tableau) et le compte « 17 produits » de `test_catalogue`. Ces deux tests ne sont pas à moi : demande au moteur.
- Un créneau fixe en 2000-06 (AT4) empêche `test_traversee` de sauvegarder « en 06/2000 sans modale » : le test doit prendre le premier mois sans modale à partir de 06/2000.
- Raccord C3 : le squelette de 1994 laisse L'Oréal à 1 018 F et Saint-Gobain à 1 208 F en 12/1998 ; les ancrages de 1999 (4 300 F, 940 F en 12/1999) supposent L'Oréal ≈ 2 700 F et Saint-Gobain ≈ 800 F en 12/1998 (docs/50 §4.3). Cette ancre appartient au chapitre 1994 (équipe A) ; tant qu'elle manque, C3 échoue et le titre fait +320 % en 1999 sur la branche B seule.
