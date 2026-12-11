# Lot 13, vie : recette du testeur

## Passage 1 (2026-12-11) : branche `lot/13-vie`, commit testé c6b5924 (base `lot/13-generique`)

**Verdict : KO** (majeures côté logique : 11 étapes de test en échec hors `test_interface`, 1 erreur de script ; 1 majeure côté interface visible dans les parties jouées).

### 1. Tests : `tests.ps1 -Recette -Delai 700` (3 724 s)
74 étapes, 2 547 vérifications OK, **28 KO, 1 erreur de script, 12 étapes en échec**. Sauvegarde et records du joueur inchangés.
- `test_interface` : 4 KO, les seuls admis, **corrigés sur `lot/13-interface`** : badge « 9+ » après un saut depuis janvier 1986 ; carnet à 9 produits (3 colonnes, 8 cartes) ; carnet à 13 produits ; fiche d'une action « Dividende : versé en mai… ».
- **Autres échecs, non admis (propriétaire logique)** :
  - `test_chapitre_1989` : SCRIPT ERROR `Invalid access to property or key 'd' on a base object of type 'Dictionary'` (`test_chapitre_1989.gd:116`, `_donnees`).
  - `test_10a_bis` (4 KO) : CA-B1 R-CADENCE tenue sur 196 / 200 parties ; CA-B2 titres hors 3-25 % (bon_pere 37,5 % pour Gérard 1984-1993 ; neveu_matelas 2,5 % pour Christine) ; CA-B4 (PEP 01/1990 : attendu notification sans pause).
  - `test_accueil` : « l'or est présenté au mois 8 ou avant dans au moins 90 % » 176/200 (88 %). Le développeur a assoupli ce seuil seulement au niveau branche (5 parties de tolérance) : au niveau complet, le critère de docs/lots/lot_12 n'est plus tenu.
  - `test_chapitre_1999` : « tout produit <= mois 20 dans >= 95 % » 189/200 (94,5 %), tolérance de +2 parties ajoutée seulement hors niveau complet.
  - `test_projets` (4 KO) : CA-L3 (événements de vie devenant notification : 4 dont 2 sans cause R_or/D03), CA-L5 (choix du projet 1 en 03/1984 +-1 mois), CA-L6, CA-L7 (référence 171 614,05 F / 635,76 F / 12 interruptions : ancienne valeur, regélée à 153 634,15 F ailleurs).
  - `test_recette_accueil` (3), `test_recette_foyer` (2 : FO2 « 8 à 10 cartes observées » g22 en a 7 ; dates imposées PEL <= 07/1984), `test_recette_routage` (2 : « repli sur le courrier » projet/gazette), `test_recette_rue` (2 : référence « rue éteinte » 171 614,05 F / 635,76 F / 12 interruptions, non recalée), `test_recette_titres` (3 : « fourmi : épargne 4 (écart 3) = non », RECORD 4 / EGALITE), `test_revenus_subis` (2 : CA-J2 R-MIROIR), et le test de gabarits : `banque.heritage.D08.texte:{donateur_fait}` signalé comme jeton qui n'est ni de Gabarits ni du moteur.
  Plusieurs de ces tests recette sont des tests de développeurs dont les références (171 614,05 F, 8 à 10 cartes, `cartes_min` 5, PEL <= 07/1984, plus de naissance scriptée) n'ont pas suivi le re-gel n° 2.

### 2. Journal de référence 1984 confronté à la réalité
`test_reference_1984` : **35 OK, 0 KO**. `-- --journal` rejoué sur les 34 parties :
- cartes : 270 au total, **7,94 en moyenne** (confirmé) ; pauses 25,09 en moyenne (confirmé) ;
- abandons de créneaux : 50 comptés dans le journal, dont **45 par fenêtre (S2 23, S4 6, S7 5, S10 4, S5 3, S6 2, S3 1, S9 1) et 5 abandons de S10 par projet** : le « 45 » du journal est exact en excluant S10=projet ;
- naissance : mois 9 à 17 (mode 15 pour 16 parties : les 14 parties de graine 7 naissent au mois 14 ou 15) ; S2 (Canal+) est bien le créneau télescopé (23 abandons, avec D04 et D03) : télescopage confirmé.
Compromis 7,94 cartes / 45 abandons accepté par le coordinateur : non compté en KO.

