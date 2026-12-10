# Lot 13, socle : recette du testeur

## Passage 1 (2026-12-11) : branche `lot/13-socle`, commit testé fff5bd4 (sur main 3055473)

**Verdict : KO** (1 majeure de tests, 1 majeure de critère CA-S1 ; le reste est conforme).

Recette courte demandée par le coordinateur (pas de captures ni de séries : aucune interface touchée). Charge machine : un autre agent (`lot13-moteur`) a fait tourner des Godot pendant mes mesures ; c'est noté pour chaque mesure.

### 1. Périmètre

`git diff main...lot/13-socle --stat` : 37 fichiers, tous attendus : `godot/data/chapitres/1977/**` et `2004/**` (squelettes), `index.json`, `1984/chapitre.json` (bloc `passage`), `periode_p0.json`, `regles.json`, `series.json`, `donnees.gd`, `etat_partie.gd`, `marche.gd`, `tests/niveaux.txt`, `test_chapitres.gd`, `test_contrat_chapitres.gd`, `test_traversee_13.gd(.uid)`, `docs/connaissances/dev-logique.md`. Rien dans `outils/`, aucune capture, aucun secret. Aucune interface, aucun fichier ville. Observation : `niveaux.txt` annonce `test_chapitre_1977` et `test_chapitre_2004`, dont les fichiers n'existent pas encore (prévus par A' et B' ; ils ne tournent qu'avec `-Chapitre 1977|2004`).

### 2. Tests automatiques

`tests.ps1 -Recette -Delai 700` (branche, 3 339 s, un autre Godot en parallèle pendant une partie du temps) : 69 étapes, 2 360 vérifications OK, **1 KO**, 0 erreur de script, 1 échec.

