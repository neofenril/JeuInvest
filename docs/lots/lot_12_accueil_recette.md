# Recette lot 12, branche `lot/12-accueil`

## Passage 1 : 2026-12-09, commit 993b702 (commits 1 a839344, 2 880e3f2, 3 993b702) : verdict **KO**

Copies isolées (`git archive` + `user://` à part) du commit 993b702, du commit 1 (a839344) et de `main` (bc59a16). Aucun fichier du dépôt principal ni du worktree du développeur modifié, hors ce rapport et `godot/tests/recette/test_recette_accueil.gd` (mien).

### Verdict

**KO**, pour une seule raison, mais bloquante : **`tests.ps1 -Niveau complet` est rouge (3 tests, 8 KO)** alors que `main` (bc59a16) est entièrement vert sur ces mêmes tests. Le développeur n'a visiblement lancé que le niveau `branche` (qui écarte les tests lourds sans chapitre : `test_10a_bis`, `test_projets`, `test_titres_mesures`). Tout le reste (journal du re-gel, accueil, cadence en 1984, textes, parties jouées) est correct ou n'appelle que des mineures.

### Anomalies

**A1, bloquante : `test_10a_bis` rouge (4 KO), régression de l'accueil** (vert sur `main`, vérifié : `tests.ps1 -Filtre 10a_bis` sur la copie de `main` = 17 OK, 0 KO).
- Reproduire : `tests.ps1 -Niveau complet -Delai 700` (ou `-Filtre 10a_bis -Delai 900`, 397 s).
- KO constatés : `CA-B1 Gérard 1984 → 1993 : R-CADENCE tenue sur 0 / 200 parties` ; `CA-B1 Christine 1989 → 1993 : R-CADENCE 0 / 200` ; `CA-B1 Christine : 21 à 26 pauses en 1989-1993` (mesuré **26,52**) ; `CA-B2 Christine : neveu_matelas 2,5 %` (sous le plancher de 3 %).
- Cause : la file d'accueil autorise des pauses de banque à **mois consécutifs** (`regles.json > accueil > ecart_min = 1`). Mesure indépendante : à chaque départ 1989, 1994, 1999, **7 à 8 pop-ups de la banque d'affilée** (Christine 1989 : juin, juillet, août, septembre, octobre, novembre, décembre 1989, janvier 1990) ; 1 400 à 1 600 paires de mois consécutifs sur 200 graines. Pour Gérard, la même file se déclenche au passage de 1989 (produits non encore vus) et casse la cadence de 1989-1993.
- Attendu : le plan §0.6 demande « un produit par mois » ET R-CADENCE (écart d'au moins 2 mois, `test_10a_bis`) : **les deux règles se contredisent**. Le développeur a tranché pour la première sans adapter le test ni le signaler comme point d'arrêt. Au chef de projet d'arbitrer : (a) amender R-CADENCE (exception « présentations d'accueil consécutives ») et recaler `test_10a_bis` (pauses 21-26 → plafond relevé, plancher de titres) ; ou (b) espacer la file de 2 mois (alors 12 produits dépassent la fenêtre de 12 mois).
- Mineure liée (gameplay, à juger) : 8 pop-ups de banque en 8 mois consécutifs au début de chaque départ 1989+ ; le joueur avait demandé de ne pas densifier.

