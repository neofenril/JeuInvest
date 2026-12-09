# Feuille de route v4 : après la 0.7, des chapitres en parallèle

> Chef de projet, 2026-12-09. **Remplace** `feuille_de_route_v3.md` pour l'ordre et le découpage (v3 reste la référence pour le catalogue des produits du monde §3 et le re-gel conscient de 1984 §4).
> Sources qui priment : `docs/10_retours_joueur.md` (07/12 et 08/12), `reprise.md`, `decisions_extension_annees.md`.
> Durées en **développeur-jours** (dev-j, ± 30 %), hors contenus d'experts. Consommation en **lancements d'agents** (§8).

## 0. En bref

| Étape | Contenu | Équipes | Sortie |
|---|---|---|---|
| **0. Experts** (dès maintenant) | docs/48 objectif (en cours), docs/49 banquier, docs/50 boursier ; puis docs/51 game designer, docs/52 UX | — | contenus |
| **Lot 11 « socle des équipes »** | carrière sans choix + événements de revenu subis ; contrat de chapitre figé ; `user://` isolé par worktree ; `tests.ps1 -Niveau / -Chapitre` ; jeu d'essai minimal ; squelettes 1994 et 1999 ; marché et catalogue par chapitre ; moteur des canaux de frais et des fonds (ETF) ; tickets de la recette 10d | 1 équipe, 3 branches (2 actives à la fois) | aucun export |
| **Lot 12 « vague 1 »** | **A** : chapitre 1994-1998 · **B** : chapitre 1999-2003 · **C** : objectif et curseur (moteur puis interface), canaux et ETF à l'écran, décor 1994-2003 | 3 équipes | — |
| **Intégration 12-F** | fusion A + B + C, recette complète, série de captures, parcours 1984 → 2003 | 1 | **export 0.8** « vingt ans » |
| Lot 13 « vague 2 » (à détailler après 12-F) | **A'** : 1977-1983 (7 ans) · **B'** : 2004-2008 · **C'** : vie complète (docs/45, re-gel de 1984) | 3 équipes | export 0.9 |
| Ensuite | un chapitre par équipe et par vague (2009-2013, 2014-2018, 2019-2023, 2024-2026) ; en équipe C : création de partie et profils (célibataire), mort du personnage, étoiles, sauvegarde manuelle, tabac si le joueur confirme | 2 + 1 | une version par vague |

Ordre strict : lot 11 → (12-A ∥ 12-B ∥ 12-C) → 12-F → export 0.8.

## 1. Décisions du joueur intégrées (07/12 et 08/12)

1. **Carrière sans aucun choix** : les cartes K4 et K5 disparaissent, ainsi que tout ce qui n'existait que pour elles (statut « prenant », compteur d'années tendues, cause « carriere », rang de cadence 0,9). On garde des **événements subis** : licenciement avec une période sans emploi, chômage partiel, baisse des salaires dans l'entreprise, augmentation, prime (lot 11, tâche J2).
2. **Humeur du couple « basique de chez basique »** : aucun mécanisme ne remplace le lien carrière → humeur. La séparation future (docs/45 §2 bis) perd son couplage avec la carrière : à signaler au game designer (docs/51), rien à coder.
3. **Objectif choisi au début + curseur qui ne suit que l'objectif** ; record face à Tata Livret et titres **inchangés**. Conception : game designer, docs/48 (en cours, non pré-emptée ici). Implémentation : équipe C de la vague 1 (§4.3).
4. **Aller plus vite sur les périodes** : équipes parallèles fusionnées à la fin ; tests **ciblés** sur les branches, **complets** à la fusion, série de captures **avant l'export seulement**.
5. **Coût** : travail continu sur une fenêtre de 5 h sans atteindre la limite → **2 développeurs actifs en même temps** la plupart du temps, 3 au plus et brièvement ; un seul chef de projet (moi), un seul testeur (passages successifs) ; pas de recette redondante (§5).

