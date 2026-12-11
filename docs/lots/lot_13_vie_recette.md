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