**A2, bloquante : `test_projets` rouge (3 KO), non recalé après le re-gel** (vert sur `main` : 44 OK).
- `CA-L7 : référence inchangée (graine 7, joueur actif) : 172 139,25 F, frais 870,08 F, 11 interruptions` → obtenu **169 947,55 F**. Le développeur a recalé la même valeur dans `test_foyer` (CA-FO1) mais pas dans `test_projets` (test lourd). Le chiffre 169 947,55 F est bien le résultat attendu du commit 3 (D03 décalée derrière l'or).
- `CA-L6 : 7 à 10 cartes par partie, au plus 2 parties à 7` : 7 parties à 7 cartes et 1 à **6 cartes** (alterner g33) sur 120 : le critère de cartes en 1984 n'est plus tenu sur les parties « tout allumé ». `CA-L3 : aucun événement de vie qui ouvre une modale cartes éteintes ne devient une notification cartes allumées` : 6 cas (`depenser g13 evt0`, `epargner g1/g12/g13`, `alterner g12/g13`) : un coup dur de 1984 devient notification quand l'or occupe le créneau.
- À traiter par le développeur (recalage de CA-L7) et par le chef de projet (CA-L3 et CA-L6 : amendement ou correction de la cadence).

**A3, bloquante (même cause que A1/A2) : `test_titres_mesures` rouge (1 KO)** (vert sur `main` : 10 OK).
- `CA-R3 : aucun titre au-dessus de 50 % d'une combinaison « alterner » active (hors Peugeot)` : `actif alterner moins_cher : apprenti 70 %`. L'or déplace les achats du joueur actif de test (D03/D05/D06 glissent) et concentre les titres. Même nature que le titre de `tout_allume_g7_actif_alterner` (bon_pere → apprenti) du journal. À recaler ou à expliquer.

**M1, mineure : la lettre de CA-AC1 n'est pas tenue, à 1 à 3 mois près** (le critère est à amender, comme l'a fait le chef de projet pour 1984).
- « Or avant le 6e mois » (1989, 1994, 1999) : mesuré **mois 6** (ex. 1989 : 198 graines sur 200 ; 1994 et 1999 : 199 sur 200 ; le reste au mois 7 ou 8). Cause : le choix du projet P1 (mois 3, date ferme) pousse le PEL au mois 5 puis l'or au mois 6. L'intention « assez tôt » est tenue.
- « Chaque produit présenté en 12 mois au plus » : en 1994 et 1999, la **SICAV monétaire** (B1, présentation du chapitre prise en charge par la file) arrive au **mois 13** (199 graines sur 200, mois 15 pour la dernière) ; en 1989 : mois 12 (198), 13-14 (2). PEA : mois 13 sur 1 graine, SCPI : mois 14 sur 1 graine, SCPI 1989 : mois 13 sur 1 graine. `test_accueil` du développeur ne contrôle pas la SICAV monétaire (cases « sans pause » absentes de `_attendus`) et tolère 2 % de graines au-delà de 12 mois : angle mort.
- Pour un départ en 1984, la suite de Gérard est inchangée : SCPI et SICAV monétaire écartées (`banque.json > accueil > sauf`, déjà écrit dans le journal et le contrat), « actions » (titres nommés) à D07 (mois 34).

**M2, mineure : journal `docs/lots/reference_1984.md`**
- Les montants du tableau (« Δ patrimoine (F) », « patrimoine −1 042 ») sont des **euros** (patrimoine interne), pas des francs : −1 042 € = −6 835 F (mesuré). Corriger l'unité de l'en-tête et du texte.
- La ligne de séparation du tableau (`|---|---|…|`) est collée à la première ligne de données (`|||| integrale_g7_actif …`) : le tableau ne s'affiche pas correctement en Markdown.
- Le journal attribue à la seule « saturation des créneaux » la perte de C12 et les ajouts de C15 / C14 de `pref_g09` : en réalité seule C03 est perdue par saturation ; C12, C14, C15 et le déplacement de C00 sont la **suite en cascade** du tirage des cartes une fois C03 manquante (données : `pref_g09` commit 1 `49 C00, 53 C12, 55 C00` ; commit 3 `49 C15, 53 C00, 55 C14`). Le nombre de parties concernées (3 sur 34) reste conforme à l'amendement.

**M3, mineure : `docs/connaissances/dev-logique.md` périmé** : « Tests de départ 1984 : l'or arrive au mois 4 » alors que le commit 3 le met au mois 8.