## 2. Principes de la parallélisation

1. **Une équipe = une branche + un worktree + une instance d'agent** (et sa base de connaissances temporaire `docs/connaissances/<agent>_<chapitre>.md` : deux instances n'écrivent jamais la même base). Pas de chef de projet ni de testeur par équipe : les plans sont écrits d'avance, le testeur passe d'une branche à l'autre.
2. **Une équipe de chapitre ne touche que des données et son test** : `data/chapitres/<id>/**`, `tests/test_chapitre_<id>.gd`. Jamais de code, jamais de fichier du monde (`data/*.json`), jamais `index.json`. Un besoin hors de ce périmètre = une **demande** écrite dans son compte rendu (« demandes au moteur »), que j'arbitre : faite par l'équipe C pendant la vague si elle bloque, sinon à l'intégration.
3. **Tout ce qui est commun passe avant** (lot 11) : contrat de données figé, squelettes de chapitres jouables, marché et catalogue par chapitre, mécanismes que les chapitres demandent (canaux, fonds/ETF, revenus subis). Leçon du lot 10 (10a bis) : un contenu révèle les trous du moteur ; d'où un **chapitre squelette jouable de bout en bout** dès le lot 11 et un test de traversée.
4. **Aucune ligne partagée entre deux équipes** : l'interrupteur `ouvert` d'un chapitre quitte `index.json` pour `chapitre.json` du chapitre ; les entrées 1994 et 1999 de l'index sont écrites au lot 11 ; les produits nés dans un chapitre vont dans son `catalogue.json` ; son segment de marché dans son `marche.json` ; ses profils dans son `profils.json`.
5. **Continuité testable sur chaque branche** : la branche B (1999) traverse le **squelette** de 1994 (ouvert pour les tests seulement) ; la vraie continuité 1994 → 1999 est vérifiée à l'intégration.
6. **`test_reference_1984` ne bouge pas** dans tout le lot 11 et la vague 1 (CA bloquant de chaque branche). Le re-gel conscient de 1984 (vie aléatoire, SCPI dès 1984) est reporté à la vague 2, équipe C'.

## 3. Lot 11 « socle des équipes » (équipe unique) → `lot_11.md`

| Branche (worktree) | Agent | Contenu | dev-j |
|---|---|---|---|
| `lot/11-socle` (`JeuClaude_lots\lot11-socle`) | dev-logique | `user://` isolé, `tests.ps1 -Niveau -Chapitre`, jeu d'essai minimal, contrat + `test_contrat_chapitres`, marché / catalogue / profils par chapitre, `ouvert` dans `chapitre.json`, squelettes 1994 et 1999, test de traversée | ≈ 5,5 |
| `lot/11-jeu` (`lot11-jeu`) | dev-logique (2e instance, base `dev-logique_11jeu.md`) | retrait K4/K5, événements de revenu subis, moteur des canaux de frais, fonds paramétrables et ETF, noms datés, tickets logiques de la recette 10d, recalibrage 1989 | ≈ 7 |
| `lot/11-interface` (`lot11-interface`) | dev-interface | tickets d'affichage de la recette 10d, retrait de l'affichage carrière, étape de capture « parcours de chapitre », écran de départ à 4 chapitres, étape `hud` réparée | ≈ 4 |

Ordre : socle ∥ jeu (fichiers disjoints) ; interface dès qu'un des deux rend sa branche (ou en même temps si la fenêtre le permet). Recettes : **une recette groupée logique** (socle + jeu fusionnées) + **une recette courte interface** ; puis fusion dans `main` et suite complète relancée par le coordinateur. Pas de série de captures, pas d'export.

## 4. Lot 12 « vague 1 » (3 équipes)

Le plan détaillé `lot_12.md` sera écrit à la fusion du lot 11 (contrat figé) et après docs/48 à docs/52. Ce qui est déjà fixé :

### 4.1 Équipe A : chapitre 1994-1998 « … » (nom : game designer)

