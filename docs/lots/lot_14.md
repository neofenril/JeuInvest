# Lot 14 : retours du joueur sur la 0.9 (version 0.9.1)

> Chef de projet, 2026-12-12. Origine : `docs/10_retours_joueur.md`, section « 2026-12-12 : essai de la version 0.9 » (3 retours, verbatim). Base : `main` af80190 (0.9, 2 656 vérifications).
> **Périmètre strict** : les trois retours, rien d'autre. Aucune nouvelle période (décision du joueur : on s'arrête à la 0.9 pour la tester). Les mineures ouvertes de la 0.9 restent au backlog.

## 0. Les trois retours et le diagnostic

### 0.1 Retour 1 : « présenter les actions individuelles AVANT la SICAV »
« Car la SICAV est en quelque sorte un regroupement de ces actions. » Aujourd'hui, partout, la SICAV passe avant les actions :
- file d'accueil du monde : `regles.json > accueil > ordre` = `livret, pel, or, emprunt, av, sicav, actions, pea, scpi, etf_cac40` (sert aux départs 1977, 1989, 1994, 1999, 2004 et à chaque passage de chapitre) ;
- chapitre 1984 (suite à déclencheurs) : `banquier.gd` `verifier()` l. 295-304 et `dates_connues()` l. 538-541 enchaînent D05 (SICAV) puis D06 (actions, « après la SICAV ») ; textes D05/D06 de `1984/banque.json` (D06 : « Après la SICAV, les actions en direct… alors que la SICAV en mélange des dizaines ») ;
- carnet : `ordre_carnet` des 6 chapitres met `sicav` avant `actions` ;
- comparaisons : `compare: ["sicav"]` sur les présentations d'actions (D06, B3 de 1989, NB1 de 1994, présentation du monde des actions) : la SICAV n'étant plus vue avant, il faut une autre référence ;
- la SICAV hors 1984 n'a pas de texte de présentation propre (`produits.json > sicav > presentation` = "D05", chaîne : hors 1984, la carte reprend la fiche).

Règle du joueur rappelée (2026-12-09) : les présentations sont **relatives à la date de départ**, jamais à dates fixes, et le joueur voit chaque présentation de produit quel que soit son départ.

