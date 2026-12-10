# Base de connaissances de dev-logique, instance A (chapitre 1994-1998)

> Lire d'abord `CLAUDE.md`, `developpeur.md` et `dev-logique.md` (sans les modifier). Ici : seulement ce qui concerne le chapitre 1994. Créée le 2026-12-09 (lot 12, branche `lot/12-a`).

## Périmètre
`godot/data/chapitres/1994/**` et `godot/tests/test_chapitre_1994.gd`. Rien d'autre. Un besoin hors de ces fichiers = « demande au moteur » dans le compte rendu.

## Sources de contenu (ordre de priorité)
docs/55 (game designer, prime sur docs/51 pour ses points) > lot_12.md §0.6 et §5.2 et consignes du coordinateur > docs/51 §1-2 > docs/50 (marché) > docs/49 (banquier) ; docs/53 (boursier), docs/54 (banquier : textes actions et or).

## Phase 1 (faite le 2026-12-09)
Chapitre, intro, foyer (N00-N14, NT1-NT9, NT4 en 1995-11 -> 12), projets, rue (NP01-NP14, NK01-NK09, NP11 texte long), temoins, titres, vitrine (4 étapes), krach, marche (60 ancrages d'indice, BNP trimestriels × 2 × 6,55957, L'Oréal 2 700 et Saint-Gobain 800 en 12/1998), evenements_vie, banque. Décisions : pas de NB4 (France Télécom = kiosque NK09 en 10/1997), pas de NB6 ni d'or, pas de bloc `rattrapage` (file d'accueil commune, lot_12 §0.6) ; NB1-NB3 restent des textes, seul NB5 (11/1998, courtage en ligne) garde une date utile.

## Phase 2 (faite le 2026-12-09, socle fusionné dans la branche)
- Contrat v2 posé : NB1 = produit `actions` (« ACTIONS INDIVIDUELLES », texte docs/54 avec Peugeot, L'Oréal, Michelin, Saint-Gobain ; `plus` de docs/55), `ordre_carnet` ... `actions`, `or`, plus de bloc `heritage`, `plan.titre` « bnp », `rearmer: true` (sinon le plan BNP ne s'ouvre pas pour Gérard après la SCPI), licenciement `indemnite_mois [1, 3]` + `{indemnite}`, `penalites.av` « 8 ans ».
- Calibrage mesuré (200 graines P-REF) : voir le compte rendu du lot. Valeurs retenues : départ de Christine livret 55 000 F (docs/51 : 40 000) et apport P2C 110 000 F (docs/51 : 130 000) pour que « sans P1C » atteigne le toit sur ≥ 60 % des graines (97 % mesuré) et « avec P1C » sur ≤ 30 % (3 %) ; paramètres des titres ajustés (`part_risquee` 0,04, `cartes_min` 3, `cartes_ecart` 1, `cc_moyen_min` 0,30, `marin_ligne_max` 0,85, `produits_surs` [livret], `bon_pere_humeur` « sereine », `ecart_min` 0,10) ; NB1 à `quand` 4 / `echeance` 6.
- Jean-Mi : 5 ★ = NP04, NP07, NP08, NP11, NP13 (NP12 et NP14 ordinaires). Raison : un seul « voisin » tous les 2 mois ; NP13 (10/1998) ne passe pas si le mois porte une panne de voiture forcée (coïncidence après un événement de marché négatif) ; un ★ en 11/1998 n'est donc pas livrable (12/1998 est une pause).
- Test : `PHASE2 := true` ; pauses et cartes sont imprimées « A CALIBRER EN PHASE 3 » (non bloquantes) ; exception de cadence : passage de chapitre suivi d'un événement de vie.

