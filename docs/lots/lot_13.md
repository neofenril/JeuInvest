# Lot 13 : vague 2 (1977-1983, 2004-2008, vie complète, actions génériques avant 1994) → export 0.9

> Chef de projet, 2026-12-10. Point de départ : 0.8 livrée (main 552c6ff, lot 12 fusionné). Feu vert du joueur (docs/10, 09/12) : enchaîner les périodes sans le consulter, commit à chaque étape, circuit testeur inchangé.
> Sources qui priment : `docs/10`, `decisions_extension_annees.md`, `feuille_de_route_v4.md` §0 et §5 (niveaux de test), `feuille_de_route_v3.md` §3-4 (catalogue du monde, re-gel conscient), docs/55 §8, `lot_12.md` §10.
> Durées en dev-j (± 30 %). Consommation : 2 développeurs actifs, 3 au plus et brièvement.

## 0. En bref

| Étape | Branche (worktree `JeuClaude_lots\lot13-*`) | Agent | Dépend de | dev-j |
|---|---|---|---|---|
| 0. Experts | — | banquier (docs/56), boursier (docs/57), game designer (docs/58), UX (docs/59) | rien : **tout de suite, en parallèle** | — |
| 1. Socle | `lot/13-socle` | dev-logique (principal) | rien (valeurs C) | ≈ 3 |
| 2a. Chapitre 1977-1983 (A') | `lot/13-1977` | dev-logique A' (base `dev-logique_1977.md`) | docs/56-58 ; phase 2 après le socle | ≈ 8 |
| 2b. Chapitre 2004-2008 (B') | `lot/13-2004` | dev-logique B' (base `dev-logique_2004.md`) | docs/56-58 ; phase 2 après le socle | ≈ 7,5 |
| 1 bis. Demandes au moteur (§9.3) | `lot/13-moteur` | dev-logique (principal) | socle fusionné ; débloque la phase 2 de A' et B' | ≈ 3 |
| 2c. Actions génériques avant 1994 + re-gel n° 1 | `lot/13-generique` | dev-logique (principal) | moteur fusionné | ≈ 3,7 |
| 3. Vie complète + re-gel n° 2 | `lot/13-vie` | dev-logique (principal) | générique fusionné, docs/58 §vie, docs/56 §vie | ≈ 8 |
| 3'. Interface | `lot/13-interface` | dev-interface | docs/59 (étape 1) ; vie-L remise (étape 2) | ≈ 3 + 3 |
| 3''. Décor | `lot/13-decor` | dev-ville | docs/59 | ≈ 2,5 + 6 |
| 4. Intégration | `lot/13-f` | dev-logique (principal) + propriétaires | tout | ≈ 3 |
| | | | **Total** | **≈ 48** |

Sortie : **export 0.9** (parties de 1977 à 2008, départs 1977, 1984, 1989, 1994, 1999, 2004). Chemin critique : socle → générique → vie → 13-F ≈ 17,5 dev-j + recettes.

## 1. Découpage et ordre des périodes

### 1.1 Ce qui est fait, ce qui reste
- **Fait au lot 12** : file d'accueil du monde (chaque produit disponible a sa pop-up, quel que soit le départ) ; or présenté dès 1984 (mois 8 chez Gérard) ; `actions` génériques **dès 1994** ; re-gel de `test_reference_1984` pour l'or (journal `reference_1984.md`).
- **Reste (2c, docs/55 §8)** : actions génériques **de 1984 à 1993** : titres nommés `fin` 1977-12 (cotés, vendables, jamais achetables), série `actions` dès 1978 (ancrage 12/1977 : docs/57), D06 → `actions`, **D07 Saint-Gobain → kiosque**, 1989 B3 → `actions`, B5 BNP → kiosque, Jean-Mi « vendeur chez Peugeot » (`plan.titre` peugeot explicite), dividendes nommés → une ligne, `strategie_test.gd`, `marin_ligne_max` 1984/1989 recalibré ; **SCPI dans la file de 1984** (retrait de `scpi` de `1984/banque.json > accueil.sauf` ; demande du joueur du 18/11 ; −1 pause D07 / +1 pause SCPI : solde nul) ; SICAV monétaire en 1984 : notification de la file (retirée de `sauf`). Un **re-gel n° 1** (journal).
- **Reste (3)** : vie complète (docs/45 révisée par docs/58, sans couplage carrière) : événements de vie aléatoires du monde, plafond de malchance, **naissance de 04/1985 et héritage de 04/1988 aléatoires**, jumeaux 1/6, décès d'un parent (note de transmission), divorce (au plus une fois, sobre, lien faible avec l'humeur). Un **re-gel n° 2** (journal), séparé du n° 1 pour que chaque écart s'explique par une seule cause.
- **Hors vague 2** (vague 3 ou plus tard) : création de partie (année précise, profils, joueuse, célibataire R-SEUL), mort du personnage, étoiles, sauvegarde manuelle, tabac/casino, simulation des impôts, investissements alternatifs, chapitres 2009+.

### 1.2 Chapitre 1977-1983 (A', D-J4 : un chapitre de 7 ans)
- Id `1977`, `debut` 1977-01, `fin` 1983-12, 84 mois. Personnage : **Gérard à 19 ans, déjà en couple avec Sylvie** (décision par défaut, Q-J1 §4) : il arrive en 1984 exactement tel que le chapitre 1984 l'attend (D-J5 : Gérard vieillit). Pas de profil de départ supplémentaire dans cette vague.
- Contenu (docs/58, docs/56, docs/57) : présentations par la file (livret, PEL, **or** (vedette 1977-1980), emprunt, AV, SICAV, actions) ; produits nés pendant le chapitre : **LEP 1982, CODEVI 1983** (`quand` utile) ; loi Monory 1978 (jouable ou notion : banquier + game designer) ; nationalisations 1982 et contrôle des changes : **notifications sans leçon** (même règle que la privatisation, 18/11) ; vitrine (candidates : mai 1981 ou l'or de 01/1980 : docs/57 et docs/58 tranchent) ; cartes, créneaux, projets, Jean-Mi, titres d'époque, intro, carte de passage vers 1984.
- Marché : segment 1977-01 → 1983-12 à **graine propre** ; **aucun cours de 1984 et après ne bouge** (au bit).
- Continuité : une partie partie de 1977 entre en 1984 avec des produits déjà vus (R-UNE-FOIS) ; la suite D01-D06 de 1984 saute ce qui est vu ; cartes et projets de 1984 restent.

### 1.3 Chapitre 2004-2008 (B')
- Id `2004`, 2004-01 → 2008-12. Profil de départ (un seul, docs/58) + continuité de Gérard (46-50 ans) et de Christine.
- Contenu : LDD (CODEVI renommé, 2007), PERP (2003, notion), fiscalité 2004-2008 (prélèvements sociaux, seuil de cession), courtage en ligne et ETF déjà là ; **subprimes et krach de 2008** (vitrine : docs/57, docs/58) ; Mme Morel ; Jean-Mi (série `cache` à choisir).
- **Le krach de l'automne 2008 tombe en fin de plage** : « un an après » serait en 2009, hors chapitre. Le game designer propose (docs/58) ; demande au socle si une clé est nécessaire (`un_an_apres` absent ou déplacé). Question Q-J2 au joueur (§4) sur la fin de partie au creux de 2008.

### 1.4 Décor (D-J3 : un décor par tranche de 2 chapitres)
- 1977-1983 : **variantes datées du thème « 1980 »** (voitures, enseignes, affiches, pas de Minitel avant 1983…), pas de thème neuf (≈ 2,5 dev-j) ; à confirmer par docs/59.
- 2004-2013 : **thème neuf « 2000 »** (≈ 6 dev-j), ligne `themes` `{ "de": "2004-01", "theme": "2000" }`.

## 2. Experts (étape 0, à lancer tout de suite en parallèle)

| Doc | Expert | Questions | Bloque |
|---|---|---|---|
| **docs/56** | banquier | **1977-1983** : taux et plafonds datés (Livret A, PEL, CEL, emprunts d'État 1977-1983 dont 1981-82 à 16-17 %, AV et sa fiscalité, SICAV) ; **loi Monory** 1978-1981 (mécanisme, plafond, jouable ou notion) ; **LEP** 1982 (conditions : Gérard y a-t-il droit ?) ; **CODEVI** 1983 ; nationalisations 1982 (ce qu'a reçu un actionnaire, en une phrase) ; contrôle des changes, IGF 1982 (notion ou rien) ; or : anonymat, taxe forfaitaire 1977-1983 (vérifier `regles.json > metaux`) ; avoir fiscal ; `salaires.json` et `regles.json` 1977-1983 à vérifier. **2004-2008** : Livret A (2,25 → 4 %), PEL, LDD 2007, PERP (notion), prélèvements sociaux et seuil de cession 2004-2008, AV (fiscalité), courtage en ligne et réseau (taux, minimum), `salaires.json` 2004-2008. **Vie complète** : décès d'un parent (donation, succession, AV, indivision : règles et abattements datés 1977-2008, en 4 phrases par époque), divorce d'un couple non marié et marié (partage, en 2 phrases), PACS 1999 (notion) ; prix datés des événements de docs/45 (franchises, réparations). Format : valeurs prêtes à recopier, certitude A/B/C, aucun conseil. | A', B', vie |
| **docs/57** | boursier | **1977-1983** : fins de mois de l'indice (CAC général ou équivalent, raccordé à P1 au 12/1983 sans saut ; certitude), dividende, taux long ; événements datés (législatives 1978, second choc pétrolier, or record 01/1980, mai 1981 et suspension des cotations, nationalisations 1982, dévaluations 1981-1983) avec signe de la variation ; **ancrage 12/1977 de la série `actions`** (docs/55 §8) ; or en fins de mois 1977-1983 ; **une vitrine** proposée (mai 1981 ou or 1980) avec ses 3 points de courbe. **2004-2008** : fins de mois du CAC (A), dividende, taux ; événements (08/2007 fonds gelés, 01/2008, 09-10/2008 Lehman) ; vitrine 2008 et ses points ; or 2004-2008 ; série `cache` pour Jean-Mi (proposition, ancrages). Années de récession 1977-2008 (chômage partiel). | A', B', générique |
| **docs/58** | game designer | (1) **1977-1983** au format du contrat v2 (`lot_11.md` §4 + amendements `lot_12.md` §4.1) : Gérard 19 ans en couple (vérifier que rien ne casse en 1984 ; signaler si un autre choix s'impose), cartes (≈ 15) et créneaux sur **84 mois**, projets (dont l'option « toit »), Jean-Mi, titres d'époque, vitrine, intro, carte de passage, moments, place de l'or (vedette 1977-1980, puis la chute) ; (2) **2004-2008** idem, profil de départ (un seul), continuité de Gérard et de Christine, fin de partie au creux de 2008 (proposition pour « un an après » hors chapitre) ; (3) **vie complète** : révision de docs/45 sans couplage carrière (humeur « basique », décision du 08/12), liste des événements, probabilités, plafond de malchance, naissance et héritage de 1984 aléatoires (effet sur D04 et sur la leçon de l'assurance-vie), décès d'un parent (contenu pédagogique : gérer le patrimoine des parents de leur vivant), divorce ; **effet sur le rythme** (pauses par chapitre, repères 1984-2003 à recaler) ; (4) confirmer ou corriger docs/55 §8 pour 1984-1993 ; (5) repères de calibrage par chapitre (pauses, cartes, titres) y compris pour un joueur qui continue (19-24, `lot_12.md` §10.3). Format : écarts et fichiers, prêts à recopier. | A', B', vie |
| **docs/59** | UX | (1) **écran de départ à 6 chapitres** (1977, 1984, 1989, 1994, 1999, 2004) aux 3 formats (1920×1080, 1440×648, 1280×720), cibles ≥ `cible_min` ; (2) décor 1977-1983 : variantes datées du thème « 1980 » (liste précise) ; **thème « 2000 »** (2004-2013) : brief complet pour dev-ville (façades, voitures, enseignes, objets, signes datés, 0 couleur hors palette) ; (3) vie complète : modale du décès d'un parent + note de transmission, divorce sobre, signes visibles dans la rue (deuil, voiture accidentée) ; (4) affichage des grands nombres et taux de 1977-1983 (inflation à 13 %, emprunt à 16 %). Lire docs/16, docs/52 §6. | interface, décor |

Pas de mission pour le client.

## 3. Briefs, branches, propriété

### 3.1 Carte de propriété (vague 2)

| Fichiers (chemins relatifs à `godot/`) | Propriétaire |
|---|---|
| `data/chapitres/1977/**`, `tests/test_chapitre_1977.gd` | A' (dev-logique A') |
| `data/chapitres/2004/**`, `tests/test_chapitre_2004.gd` | B' (dev-logique B') |
| `scripts/logique/**`, `partie.gd`, `data/*.json` (monde), `data/chapitres/1984|1989|1994|1999/**`, `data/chapitres/index.json` (sauf ligne `themes`), autres `tests/test_*.gd`, `tests/donnees/**`, `tests/niveaux.txt`, `outils/tests.ps1`, `trouver_godot.ps1`, `export_presets.cfg` | dev-logique principal (socle, générique, vie, 13-F) : **une seule de ses branches active à la fois** |
| `scripts/ui/**`, `principal.gd`, `project.godot`, scénarios d'interface, `test_interface`, `test_partie`, `test_ecran`, `capture_interface.ps1`, `capture.ps1` | dev-interface |
| `scripts/ville/**`, `shaders/**`, `juice.gd`, `sequences.gd`, `scripts/pixel/**`, `data/themes/**`, `data/pixel/**`, ligne `themes` de `index.json`, scénarios et tests de la ville, `capture_ville.ps1` | dev-ville |
| `tests/recette/**` | testeur |

Un besoin hors colonne = « demande au moteur » dans le compte rendu ; je l'arbitre (dev-logique principal pendant la vague si elle bloque, sinon 13-F).

### 3.2 Tâches et critères

**13-socle (dev-logique principal, ≈ 3 dev-j)**
- S1 : entrées `1977` (84 mois) et `2004` dans `index.json` ; squelettes jouables de bout en bout (`ouvert: false`, `Donnees.ouvrir_pour_test`) ; chapitre de 84 mois accepté partout (passage, bilan, titres, Jean-Mi, créneaux).
- S2 : marché vers l'arrière : segment 1977-1983 à graine propre (valeurs C en attendant docs/57), raccord sans saut au 12/1983 ; `series.json`, `salaires.json`, `regles.json` couvrent 1977 (vérifier inflation 1976, taux, frais) ; les cours de 1984 à 2003 **identiques au bit** à main.
- S3 : fin de plage en 12/2008 (partie 1977 → 2008 et départ 2004 jouables jusqu'au bilan final) ; « un an après » facultatif ou hors chapitre (clé du contrat v2 amendée si docs/58 le demande ; sinon chapitre sans « un an après » accepté).
- S4 : `tests/niveaux.txt` (`test_chapitre_1977 lourd 1977`, `test_chapitre_2004 lourd 2004`), `tests.ps1 -Chapitre 1977|2004`, test de traversée 1977 → 2008 ; `test_contrat_chapitres` couvre 6 chapitres.
- **CA-S1** : `test_reference_1984` identique ; `-Niveau branche -Chapitre 1989` vert ≤ 300 s ; traversée 1977 → 2008 sans erreur de script ; cours 1984-2003 identiques au bit (empreinte) ; un départ 1977 arrive en 1984 avec les produits vus sautés et les cartes de 1984 présentes.

**13-1977 (A') et 13-2004 (B')** : comme `lot_12.md` §5.2-5.3 (données et test de leur chapitre seulement ; phase 1 sans les clés du socle, phase 2 après `git merge main` avec le socle ; contenu = docs/58, valeurs docs/56-57, écarts éventuels écrits ici par moi avant la phase 2).
- **CA-A'1 / B'1** : `test_contrat_chapitres` vert ; textes dans les longueurs, aucun prénom en dur, `_certitude` partout.
- **CA-A'2 / B'2** (200 graines P-REF, départ du chapitre et Gérard en continuité) : repères de docs/58 (par défaut : cartes 7 à 10 par tranche de 60 mois, soit 10 à 14 pour 84 mois ; pauses 22-26 par 60 mois au départ, 19-24 pour un joueur qui continue ; chaque titre 3-25 % ou exclusion motivée imprimée ; R-MIROIR ≤ 0,25 point ; Jean-Mi derrière Tata d'au moins 10 % en fin de chapitre ; jamais deux pauses de suite hors exceptions).
- **CA-A'3** : or présenté au plus tard en 1977-09 ; LEP et CODEVI annoncés (messages, §9.1) après leur naissance ; nationalisations sans leçon ; aucun cours 1984+ changé. **CA-B'3** : vitrine 2008 au signe conforme ; LDD en 2007 ; fin de partie en 12/2008 avec bilan.
- **CA-A'4 / B'4** : `test_reference_1984` identique (hors re-gels de 2c et 3, qui arrivent par `main`) ; `-Niveau branche -Chapitre <id>` vert.

**13-generique (dev-logique principal, après la fusion du socle, ≈ 3,5 dev-j)** : docs/55 §8 en entier (corrigé par docs/58 s'il le fait) + SCPI et SICAV monétaire dans la file de 1984 (§1.1). Procédure du re-gel (feuille_de_route_v3 §4) : commit 1 mécanique sans effet sur la référence ; commit 2 allumage, référence régénérée, journal `reference_1984.md` (section « Vague 2, re-gel n° 1 »).
- **CA-G1** : aucun titre nommé achetable après 1977-12 (vente et dividendes oui) ; anciennes sauvegardes qui détiennent Peugeot lisibles (tuile « détenu », VENDRE) ; **CA-G2** : journal : chaque écart de pause, carte, titre et patrimoine > 500 € expliqué ; aucune carte perdue par le seul effet du changement (sinon point d'arrêt) ; **CA-G3** : mesures 1984 et 1989 (pauses, cartes, titres) dans les repères, `marin_ligne_max` recalibré ; `tests.ps1 -Niveau complet` vert.

**13-vie (dev-logique principal, après générique, ≈ 8 dev-j)** : contenu docs/58 §vie et docs/56 §vie ; événements du monde (tous chapitres) ; R-MIROIR étendue (Tata, Tonton, Jean-Mi vivent les mêmes événements) ; re-gel n° 2 (même procédure, journal « Vague 2, re-gel n° 2 ») ; recalibrage des chapitres 1984 à 1999 (fichiers dans sa colonne).
- **CA-V1** : aucun événement de vie à date fixe d'une partie à l'autre (1 000 graines : dispersion des dates) ; un même événement jamais deux fois en moins de 24 mois ; plafond de malchance tenu ; jumeaux 1/6 ± 2 points ; **CA-V2** : écart face à Tata ≤ 0,25 point (R-MIROIR) ; **CA-V3** : repères de pauses, cartes, titres de chaque chapitre (docs/58) ; **CA-V4** : décès d'un parent : note de transmission correcte selon AV oui/non, conjoint, enfants (textes relus par le testeur) ; sauvegardes 0.8 relues sans erreur (migration douce).

**13-interface (dev-interface)** : étape 1 (dès docs/59) : écran de départ à 6 chapitres aux 3 formats ; **mineure `depart_4`** : le scénario est réécrit sur `ChoixDepart.cartes()` (cartes réelles, plus de cartes fabriquées « Un profil à écrire… ») et renommé `depart_n` (6 chapitres ouverts pour la capture) ; mineures de la recette 12-F : bilan de 2003 « 10 000 F … 5 899 € » (une seule devise : celle de la date), noms de projets répétés dans la liste du foyer, étapes lot 12 et objectif ajoutées à `-Serie`. Étape 2 (après 13-vie remise) : modales et note du décès d'un parent, divorce, historique (docs/59 §3).
- **CA-I1** : captures `choix_depart` et `depart_n` (6 cartes réelles) aux 3 formats, rien hors écran, cibles ≥ `cible_min` ; **CA-I2** : `-Serie` inclut les étapes lot 12/objectif et passe ; **CA-I3** : modales de vie aux 3 formats.

**13-decor (dev-ville)** : variantes 1977-1983 du thème « 1980 » puis thème « 2000 » (docs/59 §2), signes de vie (deuil, voiture accidentée) si docs/59 les demande.
- **CA-D1** : 0 couleur hors palette, ancres identiques ; `rue_theme_1980` en 1984 identique au pixel à main ; captures datées 1978, 1982, 2005, 2008 ; thème changé derrière la carte de passage (comme 01/1994) ; `test_rue` vert ; `capture_ville.ps1 -Serie` vert.

**13-F (dev-logique principal, intégrateur)** : `lot/13-f` depuis main ; fusions `--no-ff` : 1977, 2004, interface, décor (générique et vie sont déjà dans main) ; `ouvert: true` de 1977 et 2004 ; demandes au moteur restantes ; recette complète (tests `-Recette`, parties bout à bout Gérard 1977 → 2008 et chaque départ, séries de captures, exe + APK) ; export 0.9.

### 3.3 Ordre et simultanéité

| Créneau | Actifs (développeurs) | En parallèle |
|---|---|---|
| 1 | socle | experts 56-59 |
| 2 | générique ∥ A' phase 1 (dès docs/58) | B' phase 1 si la charge le permet (3 actifs, bref) |
| 3 | A' phase 2 ∥ B' phase 2 | recette générique |
| 4 | vie ∥ décor (variantes 1977, thème 2000) | recettes A', B' |
| 5 | interface (étapes 1 et 2) ∥ corrections | recette vie, décor |
| 6 | 13-F | recette complète, export 0.9 |

Recettes : courtes par branche (CA + `-Niveau branche -Chapitre <id>` + captures ciblées au PC) ; générique et vie : recette avec `-Niveau complet` (re-gel) ; complète une fois à 13-F.

## 4. Décisions : au joueur (une seule fois) ou au chef de projet (feu vert)

**À poser au joueur, une fois, non bloquantes (le défaut s'applique sans réponse avant la phase 2 de A' et B')** :
- **Q-J1** : en 1977, Gérard a 19 ans. **Défaut : déjà en couple avec Sylvie** (il arrive en 1984 tel que le jeu le connaît). Autre choix : célibataire, il rencontre Sylvie en cours de partie (avance le profil célibataire, ≈ +4 dev-j).
- **Q-J2** : la plage s'arrêtera en décembre 2008, au creux du krach : toute partie finira sur une forte baisse. **Défaut : on garde**, le bilan final dit que la suite (2009) n'est pas encore jouable et rappelle qu'un an après un krach la Bourse peut être plus haut ou plus bas. Autre choix : arrêter la plage en 12/2007 (avant la chute) jusqu'au chapitre 2009-2013.

**Pris par moi avec le feu vert** : ordre et découpage ; deux re-gels séparés ; Gérard 19 ans en 1977 (défaut) ; SCPI et SICAV monétaire dans la file de 1984 ; D07 et B5 en kiosque ; nationalisations et contrôle des changes en notifications ; Monory et PERP : jouable ou notion selon docs/56-58 ; vitrines ; thèmes du décor ; repères de calibrage ; tout ce qui est « hors vague 2 » (§1.1) reste reporté.

## 5. Charge machine

- **Un seul `tests.ps1 -Recette` ou `-Niveau complet` à la fois sur la machine**, rien d'autre de lourd pendant ce temps (délais, `-Delai 700`). La suite complète dure déjà ≈ 2 500 s ; avec 1977 et 2004 (parties de 32 ans), prévoir ≈ 3 500 s : la lancer en tâche de fond (l'outil coupe à 10 min).
- Les `-Niveau branche` peuvent tourner à 2 en parallèle (`user://` isolé) ; **jamais 3 Godot** en même temps.
- Les mesures à 200 graines (A', B', générique, vie) sont lourdes : une campagne à la fois ; le coordinateur ne lance pas une recette pendant une campagne ; les développeurs mesurent à 12 graines en cours de travail et à 200 une seule fois, en fin de phase.
- Séries de captures (`-Serie`) : seulement avant l'export 0.9 (règle du 17/11), ≈ 1 h 30 à elles deux.
- Test de traversée 1977 → 2008 : niveau `lourd` ; au niveau `branche`, traversée raccourcie (12 mois par chapitre).

## 6. Mineure `depart_4`

Constat (recette 12-F, passages 1 et 2) : le scénario de capture `depart_4` fabrique 4 cartes (« Un profil à écrire… ») au lieu de lire les vraies ; l'étape réelle `choix_depart` est bonne. Avec 6 chapitres, le scénario doit montrer l'écran réel. Attribué à **dev-interface, 13-interface étape 1** (CA-I1) ; pas de correctif isolé avant.

## 7. Points d'arrêt

1. Un cours de 1984-2003 change hors re-gel. 2. `test_reference_1984` bouge hors des deux commits d'allumage. 3. Une carte de dilemme est perdue par le seul effet d'un re-gel. 4. Un chapitre a besoin d'une clé que le contrat refuse. 5. Repères hors tolérance sans cause analysée. 6. docs/56-58 contredit une décision du §1 au point de changer du code.

## 9. Arbitrages après docs/56 à 59 (2026-12-10) : priment sur §1 à §3 en cas de contradiction

### 9.1 Questions tranchées
- **Joueur (sans réponse, défauts appliqués)** : Q-J1 Gérard en couple dès 1977 ; Q-J2 fin en 12/2008 avec les **4 garde-fous de docs/58 §4.6** (`golden_boy` éteint en 2004 : `vente_apres_krach` 0 ; `marin` avec `marin_ecart_min` et « pourquoi » neutre ; épilogue `sans_suite` au bilan ; l'objectif ne lit aucun cours).
- **Game designer** : Q-GD1 séparation indépendante de l'humeur (lien dans le texte seulement) : oui. Q-GD2 vitrine de l'or 1980 (courbe sur la série de l'or, M1) **et** mai 1981 (krach du chapitre, pause sobre, « un an après » 05/1982) : oui ; si M1 échoue au moteur, mai 1981 seule (recommandation du boursier). Q-GD3 Christine 49 ans en 2004 : oui. Q-GD4 service militaire (≈ 75 %, −40 % pendant 12 mois, R-MIROIR) : oui. **Q-GD5 : non** : la banque de Jean-Mi n'est **pas nommée** (série cachée `banque_cachee` de docs/57 §5.2, textes « l'action de sa banque ») : une histoire négative sur une entreprise réelle identifiable n'apporte rien au jeu.
- **UX (docs/59 §7)** : Q1 oui (focus sur le dernier départ, sinon 1984). Q2 oui (`titre.qui`, ligne masquée si absente). Q3 oui (R-MIROIR s'applique à tous les événements de vie). Q4 oui (délais de docs/56). Q5 oui. Q6 `chasse_au_gaspi` gardée (campagne de 1979, A ; dates de l'affiche C). Q7 `lumiere`. Q8 5 % sur 12 mois. Q9 **non** (Jean-Mi n'a pas de voiture en 1977-1983 : sa saison 0 est l'or). Q10 non.
- **Banquier (docs/56 §0)** : Monory = **notion** (message daté 1978-07 de docs/58 ; fenêtre des achats 06/1978 → 12/1982, B). LEP = **message** « réservé aux revenus modestes » (EB2 bis) : Gérard n'y a pas droit ; pas de produit. CODEVI = **message** (EB3), LDD = nom daté dans le message 2007 de 2004 (pas de produit : M6 refusée, §9.2). **Salaire de Gérard en 1977** : 0,55 × `technicien` en 01/1977, rampe linéaire mensuelle jusqu'à **1,00 exactement en 01/1984** (clé de chapitre, M-S1) ; 1983 −6 % accepté (aucune ligne ajoutée à `salaires.json`). **PEL 1977-1983** : présenté par la file avec un texte du chapitre qui le vend pour son **droit au prêt**, pas pour son taux (il rapporte moins que le Livret A avant 06/1983). Héritage : aucun bloc `heritage` en 1977 (D6) ; décès d'un parent seulement par la vie complète. Franchises de docs/45 : valeurs de docs/56 §3.4 (13-vie).

### 9.2 Demandes au moteur (docs/58 §8 ; il n'y a pas de M3) et écarts des experts
| # | Décision | Branche |
|---|---|---|
| M1 vitrine sur la série de l'or | acceptée | moteur |
| M2 `plan.titre: "or"` | acceptée | moteur |
| M4 `rejouer_si_vu` + `texte_deja_vu` (D04 pour un départ 1977), `passage.texte_attente` de 1984 | acceptée (sans effet sur la référence : CA) | moteur |
| M5 `mois_un_an_apres` facultatif, bloc `sans_suite`, instantané sauvegardé | acceptée | moteur |
| M6 livret paramétré (LEP, CODEVI) | **refusée** pour la vague 2 (repli : messages ; ≈ 1,5 dev-j gagnés) | — |
| M7 naissance et héritage en fenêtre, `relatif_naissance`, `{aine}` | acceptée | vie |
| M8 `deces_parent` (variantes, note), `separation`, `sobre` sur un événement | acceptée ; si 13-vie dépasse 9 dev-j : séparation reportée (repli de docs/58), point d'arrêt | vie |
| M9 `enfants_initiaux[i].a_charge` | acceptée | moteur |
| M10 `evenements_vie.json` du monde + fragment | acceptée | vie |
| M11 `{donateur}` | acceptée | vie |
| M12 `{inflation}`, `{taux_livret}`, `{taux_emprunt}` dans les messages datés | acceptée | moteur |
| M13 accroche « Ma rue, de 1977 à aujourd'hui » | acceptée (chapitres 1984-1999 par le moteur ; 1977, 2004 par A', B') | moteur |
| M-S1 rampe de salaire de chapitre (0,55 → 1,00 en 01/1984), témoins compris | acceptée | moteur |
| M-UX `titre.qui` dans le contrat ; inflation sur 12 mois lisible par l'interface (docs/59 §4.2) | acceptée | moteur |
| M-UX `note_transmission`, `separation`, `signes_rue(ab)` (docs/59 §3.7, §2.3) | acceptée | vie |
| docs/56 : `regles.json > impots` `{2005 : cto 27, pea5 11}`, `{2008 : cto 29, pea5 11}` | **acceptée sans re-gel** : seules des dates ≥ 2005 changent (chapitre 2004 neuf) ; CA : tests de 1999 identiques | moteur |
| docs/56 : lignes 1977 (`impots` `{1977, cto 16, pea5 null}`, `frais` réseau dès 01/1977) ; `frais_en_ligne` `{2008-01 : 0,30 %, min 3 €}` | acceptées | moteur |
| docs/57 : récessions 1981, 1983, 2008 (`series.json`) | acceptée **si** la preuve d'identité ci-dessous tient | moteur |
| docs/57 : fins de mois 1977-1983 (dont 1981-05 = 275,6 et 1981-09 = 365) | **dans `1977/marche.json` (A')**, pas dans `periode_p1.json` ; le moteur garantit que le segment du chapitre prime pour 1977-1983 et que **rien de 1984 et après ne bouge**. `periode_p1.json` n'est corrigé que si la preuve tient aussi pour lui (sinon ses points de 1981 restent, invisibles depuis 1984) | A' (valeurs) + moteur (preuve) |
| docs/57 : série `actions` ancrée en 12/1976 (26), 12/1977, 12/1983, 12/1988, raccordée à 1993-12 = 300 ; titres nommés `fin` **1976-12** ; `exemples` « Peugeot, L'Oréal, Michelin » (docs/58 §7) | acceptée | générique |

**Preuve d'identité exigée (moteur et générique)** : empreinte (md5) des cours de fin de mois de **toutes les séries** de 1984-01 à 2003-12, identique à main ; `test_reference_1984` identique (hors commit d'allumage du générique) ; tests des chapitres 1989, 1994, 1999 identiques. Si une ligne ne passe pas : elle est retirée ou cantonnée au chapitre 1977, et je suis prévenu (point d'arrêt).

### 9.3 `lot/13-moteur` (dev-logique principal, ≈ 3 dev-j, après la fusion du socle)
Toutes les lignes « moteur » du §9.2, avec `test_contrat_chapitres` à jour (clés `serie` de vitrine, `plan.titre` or, `rejouer_si_vu`, `texte_deja_vu`, `sans_suite`, `mois_un_an_apres` facultatif, `a_charge`, rampe de salaire, `titre.qui`, `passage.texte_attente`). **CA-M1** : preuve d'identité du §9.2 ; **CA-M2** : chaque clé neuve testée sur un chapitre d'essai (valide / mal formée) ; **CA-M3** : `-Niveau branche -Chapitre 1989` vert. Le générique ne démarre qu'après la fusion du moteur.

### 9.4 Écarts pour A' (1977), qui priment sur docs/58
- Contenu = docs/58 §2 et §3 (calendrier §2.12, repères §6 : pauses 29-34, cartes 10-13), valeurs de docs/56 §1 et docs/57 §1, §3.1 (ancrages `actions` : seulement si le générique les met dans le monde ; sinon rien), §4 (or), §5.1 (Jean-Mi : Peugeot pour ses passages, plan sur l'or par M2).
- LEP et CODEVI : **messages** (EB2 bis, EB3), pas de `catalogue.json` pour eux ; `ordre_carnet` sans `lep` ni `codevi`.
- PEL : présentation propre au chapitre (texte « droit au prêt », ≤ 60 mots, prime sur le monde).
- Salaire : rampe 0,55 → 1,00 (clé M-S1) ; `depart_F` en M de 01/1977 après rampe.
- Marché : les 84 fins de mois de docs/57 §1.2 dans `1977/marche.json`, 1983-12 = 552,9 ; `moisCrise` de docs/57 §1.2.
- Vitrine : or 1980 (M1) + mai 1981 (`krach.json`, un an après 05/1982) ; Jean-Mi « tout en or » 01/1980 (M2) ; pas de Porsche.
- `titre.qui` rempli ; accroche M13 ; `golden_boy`/`marin` : règle de docs/58 §6 (exclusion imprimée si la série ne le permet pas), `apprenti` ≤ 35 %.
- Fichiers de 1984 (D04 `texte_deja_vu`, `passage.texte_attente`) : **pas A'** (moteur).
- Phase 1 maintenant (clés existantes) ; phase 2 après `git merge main` avec le moteur.

### 9.5 Écarts pour B' (2004), qui priment sur docs/58
- Contenu = docs/58 §4 (Christine 49 ans, `enfants_initiaux` avec `a_charge` M9), repères §6 (Christine 22-27, continuité 18-23, cartes 6,5-10), valeurs de docs/56 §2 et docs/57 §2, §4, §5.2, §7.
- Jean-Mi : série **`banque_cachee`** (docs/57 §5.2), **jamais nommée** : textes « l'action de sa banque » (Q-GD5).
- `krach.json` : `mois_krach` 2008-10, **sans** `mois_un_an_apres`, bloc `sans_suite` (M5) ; `golden_boy` éteint, `marin_ecart_min` mesuré.
- LDD : message daté 2007 (le CODEVI change de nom), pas de produit. PERP : notion. Livret A : table de docs/56 §2.1 (`series.json` : moteur si une ligne manque ; sinon rien).
- `titre.qui`, accroche M13.
- Phase 1 maintenant ; phase 2 après `git merge main` avec le moteur.

### 9.6 Socle (`lot/13-socle`, en cours)
Périmètre inchangé (§3.2). Son compte rendu doit dire : clés du contrat touchées, traversée 1977 → 2008, priorité du segment de chapitre sur P1 pour 1977-1983, empreinte des cours 1984-2003. Tout ce qui est au §9.2 part dans `lot/13-moteur`, pas dans le socle (pas de rallonge d'une branche en cours). Validation du socle : sur son compte rendu.

### 9.7 Démarrage sans attendre la fusion du socle
- **Maintenant** : A' phase 1 et B' phase 1 (données seulement ; ils créent `data/chapitres/1977|2004/**` et leur test ; à la fusion du squelette du socle, leur version prime). Avec le socle en cours : 3 actifs (le plafond).
- **Dès que le socle est remis** (il libère sa place) : dev-ville `lot/13-decor` (variantes 1977-1983 puis thème « 2000 » ; seule ligne de `index.json` permise : `themes`) et dev-interface `lot/13-interface` étape 1 (grille 3 × 2 ; captures finales après `git merge main` une fois le socle fusionné, pour avoir les 6 vrais chapitres). Le moteur passe avant eux s'il faut choisir : c'est le chemin critique de A' et B'.

## 8. Validation (rempli par le chef de projet)

- [ ] socle · [ ] générique · [ ] 1977 · [ ] 2004 · [ ] vie · [ ] interface · [ ] décor · [ ] 13-F · [ ] export 0.9

### 9.8 Demandes à dev-interface (lot `lot/13-generique`, 2026-12-11)
- `panneau_banque.gd` : appeler `Versements.montants(pid, e)` (l. ~676) et `Versements.minimum(pid, e)` ; lire le PEL minimum et mensuel mis à l'échelle de la rampe de salaire d'un départ 1977 (`Produits.suivre_rampe(valeur_F, e)` ; l. ~846 `mensuels_F`, l. ~1118 `mensuel_min_F`) : sans cela l'écran propose encore 300 F par mois pour un départ 1977 (coefficient 0,55 : plancher 170 F). Aucun effet pour les départs de 1984 et après (coefficient 1,0).
- `test_interface.gd` : (1) deux contrôles « Carnet à 9 produits » et « Carnet à 13 produits » attendent 9 cartes ; le carnet de 1984 en compte 8 depuis le lot 13 (livret, PEL, emprunt, AV, SICAV, SICAV monétaire, SCPI, actions) ; (2) « fiche d'une action » : la ligne détenue est désormais `actions` (« Actions individuelles ») ; les titres nommés (elf, loreal, peugeot, saintgobain, bnp) ne sont plus achetables : si le test en achète un, lever `Produits.nommes_achetables_pour_test = true` en tête de `_ready`.

### 9.9 Demandes à dev-interface (lot `lot/13-vie`, 2026-12-11)

- **Picto « deuil »** (et « maison » si utilisé : frigo, dégât des eaux, cambriolage) : le décès d'un parent (`picto: "deuil"`) retombe aujourd'hui sur le billet de banque.
- **`note_transmission`** : `contenu_modale()` renvoie la clé `note_transmission` (≤ 60 mots, posée par `VieLourde` sous le courrier du décès) : l'afficher sous le texte du courrier et la garder dans l'entrée d'historique.
- **`signes_rue(ab)`** : renvoie `{deuil, voiture_cabossee, separation}` ; `deuil` et `voiture_cabossee` valent vrai pendant 12 mois après un décès (`separation` : toujours faux, reportée). À consommer pour le décor de la rue (crêpe, voiture cabossée).
- `test_interface` : 5 KO liés au nouveau calendrier (badge « 9+ » à 8 non lus, badge au saut de janvier 1986, carnet à 9 produits : 8 cartes, fiche action « Dividende : versé en mai »).