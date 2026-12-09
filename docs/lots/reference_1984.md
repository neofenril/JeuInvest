# Journal du re-gel de `test_reference_1984` (lot 12, branche `lot/12-accueil`)

Trois commits : 1 (a839344, mécanique seule, or absent : référence identique, validé) ; 2 (880e3f2, or au mois 4 : refusé, il chassait la première carte) ; **3 (ce re-gel)**, qui remplace le 2. Tous les écarts ci-dessous sont mesurés **par rapport au commit 1** (34 parties, `-- --figer`).

## Règle du commit 3

Dans un chapitre à `declencheurs` (1984 seulement), l'or est présenté **juste après le PEL (D02) et avant l'emprunt d'État (D03)** : une case non déclarée de la file n'est proposée qu'une fois vues les présentations déclarées qui la précèdent dans l'ordre, et D03 attend que l'or soit vu (ou indisponible). Échéance de l'or et cadence inchangées.

Cause du refus du commit 2, confirmée : en 1984 les mois 0 à 7 n'ont que 4 créneaux (0, 2, 4, 6) : D01 (0), choix du projet P1 (≈ mois 2), carte S1 (mois 4), D02 (mois 6). Le commit 2 mettait l'or au mois 4, avant le PEL, et chassait S1. Au commit 3 : D02 au mois 6, **or au mois 8** (septembre 1984), S1 au mois 4 intacte.

## Mois de l'or

- **32 parties sur 34 : mois 8.**
- **2 parties : mois 10** (`pref_g09` et `pref_g11`) : un coup dur du calendrier (« voiture ») occupe le créneau du mois 8, l'or prend le suivant.
- Jamais au mois de S1 ; toujours après D02 (mois 6) et avant D03.

## Écarts par rapport au commit 1

