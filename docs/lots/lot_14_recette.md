# Lot 14 : recette

## Partie logique, passage 1 (2026-12-12)

Branche `lot/14-logique`, commit testé `326de28` (6 commits sur `main` 602afa2). Onglets de l'écran de fin : autre branche, hors recette.

### Verdict : **OK** pour le push, avec 4 mineures

La série complète n'est pas passée d'un seul trait (m1) : `test_chapitre_2004` a dépassé le délai de 700 s, puis relancé seul sur le même commit il est vert (39 OK, 0 KO). Aucune vérification n'est rouge. **m1 est à corriger avant de relancer la série sur `main`.**

### Tests automatiques

`tests.ps1 -Recette -Delai 700`, aucun autre Godot au lancement : 82 étapes, 6 873 s, **2 724 OK, 0 KO, 0 erreur de script, 1 échec (délai)**. Import propre. Avec les 5 vérifications non atteintes de `test_chapitre_2004` : 2 729.

`test_chapitre_2004` lancé seul : branche 680 s, `main` 634 à 643 s (limite 700 s).

### Périmètre

35 fichiers, conformes au tableau du plan. `test_interface.gd` : les 3 seules lignes du carnet (8 vers 9). `panneau_banque.gd` : `ordre_courant()` seulement. `etat_partie.gd` : `produits_achetables()` seulement. `project.godot` : version seule. Worktree propre, `.uid` commités. Seul écart : `tests/niveaux.txt` ne figure pas au tableau (2 lignes pour `test_ordre_actions`, sans risque).

### Critères d'acceptation

- [x] **CA-L1** : 5 lignes `PASSAGE` (8, 10, 11, 12, 13 produits, tous visibles et vendables). Test L1.1 reproduit rouge sur une copie de `main` (9 KO : or absent aux passages 1977>1984 et 1984>1989).
- [x] **CA-L2** : C-CARNET vert ; sans `or` dans `1984/banque.json` (sur copie), rouge et nomme 1984 et « or ».
- [x] **CA-L3** : au commit 2 (`70d7712`), `test_reference_1984` 35 OK avec la référence de `main`.
- [x] **CA-L4** : 6 lignes `ORDRE` à 200/200.
- [x] **CA-L5** : garde-fous recalculés depuis `-- --journal` : cartes 7,94 ; abandons 45 de fenêtre + 5 de projet ; pauses 25,00 ; D02 au plus tard au mois 6 (07/1984) ; D06 avant D05 34/34. Or 1984 : 178/200 au mois 8, 200/200 au mois 11. 1999 : 189/200 au mois 20, max 23. CA-L6 : 33 / 8 / 0, moyenne 8,09. R-MIROIR vert. Titres de 13 à 50 sur 200, `bon_pere` 15. md5 des cours `bee84d50de21f60dc1df7bdadf324533` (P1 et P0).
- [~] **CA-L6** : 0 KO, 0 erreur de script, mais 1 étape arrêtée au délai (m1).
- [x] **CA-L7** : vérifié avec de vraies sauvegardes écrites par le code de `main`. D05 vue, D06 pas encore : D06 arrive en 06/1986, rien n'est rejoué. Fenêtre D05 ouverte : voir m3. L'inverse (D06 vue sans D05) n'existe pas en 0.9.
- [x] **CA-L8** : `git status` propre.

