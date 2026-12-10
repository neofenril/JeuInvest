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

## Phase 2 (2026-12-09, après fusion du socle)
- Clés v2 posées : anquier.relais (Mme Morel 2002-03), journal.prix_dates, itrine > sobre (11/09), evenements_vie : gel_35h (periode 1999-2002), licenciement.indemnite_mois [1, 3] + {indemnite}, donation sans comparaison_succession, 	emoins > jeanmi > rearmer et plan.titre = france_telecom, penalites.av à 8 ans.
- France Télécom : série cachée dans marche.json (devise F, cache, beta 1,5, volSpe 0,35, ecartDiv -1,0, divNul [2003]). Un ancrage ne peut PAS précéder le début du segment (C3) : le point 12/1998 est omis, la série commence en 12/1999 (754 F).
- Calibrages mesurés : Livret de départ 60 000 → 75 000 F (Tata atteint le plafond de 100 357 F avant la fin : R-MIROIR de 0,46 à 0,06 point ; sous 70 000 F l'écart dépasse 0,25) ; apport du projet logement 22 000 → 30 000 € (196 787 F) : atteint dans 93 % des parties sans le Scénic, 10 % avec (cibles ≥ 60 / ≤ 30). Recaler le Livret de départ oblige à refaire la mesure du projet.
- Un fichier hors de ma propriété (1994/marche.json) ne se touche pas, même temporairement : la modification a été refusée.
- Le type gel_35h n'est pas dans EXTRAS_V2 de 	est_contrat_chapitres (clé d'identifiant refusée en C1) : demande au socle.
- Profil de test P-REF : ses dates de Bourse sont celles de 1984 ; pour 1999 le test les remplace (actions génériques, tracker). Tant que l'accueil n'a pas présenté ctions à Christine, elle n'achète rien : ecureuil ~ 54 %.

## Phase 3 (2026-12-10, après fusion de l'accueil)
- La file d'accueil (regles.json > accueil, fenêtre 20) occupe les mois impairs 1 à 19 d'une partie de Christine (9 produits, P1 au mois 3) : tout événement de banque ou de carte entre les mois 1 et 19 la décale. La donation des parents est passée de 2000-04 à 2000-10 pour que le dernier produit tombe au mois 19 (test_accueil, CA-AC1).
- Les cartes AT1 à AT4 (mois 4 à 18) n'ont plus de place pour Christine : leurs fenêtres s'allongent jusqu'en 2001 (la carte attend dans la file jusqu'à un mois libre). Résultat : 7,9 cartes au lieu de 5. AT6 et AT7 aussi allongées.
- Titres : ecart_min -0,01, cc_moyen_min 0,22, on_pere_humeur « calme » (toute valeur autre que « pas_fachee » exige une humeur calme). « marin » est inatteignable pour Christine : il exige d'avoir battu Tata en détenant des actions au krach de 2002-09, or le CAC de 12/2003 est sous celui de 12/1998.
- Un test lancé par 	ests.ps1 peut sembler bloqué plusieurs dizaines de minutes quand la machine est chargée (test_traversee, test_rue) : vérifier le CPU du processus avant de le tuer.

## Phase 4 (10/12)
- bon_pere de Gérard 1999 : ecart_min -0,01 -> 0,01 (mesure 200 graines : 28 % -> 23 % ; -0,005 donnait 26 %, 0,02 donne aussi 23 %). Prix : bon_pere de Christine 5 % -> 1 % (écart signalé, structurel : peu de projets + écart positif exigés).
- marin : « pourquoi » du chef de projet (lot_12 §10.3) ; limite de 15 mots du test portée à 30 pour marin. Le contrat C1 REFUSE la clé marin_ecart_min (champ inconnu) : à ajouter par l'intégrateur avec titres.gd et le contrat, puis à mesurer (marin de Christine = 0 %, structurel).
- Donation 2000-10 : note _date_donation dans banque.json (file d'accueil : mois impairs 1 à 19).
- Repères de test : Gérard 19-24 pauses (mesuré 20,1), Christine 22-26 (25,6) ; apprenti de Christine <= 30 % vérifié (29 %, niveau complet seulement). Aucun contenu de pause ajouté.
- Durée de test_chapitre_1999 au niveau complet : ~6 min ; -Niveau branche : 30 s.