### 3. Assouplissements de tests (liste du journal)
- `test_cadence` 7 à 10 cartes (3 parties sur 120 en ont 7, moyenne 9,10) : acceptable, ne masque rien.
- `test_accueil` or <= mois 11, tolérance 5 parties, et tolérance +2 pour 1999 : **masquent une dérive réelle au niveau complet** (176/200 = 88 % < 90 %, 189/200 = 94,5 % < 95 %), à trancher par le chef de projet (soit accepter officiellement 88 %, soit corriger) ; en l'état le niveau complet est rouge.
- `test_foyer` C06 >= 36/40 : accepté (S4 abandonné parfois).
- `test_logique` CA-12 ignore les mois >= 150 car le joueur « actif » de test fait faillite vers le mois 157 : **à surveiller**, la faillite à 13 ans d'un joueur actif signale que les coûts de la vie ajoutés pèsent lourd ; ne l'attribue pas à un défaut mais mérite une mesure du budget du joueur type.
- `test_titres` `cartes_min` 4 et jumeaux 1/6 : cohérents avec les données.
- Égalité `notif_vie + courrier_vie >= calendrier` : acceptable.

### 4. Parties jouées (harnais fenêtré plein écran 1920x1080, graine 7 ; 1977 aussi graine 9)
Durées : 1984 271 s, 1989 215 s, 1999 123 s, 1977 923 s (g7) et 324 s (g9). Aucune erreur de script, 0 jeton ou gabarit non résolu à l'écran (3 814, 3 088, 1 762, 4 711 et 4 785 textes vus).
- **Décès observé** (1977 graine 9) : courrier « UN DEUIL », « Votre père nous a quittés, à 52 ans. Votre mère garde la maison et l'usage des biens : votre part viendra plus tard. », « PAYER 1 807 F », juillet 1983 : texte correct. Mesuré sur 12 graines par départ : 1 décès (1977, g9, mois 78) ; 0 en 1984, 1989, 1999.
- **Héritage** : présent dans les calendriers de référence (D08 mois 32 à 45, journal) ; je n'ai pas relu son texte final dans une partie jouée (non vérifié à l'écran, le jeton `{donateur_fait}` du test de gabarits reste à justifier côté données).
- Cours : md5 total des 13 séries `bee84d50de21f60dc1df7bdadf324533` : **identique** à la base du lot 13 générique, cours inchangés.

### 5. Anomalies
**A1 (majeure, logique)** : 11 étapes de test en échec et 1 erreur de script au niveau complet (liste §1) ; références non recalées (171 614,05 F, 8 à 10 cartes, PEL <= 07/1984, `test_chapitre_1989.gd:116` clé `d`), ou seuils de lot 12 non tenus (or mois 8 : 88 %, 1999 : 94,5 %).
**A2 (majeure, interface)** : l'écran de fin à 5 ou 6 titres déborde de l'écran en 1920x1080 : départ 1977 (6 colonnes de titres), panneau large de 2 116 px pour 1 920 : « VOTRE PATRIMOINE 127… » et la bande « VOUS : 1 270 € de moins que… » coupés à droite, bouton QUITTER coupé ; départ 1984 (5 titres) : 1 927 px, patrimoine collé au bord. Contrôle `panneau de fin dans l'ecran` en KO (1984 et 1977). Capture : `img_vie_1977_g7/pc_fin_1977.png`, `img_vie_1984_g7/pc_fin_1984.png` (scratchpad). Le défaut tient au nombre de titres de la partie longue (chapitre 2004), pas à la branche vie.
**A3 (majeure, logique/données)** : jeton `{donateur_fait}` dans `banque.heritage.D08.texte` rejeté par le test de gabarits.

### Mineures
- Décès à 52 ans (père de Gérard né en 1931 : 52 ans en 1983) : plausible mais jeune.
- `test_reference_1984` et le journal comptent 45 abandons par fenêtre + 5 par projet : préciser dans le journal.

### Non vérifié
Héritage vu à l'écran dans une partie jouée ; formats téléphone ; captures de l'écran de fin au téléphone ; décès pour un départ 1984/1989/1999 (aucun sur 12 graines).