- Import : propre (7,1 s) ; aucun `SCRIPT ERROR` ni `Parse Error`.
- `test_reference_1984` : 35 OK ; fichier inchangé par la branche ; sorties comparées à `main` (copie isolée) : les 35 lignes sont identiques.
- `test_traversee_13` : **20 OK, 0 KO** (32,8 s).
- `test_chapitres` (modifié par le développeur) et `test_contrat_chapitres` : verts.
- Sauvegarde du joueur : inchangée (absente) ; records du joueur : inchangés (absents).
- **KO : `test_traversee`** (test du lot 12, propriétaire dev-logique) : « chapitres() : 1984 et 1989 seulement ; chapitres(true) : 4 ; derniere_annee = 1993 », car `chapitres(true)` compte maintenant 6 chapitres (1977 et 2004 ajoutés à l'index). Le développeur a mis à jour `test_chapitres.gd` pour la même raison mais pas `test_traversee.gd` (ligne 53-54). Les 16 autres vérifications de ce fichier sont OK. Ce test passe sur `main`.

### 3. Preuve d'identité au bit des cours (indépendante)

Script de recette `godot/tests/recette/recette_empreinte_cours.gd` (md5 de chaque série, indice compris, de 01/1978 à 12/2003 = 312 cases, 12 séries) lancé sur une copie isolée de `main` (3055473) et sur la branche :

| Lancement | md5 de l'ensemble des 12 séries |
|---|---|
| `main`, P1 | fa35fa0b48de82cf27f25903aaa81692 |
| branche, 1977 et 2004 fermés, P1 | fa35fa0b48de82cf27f25903aaa81692 |
| branche, 1977 et 2004 fermés, P0 | fa35fa0b48de82cf27f25903aaa81692 |
| branche, 1977 et 2004 ouverts, P1 | fa35fa0b48de82cf27f25903aaa81692 |
| branche, 1977 et 2004 ouverts, P0 | fa35fa0b48de82cf27f25903aaa81692 |

Les empreintes de chaque série sont donc identiques partout : **cours de 1978 à 2003 inchangés au bit**, avec 1977 et 2004 ouverts. Conforme (CA-S1, point cours).

### 4. Fin de partie 12/2008 et sauvegarde

Script `godot/tests/recette/recette_parties13.gd` (parties jouées de bout en bout, journal des modales) :

- Départ 2004, graines 1 à 3 : fin « fin » en décembre 2008 (60 mois), bilan (35 clés) et titres (4) calculés, sauvegarde écrite puis relue à l'identique en 06/2008 et en fin de partie. Conforme.
- Gérard 1977, graines 1 à 3 : fin en décembre 2008 (384 mois), cinq cartes de passage (01/1984, 01/1989, 01/1994, 01/1999, 01/2004), sauvegarde relue à l'identique en 06/2007 et en fin de partie. Conforme.
- Départ 1984 avec 2004 ouvert (graines 1 et 2) : fin 12/2008, sauvegarde relue.

### 5. Départ 1977 jusqu'en 1984

- Livret A / PEL : présentations avant 1984 (D01 01/1977, D02, R_or, D03, D04, D05, D06, D08) ; en 1984-1988 seulement D07 (11/1986) et D08 (04/1988). Aucun produit présenté deux fois (D08 est une carte de rappel qui revient aussi dans une partie qui part de 1984 : 4 fois, contre 5 ici ; pas une régression). Conforme.
- Carte de passage de 01/1984 : texte « Sept ans ont passé. Les années fric commencent : la Bourse s'ouvre aux particuliers. », date « JANVIER 1984 », aucun jeton non résolu, bouton CONTINUER (texte provisoire accepté).
- **Cartes de dilemme de 1984 : non conforme** (voir A2).

### 6. Mesure du niveau branche 1989 (`-Niveau branche -Chapitre 1989 -Delai 700`)

Mesuré quatre fois, en alternance, sur une copie isolée de `main` et sur la branche (même machine, un autre agent faisant parfois tourner un Godot : noté « charge » ci-dessous) :

| Ordre | Source | Durée | Charge extérieure | Vérifications |
|---|---|---|---|---|
| 1 | main | 387 s | oui (au début) | 1 721 |
| 2 | branche | 413 s | oui (à la fin) | 1 729 |
| 3 | main | 383 s | oui (au début) | 1 721 |
| 4 | branche | 387 s | non | 1 729 |

Conclusion : **pas de régression propre au lot** (387 s contre 383-387 s sur `main` à charge comparable ; les 462 s du développeur viennent de la charge machine). En revanche, la cible de 300 s de CA-S1 n'est atteinte ni sur `main` ni sur la branche (≈ 385 s sur cette machine) : c'est un écart de cible, pas de code. Les étapes les plus longues sont les mêmes des deux côtés (test_jetons_foyer 49-60 s, test_interface 48 s).

### Anomalies

**A1 (majeure, propriétaire : dev-logique)** : `godot/tests/test_traversee.gd` ligne 53-54 attend `chapitres(true).size() == 4` ; il y en a 6. Suite non verte. Attendu : test mis à jour comme `test_chapitres.gd` (6 chapitres, 1977 et 2004 fermés). Constaté : 1 KO sur 16 OK. Étapes : `tests.ps1 -Filtre test_traversee`.

**A2 (majeure, propriétaire : dev-logique, données du squelette et test)** : CA-S1 exige que « les cartes de 1984 [soient] présentes » pour un départ 1977. Le squelette `data/chapitres/1977/foyer.json` reprend les mêmes 16 cartes (C00 à C15) que `1984/foyer.json` ; une partie qui part de 1977 les consomme toutes en 1977-1983 (7 à 9 cartes) et ne voit **aucune carte de dilemme en 1984-1988** (constaté sur les graines 1, 2 et 3 ; un départ 1984 en voit 9 sur la même période). Le test `test_traversee_13` ne le détecte pas : il compare seulement le nombre de cartes jouées au mois 01/1984 à celui de la fin de partie, ce qui compte les cartes de 1989 et suivantes. Attendu : au moins quelques cartes du chapitre 1984 jouées entre 01/1984 et 12/1988 (ids distincts pour 1977, ou dédoublonnage par chapitre), et un test qui borne la fenêtre 1984-1988. Remarque : le problème devrait disparaître quand A' remplacera le squelette par de vraies cartes 1977 ; le chef de projet peut décider de le traiter alors, mais le critère n'est pas démontré en l'état.

### Mineures

- M1 : la carte de passage de 01/2004 dit « L'euro arrive, internet aussi : cinq ans de plus, et un nouveau siècle. » alors que l'euro date de 2002 : texte provisoire du squelette à reprendre par B'.
- M2 : cible de 300 s du niveau branche 1989 non tenable avec les étapes actuelles (≈ 385 s sur `main` comme sur la branche) ; à réviser dans le plan.
- M3 : `niveaux.txt` référence `test_chapitre_1977` et `test_chapitre_2004`, absents (A' et B').

### Critères d'acceptation CA-S1

- [x] `test_reference_1984` identique (35 OK, sorties identiques à `main`).
- [ ] `-Niveau branche -Chapitre 1989` vert ≤ 300 s : vert (43 étapes, 0 KO), mais 387 s ; identique à `main` (voir M2).
- [x] Traversée 1977 → 2008 sans erreur de script (20 OK ; parties de bout en bout rejouées).
- [x] Cours 1984-2003 identiques au bit (empreintes md5 identiques à `main`).
- [ ] Départ 1977 : produits vus sautés (oui) et cartes de 1984 présentes (non : A2).

### Non vérifié

Aucune capture (rien d'interface dans ce socle) ; rendu de l'écran de départ et du passage non regardés ; ressenti de la période 1977-1983 (squelette).

### Mesures de recette et fichiers ajoutés

- `godot/tests/recette/recette_empreinte_cours.gd` : empreintes md5 des cours (main ou branche ; variables `TESTEUR_OUVRIR`, `TESTEUR_P1SEUL`).
- `godot/tests/recette/recette_parties13.gd` : parties jouées de bout en bout et journal des présentations, cartes et passages (variables `TESTEUR_CHAPS`, `TESTEUR_GRAINES`, `TESTEUR_ACTIF`).
- Durées : suite `-Recette` 3 339 s ; mesures du niveau branche 4 × ≈ 390 s ; scripts de recette ≈ 6 s chacun.
