# Journal du re-gel de `test_reference_1984` (lot 12, branche `lot/12-accueil`)

Procédure de `feuille_de_route_v3.md` §4 : deux commits.

1. **Commit 1 (mécanique, or absent)** : la file d'accueil du monde (`regles.json > accueil`) est écrite, `banque.json` de 1984 porte `accueil.sauf` (SCPI et SICAV monétaire n'entrent pas en 1984) et l'ordre par défaut ne contient pas encore l'or. **Les 34 lignes de la référence sont identiques** (`test_reference_1984` : 35 OK, 0 KO) : preuve que la mécanique seule ne change pas 1984-1988.
2. **Commit 2 (allumage)** : l'or entre dans l'ordre d'accueil (livret, pel, **or**, emprunt, av, sicav, actions, pea, scpi, etf_cac40 ; sans pause : sicav_monetaire, courtage_en_ligne). Valeurs régénérées par `-- --figer`.

## Cause unique des écarts

Gérard (D01 au mois 0, D02 au mois 6, D03 au mois 13…) reçoit désormais **une pause supplémentaire « R_or » (présentation de l'or)** :

- **parties sans cartes de dilemme** (`integrale_g7_*`, cartes éteintes) : l'or passe au **mois 2** ; rien d'autre ne bouge (patrimoine, frais, impôts, titre, rang identiques ; seuls le nombre d'interruptions et l'historique gagnent une ligne) ;
- **parties avec cartes** (32 sur 34) : l'or passe au **mois 4**, c'est-à-dire au créneau où la première carte de dilemme (C01 ou C02) se pose. La cadence (une pause par mois, jamais deux mois de suite) lui donne la place : **cette première carte n'est jamais jouée** dans 32 parties sur 34. Le reste de l'écart de patrimoine vient de là (un dilemme en moins ; l'écart de patrimoine va de −4,1 k€ (`pref_g20`, qui perd aussi C00 et voit le projet P1C avancé de 4 mois) à +3,1 k€ (`pref_g04`), selon la carte perdue et la stratégie), plus, dans 11 parties, une carte tardive qui prend la place libérée (C15 au mois 49, C14 au mois 55, C07, C09) ou qu'un coup dur perd (« medical », C12, C13).
- l'achat de la stratégie : aucune stratégie de test n'achète d'or (`StrategieTest._placer` n'a pas de cas « or ») ; l'or n'entre donc dans aucun patrimoine de la référence, les écarts de frais et d'impôts viennent des décalages de cartes et de projets.

**Recommandation (à valider par le chef de projet)** : la perte de la première carte est un effet de bord de la cadence, pas voulu. Deux remèdes : (a) un décalage de départ de la file propre à 1984 (`banque.json > accueil.debut` : l'or après la première carte, vers le mois 7, mais alors « avant le 6e mois » de CA-AC1 n'est plus tenu en 1984) ; (b) laisser la carte passer avant l'or et reporter l'or au mois suivant libre. Aucun des deux n'est fait : chacun change `regles.json` ou la cadence et obligerait à un second re-gel.

## Tableau par partie (avant > après)

Colonnes : or = mois de la pause « R_or » ; ajoutées = pauses qui n'existaient pas avant (hors or) ; perdues = pauses qui n'ont plus lieu ; décalées = pause qui change de mois ; Δ = après moins avant ; `md5` de l'historique change dans les 34 parties (ligne de l'or).