**M4, mineure : texte du courtage en ligne** (notification d'accueil de 1999, mois 1) : « À vous de choisir seul. » ; E5 / Q3 du plan demande « … La décision vous revient. » (sans « seul »). À rattacher à la branche qui porte E5 si ce n'est pas celle-ci.

**M5, mineure : fichiers `.uid` de mes tests** (`test_recette_parties12.gd.uid`, `test_recette_socle12.gd.uid`) commités par le développeur : sans gravité, je les avais laissés non suivis.

### Critères d'acceptation

- [x] **Périmètre** : 24 fichiers ; `banquier.gd`, `cadence.gd`, `regles.json`, `produits.json`, `1984/banque.json`, `1989/banque.json`, `test_reference_1984.gd`, `test_accueil.gd` (neuf), journal : dans la colonne de l'accueil. **Hors colonne** : `etat_partie.gd` (`valeur_bourse`, commit 2, point 7 ci-dessous), et des tests touchés par le re-gel (canaux, catalogue_ids, chapitre_1989, contrat_chapitres, demo, foyer, fragments, socle12) : conformes à « tests logiques touchés par le re-gel ». Aucun fichier temporaire, capture, secret ni `outils/`.
- [ ] **(1) Tests** : `-Niveau branche -Chapitre 1989,1994 -Delai 700` : 43 étapes, **1 610 OK, 0 KO**, 0 erreur de script, 395 s ; `test_accueil` 25 OK, `test_reference_1984` **35 OK**, `test_foyer` 34 OK, `test_cadence` 18 OK, `test_socle12` 59 OK. **`-Niveau complet -Delai 700` : 47 étapes, 1 701 OK, 8 KO, 3 échecs** (A1, A2, A3), 0 erreur de script, 1 716 s. Sauvegarde et records du joueur inchangés (SHA-256 identique avant / après).
- [~] **CA-AC1** : mesure indépendante (observation de `e.modale` et des notifications, pas de `interruptions_liste` ; 200 graines par départ ; script `godot/tests/recette/test_recette_accueil.gd`). Aucun produit manquant ; **jamais deux pauses le même mois** (0 sur 800 parties) ; ordre pédagogique respecté (0 inversion) ; mais or au mois 6 (pas ≤ 5) et SICAV monétaire au mois 13 en 1994 / 1999 (M1). 1984 : or **toujours après D02 et avant D03, mois 8 dans 188 parties sur 200, mois ≤ 9 dans 192, mois 10 dans 8**, dans le plafond amendé (octobre 1984 = mois relatif 9, voir ci-dessous).
- [x] **CA-AC4 amendé** (au plus 3 parties sur 34 perdent une carte, par saturation, chacune nommée) : relu ligne à ligne sur les 34 parties, commit 1 contre commit 3 (script `testeur_ac_dump.gd`, listes `mois:genre:id` complètes). **Exactement 3 parties perdent une carte** : `pref_g03` (C03), `pref_g11` (C03), `pref_g09` (C03, puis en cascade C12 perdue, C15 et C14 ajoutées, net −1). Les trois sont nommées dans le journal. Cause vérifiée pour g03 et g11 : voiture au mois 8-10, D03 au 13, or au 8 ou 10, la carte C03 (mois 11-12) n'a plus de créneau (écart de 2 mois). **Les 31 autres parties gardent exactement la même liste de cartes** ; patrimoine identique dans 30 parties sur 34 ; écarts (en euros) : g03 −1 042, g09 +186, `integrale_g7_actif` −334, `tout_allume_g7_actif_alterner` −450 : tous expliqués dans le journal et recoupés (×6,55957 = −6 835 F, +1 222 F, −2 192 F, −2 951 F). Titres : un seul change (`tout_allume_g7_actif_alterner` bon_pere → apprenti) ; aucun rang ne change. Tous les décalages D03 8→10, C03 11→12, D05/D06/C06 du journal retrouvés dans mes listes (hors artefacts de recherche par id répété).
- [~] **CA-AC5 / écarts du développeur, à juger** (mesure indépendante sur 200 graines, joueur de référence, commit 1 contre commit 3) :
  - **Cartes jouées 9,485 → 9,415 (−0,07, tolérance annoncée ±0,05)** : reproduit au centième (`testeur_ac_mesure200.gd`). Répartition commit 3 : 10 cartes 97, 9 cartes 90, 8 cartes 12, 7 cartes 1 (commit 1 : 107 / 84 / 8 / 1). 14 parties sur 200 jouent une carte de moins (7 %), la partie à 7 cartes existe déjà au commit 1. **Acceptable** : écart dû uniquement à la saturation déjà amendée, pas de partie sous 7 cartes en simulation 1984, le repère 8-10 n'est pas franchi plus qu'avant. Recommandation : amender la tolérance à ±0,10. (Mais voir A2 : les parties « tout allumé » de `test_projets`, elles, descendent à 6 cartes.)
  - **Or ≤ mois 9 dans 96 % des 200 graines (8 parties au mois 10)** : reproduit (188 / 4 / 8). Les 8 parties au mois 10 ont un coup dur au créneau du mois 8 (confirmé sur g09, g11). **Acceptable** comme amendement : jamais après le mois 10, toujours après D02 et avant D03, jamais au mois de la 1re carte (0 partie), 0 doublon de mois.
  - Pauses 26,23 → 27,14 par partie (reproduit).
  - **Jamais deux pauses deux mois de suite en 1984** (hors exceptions marché / panne et carte → coup dur) : vérifié sur les 34 parties et sur les 200 (0 cas hors exception). Seul cas nouveau par rapport au commit 1 : `pref_g19`, C03 (mois 12) puis voiture (mois 13), exception « carte puis coup dur » permise.
- [x] **(5) Pauses** : jamais deux pauses de banque le même mois (0 sur 4 × 200 parties) ; pas deux mois de suite en 1984 ; **à mois consécutifs en 1989+ par conception (A1)**.
- [x] **(6) Parties jouées** (harnais `test_recette_finale.gd`, fenêtré, `user://` isolé) : **Gérard 1984 → 1993, graine 7, actif** (131 s) : 7 OK, 0 KO, 1 859 textes d'écran vus, 0 jeton / gabarit résiduel (les 2 `{mise}` « informatifs » sont dans des données brutes de l'historique, faux positifs connus) ; pop-up de l'or en **septembre 1984** (mois 8), après D02 (juillet 1984) et avant D03 (février 1985), après la carte C01 (mai) : bon moment. **Christine 1989 → 1993, graine 11, actif, format téléphone** (79 s) : 7 OK, 0 KO ; or en juillet 1989, 8 pop-ups de banque d'affilée (A1). `stderr` des deux parties : uniquement les 2 WARNING de fuite mémoire à la sortie du harnais (`RIDs … leaked`, `ObjectDB instances were leaked`), sans `SCRIPT ERROR`, `Parse Error` ni `ERROR`. **Christine 1994 non jouée** : le chapitre 1994 n'est pas jouable dans cette branche (squelette ouvert seulement par `Donnees.ouvrir_pour_test`, `lot/12-a` non fusionné). Texte de l'or relu (1984 mois 8, 1994 mois 6) et des produits d'accueil (`R_actions`, courtage en ligne, PEP) : sans jeton, sans prénom, sans conseil ; l'or ≤ 60 mots, tickets et « En savoir plus » cohérents (taxe sur le prix de vente, « Le taux du moment est lu dans le relevé »).
- [x] **(7) `etat_partie.gd` / `valeur_bourse` (commit 2)** : changement minimal et cohérent : `valeur_bourse` = valeur risquée sans l'or ni le monétaire ; utilisée par le krach (`detient`, `choix_marche`, contenu de la modale, `v0` de la panique) et le message d'après-krach ; l'or reste dans le patrimoine. Exactement l'esprit de M3/M4 du socle ; `test_projets` « G1 : tout vendre du krach ne vend pas l'or » et « krach avec l'or seul » : OK. **Fusion avec `lot/12-objectif`** (`git merge-tree --write-tree`) : `etat_partie.gd` et `banquier.gd` **fusionnent sans conflit** ; `objectifs.gd` (neuf) n'utilise ni `valeur_risquee` ni `valeur_bourse`. **Conflits prévisibles ailleurs** : `godot/tests/test_canaux.gd` et `godot/tests/test_fragments.gd` (modifiés par les deux branches), à résoudre à la fusion.