## Passage 2 (2026-12-11) : branche `lot/13-vie`, commit testé c6fa1e7 (main 4612fb5 déjà fusionné)

**Verdict : KO (léger)** : une seule anomalie majeure, côté test (`test_interface`, critère CA-VC « 0 KO » non tenu), absente de `main` 4612fb5, causée par le calendrier de vie ; correction d'une ligne de test, tout le reste est conforme. Rien poussé, aucun code modifié.

### 1. Tests : `tests.ps1 -Recette -Delai 700`, niveau complet, seul Godot (4 505 s)
**77 étapes, 2 620 vérifications OK, 1 KO, 0 erreur de script, 1 étape en échec** (`test_interface`, 197 OK + 1 KO). Import propre, aucun `SCRIPT ERROR` / `Parse Error` (relu dans la sortie). Sauvegarde et records du joueur inchangés (records.sav du 27/11, pas de partie_en_cours.sav).
- **Les KO de `test_interface` n'existent pas sur `main` 4612fb5** (copie isolée, 3 lancements : 198 OK, 0 KO, à chaque fois). Sur la branche : 4 lancements, 1 KO (`badge : égal à non_lues()… (1 non lue : SICAV MONÉTAIRE, février 1986)`) ou 2 KO (le même + `précondition : non_lues() > 0`, 0 non lue), selon le lancement. Donc **régression de vie** (voir A1).
- Chiffres du dev à comparer : annoncés 77 étapes / 2 619 OK / 2 KO ; constatés 77 / 2 620 / 1 KO (le nombre de KO varie de 1 à 2 d'un lancement à l'autre).

### 2. Critères du passage 2
- **Cours** : `recette_empreinte_cours.gd`, `TESTEUR_OUVRIR=1` : md5 total des 13 séries (312 cases) = `bee84d50de21f60dc1df7bdadf324533` : **identique**.
- **C1 PEL ≤ 07/1984** : mesure indépendante (200 graines × 2 politiques, `config_demo(g)`, présentation observée) : D02 au mois relatif ≤ 6 dans **400 / 400** (mois 6 : 390, 5 : 5, 4 : 4, 3 : 1). Dans les tests : `test_cadence` CA-FO2 (tolérance retirée) et `test_recette_foyer` FO2 verts. Code relu (`cadence.gd` `_d02_au_mois_suivant`) : aucun tirage ajouté ni retiré.
- **C2 doublon voiture** : `test_espacement_vie` vert : 0 paire sur 200 parties 1977 et 200 parties 1984, régressions nommées (1977 g2, g9, g10, 1984 g5) vertes. Exceptions nommées : **10 paires par départ** (5 % des parties) où un événement aléatoire déjà arrivé précède la panne forcée du krach. **Jugé acceptable (mineure)** : l'aléatoire est déjà joué, la panne forcée est un scénario voulu (« les forcés sont toujours gardés ») ; le joueur peut voir deux « voiture » à moins de 24 mois dans 5 % des parties, ce qui déroge à sa règle du 27/10 : à connaître du chef de projet.
- **Seuils d'accueil 1984** : or ≤ mois 8 : 178/200 (89 % ≥ 85 %) ; ≤ mois 11 : 200/200 ; mois 10 : 4 parties, mois 11 : 18 ; or après D02 : 100 % ; or avant D03 : 182/200 (91 % ≥ 90 %). Causes imprimées : naissance au mois 9 pour les 18 du mois 11. **Seconde cause (4 parties g7, g8, g108, g144, or au mois 10, voiture au mois 8)** : **acceptable** : un coup dur tiré passe avant la file (R-CADENCE), l'or reste sous le plafond du mois 11, la leçon n'est pas touchée ; le plan annonçait une cause unique, le test la nomme et la compte. 1999 : 11/200 avec un produit après le mois 20 (94,5 % ≥ 93 %), tous ≤ mois 24.
- **R-MIROIR** : face à Tonton Matelas écart max 0,0000 F (au centime) ; face à Tata en francs : identité exacte aux intérêts non perçus (vert) ; en points : chômage partiel 0,15 (≤ 0,25), licenciement 0,58 (≤ 0,75), augmentation 0,54 (≤ 0,75), baisse des salaires 0,88 (≤ 1,0) ; signe de l'écart inchangé 20/20. Conforme à l'arbitrage 2.
- **CA-L6** : 33 parties sous 8 cartes (≤ 34), 8 à 6 cartes (≤ 10), 0 à 5 ou moins, moyenne 8,07 (≥ 7,5), 120 parties finies. Marge de 1 sur le seuil des 34 (fragile) ; le journal dit 31 (l. 344) et 33 (l. 372).
- **Re-gel n° 2 ter** : un seul changement dans `test_reference_1984` (diff `6fb383e..HEAD`) : `pref_g11` 17 469,51 → 17 481,61 (md5 mis à jour), commentaire de re-gel ajouté ; 35 OK. Garde-fous respectés (cartes 7,94, abandons inchangés, pauses 26).
- **CA-12 / faillite** : `test_faillite_mesure` 0 / 200 depuis 1977 et 0 / 200 depuis 1984 ; test_logique CA-12 contrôle de nouveau tous les mois.
- **Journal `reference_1984.md` (valeurs changées) contre les diffs** : conforme. Vérifiés : CA-L7 et `recette_rue` (153 634,15 F / 374,62 F / 14), CA-L6, CA-L3 (fenêtre m−6..m+1 + chaîne un mois sur deux), CA-L5 (03-04/1987 si D08 en fenêtre), CA-B1 (exception passage → vie 02/1989), CA-B2 (38 % / 2,0 %), CA-B4 (57/60), `test_chapitre_1989` (fenêtre), jetons `donateur(_fait)` (1994/1999/2004 et test de gabarits), accueil, Jean-Mi, `cartes_min` 4, FO2 7-10, routage, CA-12, R-MIROIR, `Records.enregistrer` (EPS_EGALITE + test). Valeurs recalées présentes dans les diffs mais décrites dans des sections antérieures du journal (golden g8, plus_cher +1, budget classiques 16, REF_20) : pas d'écart. Écarts de forme : A-m1 ci-dessous.
- **Gabarits** : `{donateur_fait}` : plus de KO dans test_gabarits ; 0 jeton ou gabarit non résolu à l'écran dans les 2 parties jouées (3 903 et 4 891 textes vus).