- Branche `lot/12-chapitre1994`, worktree `JeuClaude_lots\lot12-1994`, agent **dev-logique** (instance A, base `dev-logique_1994.md`).
- Fichiers : `data/chapitres/1994/**` (le squelette du lot 11 est remplacé), `tests/test_chapitre_1994.gd` (neuf). Rien d'autre.
- Périmètre : profil de départ de 1994 (un seul) et continuité de Gérard (41-46 ans) et de Christine ; présentations (dont le **courtage en ligne** à la date du banquier, 1996-1998, et la privatisation de France Télécom 10/1997 en offre datée) ; cartes, créneaux, projets (dont l'option « toit » de l'objectif), Jean-Mi, titres d'époque, vitrine (1997-1998 selon le boursier), événements de revenu subis du chapitre, intro, carte de passage, moments ; segment de marché 1994-1998 (`marche.json`) ; calibrage (P-REF : pauses, cartes, titres ≥ 3 % et ≤ 25 %, projets).
- Tests sur branche : `tests.ps1 -Niveau branche -Chapitre 1994` ; parcours Gérard 1984 → 1998 et départ 1994 sur 200 graines.
- dev-j ≈ 7.

### 4.2 Équipe B : chapitre 1999-2003 « … »

- Branche `lot/12-chapitre1999`, worktree `lot12-1999`, agent **dev-logique** (instance B, base `dev-logique_1999.md`).
- Fichiers : `data/chapitres/1999/**`, `tests/test_chapitre_1999.gd`.
- Périmètre : profil de départ de 1999 et continuité (traversée du squelette de 1994 sur la branche) ; euro (Bourse en euros dès 01/1999 : message daté ; pièces et billets en 01/2002 : l'affichage bascule déjà seul, `Format.devise`) ; **ETF** (01/2001) et courtage en ligne (rattrapage si 1994-1998 ne l'a pas présenté) ; bulle et krach 2000-2003 (vitrine) ; noms datés (Elf → TotalFinaElf → Total, BNP → BNP Paribas) ; reste comme A.
- Tests sur branche : `-Niveau branche -Chapitre 1999` ; départ 1999 sur 200 graines ; Gérard 1984 → 2003 à travers le squelette 1994 (sans calibrage de 1994).
- dev-j ≈ 8.

### 4.3 Équipe C : commun (objectif, écrans, décor)

| Branche (worktree) | Agent | Contenu | dev-j |
|---|---|---|---|
| `lot/12-commun-logique` (`lot12-commun-l`) | dev-logique (base principale) | moteur de l'objectif et du curseur (docs/48 : `objectifs.gd`, `data/objectifs.json`, sauvegarde, bilan, messages), étiquette « toit » des projets de 1984 et 1989 ; demandes au moteur des équipes A et B si bloquantes | ≈ 4 |
| `lot/12-commun-interface` (`lot12-commun-i`) | dev-interface | écran de choix de l'objectif, curseur permanent, messages, objectif sur la carte de passage et le bilan (docs/48 §4, docs/52) ; choix du canal dans le formulaire d'ordre ; fiche ETF ; noms datés à l'écran | ≈ 6 |
| `lot/12-ville` (`lot12-ville`) | dev-ville | décor 1994-2003 (thème neuf, docs/52), personnages des profils 1994 et 1999, vieillissement de Gérard et des enfants si docs/51 le demande ; ligne du thème dans `index.json` | ≈ 6 |

Ordre dans C : commun-logique d'abord (l'interface lit son contrat, figé dans `lot_12.md`) ; commun-interface ensuite (branche créée depuis `lot/12-commun-logique`, empilée) ; ville quand une autre équipe est en recette (pour rester à 2 actifs).

### 4.4 Simultanéité (2 actifs, 3 au plus)