### 0.2 Retour 2 : « J'ai placé de l'or en 1980 et quand j'arrive à la seconde période, l'or disparaît de la liste des produits »
**Cause trouvée (lecture du code et des données, à reproduire par un test avant correction) :**
- Le carnet de la banque (`panneau_banque.gd` `ordre_courant()`, l. 195-209) n'affiche que `Banquier.ordre_carnet()` = `banque.json > ordre_carnet` **du chapitre actif**, plus, en repli, les lignes détenues **de type `action`** seulement.
- `ordre_carnet` de `1977/banque.json` contient `or` ; ceux de **`1984/banque.json`** (8 produits) et de **`1989/banque.json`** (9 produits) **ne le contiennent pas** (oubli au lot 12 « or dès 1984 » : seule la file d'accueil a été changée). 1994, 1999, 2004 le contiennent.
- L'or est de type `sicav` (`suit: "or"`), donc le repli « action détenue » ne le rattrape pas : au passage 1977 → 1984, la tuile disparaît. La ligne `joueur.lignes["or"]` reste dans le patrimoine (calcul intact) mais le joueur ne peut plus la voir ni la vendre au carnet.
- Même défaut, conséquences secondaires : `EtatPartie.produits_achetables()` (l. 220-226) et `Banquier.nb_detenus()/nb_decouverts()` itèrent aussi `ordre_carnet()` : en 1984-1993, l'or **présenté par la file d'accueil** (départ 1984 ou 1989) n'est ni au carnet ni achetable ; l'or détenu ne compte pas dans « produits détenus » (déclencheur de D03) ni dans « Produits découverts x/y » de l'écran de fin.
- Autres produits, autres passages (vérifié sur les 6 `ordre_carnet`) : 1977 → 1984 : seul `or` manque ; 1984 → 1989 : `or` absent des deux ; 1989 → 1994, 1994 → 1999, 1999 → 2004 : aucun produit ne manque (les titres nommés, absents de 1994, sont rattrapés par le repli « action détenue »). La cause est générale (une liste par chapitre sans garde-fou) : la correction doit l'être aussi.

### 0.3 Retour 3 : « Écran de récap trop d'infos, prévoir plusieurs onglets »
- Écran visé : **l'écran de fin de partie** (`modale_releve_fin.gd` `fin_demo()`, 1 à 6 plaques de titre, foyer, objectif, rue, comparaison Tata, patrimoine, 2 records, courbe, frais, produits, exemple 20 ans, projets).
- La **carte de passage** de chapitre (`modale_passage.gd`) n'a que 3 repères (patrimoine, écart Tata, rang), la promesse et « Ce qui vous attend » : déjà sobre, **non touchée** (défaut). Question posée au joueur dans les notes de la 0.9.1 (Q-J1, §7) ; s'il la vise aussi, mini-lot ensuite.

## 1. Mode

Deux branches en parallèle (2 développeurs actifs), fichiers disjoints :

| Branche | Développeur | Worktree | Contenu |
|---|---|---|---|
| `lot/14-logique` | dev-logique | `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot14-logique` | retours 1 et 2, re-gel n° 3, version 0.9.1 |
| `lot/14-interface` | dev-interface | `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot14-interface` | retour 3 (onglets de l'écran de fin) |

dev-ville : aucune tâche. Mise en place (coordinateur) : committer ce plan sur `main`, puis `git worktree add -b lot/14-logique ..\JeuClaude_lots\lot14-logique main` et idem `lot/14-interface` ; `--import` dans chaque worktree ; vérifier que `tests.ps1` et `capture_interface.ps1` trouvent Godot depuis le worktree (`trouver_godot.ps1`).

## 2. Attribution des fichiers (chemins relatifs à `godot/`)

| Fichier | Propriétaire au lot 14 |
|---|---|
| `data/regles.json`, `data/produits.json`, `data/chapitres/*/banque.json` (les 6) | dev-logique |
| `scripts/logique/banquier.gd`, `scripts/logique/etat_partie.gd` (`produits_achetables` seulement), `scripts/logique/strategie_test.gd` (commentaires seulement, si besoin) | dev-logique |
| `scripts/ui/panneau_banque.gd` : **fonction `ordre_courant()` seulement** (prêt) | dev-logique |
| `tests/test_*.gd` sauf `test_interface` et `test_ecran` ; nouveaux `tests/test_passages_produits.gd`, `tests/test_ordre_actions.gd` ; `tests/donnees/**` si un test l'exige | dev-logique |
| `tests/recette/*.gd` : **valeurs de référence seulement** (règle de `lot_13_fin.md` §0), chaque valeur listée au journal | dev-logique |
| `docs/lots/reference_1984.md` (journal du re-gel n° 3) | dev-logique |
| `export_presets.cfg` (0.9.1) ; `project.godot` **ligne `config/version` seule** (prêt) | dev-logique |
| `scripts/ui/modale_releve_fin.gd`, nouveau `scripts/ui/onglets_fin.gd` (sans `class_name`, ou `class_name OngletsFin` s'il est réutilisé), `scripts/ui/style.gd` si un style d'onglet manque | dev-interface |
| `tests/test_interface.gd`, `tests/test_ecran.gd`, `scripts/outils/scenarios/interface.gd`, `scripts/outils/scenarios/objectif.gd`, `outils/capture_interface.ps1` | dev-interface |
| `docs/lots/lot_14_recette.md`, `tests/recette/` (logique des tests) | testeur |

**Interdits aux deux** : `principal.gd`, `scripts/ville/**`, `sequences.gd`, `juice.gd`, `data/series.json`, `data/periode_*.json`, `data/chapitres/*/marche.json`, `modale_passage.gd`. Un fichier absent du tableau est interdit.

## 3. Interfaces

- **Nouveau** `Banquier.carnet(e: EtatPartie) -> Array` (dev-logique) : ids de produits à montrer au carnet à la date jouée, dans l'ordre. Règle : l'`ordre_carnet` du chapitre (sans série cachée ; un produit non achetable à la date n'y reste que s'il est détenu, en compte-titres ou en PEA), **puis tout produit détenu ou déjà présenté (`presente`) absent de cet ordre**, hors série cachée, dans l'ordre de `regles.json > accueil > ordre` puis du catalogue. Un produit détenu ou présenté **ne disparaît jamais** du carnet, quel que soit le chapitre.
- `panneau_banque.gd` `ordre_courant()` devient `return Banquier.carnet(e)` (dev-logique, prêt d'une fonction).
- `EtatPartie.produits_achetables()`, `Banquier.nb_detenus()`, `Banquier.nb_decouverts()` itèrent `Banquier.carnet(e)` (ou une variante sans filtre d'achat), plus `ordre_carnet()`.
- `Banquier.ordre_carnet()` reste (données brutes du chapitre, lue par des tests).
- **Écran de fin** : l'interface reste en lecture seule ; aucun champ nouveau n'est demandé à la logique (`Bilan.calculer` inchangé). `modale_releve_fin.gd` garde le nœud `Patrimoine`, les clés de `infos_fin` existantes (tests de recette) et ajoute `infos_fin["onglets"]` (liste des onglets affichés) et `infos_fin["onglet"]` (onglet courant). Pour le compte « Produits découverts x/y », dev-interface utilise `Banquier.carnet(e).size()` **après** `git merge main` (§5, étape 3) ; avant, ligne inchangée.
- Sauvegarde : **aucun changement de format**. Les ids D05 (SICAV) et D06 (actions) de 1984 sont **gardés** (captures, stratégies, historique, sauvegardes) : seul l'ordre de la suite change.

## 4. Tâches

### 4.1 dev-logique : `lot/14-logique` (4 commits, dans cet ordre)

**Commit 1 : le bug de l'or (retour 2), sans effet sur la référence.**
- L1.1 Test qui reproduit d'abord le défaut (rouge sur `main`, nommé dans le compte rendu) : partie départ 1977, or acheté en 1980, passage à 01/1984 : `or` absent du carnet.
- L1.2 Ajouter `or` à `ordre_carnet` de `1984/banque.json` et `1989/banque.json` (1984 : 9 produits, grille 3 × 3). Mettre à jour `_ordre_carnet`.
- L1.3 `Banquier.carnet(e)` (§3) ; `ordre_courant()`, `produits_achetables()`, `nb_detenus()`, `nb_decouverts()` branchés dessus.
- L1.4 **`test_passages_produits.gd`** (neuf) : pour **chacun des 5 passages** (1977→1984, 1984→1989, 1989→1994, 1994→1999, 1999→2004), au dernier mois du chapitre N : rendre présentés et détenus **tous** les produits non cachés achetables à cette date (livret, PEL, emprunt, AV, SICAV, SICAV monétaire, actions, SCPI, or, PEA et sa ligne, ETF, selon la date), plus un titre nommé détenu via le jeu d'essai si la date l'autorise ; passer au chapitre N+1 ; vérifier pour chaque produit : présent dans `Banquier.carnet(e)`, `Banquier.detenu` vrai, `presente` vrai, valeur inchangée au passage (même mois de marché), **vente possible** (`devis_vente` ok pour les lignes ; retrait/rachat/revente/clôture pour livret, AV, emprunt, PEL), et achetable s'il l'est à la date. Ligne imprimée par passage : `PASSAGE 1977>1984 produits=N detenus_visibles=N vendables=N`.
- L1.5 `test_contrat_chapitres` : nouvelle règle C-CARNET : pour tout chapitre, `ordre_carnet` ⊇ (`ordre_carnet` du chapitre précédent, hors titres nommés après leur `fin`) et contient tout produit de `accueil.ordre` + `sans_pause` disponible pendant le chapitre ; message nommant le chapitre et le produit manquant.
- L1.6 Mettre à jour les tests qui figent la taille 8 du carnet de 1984 (`test_demo` l. 151 et 159, `test_generique_13` l. 103-104) : 9 avec l'or.
- **Garde-fou** : `test_reference_1984` **inchangé au bit** (aucune stratégie de test n'achète d'or ; si la référence bouge, point d'arrêt et cause écrite).

**Commit 2 : la suite de 1984 exprimée en produits vus, sans effet sur la référence.**
- L2.1 Dans `verifier()` et `dates_connues()`, les conditions de la suite 1984 (`_vu("D01")`, `_vu("D02")`, `_vu("D03")`…) deviennent « produit vu » (`presente(e, "livret")`, `"pel"`, `"emprunt"`…), pour qu'un joueur venu de 1977 (produits vus sous `R_*`) ne bloque jamais la suite. Équivalent pour un départ 1984 : `test_reference_1984` **inchangé au bit**, sinon point d'arrêt.

**Commit 3 : les actions avant la SICAV (retour 1), re-gel n° 3 de la référence 1984.**
- L3.1 `regles.json > accueil > ordre` : `livret, pel, or, emprunt, av, actions, sicav, pea, scpi, etf_cac40`.
- L3.2 Suite de 1984 : D06 (actions) prend la place de D05 : proposé une fois l'emprunt d'État vu, condition `taux_fixe_depuis_mois` 6 ou échéance 25 ; D05 (SICAV) vient ensuite : une fois les actions vues et (assurance-vie vue ou aucune naissance prévue), condition `actions_depuis_mois` 3 (actions détenues depuis 3 mois) ou échéance 31. `declencheurs` de `1984/banque.json` réécrits en conséquence (clés et `_echeance` commentées) ; `dates_connues()` suit exactement la même règle. `accueil.apres.scpi` reste `actions` (la SCPI suit les actions, comme avant).
- L3.3 Textes (≤ 60 mots, aucun conseil, testés ; relecture du banquier non bloquante, signalée dans le compte rendu) :
  - D06 (1984), point de départ : « Votre {produit_fixe} vous rapporte {taux_fixe} %, garanti. Une action, elle, ne garantit rien : c'est un morceau d'une seule entreprise, Peugeot, L'Oréal, Michelin… Vous touchez ses dividendes, mais son cours peut chuter seul. Chaque ordre coûte 1,3 %, au moins 50 F : sur {m}, {courtage_m}. » ; `compare` : `["emprunt", "pel", "livret"]`.
  - D05 (1984), point de départ : « Les actions, vous les connaissez : une seule entreprise peut chuter seule. La SICAV actions en regroupe des dizaines : avec {m}, vous possédez un petit morceau de chacune, choisies par un gérant. Le risque est réparti, pas supprimé : − 30 % en 1974. Comptez {frais_m} de droits d'entrée et 1,5 % de frais par an. » ; `compare` : `["actions", "emprunt", "pel", "livret"]`. Le `plus` de D05 et de D06 relu pour ne plus dire « après la SICAV ».
  - Présentation du monde de la SICAV (`produits.json > sicav`) : texte qui s'appuie sur les actions (même idée, sans variable si le moteur ne les rend pas pour une présentation du monde), utilisée hors 1984 ; `presentation_de("sicav")` doit toujours rendre D05 en 1984.
  - Actions : `compare` sans `sicav` en tête (B3 de 1989, NB1 de 1994, présentation du monde) ; `plus` du monde : « répartir sur plusieurs entreprises l'atténue : c'est ce que fait une SICAV » (plus de « passer par une SICAV » avant qu'elle soit présentée).
- L3.4 Carnet : `actions` juste avant `sicav` dans l'`ordre_carnet` des 6 chapitres (1984 : `livret, pel, or, emprunt, av, actions, sicav, sicav_monetaire, scpi`).
- L3.5 **`test_ordre_actions.gd`** (neuf) : pour les **6 départs** × 200 graines P-REF, parties jusqu'à la fin : la présentation des actions précède celle de la SICAV dans **100 %** des parties (et dans chaque partie qui traverse un passage) ; chaque produit de la file est présenté **une fois** et au moins une fois avant la fin de sa fenêtre ; aucun texte vu ne contient « Après la SICAV » ; ligne `ORDRE depart=AAAA actions_avant_sicav=200/200`.
- L3.6 **Re-gel n° 3** : un commit dédié qui régénère `test_reference_1984`, journal « re-gel n° 3 (lot 14, actions avant la SICAV) » dans `reference_1984.md` : parties changées, mois de D05/D06 avant/après, Δ patrimoine, références de recette recalées (valeurs seulement, listées).
  **Garde-fous (identiques à tous les niveaux ; un seul manquant = point d'arrêt, me prévenir, pas d'assouplissement)** :
  - 34 parties de référence : cartes par partie **≥ 7,85** (moyenne), abandons **≤ 48**, pauses **24-26** ;
  - PEL (D02) présenté au plus tard en **07/1984** dans **100 %** (200 graines P-REF et 120 parties de `test_cadence`) ;
  - or 1984 : mois ≤ 8 dans **≥ 85 %**, ≤ 11 dans **100 %** (toute partie au-delà de 8 a la naissance au mois 9), après D02 **100 %**, avant D03 **≥ 90 %** ;
  - 1999 : tout produit ≤ mois 20 dans **≥ 93 %**, ≤ mois 24 dans **100 %** ;
  - CA-L6 (`test_projets`) : ≤ 34 parties sous 8 cartes, ≤ 10 à 6, aucune à ≤ 5, moyenne ≥ 7,5 ;
  - R-MIROIR (`test_revenus_subis` CA-J2) inchangé (Matelas au centime, Tata en francs au centime, points par événement 0,25 / 0,75 / 0,75 / 1,0, signe 20/20) ;
  - titres : chaque titre 3-25 % (exclusions motivées existantes seulement) ;
  - **cours** : 1977-2008 identiques au bit (le lot ne touche aucune donnée de marché) ; md5 des 13 séries 1978-2003 = `bee84d50de21f60dc1df7bdadf324533`, affiché dans le compte rendu.

**Commit 4 : version 0.9.1.** `export_presets.cfg` (version 0.9.1, code suivant) et `project.godot config/version` = 0.9.1.

**CA-L (vérifiés par le testeur)** :
- CA-L1 `test_passages_produits` vert : 5 lignes `PASSAGE`, chaque produit visible, détenu, vendable ; le test L1.1 était rouge sur `main` (preuve dans le compte rendu : sortie avant/après).
- CA-L2 `test_contrat_chapitres` C-CARNET vert ; en retirant `or` de `1984/banque.json` à la main, il devient rouge en nommant 1984 et `or` (le testeur fait l'essai et remet le fichier).
- CA-L3 commits 1 et 2 : `test_reference_1984` identique à `main` (diff vide du fichier de référence entre `main` et le commit 2).
- CA-L4 `test_ordre_actions` : 6 lignes `ORDRE` à 200/200.
- CA-L5 garde-fous du re-gel n° 3 tous tenus, valeurs mesurées imprimées et recopiées dans le journal.
- CA-L6 `tests.ps1 -Recette -Delai 700`, niveau complet, **seul Godot sur la machine** : 0 KO, 0 erreur de script, vérifications ≥ 2 656 (+ les nouvelles).
- CA-L7 Sauvegarde 0.9 en cours de 1984 (D05 vue, D06 pas encore, et l'inverse) : reprise sans erreur, aucune présentation rejouée, D06 finit par venir.
- CA-L8 `git status` propre, `.uid` des nouveaux tests commités.

### 4.2 dev-interface : `lot/14-interface` (retour 3)

Écran de fin en **4 onglets**, au-dessus d'un en-tête fixe (« DÉCEMBRE 2008 · TRENTE-DEUX ANS DE LA VIE DE GÉRARD ») et sous lequel les boutons **REJOUER AUTREMENT / QUITTER restent toujours visibles**. L'écran s'ouvre sur le 1er onglet.

| Onglet | Libellé PC / téléphone | Contenu |
|---|---|---|
| 1 | L'ESSENTIEL / ESSENTIEL | **Patrimoine** en grand (chiffre qui roule) ; **écart face à Tata Livret** : 2 barres VOUS / TATA LIVRET + bloc de comparaison (écart en % et en F/€) ; **record de partie** (« NOUVEAU RECORD ! » ou rappel du record ; « hors record » si rejouée) ; verdict de l'objectif sur **une ligne** (pastille ✓ ~ !) ; phrase de synthèse. Rien d'autre. |
| 2 | VOS TITRES / TITRES | Plaques des titres d'époque (1 à 6) avec leur « pourquoi », record de chapitre sous chaque plaque, « NOUVEAU DANS LA COLLECTION ». |
| 3 | LA RUE ET LE FOYER / RUE · FOYER | Classement de la rue (4 barres) et réplique du voisin ; le foyer (portrait, humeur, deuil s'il y a lieu) ; projets réalisés et leur liste ; bloc complet de l'objectif (étapes). |
| 4 | VOS COMPTES / COMPTES | Courbe de la partie ; argent mis de côté ; frais payés et gains manqués ; produits découverts / utilisés ; exemple « 20 ans à 7 % ». |

Règles :
- Onglet sans contenu masqué (pas de titre : 3 onglets ; pas de rue : l'onglet 3 garde le foyer). Une pastille « NOUVEAU » sur l'onglet TITRES si un titre entre dans la collection, et sur L'ESSENTIEL rien (le record y est déjà).
- Changement d'onglet : toucher / clic, touches ← → et 1-4 au PC ; cibles ≥ `Ecran.cible_min` au téléphone ; l'onglet courant est marqué (couleur ACCENT + soulignement), jamais par la couleur seule.
- Animations (roulement du patrimoine, barres) : jouées à la première ouverture de leur onglet seulement.
- Texte avec chiffre en Atkinson ; téléphone : polices ≥ 24 px (règle de la 0.6.1).
- **L'ESSENTIEL ne défile jamais**, à aucun format. Les autres onglets : sans défilement au PC (1920 × 1080, 1920 × 1009, 1152 × 648) ; au téléphone, défilement vertical permis dans la zone de l'onglet seulement (onglet 2 à 6 titres), barre d'onglets et boutons fixes.
- Plus de mise en page « serre » / « dense » sur un seul écran si les onglets la rendent inutile : simplifier, sans perdre d'information (tout ce qui est affiché aujourd'hui l'est encore dans un des 4 onglets).

**CA-I (vérifiés par le testeur)** :
- CA-I1 Aux 5 formats (PC 1920 × 1080, 1920 × 1009, 1152 × 648 ; téléphones 1440 × 648 et 1280 × 720) et pour 1, 2, 4, 5 et 6 titres : rien hors écran, aucun chevauchement, onglet 1 sans défilement (contrôle « panneau de fin dans l'écran » de `test_ecran` étendu à chaque onglet).
- CA-I2 `test_interface` : chaque onglet s'ouvre (clic et touches), le nœud `Patrimoine` existe, `infos_fin` garde ses clés + `onglets` / `onglet` ; aucune information perdue (liste des blocs présents dans l'union des onglets = liste d'avant le lot, vérifiée par nom de nœud).
- CA-I3 Captures (`capture_interface.ps1`, étapes nouvelles `fin_onglet_1` à `fin_onglet_4` sur le scénario `fin_6_titres`, et `fin_onglet_1` sur `fin_titre`, `fin_sans_titre`, `fin_sans_rue`, `fin_hors_record`, `fin_objectif`) aux 3 formats de test (PC 1920 × 1080, 1440 × 648, 1280 × 720), relues par le développeur.
- CA-I4 Étapes existantes `fin_*` (fin_1988, fin_1993, fin_5_titres, fin_6_titres, fin_objectif_*) toujours vertes.
- CA-I5 Après `git merge main` (logique fusionnée) : « Produits découverts x/y » utilise `Banquier.carnet(e)` ; `test_interface` ajoute : départ 1977, or détenu, passage 1984 : tuile « détenu » de l'or au carnet avec VENDRE actif ; capture `carnet_or_passage` (PC + 1280 × 720).
- CA-I6 0 erreur de script ; `tests.ps1` vert (recette courte : tests + étapes touchées).

## 5. Ordre

1. Coordinateur : plan commité sur `main`, 2 branches et worktrees (§1). Lancer **dev-logique ∥ dev-interface**.
2. `lot/14-logique` livré → testeur (recette `lot_14_recette.md`, partie logique, `-Recette` complet, seul Godot sur la machine : prévenir dev-interface de ne rien lancer pendant ce temps) → OK → push → ma validation → fusion `--no-ff` dans `main`, tests relancés, push.
3. `lot/14-interface` : `git merge main` (CA-I5 ne se fait qu'après), recette courte du testeur → OK → push → validation → fusion `--no-ff`, tests relancés, push.
4. Avant l'export : **recette complète** sur `main` : `tests.ps1 -Recette -Delai 700` ; `capture_interface.ps1 -Serie` et `capture_ville.ps1 -Serie` (seules sur la machine) aux 3 formats ; parties jouées au PC : départ 1977 avec or acheté en 1980 jusqu'en 1994 (or visible et vendable à chaque passage), départ 1984 et départ 1999 (actions avant SICAV) ; exe vérifié (`--etape=titre|reprise|raccourcis`), sauvegarde 0.9 relue. Puis exports 0.9.1 (exe + APK).

Charge estimée : dev-logique ≈ 3-4 j (dont re-gel ≈ 1,5 j), dev-interface ≈ 2-3 j, testeur 2 passages + recette complète.

## 6. Points d'arrêt (me prévenir, ne pas trancher seul)
- `test_reference_1984` qui bouge aux commits 1 ou 2.
- Un garde-fou du re-gel n° 3 manqué (§4.1 L3.6), en particulier cartes < 7,85 ou PEL après 07/1984.
- Une partie où la SICAV passerait avant les actions (cas limite : actions plus disponibles, file pleine) : décrire le cas.
- Un écran de fin qui ne tient pas en 4 onglets sans défilement de L'ESSENTIEL.

## 7. Questions au joueur (dans les notes de la 0.9.1, non bloquantes)
- Q-J1 La **carte de passage** de chapitre (3 repères + « ce qui vous attend ») est-elle aussi trop chargée ? Défaut : non touchée.
- Q-J2 Les 4 onglets (L'ESSENTIEL, VOS TITRES, LA RUE ET LE FOYER, VOS COMPTES) vous conviennent-ils ?
- Information : en 1984, la SICAV est désormais présentée quelques mois après les actions (au lieu d'avant) ; l'or reste au carnet à chaque passage de chapitre, et il est maintenant au carnet dès 1984 pour les départs 1984 et 1989 (il en manquait aussi).

## 9. Arbitrage (2026-12-12) : échéance de D05 au re-gel n° 3

Point d'arrêt de dev-logique (commit 3, arbre de travail à 29, non commité). Mesures sur la population de référence (34 parties) et P-REF (200 graines) :

| échéance D05 | abandons | cartes | bon_pere /200 |
|---|---|---|---|
| 25 | 63 | 7,41 | 21 |
| 27 | 65 | 7,35 | 21 |
| 29 | 65 | 7,35 | 21 |
| **31** | **45** | **7,94** | **15** |
| 32 | 47 | 7,88 | 13 |
| 33 | 46 | 7,91 | 12 |
| 35 | 58 | 7,56 | 12 |

**Décision : option 1. On garde l'échéance 31 (celle du plan) et le plancher de « bon père » passe de 8 % à 7 % (≥ 14/200) dans CA-R2.**
- Raisons : les cartes par partie (≥ 7,85) et les abandons (≤ 48) mesurent le rythme, c'est-à-dire le premier objectif du jeu (« on s'ennuie un peu ») ; 29 les casse nettement (7,35 / 65), car la SICAV tombe sur le créneau de la carte S5. À 31, tous les autres garde-fous tiennent. La baisse de « bon père » (21 → 15) a une cause mécanique et voulue : la SICAV, désormais présentée après les actions, est détenue moins longtemps. C'est la conséquence directe de la demande du joueur, pas une dérive. À 7,5 %, le titre reste fréquent, loin au-dessus du plancher général de 3 %.
- Option 2 refusée : ces deux seuils ont été arbitrés le 2026-12-11 sur décision écrite et ne bougent pas pour un réglage.
- Option 3 refusée pour ce lot : un levier hors plan (D06, fenêtre S5) relancerait toute la calibration de 1984 (naissance, or, PEL) pour un seul titre.
- Correction de mon plan : le garde-fou « titres 3-25 % » du §4.1 L3.6 oubliait la bande propre de « bon père » (8-25 %, lot 08b). Elle devient **7-25 %**, et seulement elle.
- Marge faible (15 pour un plancher à 14) : si un changement ultérieur fait passer « bon père » sous 14/200, c'est un point d'arrêt, pas un nouvel assouplissement.

**Consigne pour dev-logique (`lot/14-logique`, commit 3)** :
1. `data/chapitres/1984/banque.json` > `declencheurs` > `D05` : `echeance` **31** (remplace 29 dans l'arbre de travail) ; mettre à jour `_echeance` ou le commentaire en citant ce §9.
2. `tests/test_titres_mesures.gd` l. 137, CA-R2 : `bp >= 16` devient **`bp >= 14`**, libellé « bon_pere entre 7 % et 25 % (14 à 50 sur 200) », commentaire « lot 14 §9 : SICAV après les actions ». Plafond (50) et CA-R3 inchangés. Si un test de `tests/recette/` porte le même plancher (16/200 ou 8 %), même changement, valeur seulement, listé au journal.
3. Relancer **tous** les garde-fous de L3.6 à 31 (PEL ≤ 07/1984 à 100 %, seuils de l'or, 1999, CA-L6, R-MIROIR, cours md5) et imprimer les valeurs.
4. Commit dédié du re-gel n° 3 ; dans `reference_1984.md`, recopier le tableau ci-dessus, la décision et la nouvelle valeur de CA-R2.
5. Ensuite, commit 4 (version 0.9.1) et remise au testeur comme prévu.

## 10. Arbitrage (2026-12-12) : recette logique OK (37a9f3a), 4 mineures

**Fusion de `lot/14-logique` : validée, après le correctif m1 + m4 ci-dessous** (sinon la série sur `main` risque de retomber au délai).

- **m1 : corriger, dev-logique, avant fusion.** `godot/tests/niveaux.txt` : `test_chapitre_2004 lourd 2004 delai=1400` (fichier ajouté au tableau §2 pour dev-logique, régularise aussi l'écart signalé par le testeur). Pas d'enquête sur les +7 % (non bloquant ; à surveiller si un autre test lourd approche le délai).
- **m2 : accepté, aucune correction.** Le mode « produits vus seulement » au-delà de 9 produits est le comportement prévu depuis le lot 10b (D4) et existait déjà en 1989 dès qu'un titre nommé était détenu, comme en 1994-2004. Le joueur a demandé que l'or ne disparaisse pas : c'est fait ; perdre la silhouette du PEA au départ 1989 est le prix acceptable (le PEA reste présenté par la file d'accueil). Relever le seuil toucherait `panneau_banque.gd` hors `ordre_courant()` (dev-interface, hors périmètre). À vérifier en recette finale : départ 1989, carnet au téléphone 1280 × 720 avec 10 produits vus (défilement).
- **m3 : accepté, aucune correction.** Seules les sauvegardes 0.9 prises avec la SICAV à l'écran sont touchées, la suite reste juste (D06 vient). Noté dans les notes de version 0.9.1.
- **m4 : corriger, dev-logique, avant fusion.** `docs/lots/reference_1984.md`, journal du re-gel n° 3 : ajouter `pref_g19` rang 3 → 2 (cause : ordre actions / SICAV).

Circuit : 1 commit sur `lot/14-logique` (ces 2 fichiers seulement) → recette courte du testeur (périmètre, `test_chapitre_2004` via `tests.ps1` avec le délai lu dans `niveaux.txt`, journal relu) → push → fusion `--no-ff` dans `main`, `tests.ps1 -Recette -Delai 700` sur `main` → push. Puis dev-interface (§5 étape 3). Observation du testeur sur le texte D05 (horizon « 8 à 10 ans » disparu) : transmise au banquier, non bloquante.

## 11. Arbitrage (2026-12-12) : recette interface OK (cc0f238), 4 mineures

**Fusion de `lot/14-interface` : validée après correctifs m1, m2, m3** (un commit de dev-interface sur `lot/14-interface`, fichier `godot/scripts/ui/modale_releve_fin.gd`, plus `onglets_fin.gd` / `test_interface.gd` si besoin ; rien d'autre).
- **m1 : corriger.** Règle du plan « aucune information perdue » : remettre l'intitulé « VOUS ET TATA LIVRET (TOUT AU LIVRET A) » au-dessus des 2 barres de L'ESSENTIEL dans tous les cas, rue éteinte comprise. Test : présence du libellé, partie sans rue.
- **m2 : corriger, à l'affichage seulement.** Dans un jeu qui apprend à compter, l'écart écrit doit égaler la différence des deux montants affichés : écart = arrondi(VOUS) − arrondi(TATA), calculé dans `modale_releve_fin.gd` (ne pas toucher `Bilan` ni la logique). Test : cas 64 019 / 79 693 → 15 674 (ou égalité générale sur la partie de test).
- **m3 : corriger.** Espace insécable (ou chaîne sans coupure) entre « % » et « / an » dans l'exemple à 20 ans ; vérifier les autres « %/an » de l'écran. Capture `fin_onglet_4` PC 1920 × 1080 relue.
- **m4 : pas de correction.** Défilement permis par le plan (§4.2) ; question ajoutée aux notes de la 0.9.1 (Q-J3 : « au téléphone, voyez-vous que les onglets TITRES et RUE · FOYER défilent ? »). Si le joueur dit non, mini-lot (indice visuel de suite).

Circuit : commit → recette courte du testeur (tests `interface` + `ecran`, étapes `fin_onglet_1` à 4 et `fin_sans_rue`, aux 3 formats) → push → fusion `--no-ff` → recette complète sur `main` (§5 étape 4) → exports 0.9.1.

## 8. Validation (chef de projet)
- CA-L1 à L8 et CA-I1 à I6 cochés avec preuve dans `lot_14_recette.md` ; journal du re-gel n° 3 relu ; captures des onglets relues (PC et téléphones) ; recette complète avant export verte ; `CLAUDE.md` mis à jour par le coordinateur (version 0.9.1).