### 3. Parties jouées (harnais fenêtré 1920×1080 plein écran, copie isolée du commit testé, joueur actif)
- **Gérard 1984 graine 1** (285 s, 0 erreur de script) : l'héritage s'affiche à l'écran **en 12/1986** (carte D08 du banquier) : « TANTE LUCIENNE … 60 000 F, versés ce mois-ci, sans un centime de droits. Par sa succession, l'État aurait pris 27 500 F… Il vous serait resté 32 500 F, six mois plus tard. », bloc « REÇU PAR ASSURANCE-VIE 60 000 F / SI ÇA AVAIT ÉTÉ PAR SUCCESSION 32 500 F nets », bouton COMPRIS, aucun jeton. Dans la même partie : 11/1991 « ONCLE RAYMOND » 70 000 F (succession : 37 000 F nets, 33 000 F de droits) et 10/2000 « LA DONATION DE VOS PARENTS » 60 000 F (capture `img_p2_1984_g1/pc_heritage_1984.png` : carte lisible, rien ne déborde). Le test `test_heritage_ecran` (12 OK) confirme D08 dans les 30 graines de 1984, 1989 et 1999.
- **Gérard 1977 graine 9** (325 s, 0 erreur de script) : **décès en 07/1983** : courrier « UN DEUIL », « Votre père nous a quittés, à 52 ans. Votre mère garde la maison et l'usage des biens : votre part viendra plus tard. », « PAYER 1 807 F » (texte identique au passage 1). Partie menée jusqu'en 12/2008.
- Dans les deux parties, seul KO du harnais : `panneau de fin dans l'ecran` (1957 px pour 1984, 2116 px pour 1977) = anomalie A2 du passage 1, **portée par `lot/13-interface2`**, hors de cette branche.