| Créneau | Actifs |
|---|---|
| 1 | A ∥ B |
| 2 | A (corrections ou calibrage) ∥ C-logique ; B en recette |
| 3 | B (corrections) ∥ C-interface ; A en recette |
| 4 | C-ville ∥ C-interface (suite) ; recette groupée C |
| 5 | intégration 12-F (coordinateur + testeur, corrections ponctuelles) |

## 5. Niveaux de test (règle pour toute la suite)

| Moment | Qui | Quoi | Durée visée |
|---|---|---|---|
| Pendant le développement | développeur | `tests.ps1 -Niveau branche [-Chapitre <id>]` : import, tests rapides, test du chapitre, `test_contrat_chapitres`, `test_reference_1984`, erreurs de script | ≤ 5 min |
| Fin de branche | **testeur, recette courte** | CA du plan + `-Niveau branche -Chapitre <id>` + étape de capture « parcours de chapitre » au **PC 1920 × 1080 seulement** (relecture des textes : débordement, jeton, genre) | 1 passage, ≤ 1 h |
| Fusion de lot ou intégration de vague | coordinateur puis **testeur, recette complète** | `tests.ps1 -Recette -Delai 700` (seul Godot actif), parties jouées bout à bout avec lecture des erreurs (Gérard 1984 → fin, chaque départ), « parcours de chapitre » des chapitres neufs aux 3 formats | 1 passage |
| Avant un export | testeur | + série complète (`capture_interface.ps1 -Serie`, `capture_ville.ps1 -Serie`), exe et APK | une fois par export |

- **Pas de recette** sur un commit intermédiaire ; un **re-passage** après KO ne rejoue que les points KO et `-Niveau branche`.
- **Recettes groupées** quand deux branches d'une même équipe se suivent (socle + jeu au lot 11 ; commun-logique + interface + ville en vague 1) : une seule recette sur leur fusion.
- Un KO se limite à : test rouge, erreur de script, chiffre faux, contrat ou sauvegarde cassés, pédagogie fausse, information cachée ou illisible, hors périmètre. Le reste va dans la liste de peaufinage (pas de re-passage pour lui).
- `tests.ps1 -Recette` complet : **jamais deux en même temps** sur la machine (charge du processeur, délais) ; les `-Niveau branche` peuvent tourner en parallèle grâce au `user://` isolé (lot 11).

## 6. Fusion de la vague 1 (12-F)