## Phase 3 (faite le 2026-12-10, accueil fusionné)
- La file d'accueil (`regles.json > accueil`) occupe les mois IMPAIRS 1 à 19 (10 présentations, P1 comprise) et, avec R-CADENCE (écart 2), aucun autre créneau n'y passe : NT1 à NT3 déplacés après le mois 20 (1996-02/05, 1997-05/09, 1997-11/12), NT4 élargi à 1995-11 -> 1996-01 (sinon la file le perdait : escargots à 0 %), N10 « Vacances 94 » n'est plus tirée.
- NB1 (actions, né en 1994-01) n'a plus de `quand` (texte seulement, la file la présente) ; NB2/NB3 (nés avant 1994) sont pris en charge par la file ; SICAV monétaire non déclarée (notification de la file) ; `ordre_carnet` termine par actions, or, etf_cac40, courtage_en_ligne.
- Mesures avant -> après : Christine pauses 20,8 -> 24,5, cartes 8,94 -> 6,65 ; Gérard 20,9 -> 19,6 et 8,73 -> 7,46. POINTS D'ARRET : Gérard < 22 (même avec 9 cartes sur 9 il plafonne à 21,1 : 1 banque + 1 Gazette + 3 marché + 1 passage + 4 projets + 2 vie), Christine cartes 6,65, titres de Christine (la SICAV est présentée au mois 11, le krach est au mois 8 : golden_boy et marin impossibles ; apprenti 34 %), apprenti de Gérard 2 %.
- Piège : après une fusion qui ajoute des classes (Objectifs...), lancer `godot --headless --path . --import` dans le worktree avant tout test isolé (sinon « Identifier not declared »).

## Pièges rencontrés
- Contrat C2 : toute date « AAAA-MM » d'un fichier de chapitre (hors marche) doit être dans [début, fin] (sauf 2099-12) ; les ancrages d'un segment ne peuvent pas précéder son début (pas de 12/1993).
- `{variation}` de la vitrine = valeur ABSOLUE en % (texte « recule de {variation} % »).
- Compter les mots avec les espaces : « : » et « ; » comptent pour un mot.
- Insécables (U+00A0) : après écriture, post-traiter par regex `(\d) (%|F|\d{3})` ; UTF-8 sans BOM. Avec PowerShell, `[IO.File]::ReadAllText` veut un chemin absolu (le répertoire courant .NET n'est pas celui de PowerShell).
- GDScript : `var x := dict["k"] / dict["j"]` ne s'infère pas : typer `var x: float`. Comparer `[8.0, 14.0] == [8, 14]` est risqué : passer par `int()`.
- Passages de rue : 1 voisin tous les 2 mois, aucun les mois de pause, `rang` passe avant les ★ ; les pauses de marché (09/1998) et la panne de voiture forcée du mois suivant (10/1998) bloquent des créneaux : vérifier la livraison des ★ par mesure (passages_vus), pas seulement les dates.
- Les fichiers du scratchpad portent des noms partagés avec d'autres agents : préfixer les sorties de test (`dla_1994_...`).
- Demandes au moteur restantes : taux nets de la SICAV monétaire 1994-1998 (monde) ; table de rachat de l'assurance-vie à 8 ans après 1990 (monde, `produits.json > av.rachat`).

## Phase 4 (2026-12-10, décisions lot_12.md §10.3)
- Cartes de Christine : le créneau NT2 était mort (fenêtre 1997-05/09 : les mois 41 à 44 sont pris par N12, P2A et l'avant-Asie). NT2 déplacé à 1998-03/05 (mois 51, libre), candidates [N14, N11, N08] : cartes 6,65 -> 7,65. Pour trouver les mois libres : lister les pauses d'une partie (kind:id par mois relatif) avec un script de diagnostic, pas deviner.
- Repères du test : Gérard 19 à 24 pauses, Christine 22 à 26, cartes 7 à 10 ; titres de Christine sans golden_boy ni marin (rien de risqué avant le mois 8), apprenti <= 35 % ; Gérard sans plancher pour apprenti ; `cc_moyen_min` 0,15 (neveu_matelas de Christine 2,5 % -> 7 %). Au niveau branche (12 graines) : marge de bruit 1 pause / 0,6 carte, règle des titres non bloquante.
- Mesures 200 graines avant -> après : Gérard 19,6 -> 20,5 pauses, 7,46 -> 8,38 cartes ; Christine 24,5 -> 25,5 pauses, 6,65 -> 7,65 cartes ; apprenti de Christine 34 -> 26 %.
- Piège d'attente : un motif de fin `TOUT EST` insensible à la casse correspond à une ligne de test (« tout est versé ») ; utiliser `-cmatch 'TOUT EST PROPRE|ÉCHEC DES TESTS'`.