### 4. Anomalies
**A1 (majeure, test fragile à corriger côté logique/test ; propriétaire : dev-logique, fichier de dev-interface)** : `test_interface` : « badge : égal à non_lues() après un saut depuis janvier 1986 qui franchit « Le Livret A baisse » ». Reproduire : `tests.ps1 -Filtre test_interface` sur la branche (graine 7, `StrategieTest.aller_a(1986-01)` puis saut). Attendu (et constaté sur `main` 4612fb5) : le saut franchit les notifications jusqu'en mai-juin 1986 (3 non lues). Constaté : le saut s'arrête en **février 1986**, parce que la présentation D06 (actions) tombe à ce mois dans le calendrier de la branche (diagnostic : `modale=banquier D06` en février 1986 sur la branche, rien sur `main`) ; 1 non lue (« SICAV MONÉTAIRE ») ou 0. Le commentaire du test dit « indépendantes de la vie » : faux depuis le re-gel n° 2. Correction suggérée : partir d'une date où aucune pause banque ou vie n'est attendue avant mai 1986 (ou résoudre la modale D06 puis relancer le saut), sans toucher au jeu. Critère CA-VC (0 KO, `test_interface` compris) non tenu en l'état.

**Mineures**
- m1 (dev-logique) : `docs/lots/reference_1984.md` a deux caractères de contrôle introduits par une chaîne mal échappée : l. 372 « \test_projets » (une tabulation) et md5 « \bee84d50… » (le « b » devenu une retour-arrière : « ee84d50de21f60dc1df7bdadf324533 ») ; l. 344 annonce 31 parties sous 8 cartes, l. 372 en annonce 33 (la mesure finale est 33).
- m2 (dev-logique) : `test_accueil` / `recette_accueil` : « ordre pédagogique » 1984 assoupli de 100 % à 90 % (18 inversions sur 200), non prévu mot pour mot par l'arbitrage 2 (mêmes 18 parties que l'or après D03, cause identique) ; à entériner.
- m3 (dev-logique) : seuil CA-L6 à 34 avec 33 mesurés : marge d'une partie.
- m4 (hors lot, à vérifier sur `main`) : à l'écran de fin d'un départ 1977, « Frais payés : 0 € · Tata Livret : 0 F » (unités mélangées sur la même ligne) ; non comparé à `main`.
- Rappel (hors lot) : A2 de l'écran de fin (propriétaire dev-interface, `lot/13-interface2`).

### 5. Non vérifié
Formats téléphone et captures de l'écran de fin ; héritage de 1989 et 1999 vu à l'écran dans une partie jouée (couvert par `test_heritage_ecran`, textes finaux, 30 graines chacun) ; décès pour les départs 1984 / 1989 / 1999 (aucun observé) ; rendu du `deuil` (picto, note de transmission) : livré par `lot/13-interface2`, pas par cette branche.

### Pour passer à OK
Corriger A1 (une ligne de test), relancer `test_interface` (plusieurs fois, le KO varie de 1 à 2) puis, par prudence, `tests.ps1 -Recette -Delai 700` ; m1 à corriger au passage. Aucune autre reprise nécessaire.
## Passage 3 (repasse courte) - 2026-12-11 - branche lot/13-vie - commit 14a08bd

**Verdict : OK**

- Perimetre : `git diff c6fa1e7..14a08bd` ne touche, hors ce rapport, que `godot/tests/test_interface.gd` et `docs/lots/reference_1984.md`. Aucun code du jeu.
- Correction A1 legitime : depart en mars 1986 (apres D06, fevrier 1986) au lieu de janvier, et attente de 2 s des fiches en vol (badge = non lues - fiches en vol). L'assertion est inchangee : `franchis.has("Le Livret A baisse")`, `n > 0` et `texte_badge_affiche() == Hud.texte_badge(n)` ; le test « 9+ a 10, absent a 0 » est intact. Pas d'assouplissement.
- `test_interface` seul, 4 lancements consecutifs : 198 verifications, 0 KO, 0 erreur, TOUT EST PROPRE (4/4).
- Journal `reference_1984.md` : 0 caractere de controle ; md5 et noms de tests en clair ; CA-L6 = 33 coherent (seuil 34) ; note de l'ordre pedagogique 1984 a 90 % presente (18 inversions sur 200). Anomalie A1 et mineure m1 closes ; m2 documentee, a enteriner par le chef de projet.
- Non rejoue (par consigne) : serie complete, captures.