| partie | or (mois) | pauses ajoutées | pauses perdues | pauses décalées | Δ patrimoine | Δ frais | Δ impôts | Δ interruptions | titre | rang |
|---|---|---|---|---|---|---|---|---|---|---|
| integrale_g7_actif | 2 |  |  |  | 0 | 0 | 0 | +1 | apprenti > apprenti | 2 > 2 |
| integrale_g7_passif | 2 |  |  |  | 0 | 0 | 0 | +1 | neveu_matelas > neveu_matelas | 3 > 3 |
| pref_g01 | 4 |  | C01 |  | +515,87 | +16,80 | +2,14 | 0 | fourmi > fourmi | 2 > 2 |
| pref_g02 | 4 |  | C01 |  | +2472,48 | +20,93 | +18,22 | 0 | apprenti > apprenti | 2 > 2 |
| pref_g03 | 4 |  | C02 |  | -201,18 | -1,56 | +3,88 | 0 | bon_pere > bon_pere | 2 > 2 |
| pref_g04 | 4 |  | C02 |  | +3110,37 | +62,18 | -20,20 | 0 | marin > marin | 2 > 2 |
| pref_g05 | 4 |  | C02 |  | +1210,90 | +20,80 | 0 | 0 | marin > marin | 2 > 2 |
| pref_g06 | 4 |  | C01 | P2A 59>42 | +2807,09 | +66,35 | 0 | -1 | bon_pere > bon_pere | 2 > 2 |
| pref_g07 | 4 |  | C01 |  | +1677,13 | 0 | 0 | 0 | ecureuil > cigale | 3 > 3 |
| pref_g08 | 4 |  | C02 |  | 0 | 0 | 0 | 0 | apprenti > apprenti | 2 > 2 |
| pref_g09 | 4 | C15@49, C14@55 | C02,C12 | C00 55>53 | +186,37 | 0 | 0 | 0 | fourmi > fourmi | 2 > 2 |
| pref_g10 | 4 |  | C01 |  | +413,83 | +5,30 | +0,89 | 0 | fourmi > fourmi | 3 > 3 |
| pref_g11 | 4 |  | C01 |  | +469,87 | 0 | 0 | 0 | escargots > escargots | 3 > 3 |
| pref_g12 | 4 |  | C02 |  | 0 | 0 | 0 | 0 | golden_boy > golden_boy | 2 > 2 |
| pref_g13 | 4 |  | C01 |  | +573,27 | +16,75 | -7,32 | 0 | fourmi > fourmi | 2 > 2 |
| pref_g14 | 4 |  | C01 |  | +1096,39 | 0 | 0 | 0 | ecureuil > ecureuil | 3 > 3 |
| pref_g15 | 4 |  | C01 |  | +84,97 | 0 | 0 | 0 | escargots > escargots | 4 > 3 |
| pref_g16 | 4 |  | C01 | P2B 59>49 | +2262,23 | -15,28 | +0,87 | -1 | escargots > escargots | 4 > 4 |
| pref_g17 | 4 |  | C02 |  | 0 | 0 | 0 | 0 | neveu_matelas > neveu_matelas | 3 > 3 |
| pref_g18 | 4 |  | C01 |  | +469,87 | 0 | 0 | 0 | fourmi > ecureuil | 3 > 3 |
| pref_g19 | 4 | C15@49, C14@55 | C02,C12 | C00 55>53 | +201,99 | 0 | 0 | 0 | fourmi > fourmi | 2 > 2 |
| pref_g20 | 4 | C07@31, C09@38 | C01,C00 | P1C 31>27 | -4137,60 | -23,04 | 0 | 0 | apprenti > marin | 2 > 2 |
| profil_apprenti_g7 | 4 | C15@49 | C01,medical |  | +1909,50 | +17,54 | 0 | 0 | apprenti > apprenti | 2 > 2 |
| profil_bon_pere_g7 | 4 |  | C01,medical |  | +2435,65 | +45,87 | -81,12 | -1 | bon_pere > bon_pere | 2 > 2 |
| profil_cigale_g7 | 4 |  | C01 |  | +1689,11 | 0 | 0 | 0 | cigale > cigale | 3 > 3 |
| profil_ecureuil_g7 | 4 | C15@49 | C01,medical |  | +1776,62 | 0 | 0 | 0 | ecureuil > ecureuil | 3 > 3 |
| profil_escargots_g7 | 4 | C15@49 | C01,medical |  | +1776,86 | 0 | 0 | 0 | escargots > escargots | 3 > 3 |
| profil_fourmi_g7 | 4 | C15@49, C14@55 | C01,C13 | C00 55>53 | +881,48 | 0 | 0 | 0 | fourmi > fourmi | 3 > 3 |
| profil_golden_boy_g7 | 4 | C15@49 | C01,medical |  | +2343,41 | +78,96 | +14,12 | 0 | golden_boy > golden_boy | 2 > 2 |
| profil_marin_g7 | 4 | C15@49 | C01,medical |  | +2229,31 | +48,35 | 0 | 0 | marin > marin | 2 > 2 |
| profil_neveu_matelas_g7 | 4 |  | C01 |  | +1936,10 | 0 | 0 | 0 | neveu_matelas > neveu_matelas | 3 > 3 |
| tout_allume_g7_actif_alterner | 4 | C15@49 | C01,medical |  | +726,47 | -6,31 | -7,12 | 0 | bon_pere > apprenti | 2 > 2 |
| tout_allume_g7_passif_depenser | 4 |  | C01 |  | +1372,04 | 0 | 0 | 0 | escargots > escargots | 4 > 4 |
| tout_peugeot_g7 | 4 |  | C01 |  | +697,69 | -5,59 | +8,71 | 0 | apprenti > apprenti | 1 > 1 |

5 parties sur 34 gardent un patrimoine identique (les deux parties sans cartes, `pref_g08`, `pref_g12`, `pref_g17` : la carte perdue y était sans effet sur l'argent). Titres qui changent : `tout_allume_g7_actif_alterner` (bon_pere > apprenti), `pref_g07` (ecureuil > cigale), `pref_g18` (fourmi > ecureuil), `pref_g20` (apprenti > marin) ; rang qui change : `pref_g15` (4 > 3). Tous ces cas sont des effets de la carte perdue ou décalée (le titre dépend des cartes jouées), non de l'or lui-même.