### Ce que je n'ai pas pu vérifier

- Rendu à l'écran (captures PC / téléphone) de la pop-up de l'or : non demandé pour ce lot logique ; les textes ont été relus par le moteur et par le balayage des écrans du harnais (0 jeton), pas à l'image.
- Christine 1994 et départ 1999 par parties jouées (chapitres non jouables) : mesurés seulement en simulation passive (200 graines, 26 mois).
- Ressenti de 8 pop-ups de banque consécutifs (A1) : jugement de game design.

### Livrables de la recette

- `godot/tests/recette/test_recette_accueil.gd` (+ `.uid`), commité avec ce rapport : mesure indépendante des quatre départs (200 graines, `TESTEUR_N` pour réduire), vert avec les plafonds mesurés (or ≤ mois 8 hors 1984, tout produit ≤ mois 15).
- Mesures de référence : `main` / commit 1 : cartes 9,485, pauses 26,23 ; commit 3 : 9,415 / 27,14 ; or 188 / 4 / 8 ; complet branche 1 701 OK + 8 KO ; complet `main` : `test_10a_bis` 17 OK, `test_projets` 44 OK, `test_titres_mesures` 10 OK.

### Pour la suite (chef de projet)

Pour obtenir un OK au passage 2 : (1) trancher l'écart R-CADENCE / « un produit par mois » (A1) et recaler `test_10a_bis` en conséquence ; (2) recaler `test_projets` (CA-L7 169 947,55 F, CA-L6, CA-L3) et `test_titres_mesures` (CA-R3) ou corriger la cadence ; (3) lancer `tests.ps1 -Niveau complet` avant de me remettre la branche ; (4) corriger le journal (M2) et `dev-logique.md` (M3). Les écarts de CA-AC1 (M1) peuvent être amendés sans code.