- **Pause D03 avancée** (mois 13 → 10) dans les parties où l'or est au mois 8 et le coup dur plus tard : D03 suit directement l'or (règle « D03 après l'or ») ; C03 est alors décalée d'un mois (11 → 12), D05 et D06 peuvent glisser avec D03 (`tout_allume_g7_actif_alterner`).
- **3 parties perdent une carte, par saturation des créneaux** (acceptée par le chef de projet, CA-AC4 amendé) : les créneaux sont pleins jusqu'au mois 13 (D02 6, or 8 ou 10, coup dur « voiture », D03 13) ; la carte C03 du mois 11 n'a plus de place (écart de 2 mois, jamais deux mois de suite) :
  - `pref_g03` : C03 perdue (patrimoine −1 042 €) ; au commit 3 : 4 C02, 6 D02, 8 R_or, 10 voiture, 13 D03.
  - `pref_g11` : C03 perdue ; 6 D02, 8 voiture, 10 R_or, 13 D03 (patrimoine inchangé).
  - ``pref_g09` : seule C03 est perdue par saturation ; C12 (perdue), C15 (mois 49) et C14 (mois 55) (ajoutées) et le déplacement de C00 (mois 55 → 53) sont la suite en cascade du tirage des cartes une fois C03 absente (commit 1 : 49 C00, 53 C12, 55 C00 ; commit 3 : 49 C15, 53 C00, 55 C14) ; or au mois 10 (patrimoine +186 €).
- **Écarts de patrimoine > 500** : `pref_g03` −1 042 € (carte C03 perdue) et `tout_allume_g7_actif_alterner` −450 € (D05 13 → 19, D06 19 → 23, C06 24 → 25 : décalage en chaîne derrière l'or). `integrale_g7_actif` −334 € (D03 plus tôt).
- Un seul titre change : `tout_allume_g7_actif_alterner` (bon_pere > apprenti), par le décalage en chaîne de D05/D06/C06 ; aucun rang ne change.
- Aucune stratégie de test n'achète d'or : l'or n'entre dans aucun patrimoine.

## Tableau par partie (commit 1 > commit 3)

| partie | or (mois) | D02 / D03 | pauses ajoutées | pauses perdues | pauses décalées | Δ patrimoine (€) | titre | rang |
|---|---|---|---|---|---|---|---|---|
| integrale_g7_actif | 8 | D02 6 D03 10 |  |  | D03 8>10 | -334 | apprenti > apprenti | 2 > 2 |
| integrale_g7_passif | 8 | D02 6 D03 10 |  |  | D03 8>10 | 0 | neveu_matelas > neveu_matelas | 3 > 3 |
| pref_g01 | 8 | D02 6 D03 13 |  |  |  | 0 | fourmi > fourmi | 2 > 2 |
| pref_g02 | 8 | D02 6 D03 13 |  |  |  | 0 | apprenti > apprenti | 2 > 2 |
| pref_g03 | 8 | D02 6 D03 13 |  | C03 |  | -1042 | bon_pere > bon_pere | 2 > 2 |
| pref_g04 | 8 | D02 6 D03 13 |  |  |  | 0 | marin > marin | 2 > 2 |
| pref_g05 | 8 | D02 6 D03 13 |  |  |  | 0 | marin > marin | 2 > 2 |
| pref_g06 | 8 | D02 6 D03 13 |  |  |  | 0 | bon_pere > bon_pere | 2 > 2 |
| pref_g07 | 8 | D02 6 D03 13 |  |  |  | 0 | ecureuil > ecureuil | 3 > 3 |
| pref_g08 | 8 | D02 6 D03 13 |  |  |  | 0 | apprenti > apprenti | 2 > 2 |
| pref_g09 | 10 | D02 6 D03 13 | C15@49, C14@55 | C03,C12 | C00 55>53 | +186 | fourmi > fourmi | 2 > 2 |
| pref_g10 | 8 | D02 6 D03 10 |  |  | D03 8>10,C02 11>12 | 0 | fourmi > fourmi | 3 > 3 |
| pref_g11 | 10 | D02 6 D03 13 |  | C03 |  | 0 | escargots > escargots | 3 > 3 |
| pref_g12 | 8 | D02 6 D03 13 |  |  |  | 0 | golden_boy > golden_boy | 2 > 2 |
| pref_g13 | 8 | D02 6 D03 13 |  |  |  | 0 | fourmi > fourmi | 2 > 2 |
| pref_g14 | 8 | D02 6 D03 13 |  |  |  | 0 | ecureuil > ecureuil | 3 > 3 |
| pref_g15 | 8 | D02 6 D03 13 |  |  |  | 0 | escargots > escargots | 4 > 4 |
| pref_g16 | 8 | D02 6 D03 10 |  |  | D03 8>10,C03 11>12 | 0 | escargots > escargots | 4 > 4 |
| pref_g17 | 8 | D02 6 D03 10 |  |  | D03 8>10,C03 11>12 | 0 | neveu_matelas > neveu_matelas | 3 > 3 |
| pref_g18 | 8 | D02 6 D03 13 |  |  |  | 0 | fourmi > fourmi | 3 > 3 |
| pref_g19 | 8 | D02 6 D03 10 |  |  | D03 8>10,C03 11>12 | 0 | fourmi > fourmi | 2 > 2 |
| pref_g20 | 8 | D02 6 D03 13 |  |  |  | 0 | apprenti > apprenti | 2 > 2 |
| profil_apprenti_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | apprenti > apprenti | 2 > 2 |
| profil_bon_pere_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | bon_pere > bon_pere | 2 > 2 |
| profil_cigale_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | cigale > cigale | 3 > 3 |
| profil_ecureuil_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | ecureuil > ecureuil | 3 > 3 |
| profil_escargots_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | escargots > escargots | 3 > 3 |
| profil_fourmi_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | fourmi > fourmi | 3 > 3 |
| profil_golden_boy_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | golden_boy > golden_boy | 2 > 2 |
| profil_marin_g7 | 8 | D02 6 D03 13 |  |  |  | 0 | marin > marin | 2 > 2 |
| profil_neveu_matelas_g7 | 8 | D02 6 D03 10 |  |  | D03 8>10,C03 11>12 | 0 | neveu_matelas > neveu_matelas | 3 > 3 |
| tout_allume_g7_actif_alterner | 8 | D02 6 D03 10 |  |  | D03 8>10,C03 11>12,D05 13>19,D06 19>23,C06 24>25 | -450 | bon_pere > apprenti | 2 > 2 |
| tout_allume_g7_passif_depenser | 8 | D02 6 D03 10 |  |  | D03 8>10,C03 11>12 | 0 | escargots > escargots | 4 > 4 |
| tout_peugeot_g7 | 8 | D02 6 D03 10 |  |  | D03 8>10,C03 11>12 | 0 | apprenti > apprenti | 1 > 1 |

30 parties sur 34 gardent un patrimoine identique au commit 1.

## Mesures sur 200 graines (CA-AC5, joueur P-REF, graine g, profil ((g-1) mod 20)+1 ; commit 1 contre commit 3)

- **Mois de R_or** : mois 8 : 188 parties, mois 9 : 4, mois 10 : 8. L'objectif « mois ≤ 9 dans 100 % des parties » est tenu à 96 % ; les 8 parties au mois 10 ont un coup dur au créneau du mois 8. Jamais au mois de S1 (0 partie), toujours après D02 (mois 6) et avant D03.
- **Cartes jouées** : 9,485 (commit 1) → 9,415 (commit 3), soit −0,07 : **hors de la tolérance ± 0,05** demandée ; 14 parties sur 200 jouent une carte de moins (même cause de saturation que les 3 parties de la référence, soit 7 %, au lieu de 3 sur 34 = 9 %).
- **Pauses** : 26,24 → 27,14 par partie (+ la pause de l'or ; D03 plus tôt déplace D05/D06).
- Jamais deux pauses de banque le même mois (`test_accueil`, 4 départs).
- `test_accueil` (graines propres au test) : 1984 : mois 8 : 197, mois 9 : 2, mois 10 : 1.

## Autres références recalées par le commit 3

- `test_foyer` CA-FO1 (partie intégrale graine 7, joueur actif, 1984-1988) : patrimoine 172 139,25 F → 169 947,55 F, frais 870,08 F → 635,76 F ; cause : D03 (emprunt d'État) passe du mois 8 au mois 10 derrière l'or, ce qui décale les achats du joueur actif. 12 interruptions inchangées.

Note : les montants de patrimoine du tableau et du texte sont des **euros** (patrimoine interne) ; ×6,55957 pour des francs (−1 042 € = −6 835 F).
