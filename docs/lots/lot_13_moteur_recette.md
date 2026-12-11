# Lot 13, moteur : recette courte du testeur

## Passage 1 (2026-12-11) : branche `lot/13-moteur`, commit testé 5537d6c (socle fff5bd4 + 3 commits du moteur)

**Verdict : OK** (A2 du socle laissé à A', non compté ; aucune anomalie bloquante ni majeure).

### 1. Tests automatiques
`tests.ps1 -Recette -Delai 700` : 70 étapes, **2 429 vérifications OK, 0 KO, 0 erreur de script, 0 échec**, 2 998,5 s (aucun autre Godot actif). `test_traversee` 17 OK (A1 du socle corrigé), `test_traversee_13` 20 OK, `test_moteur_13` 47 OK, `test_reference_1984` 35 OK. Sauvegarde et records du joueur inchangés (absents).

### 2. Identité des cours (scripts `recette_empreinte_cours.gd`)
Empreinte md5 des 12 séries, 1978-2003, sur les 4 cas (P1 et P0, chapitres 1977 et 2004 fermés puis ouverts) : `fc3cd934b66d675890965b3099b0413f`, identique dans les 4 cas, mais **différente de la référence `fa35fa0b...` de main**. Cause : une seule série diffère, **`or`** (`periode_p1.json` : `dispo` passé de 1984-01 à 1977-01 et `or_mensuel` prolongé) : l'or est maintenant coté en 1978-1983 au lieu d'être vide. Changement voulu (or_mensuel 1977-83). Sur 1984-2003 (240 cases), les 12 séries, or compris, sont **identiques au bit à main** : md5 `9653c78cb0f4afd7554868c049d35369` des deux côtés. L'indice et les 10 autres séries sont identiques sur 1978-2003. `test_reference_1984` : 35 lignes identiques à main. Conforme. À retenir : la nouvelle empreinte de référence 1978-2003 est `fc3cd934...`.

### 3. Salaires
- Départ 1984 : salaire initial 1 034,57 et salaires de chaque janvier 1984-1989 (1 034,57 ; 1 146,91 ; 1 193,88 ; 1 242,77 ; 1 293,66 ; 1 346,64) **identiques à main** (graines 1 et 2).
- Rampe : le moteur est correct. Avec `rampe_salaire {depart 0,55 ; fin 1984-01}` injecté, Gérard 1977 démarre à 297,46 (0,55 x 540,83), puis 367,45 ; 448,94 ; 543,59 ; 644,04 ; 758,22 ; 887,78 et arrive à **1 034,57 en 01/1984 = la table**, puis suit la table. **Mais aucune donnée de chapitre ne porte `rampe_salaire`** (le squelette `1977/chapitre.json` ne la déclare pas) : sans injection, la partie 1977 démarre à 540,83 (coef 1,0000) sans rampe. Attendu d'A' (mineure, à ne pas oublier).

### 4. Parties jouées
Départs 1977, 1984 et 1994, graines 1 à 3 (`recette_moteur13.gd`) : toutes vont en décembre 2008, 0 erreur de script, aucun jeton `{...}` non résolu ni « squelette » ni « null » dans l'historique (le seul `{mise}` des `krach.json` est un jeton d'affichage rempli au rendu, présent aussi dans main). Parties 1984 et 1994 : OK.

### 5. Périmètre
28 fichiers : données de chapitres, `periode_p1`, `produits`, `regles`, `series`, logique (`banquier`, `bilan`, `etat_partie`, `gabarits`, `marche`, `produits`, `quartier`, `titres`), tests et `docs/connaissances/dev-logique.md`. Rien dans `outils/`, aucune capture, aucun secret. Un processus Godot `_dbg.gd` (non lancé par moi) tournait pendant la recette : le développeur doit vérifier qu'il n'est pas resté orphelin.

### Mineures
- M1 : la rampe n'est portée par aucune donnée (A').
- M2 : titre.qui (`{prenom}, {age} ans, et {proche}`) non vérifié à l'écran (interface hors périmètre).

### Non vérifié
Rendu et captures (non demandés) ; valeurs historiques des nouvelles données (docs/56 à 59) non recontrôlées.