Cas du joueur avec une vraie sauvegarde 0.9 (départ 1977, or acheté en 1980, sauvée en 01/1985 où `main` ne liste pas l'or) : reprise sur la branche, l'or est au carnet, achetable et vendable.

### Valeurs recalées : aucune régression masquée

- `test_canaux` (REF_20) : 18 OK au commit 2 avec les anciennes valeurs, donc le changement vient du seul ordre actions / SICAV.
- `test_fragments` : au commit 2, seuls les md5 bougent. Comparaison clé par clé des 20 parties `main` / commit 2 : seul `historique` diffère, et uniquement par `rang` / `total` des cartes (l'or au carnet).
- `test_foyer`, `test_projets`, `recette/test_recette_rue` : même couple 154 150,58 F / 401,30 F, 14 interruptions inchangées.
- `bon_pere` à 7 % (lot_14.md §9) : mesuré 15 pour un plancher de 14, marge d'une partie. `apprenti` est à 50/200, au plafond exact.

### Anomalies (toutes mineures)

**m1. `test_chapitre_2004` à la limite du délai.** Reproduire : série complète avec `-Delai 700`. Attendu : tout vert. Constaté : arrêt à 700 s après 34 OK. Le test n'a pas de `delai=` dans `tests/niveaux.txt` ; la marge était déjà faible sur `main` (634 s). La branche mesure 680 s en une seule prise, soit environ 7 % de plus, sans cause identifiée. Proposition (dev-logique) : `test_chapitre_2004 lourd 2004 delai=1400`.

**m2. Le carnet de 1989 change de présentation (effet de bord non prévu au plan).** L'ajout de `or` porte ce chapitre à 10 produits, au-delà du seuil de 9 : la grille passe en mode « produits vus seulement » (4 colonnes au PC). Reproduire : départ 1989, ouvrir la Banque en 06/1990. Attendu d'après `main` : grille 3 x 3 avec la silhouette « ? Une enveloppe pour les actions » (PEA). Constaté : plus aucune silhouette ; d'après le code (`panneau_banque.gd` l. 141-151), un début de partie en 1989 n'affiche que les produits déjà présentés. Rien ne déborde au PC ni au téléphone 1280 x 720 ; au téléphone, un 10e produit vu fera défiler la grille. **À arbitrer par le chef de projet** (accepter, ou relever le seuil / garder les silhouettes).

**m3. Sauvegarde 0.9 faite fenêtre SICAV ouverte.** Reproduire : sauver sur `main` avec D05 à l'écran (02/1986), reprendre sur la branche. Constaté : la SICAV passe avant les actions et son nouveau texte dit « Les actions, vous les connaissez » alors qu'elles n'ont pas été présentées. La suite est correcte (D06 en 06/1986). Fenêtre très étroite.

**m4. Journal du re-gel.** `pref_g19` passe du rang 3 au rang 2, non signalé dans `reference_1984.md`.

### Observations (sans action demandée sur la branche)

- Pour la branche interface : `modale_releve_fin.gd` compte encore « Produits découverts » avec `ordre_carnet()` au dénominateur et `nb_decouverts()` (désormais sur `carnet()`) au numérateur ; prévu par CA-I5.
- Pour le banquier : le nouveau texte D05 (conforme au plan) ne dit plus l'horizon « 8 à 10 ans » ni le « + 50 % » possible.
- `Banquier.carnet()` coûte 0,5 à 0,8 ms par appel sur ce PC, appelé plusieurs fois à chaque rafraîchissement du carnet : sans effet visible ici, non mesuré sur téléphone.
- 1994 : des produits présentés jusqu'au mois 25 ; même répartition que sur `main`.

### Non vérifié

Vrai téléphone ; ressenti en mouvement ; séries de captures (réservées à la recette finale sur `main`) ; export 0.9.1 ; parties jouées à la main au PC (§5 étape 4) ; carnets de 1994 à 2004 à l'écran (contrôlés par les tests, pas relus en image).

## Partie logique, passage 2, recette courte (2026-12-12)

Branche `lot/14-logique`, commit testé `9055f0b` (correctifs m1 et m4, lot_14.md §10).

### Verdict : **OK** pour le push

- **Périmètre** (depuis 37a9f3a) : 2 fichiers, `godot/tests/niveaux.txt` (1 ligne) et `docs/lots/reference_1984.md` (2 lignes ajoutées). Aucun code, aucune donnée, aucun test modifié.
- **m1 corrigée** : `tests.ps1 -Filtre test_chapitre_2004`, sans `-Delai` (défaut 120 s) : 39 OK, 0 KO, 0 erreur de script, « TOUT EST PROPRE » en 676 s. Le délai de 1 400 s est donc bien lu dans `niveaux.txt`.
- **m4 corrigée** : le journal note `pref_g19` rang 3 vers 2, titre `fourmi` inchangé, conforme à la comparaison des références du passage 1.
- m2 et m3 : hors de ce commit (arbitrées en lot_14.md §10).
- Non rejoué : la série complète (à lancer sur `main` après la fusion).

## Partie interface, recette courte (2026-12-12)

Branche `lot/14-interface`, commit testé `cb7a2bf` (`main` c6f44eb fusionnée).

### Verdict : **OK** pour le push

Aucune anomalie bloquante ni majeure.

### Périmètre
`git diff main...lot/14-interface` : 8 fichiers, tous attribués (`modale_releve_fin.gd`, `onglets_fin.gd` et son `.uid`, scénarios `interface.gd` et `objectif.gd`, `capture_interface.ps1`, `test_interface.gd`, connaissances dev-interface). `principal.gd`, ville, données, `modale_passage.gd` : intacts. `test_ecran.gd` non modifié.

### Tests
- `tests.ps1 -Filtre interface -Delai 700` : 235 vérifications, 0 KO, 0 erreur de script.
- `tests.ps1 -Filtre ecran -Delai 700` (`test_ecran` et `test_heritage_ecran`) : 120 vérifications, 0 KO.
- Recette : `test_recette_fin_titres` 25 OK, `test_recette_rue_ui` 14 OK (parties jouées par `principal.tscn` jusqu'à l'écran de fin).
- Série complète non rejouée (recette courte).

### Captures
- 17 cas d'écran de fin et de carnet en PC 1920 × 1080, 1440 × 648 et 1280 × 720, chaque onglet photographié (copie isolée instrumentée, `user://` à part) ; `fin_6_titres` et `fin_objectif_toit` aussi en 1920 × 1009 et 1152 × 648. Titres : 1, 2, 4, 5 et 6 (4 = départ 1989, forcé dans la copie). Tous à code 0 : 0 débordement, 0 chevauchement, 0 cible sous le seuil, aucun défilement au PC ni sur l'onglet 1.
- Étapes du développeur rejouées sur le worktree (`fin_onglet_1` à `4`, `*_onglet_N`, `fin`, `fin_objectif_partie`, `fin_objectif_serre`, `integrale_saut`) : code 0.
- Images relues (montages) : les quatre onglets sont lisibles, rien de coupé hors défilement permis.
- Vrais clics de souris sur chaque onglet et touches 4, flèches, 1, 2 (événements injectés, PC et 1280 × 720) : le bon onglet s'ouvre, l'écran reste ouvert.

### Rien de perdu
Comparaison du code avec `main` : titres et « pourquoi », records, rue et réplique, foyer (portrait, humeur, deuil, projets et liste), objectif complet, patrimoine, écart Tata Livret, courbe, frais, gains manqués, argent mis de côté, produits, exemple à 20 ans, phrase : tout est présent dans un onglet. Gain : au PC à 5 ou 6 titres, la liste des projets et l'exemple, absents sur `main`, sont de retour. Seule perte : m1.
Chiffres identiques d'un onglet à l'autre (ex. 112 918 € patrimoine, barre VOUS, rang « VOUS » ; 131 653 € Tata).

### Critères
- [x] CA-I1 : 5 formats ; 1, 2, 4, 5, 6 titres. Contrôle porté par les scénarios et `test_interface`, pas par `test_ecran`.
- [x] CA-I2 : onglets au clic et aux touches, `Patrimoine`, `infos_fin` + `onglets` / `onglet`, blocs présents.
- [x] CA-I3 : étapes `fin_onglet_*` présentes et vertes.
- [x] CA-I4 : `fin_*` existantes vertes.
- [x] CA-I5 : or acheté en 1980, au carnet en 1984, « détenu », VENDRE actif (test et capture aux 3 formats) ; « Produits découverts » sur `Banquier.carnet(e)`.
- [x] CA-I6 : 0 erreur de script ; tests touchés verts.

### Mineures
- m1. Rue éteinte seulement : la mention « VOUS ET TATA LIVRET (TOUT AU LIVRET A) » a disparu. Attendu : la garder au-dessus des 2 barres.
- m2. Écart affiché à 1 € près : partie départ 1984, barres 64 019 € et 79 693 €, écart écrit « 15 673 € » (la soustraction donne 15 674). Arrondi d'euros hérité de `main`, plus visible maintenant que les deux barres sont juste sous le bloc.
- m3. Onglet COMPTES au PC 1920 × 1080 : l'exemple à 20 ans passe à la ligne entre « 1,5 %/ » et « an ».
- m4. Téléphone, onglets TITRES (5 ou 6 titres) et RUE · FOYER : la suite n'est signalée que par une barre de défilement fine, avec une rangée coupée à mi-texte en 1280 × 720. Défilement permis par le plan ; à juger par le joueur.

### Non vérifié
Vrai téléphone et défilement au doigt ; ressenti en mouvement (roulement, animation des barres) ; étapes `integrale` et `fin` (elles s'arrêtent à la carte de passage de 1989 sans atteindre l'écran de fin, scénarios inchangés par le lot) ; série de captures complète ; export.

## Partie interface, passage 2, recette courte (2026-12-12)

Branche `lot/14-interface`, commit testé `0f9c6a6` (mineures m1, m2, m3, arbitrage lot_14.md §11).

### Verdict : **OK** pour le push

- **Périmètre** (depuis cc0f238) : 2 fichiers, `modale_releve_fin.gd` et `test_interface.gd`.
- **Tests** : `interface` 246 OK, `ecran` 120 OK, 0 KO, 0 erreur de script.
- **Captures** : `fin_onglet_1` à `4` et `fin_sans_rue` en 1920 × 1080, 1440 × 648 et 1280 × 720 : code 0, images relues. Onglet 1 vérifié aussi en 1920 × 1009 et 1152 × 648.
- **m1 corrigée** : l'intitulé « VOUS ET TATA LIVRET (TOUT AU LIVRET A) » est au-dessus des 2 barres, rue allumée ou éteinte.
- **m2 corrigée** (cas d'origine rejoué) : 64 019 € et 79 693 €, écart écrit 15 674 € dans le bloc et dans la phrase.
- **m3 corrigée** : « 1,5 %/an » ne se coupe plus au PC ; aucun caractère manquant à l'image.
- **m4** : non corrigée, voulu (§11).
- **Onglet 1 en 1280 × 720** : il tient sans défiler, avec **6 px de marge** dans le cas le plus chargé (départs 1977 et 1984 : record de partie, objectif, phrase sur 2 lignes). Marge des autres cas mesurés : 25 px et plus. Toute ligne ajoutée à cet onglet le ferait déborder.
- Observation : l'écran de fin calcule l'écart sur les montants arrondis ; la pastille « VS LIVRET A » du HUD, assombrie derrière, garde l'écart exact et peut différer de 1 F ou 1 €.
- Non vérifié : vrai téléphone, série complète, export.