## Passage 2 : 2026-12-10, tête b88a3f9 (commit 5 ec48169 + fusion de main 6c2146b) : verdict **OK** (4 mineures)

Copie isolée du commit b88a3f9 (`user://` à part) ; copie de `main` (8265fbe) pour comparer.

### Verdict

**OK.** Les trois tests rouges du passage 1 sont verts, la cadence est redevenue conforme (aucune présentation de banque à mois consécutifs, 0 sur 800 parties), les critères amendés sont tenus avec ma propre mesure, les deux parties réelles sont propres, la fusion avec l'objectif n'a rien cassé. Les amendements masquent un seul fait de game design (mineure N1), pas un défaut de code.

### Vérifications

- **Tests** : `tests.ps1 -Niveau complet -Delai 900` : **48 étapes, 1 822 vérifications OK, 0 KO, 0 erreur de script, 0 échec**, 1 786 s (sous charge d'autres Godot). `test_10a_bis` 17 OK, `test_projets` 44 OK, `test_titres_mesures` 16 OK, `test_accueil` 34 OK, `test_foyer` 34 OK, `test_cadence` 18 OK, **`test_reference_1984` 35 OK**. Sauvegarde et records du joueur inchangés (SHA-256 identique). Mes tests de recette de l'objectif : `test_recette_objectif_ui` 22 OK (écran de choix, curseur, touches, talon), `test_recette_objectif12` 31 OK.
- **`test_reference_1984`** : fichier identique au commit 3 (aucune différence entre 993b702 et b88a3f9) ; comparé au commit 1 (= état de `main` avant l'or) par mon script `testeur_ac_dump.gd` sur les 34 parties : mêmes résultats qu'au passage 1 : 29 parties au patrimoine identique ; écarts en euros : `integrale_g7_actif` −334, `tout_allume_g7_actif_alterner` −450 (titre bon_pere → apprenti), `pref_g03` −1 042, `pref_g09` +186, `pref_g11` 0 ; **3 parties perdent une carte** (g03 C03, g11 C03, g09 C03 + cascade), or au mois 8 dans 32 parties, mois 10 dans 2 (g09, g11) ; seul cas à mois consécutifs hors exceptions : `pref_g19` carte puis coup dur (exception permise). Journal M2 corrigé (unité, tableau) : relu, conforme à mes listes.
- **Critères amendés, mesure indépendante, 200 graines par départ** (`godot/tests/recette/test_recette_accueil.gd`, 19 OK / 0 KO ; observation de `e.modale` et des notifications, pas de `interruptions_liste`) :
  - **1984** (200 graines, joueur de référence) : or toujours après D02 et avant D03 ; **mois 8 : 188 parties (94 % ≥ 90 %)**, mois 9 : 4, mois 10 : 8 (jamais au-delà) ; jamais au mois de la 1re carte ; cartes jouées 9,415 (commit 1 : 9,485), pauses 27,14.
  - **1989** : or mois 7 dans 197 parties, mois 9 dans 3 (≥ 95 % à ≤ 8, toujours ≤ 9) ; tous les produits présentés au plus tard au mois 20 dans **200/200**, 24 dans 200/200.
  - **1994** : or mois 7 : 198, mois 9 : 2 ; produits ≤ mois 20 : **191/200 (95,5 %)**, ≤ mois 24 : 200/200 (SCPI aux mois 22-23 sur 9 graines).
  - **1999** : or mois 7 : 196, mois 9 : 4 ; produits ≤ mois 20 : **190/200 (95,0 %)**, ≤ mois 24 : 200/200 (SCPI aux mois 22-23 sur 10 graines, PEA mois 19 sur 10).
  - **Aucune présentation de banque à mois consécutifs** (0 sur 800 parties), jamais deux pauses le même mois, ordre pédagogique respecté (0 inversion), SICAV monétaire présentée par notification au mois 4, PEP au mois 12, courtage en ligne au mois 1 (1999).
- **Parties réelles** (harnais `test_recette_finale.gd`, fenêtré, `user://` isolé ; j'ai ajouté dans MA copie du harnais la gestion de l'écran de choix de l'objectif, nouveau depuis la fusion de l'objectif : sans elle la partie restait bloquée sur cet écran, ce n'est pas un défaut du jeu) :
  - **Gérard 1984 → 1993, graine 7, actif** (133 s) : 7 OK, 0 KO, 0 jeton ni gabarit résiduel à l'écran. Pop-ups de banque : D02 juillet 1984, **or septembre 1984**, D03 février 1985, D04 juin 1985, D05 février 1986, D06 août 1986, D07 novembre 1986, D08 avril 1988, puis SCPI (B2) mai 1989 et PEA (B4) novembre 1992 : cadence détendue, jamais deux d'affilée.
  - **Christine 1989 → 1993, graine 11, actif, format téléphone** (76 s) : 7 OK, 0 KO, 0 `SCRIPT ERROR` / `Parse Error` / `ERROR`. Pop-ups de banque : livret février 1989, **projet P1 avril**, PEL juin, **or août 1989**, emprunt octobre, assurance-vie décembre, SICAV février 1990, B3 avril, B2 juin 1990 : un pop-up de produit **tous les deux mois** pendant 17 mois, puis plus rien de comparable.
  - `stderr` : Christine : seulement 2 WARNING de fuite mémoire à la sortie. Gérard : en plus ~16 lignes `ERROR: Texture with GL ID … leaked` et `1 resources still in use at exit`, **reproduites à l'identique sur une copie de `main` (8265fbe, même harnais)** : fuites de sortie du harnais, préexistantes, pas de ce lot.
- **Fusion avec l'objectif** : écran de choix ouvert dans les deux parties (janvier 1984 / janvier 1989), choix par touche 2 + Entrée accepté, partie jouée jusqu'au bout ; mes tests de recette de l'objectif verts (ci-dessus). Rien de cassé.
- **Textes** : courtage en ligne « La décision vous revient » (E5) : corrigé ; pop-up de l'or (1984 mois 8) relu au passage 1, inchangé.

### Les amendements masquent-ils un défaut ?

Non pour le code : la file respecte maintenant R-CADENCE (2 mois d'écart), les tests de cadence, de projets, de titres et de dix ans sont verts sans seuil abaissé en douce (les relâchements de CA-L6 et CA-R3 sont documentés avec preuve avec/sans or). Les écarts de lettre de CA-AC1 sont réels mais petits : 4,5 à 5 % des parties 1994 / 1999 reçoivent la SCPI (ou le PEA) aux mois 22-23 au lieu de ≤ 20, cause expliquée (projet P1 du mois 3, chômage / licenciement, événement de marché fixe du mois 20) ; l'or est à 7 (≥ 95 % à ≤ 8, jamais > 9), donc bien plus tôt que « mois 8 ». À noter, sans en faire un défaut :

### Mineures

- **N1 (game design, à juger par le game designer)** : en départ 1989 / 1994 / 1999, la file occupe un créneau sur deux de février à juin 1990 (9 pop-ups de produits en 17 mois) et **le premier dilemme de la maison arrive tard** (décembre 1990 pour Christine g11, mois 23 dans les listes de 200 graines ; au passage 1 : H10 au mois 16). Cadence régulière, mais le début de partie est « tout banque ». À surveiller au 12-F (ressenti), pas bloquant.
- **N2** : SCPI et PEA jusqu'au mois 23 sur 5 % des parties 1994 / 1999 (cf. ci-dessus) : amendement accepté, à garder dans la liste de peaufinage.
- **N3** : `ERROR` de fuite de textures à la sortie du harnais sur une partie de Gérard (préexistant sur `main`, hors lot).
- **N4** : mon harnais `test_recette_finale.gd` ne gérait pas l'écran de choix de l'objectif (corrigé dans ma copie ; à reporter dans `godot/tests/recette/` à la fusion).

### Ce que je n'ai pas pu vérifier

- Christine 1994 et départ 1999 par parties jouées (chapitres non jouables avant fusion de `lot/12-a` et `lot/12-b`) : mesurés en simulation passive (200 graines, 30 mois).
- Rendu à l'image de la pop-up de l'or ; ressenti réel des pop-ups tous les deux mois.

### Livrables

- `godot/tests/recette/test_recette_accueil.gd` (version passage 2, critères amendés), commité avec ce rapport.