1. Chaque branche a son OK (recette courte) et est poussée ; je valide.
2. Le coordinateur crée `lot/12-integration` depuis `main`, y fusionne (`--no-ff`) A, puis B, puis C (conflits attendus : aucun, par construction ; s'il y en a un, il revient à son propriétaire).
3. Le squelette de 1994 n'existe plus (remplacé par A) : B relance son parcours 1984 → 2003 sur la vraie suite. Corrections d'intégration : par le propriétaire du fichier, sur `lot/12-integration`.
4. Recette complète + série de captures + exe + APK (le testeur, une seule fois), puis fusion dans `main`, push, **export 0.8**.

## 7. Commandes aux experts (d)

### 7.1 À commander tout de suite, en parallèle (indépendant du contrat)

| Doc | Expert | Contenu | Bloque |
|---|---|---|---|
| docs/48 | game designer | objectif et curseur (**en cours**) | 12-C |
| **docs/49** | banquier | **(1) carrière subie chiffrée** par époque 1984-2003 : licenciement (durée sans emploi, indemnités ASSEDIC / allocation unique dégressive 1992-2001, PARE 2001), chômage partiel, gel ou baisse des salaires, augmentation, prime (fourchettes en mois de salaire, certitude) ; **(2) deux canaux de frais** : date à laquelle un particulier peut passer ses ordres en ligne (1996 ? 1998 ?), courtage réseau / en ligne 1994-2008 (taux, minimum), droits de garde à ignorer ou non ; **(3) fonds et ETF** : frais d'entrée et de gestion d'une SICAV et d'un ETF CAC 40 (01/2001), éligibilité PEA ; **(4) monde 1994-2003** : vérification de `regles.json` (impôts 1998, CSG/CRDS), `series.json` (Livret A, plafonds), `salaires.json` 1994-2003 ; produits nés en 1994-2003 avec leur date (catalogue : France Télécom 1997, ETF, LDD/CODEVI, PERP 2003 en notion…) ; offre France Télécom (prix, décote, actions gratuites) ; pédagogie de l'euro (1999 / 2002) | J2 et J3 du lot 11 (valeurs C acceptées en attendant), puis A et B |
| **docs/50** | boursier | marché 1994-2003 : clôtures mensuelles du CAC (A), cours des titres du jeu (Elf → TotalFinaElf → Total, L'Oréal, Peugeot, Saint-Gobain, BNP → BNP Paribas, France Télécom dès 1997, une valeur « internet » si le game designer en veut une), dividendes, événements de marché datés (1994 krach obligataire, 1997 Asie, 1998 Russie / LTCM, 2000 bulle, 09/2001, 2002-2003), **une vitrine par chapitre** (candidates), années de récession 1977-2008 (probabilité du chômage partiel) ; confirmation des valeurs C 1990-1991 (reprise.md) | A et B (le squelette du lot 11 tourne sans) |

### 7.2 À commander après docs/48 à docs/50 (et dès que `lot_11.md` §4, le contrat, est commité)

| Doc | Expert | Contenu | Bloque |
|---|---|---|---|
| **docs/51** | game designer | chapitres 1994-1998 et 1999-2003 **au format du contrat** : profil de départ de chacun (un seul), continuité de Gérard et de Christine, cartes (≈ 15 par chapitre) et créneaux, projets dont l'option « toit » de l'objectif, Jean-Mi, titres d'époque, vitrine, intro, passage, moments ; événements de revenu subis (valide ou corrige les valeurs C du lot 11) ; séparation sans couplage carrière (note) ; avis sur les cartes de formation C07 / H17 si le joueur les garde | A et B |
| **docs/52** | UX | écran de choix d'objectif et curseur permanent (PC, 1440 × 648, 1280 × 720), messages de zone ; choix du canal dans le formulaire d'ordre ; écran de départ à 4 chapitres ; transition franc → euro à l'écran ; **brief du décor 1994-2003** pour dev-ville (façades, voitures, enseignes, objets, signes datés) | 12-C interface et ville |

Pas de mission pour le client (aucun arbitrage de périmètre nouveau).

### 7.3 Pendant la vague 1, pour la vague 2

Banquier et boursier : 1977-1983 (loi Monory, LEP 1982, CODEVI 1983, nationalisations 1982, inflation, marché de 1977 rétropolé) et 2004-2008 (LDD 2007, impôt de bourse 2008, subprimes). Game designer : profil de départ de 1977 et **sa continuité vers 1984-1988** (le chapitre 1984 est écrit pour Gérard en couple ; un célibataire exige R-SEUL), vie complète (docs/45 mise à jour sans carrière).

## 8. Estimations (e)

### 8.1 Durée

| Étape | dev-j | Chemin critique (calendrier, 2 actifs) |
|---|---|---|
| Lot 11 | ≈ 16,5 (5,5 + 7 + 4) | ≈ 7-8 dev-j + 2 recettes |
| Vague 1 (A, B, C) | ≈ 31 (7 + 8 + 4 + 6 + 6) | ≈ 14-16 dev-j + 4 recettes |
| Intégration 12-F | ≈ 3 | ≈ 3 dev-j + 1 recette complète + export |
| **Total jusqu'à la 0.8** | **≈ 50** | |

Repère : le lot 10 (un chapitre + moteur) a coûté ≈ 43 dev-j estimés ; ici deux chapitres, l'objectif et le socle pour ≈ 50, parce que les chapitres deviennent des données pures.

### 8.2 Consommation (lancements d'agents)

| Étape | Experts | Développeurs | Testeur | Chef de projet | Total |
|---|---|---|---|---|---|
| Experts (§7.1-7.2) | 4 (49, 50, 51, 52) | — | — | — | 4 |
| Lot 11 | — | 3 + ≈ 2 corrections | 2 + ≈ 1 re-passage | 1 validation | ≈ 9 |
| Vague 1 + 12-F | — | 5 (A, B, C-L, C-I, C-V) + ≈ 3 corrections | 3 courtes + 1 complète + ≈ 1 re-passage | 1 plan + 2 validations | ≈ 16 |
| **Total** | 4 | ≈ 13 | ≈ 8 | ≈ 4 | **≈ 29** |

Hypothèse (à mesurer au lot 11 : le coordinateur note l'usage de chaque lancement dans `reprise.md`) : une fenêtre de 5 h tient ≈ 4 à 5 lancements de développeur ou de testeur avec 2 actifs à la fois. Soit **≈ 6 à 8 fenêtres de 5 h** jusqu'à la 0.8 (≈ 2 pour le lot 11, ≈ 4 à 5 pour la vague 1 et l'intégration, le reste pour les experts), ± 50 % tant que la mesure n'est pas faite. Les économies retenues : pas d'agent chef de projet ni testeur par équipe, pas de client, recettes groupées, captures au PC seul sur les branches, série complète une fois.

## 9. Carte de propriété (vague 1 ; lot 11 : voir `lot_11.md` §2)

| Fichiers | Propriétaire |
|---|---|
| `data/chapitres/1994/**`, `tests/test_chapitre_1994.gd` | équipe A (dev-logique A) |
| `data/chapitres/1999/**`, `tests/test_chapitre_1999.gd` | équipe B (dev-logique B) |
| `scripts/logique/**`, `partie.gd`, `data/*.json` (monde), `data/objectifs.json`, `data/chapitres/1984/**`, `data/chapitres/1989/**`, autres `tests/test_*.gd`, `tests/donnees/**`, `tests.ps1`, `trouver_godot.ps1`, `export_presets.cfg` | équipe C, dev-logique |
| `scripts/ui/**`, `principal.gd`, `project.godot`, scénarios d'interface, `test_interface`, `test_partie`, `test_ecran`, `capture_interface.ps1`, `capture.ps1` | équipe C, dev-interface |
| `scripts/ville/**`, `sequences.gd`, `juice.gd`, `scripts/pixel/**`, `data/themes/**`, `data/pixel/**`, `data/chapitres/index.json` (ligne `themes`), scénarios et tests de la ville, `capture_ville.ps1` | équipe C, dev-ville |
| `tests/recette/**` | testeur |

## 10. Risques

| Risque | Gravité | Parade |
|---|---|---|
| Une équipe de chapitre a besoin de code | forte | lot 11 couvre les besoins connus (canaux, ETF, euro déjà affiché, noms datés, offres datées, revenus subis) ; demande au moteur → équipe C ; sinon valeur reportée à l'intégration |
| Continuité 1994 → 1999 vue seulement à l'intégration | moyenne | squelette 1994 traversé sur la branche B ; règles d'idempotence et de rattrapage du catalogue ; 3 dev-j d'intégration prévus |
| Cours discontinus entre segments de marché | moyenne | segment ancré sur les clôtures A de décembre (boursier) ; test de raccord dans `test_contrat_chapitres` |
| Quota de 5 h dépassé | moyenne | 2 actifs ; ville et interface placées pendant les recettes ; mesure au lot 11 |
| Calibrage de 1989 bouleversé par le retrait de K4/K5 | faible | J6 du lot 11 : nouvelles tolérances validées par moi |
| Durée des tests qui grimpe avec les chapitres | moyenne | `-Niveau branche`, `-Chapitre`, P-REF par chapitre |

## 11. Questions au joueur (voir le compte rendu au coordinateur)

Q-V1 (chapitres de la vague 1), Q-V2 (cartes de formation), Q-V3 (export intermédiaire) : réponses par défaut appliquées dans ce plan.
