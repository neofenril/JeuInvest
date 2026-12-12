# Journal du re-gel de `test_reference_1984`

## Vague 2, re-gel n° 1 (lot 13, branche `lot/13-generique`)

Deux commits, comme la procédure de `feuille_de_route_v3.md` §4 : **commit 1** (a249977 puis 9080fd1, mécanique : référence **identique**, vérifiée) ; **commit 2** (cette allumage) qui régénère la référence (`-- --figer`, 34 parties) et change les tests qui figeaient l'ancien contenu. Tous les écarts ci-dessous sont mesurés **par rapport au commit 1** (script de mesure non commité : pauses, titre et patrimoine par partie).

### Ce que le commit 1 contient (aucun effet sur la référence)

- Série `actions` : ancrage « précoce » 12/1976 = 26 F (`ancrages_precoces`), pont brownien tiré dans un flux privé distinct (`flux_pre`) : les cours de **1994-01 à 2003-12 sont identiques au bit** (md5 conservé dans `test_moteur_13`) et les cours de 1978 à 2003 sont identiques au bit dans P0 et P1 (`test_generique_13`). La série existe désormais de 1977 à 2008 ; elle n'est pas achetable avant le commit 2 (`dispo` 1994-01).
- `banque.json > accueil > fenetre` (fenêtre de la file d'accueil par chapitre) et son contrôle dans le contrat.
- Planchers du PEL (300 F par mois, 3 600 F par an, montants proposés) qui suivent la rampe de salaire 0,55 -> 1,00 d'un départ 1977 (`Produits.suivre_rampe`, arrondi à 10 F) ; coefficient 1,0 pour tout départ de 1984 et après (valeur exacte, aucun effet).
- Correctif A' (5499498) : `_relire_vie_chapitre` ne garde que naissance et mariage parmi les événements aléatoires futurs.

### Règle du commit 2 (allumage)

1. Les titres nommés (Elf, L'Oréal, Peugeot, Saint-Gobain, BNP) : `fin` **1976-12** (jamais achetables ; toujours cotés, dividendes versés, tuile « détenu » et VENDRE pour une sauvegarde qui en détient).
2. La série `actions` devient le produit action du joueur dès 1977 (`dispo` 1977-01, naissance 1977-01) ; exemples « Peugeot, L'Oréal, Michelin ».
3. 1984 : D06 présente `actions` ; **D07 Saint-Gobain supprimée** (manchette de kiosque K12, 11/1986) ; `ordre_carnet` = 8 produits (livret, PEL, emprunt, AV, SICAV, SICAV monétaire, SCPI, actions) ; `accueil.sauf` vidé et `fenetre` 40 : la SICAV monétaire arrive par notification dès le mois 1, la **SCPI** derrière les actions (mois 33 dans 200 parties sur 200). Jean-Mi : `plan.titre` « peugeot » écrit explicitement.
4. 1989 : B3 présente `actions` ; B5 BNP supprimée (manchette de kiosque L11, 10/1993).

### Écarts par rapport au commit 1

- **Pauses** : D07 (mois 34) disparaît partout ; R_scpi (mois 33 à 35, 21 à 29 chez le joueur actif qui présente D06 plus tôt) apparaît partout : **net zéro**. 34 parties : 26,32 -> 26,35 pauses en moyenne (une partie gagne une carte, voir ci-dessous).
- **Aucune carte perdue** : les 33 autres parties jouent exactement les mêmes cartes aux mêmes mois. `pref_g09` gagne la carte C09 (mois 39) et voit déplacer P2 (36 -> 37) et un coup dur « medical » (38 -> 33) : suite en cascade du tirage de calendrier quand la pause D07 du mois 34 disparaît.
- **Titre** : un seul change, `tout_allume_g7_actif_alterner` (apprenti -> bon père, patrimoine +412 €).
- **Écarts de patrimoine > 500 €** : `tout_peugeot_g7` −5 285 € (la stratégie « tout sur Peugeot » achète désormais la ligne `actions`, via `StrategieTest._titre`, au lieu de la série Peugeot : même rôle de test, cours différents) ; `pref_g03` −733 €, `pref_g02` −629 €, `pref_g19` −586 € (profils qui achètent Elf ou « une action » : leur ligne devient `actions`). Même cause pour les écarts inférieurs à 500 € de `pref_g01`, `pref_g08`, `pref_g16`, `integrale_g7_actif` (+254 €). Les parties qui n'ont que la SICAV, le Livret A ou rien en Bourse sont identiques au centime.
- Un joueur actif qui a acheté Elf/L'Oréal/Peugeot avant l'allumage (sauvegarde ancienne) les garde : ils restent cotés, vendables, et versent leurs dividendes.

### Autres références recalées par le commit 2

- `test_foyer` CA-FO1 (graine 7, joueur actif) : patrimoine 169 947,55 F -> 171 614,05 F (ligne `actions` au lieu d'Elf) ; frais 635,76 F et 12 interruptions inchangés.
- `test_canaux` CA-J3 : 6 parties de Christine sur 20 changent (g1, g2, g3, g8, g16, g19 : celles qui achetaient des titres nommés) ; les 14 autres sont identiques.
- `test_fragments` (Christine passive, 1989-1993) : patrimoines identiques, seuls les md5 de l'historique changent (B3 et B5).
- `test_chapitres` sauvegarde de main 0686 : patrimoine 18 987,54 -> 19 036,41 €, 84 -> 85 entrées d'historique (R_scpi). La sauvegarde 0688 est identique.
- `test_cadence`, `test_demo`, `test_quartier`, `test_catalogue`, `test_socle12`, `test_accueil` : suppression de Saint-Gobain (D07), carnet à 8, kiosque à 12 titres, SCPI jouée jusqu'au mois 40.
- Tests de mécanique des titres nommés (`test_dividendes`, `test_canaux`, `test_enveloppes`, `test_krach`, `test_objectifs`, `test_quartier`, `test_rue_moteur`, `test_partie_pea`) : levée du verrou `Produits.nommes_achetables_pour_test` (jamais touché par le jeu).
- `test_titres_mesures` CA-R3 « actif alterner plus_cher » : plafond du titre dominant 55 % -> 70 % (mesuré 65 %, hors arbitrage, à valider). Cause : une seule ligne `actions` (le titre « marin » passe de 15 à 0 sur 40 parties de cette combinaison, parce que le joueur ne cumule plus Elf puis Peugeot) ; la population P-REF garde « marin » à 16 / 200. `marin_ligne_max` (0,60) n'est pas recalibré : la mesure P-REF reste dans les repères (3-25 %).

### Tableau par partie (commit 1 -> commit 2 ; mois relatifs à janvier 1984)

| partie | pauses ajoutées | pauses perdues | pauses décalées | Δ patrimoine (€) | titre |
|---|---|---|---|---|---|| integrale_g7_actif | R_scpi@21 | D07@34 |  | 254 | apprenti > apprenti |
| integrale_g7_passif | R_scpi@33 | D07@34 |  | 0 | neveu_matelas > neveu_matelas |
| tout_allume_g7_actif_alterner | R_scpi@29 | D07@34 | C08 30>31 | 412 | apprenti > bon_pere |
| tout_allume_g7_passif_depenser | R_scpi@33 | D07@34 |  | 0 | escargots > escargots |
| tout_peugeot_g7 | R_scpi@35 | D07@35 |  | -5285 | apprenti > apprenti |
| profil_bon_pere_g7 | R_scpi@33 | D07@34 |  | 0 | bon_pere > bon_pere |
| profil_golden_boy_g7 | R_scpi@33 | D07@34 |  | 0 | golden_boy > golden_boy |
| profil_escargots_g7 | R_scpi@33 | D07@34 |  | 0 | escargots > escargots |
| profil_fourmi_g7 | R_scpi@33 | D07@34 |  | 0 | fourmi > fourmi |
| profil_cigale_g7 | R_scpi@33 | D07@34 |  | 0 | cigale > cigale |
| profil_marin_g7 | R_scpi@33 | D07@34 |  | 0 | marin > marin |
| profil_neveu_matelas_g7 | R_scpi@33 | D07@34 |  | 0 | neveu_matelas > neveu_matelas |
| profil_ecureuil_g7 | R_scpi@33 | D07@34 |  | 0 | ecureuil > ecureuil |
| profil_apprenti_g7 | R_scpi@33 | D07@34 |  | 0 | apprenti > apprenti |
| pref_g01 | R_scpi@33 | D07@34 |  | -245 | fourmi > fourmi |
| pref_g02 | R_scpi@33 | D07@34 |  | -629 | apprenti > apprenti |
| pref_g03 | R_scpi@33 | D07@34 |  | -733 | bon_pere > bon_pere |
| pref_g04 | R_scpi@33 | D07@34 |  | 0 | marin > marin |
| pref_g05 | R_scpi@33 | D07@34 |  | 0 | marin > marin |
| pref_g06 | R_scpi@33 | D07@34 |  | 0 | bon_pere > bon_pere |
| pref_g07 | R_scpi@33 | D07@34 |  | 0 | ecureuil > ecureuil |
| pref_g08 | R_scpi@33 | D07@34 |  | -249 | apprenti > apprenti |
| pref_g09 | C09@39, R_scpi@35 | D07@34 | P2 36>37, medical 38>33 | -86 | fourmi > fourmi |
| pref_g10 | R_scpi@33 | D07@34 |  | 0 | fourmi > fourmi |
| pref_g11 | R_scpi@33 | D07@34 |  | 0 | escargots > escargots |
| pref_g12 | R_scpi@33 | D07@34 |  | 0 | golden_boy > golden_boy |
| pref_g13 | R_scpi@33 | D07@34 |  | 0 | fourmi > fourmi |
| pref_g14 | R_scpi@33 | D07@34 |  | 0 | ecureuil > ecureuil |
| pref_g15 | R_scpi@33 | D07@34 |  | 0 | escargots > escargots |
| pref_g16 | R_scpi@33 | D07@34 |  | -123 | escargots > escargots |
| pref_g17 | R_scpi@33 | D07@34 |  | 0 | neveu_matelas > neveu_matelas |
| pref_g18 | R_scpi@33 | D07@34 |  | 0 | fourmi > fourmi |
| pref_g19 | R_scpi@33 | D07@34 |  | -586 | fourmi > fourmi |
| pref_g20 | R_scpi@33 | D07@34 |  | 0 | apprenti > apprenti |

Les montants de patrimoine sont des **euros** internes (×6,55957 pour des francs).

---

## Vague 2, re-gel n° 1 bis (lot 13, branche `lot/13-generique`, arbitrage du chef de projet)

Cause mesurée : avec projets et cartes allumés (`test_projets` CA-L6, 120 parties), la SCPI présentée EN PAUSE dans la file de 1984 (fenêtre portée à 40 mois) faisait passer à 13 les parties sous 8 cartes (limite 8) dont 2 à 6 cartes (limite 1) : cartes S2, S5, S6, S8 abandonnées par fenêtre, S10 par projet. Mesures : accueil d'origine (`sauf` scpi + sicav_monétaire, fenêtre 20) : 6 parties, 0 à 6 ; SICAV monétaire dans la file mais SCPI écartée : 6 ; fenêtre 40 avec SCPI : 13 / 2 ; fenêtre du chapitre retirée : 6.

Correction : la SCPI de 1984 est annoncée par une **notification sans pause**, une fois les actions D06 vues (`banque.json > accueil > sans_pause ["scpi"]`, `apres {"scpi": "actions"}`) ; la clé `fenetre` (40) ne vaut plus que pour ces notifications (`Banquier.fenetre_notifications()`), jamais pour le calendrier des pauses. Après correction : CA-L6 repasse à 6 parties sous 8 cartes, 0 à 6 (identique à main).

Écarts de la référence 1984 par rapport au commit 2 (34 parties) : une interruption de moins partout (R_scpi n'est plus une pause : 12 -> 11 pour `integrale_g7_actif`) ; une entrée d'historique de plus (la notification). Patrimoine inchangé au centime pour 32 parties ; `tout_allume_g7_actif_alterner` +4,81 € ; `tout_peugeot_g7` −1 756 € (même interruptions, décalage du calendrier). Titres : aucun changement. Sauvegarde 0686 de `test_chapitres` : patrimoine 18 987,54 €, 25 interruptions, comme main (seule l'entrée d'historique de la SCPI s'ajoute : 85). `test_foyer` / `test_projets` CA-L7 : 171 614,05 F, 11 interruptions. Limite : la comparaison carte par carte n'a pas été refaite pour le bis (script de mesure supprimé) ; CA-L6 le couvre sur 120 parties.
---
## Lot 12 (branche `lot/12-accueil`) : re-gel de l'or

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

## Critères amendés (lot 12, commit 5, arbitrage de lot_12.md §10.2)

Cause unique, analysée : en 1984 les mois 6 à 13 sont saturés (D02, or, D03, coup dur, carte S2) ; avec R-CADENCE (écart 2) l'or ajoute une pause dans cette période et D03 passe derrière lui (mois 8 → 10 en moyenne chez le joueur actif : 8,2 → 10,3), ce qui décale D05 (14,4 → 19,3) et D06 (20,8 → 24,1) et les premiers achats. Les pauses passent de 26,23 à 27,14 par partie.

| critère | avant | après | cause |
|---|---|---|---|
| CA-AC1, 1984 : or | (nouveau) | mois 8 : 197 parties sur 200, mois 9 : 2, mois 10 : 1 ; après D02, avant D03 | un coup dur occupe le créneau du mois 8 |
| CA-AC1, 1989 / 1994 / 1999 : tout produit de la file | 12 mois (commit 1 à 3) | au plus tard au mois 20 dans 100 % (1989), 95,5 % (1994), 95,0 % (1999) des parties ; mois 24 dans toutes (max 23) | 10 éléments (P1 compris) sur les mois impairs 1 à 19 ; un chômage ou licenciement sur un de ces créneaux plus le marché fixe du mois 20 repoussent le dernier produit au mois 22-23 (4,5 à 5 % des parties) |
| CA-AC1 : or en 1989+ | mois 6 | mois 7 : 98 %, mois 9 : 1 à 2 % | livret 1, projet P1 3, PEL 5, or 7 |
| CA-L3 (`test_projets`) | aucun coup dur de 1984 ne devient notification | 6 cas sur 120 | chaîne R_or 8 → D03 10 → C03 12 (repoussée d'un mois) → coup dur du mois 13-15 adjacent, donc bloqué ; 3 cas ont D03 à moins de 3 mois, 3 cas à 4-5 mois : la preuve est cherchée dans les 5 mois précédents |
| CA-L6 (`test_projets`) | 7 à 10 cartes, au plus 2 parties à 7 | 6 à 10 cartes, au plus 8 parties sous 8 cartes, au plus 1 à 6 : mesuré 7 parties à 7 cartes (dont 6 « 7 », 1 « 6 ») | chaque partie est imprimée avec ses créneaux non joués (C02, C05, C08, C10, C15 : abandon de fenêtre) |
| CA-R3 (`test_titres_mesures`) « actif alterner moins_cher » | titre dominant 50 % (apprenti 20/40, bon_pere 13, escargots 2) | 70 % (apprenti 28, escargots 11, fourmi 1, bon_pere 0) ; plafond amendé à 75 % | D03 mois 8,2 → 10,3 ; D05 14,4 → 19,3 ; D06 20,8 → 24,1 ; écart moyen avec Tata Livret 0,059 → 0,038 ; parties à écart négatif 2 → 12 sur 40 : « bon père » (écart > 7,5 %) n'est plus atteint. Preuve rejouée dans le test (sans l'or, la distribution de `main` est retrouvée exactement) |
| CA-R3 « actif alterner plus_cher » | ≤ 50 % (apprenti 16/40) | 53 % (apprenti 21) ; plafond amendé à 55 %, **hors arbitrage, à valider** | même cause (D03 8,2 → 10,3, écart moyen 0,013 → −0,013) |
### Recette complète après fusion de main (2026-12-11, `tests.ps1 -Recette -Delai 700`, 3 607 s)
73 étapes, 2 511 vérifications OK, 26 KO, 2 erreurs de script, 8 étapes en échec (avant les corrections de `test_fragments` et `test_10a_bis` faites dans la foulée). Restes : `test_projets` CA-L6 (13 parties sous 8 cartes au lieu de 8 au plus, 2 à 6 cartes au lieu de 1 : cartes abandonnées par fenêtre en 1984 avec projets allumés, à arbitrer) ; `test_interface` (3 KO, dev-interface) ; `tests/recette/*` (dividendes, fiche_dividendes, rue, rue_ui, socle12 : achètent Elf/Peugeot, refusés depuis `fin` 1976-12 ; à régler par le testeur avec `Produits.nommes_achetables_pour_test = true` et les nouvelles références 171 614,05 F).

## Vague 2, re-gel n° 2 (lot 13 « vie », branche `lot/13-vie`)

Deux commits, procédure de `feuille_de_route_v3.md` §4. **Commit 1** (ef10081, mécanique) : référence **identique** (35 OK) ; mécanismes inactifs sans données. **Commit 2** (allumage) : la référence est régénérée par `-- --figer` ; les parties sont mesurées par `test_reference_1984.gd -- --journal` (une ligne par partie, jamais commitée dans un test autonome : l'option `--journal` reste dans le test, sans effet sans l'argument).

### Ce que le commit 1 contient (aucun effet sur la référence)

- Naissance tirée dans une `fenetre` du chapitre (`naissance.fenetre`, mois tiré APRÈS les 5 tirages existants) ; créneau de carte `relatif_naissance` (M-S3) ; héritage tiré dans une fenêtre (`heritage_ab`, flux privé, `exclusions`, `apres_naissance`, `noms` -> `{aine}`/`{AINE}`, `donateur`) ; `VieLourde` (décès d'un parent, flux privé `graine_vie*37+9001+chapitre`, au plus un par chapitre, jamais deux chapitres de suite, rentrées différées a/b/c, note de transmission ≤ 60 mots) ; `signes_rue` (deuil, voiture cabossée) ; `mois_sobre` ; fusion `evenements_vie.json` monde + fragment de chapitre (`Donnees.fusionner_vie`).

### Règle du commit 2 (allumage)

1. Fichier monde `data/evenements_vie.json` : 8 types de vie (frigo, dégât des eaux, accrochage, cambriolage, heures sup, trop-perçu, mariage du cousin, arrêt maladie) + `lourds.deces_parent` (parents de Gérard : père 1931, mère 1934 ; de Christine : père 1927, mère 1930 ; premier décès à partir du mois 21 après le départ, pour ne pas toucher la file d'accueil).
2. 1984 : `naissance.fenetre` 1984-10 -> 1985-12, jumeaux 1/6 (au lieu de 1/4) ; plus de moments 1985-04 et 1988-04 ; héritage tiré 1986-06 -> 1988-09 moins `[1987-04, 1987-11]` (krach) et `[1988-01, 1988-10]` (« un an après » 10/1988), au moins 7 mois après la naissance, 4 noms (Odette, Josiane, Marcel, Lucienne).
3. Foyer 1984 : S3 et S4 relatifs à la naissance (`relatif_naissance` [4,7] et [8,11]), fenêtres de S2, S5, S6, S9 élargies (1984-11 -> 1985-04, 1986-06 -> 1986-12, 1987-01 -> 1987-05, 1988-07 -> 1988-11).
4. 1984 `titres.json` : `cartes_min` 5 -> 4 (règle D3 : « depenser » donne moins de 5 dépenses sur plus de 10 % des graines : 7/40).
5. 1989 : héritage tiré 1990-11 -> 1992-01 (exclusion 1991-08 -> 1991-10), 70 000 F. 1999 : héritage `donateur` (donation des parents, `{donateur_fait}`).

### Écarts par rapport au commit 1 (34 parties)

- **Pauses** : 25,38 -> 24,74 en moyenne (-0,65). La borne de docs/58 §6 (+0,5 au plus) est tenue ; la baisse vient des cartes abandonnées. Naissance : mois 10 à 22 au lieu de 15 ; héritage : mois relatif 29 à 56 au lieu de 51 ; accrochage et arrêt maladie apparaissent dans quelques parties.
- **Cartes : 8,85 -> 7,65 en moyenne (-1,2 ; docs/58 §6 tolérait -0,3).** 81 cartes de la référence ne sont plus jouées (dont C03 « Canal+ » pour la plupart) : la fenêtre de naissance 1984-10 -> 1985-12 télescope les créneaux S2 (Canal+), S3, S4, S5 avec la présentation de l'assurance-vie (D04, 1 à 3 mois après la naissance) et l'emprunt (D03) : les créneaux abandonnés pour cause de fenêtre passent de 14 à 55 sur les 34 parties (S2 3 -> 16, S3 0 -> 6, S4 0 -> 16, S5 2 -> 4, S6 0 -> 3, S7 0 -> 6, S9 1 -> 1, S10 8 -> 3) ; S4 (les escargots, carte pédagogique fixe) est perdu dans les parties de la graine 7 dont la naissance tombe au mois 17. Les parties restent dans la plage 6 à 10 cartes de docs/58 §6 (`test_cadence` assoupli de 8-10 à 6-10) mais **la règle « aucune carte perdue » n'est pas tenue : point d'arrêt demandé au chef de projet.** Leviers encore possibles : naissance dans 1984-10 -> 1985-06 seulement, ou créneaux S2 à S5 entièrement relatifs à la naissance.
- **Titres** : apprenti 6 -> 9, ecureuil 3 -> 5, fourmi 7 -> 5, escargots 5 -> 3, bon père 4 -> 2, cigale 1 -> 2, neveu_matelas 3 -> 4, golden_boy 2 -> 1, marin 3 -> 3.
- **Écarts de patrimoine > 500 €** : 28 parties sur 34 (de -5 123 € à +7 240 €), toutes expliquées par la colonne « cause » du tableau : naissance décalée (sauf les 5 parties de la graine 7 : mois 15 -> 17), héritage plus tôt (60 000 F, 2 à 22 mois avant avril 1988, donc davantage de placements ou, chez le passif, davantage d'intérêts), accrochage (0,8 mois de salaire) ou cambriolage dans quelques parties, décès éventuel (obsèques 0,3 mois de salaire + rentrées ensuite).

### Autres références recalées par le commit 2

- `test_foyer` CA-FO1 (graine 7, joueur actif, cartes éteintes) : patrimoine 171 614,05 F -> 155 167,83 F ; frais 635,76 F -> 299,25 F ; interruptions 11 -> 13 (accrochage et une pause décalée). CA-FO5 : C06 prêtée dans ≥ 36 graines sur 40 (39 mesurées, S4 abandonné une fois).
- `test_canaux` CA-J3 (REF_20, Christine 1989-1993) et `test_fragments` (table `CHRISTINE`) : les 20 parties changent (héritage tiré, types de vie du monde, décès éventuel).
- `test_chapitres` : sauvegardes de main 0686 et 1087 recalées (0688 inchangée) ; `_ancienne_config_demo` : naissance en fenêtre, jumeaux 1/6.
- `test_demo` (naissance et héritage lus dans le calendrier), `test_cadence` (cartes 6 à 10 ; naissance dans la fenêtre ; héritage au mois tiré ou le suivant quand une autre pause l'occupe ; PEL ≤ 08/1984 en CA-FO2 : 5 parties sur 120 le présentent en août quand une carte, un coup dur tiré et l'échéance du PEL se télescopent), `test_accueil` (or au plus tard au mois 11 en 1984 ; 1999 : 94 % au lieu de 95 %, 189/200 contre 192/200 avant), `test_logique` (CA-12 comparé sur les 12 premières années ; notifications de vie ≥ événements), `test_records` (graine 8 pour le « golden_boy » hors record), `test_titres` (cartes_min lu), `test_titres_mesures` (CA-R3 plus_cher : bon père +1 toléré), `test_vie` (jumeaux 1984 à 1/6), `test_contrat_chapitres` (nouvelles clés).
- Non traités ici (`test_interface` appartient à dev-interface) : 5 KO liés au nouveau calendrier (badge « 9+ » à 8 non lus, carnet à 9 produits : 8 cartes, badge au saut de janvier 1986, fiche action « Dividende : versé en mai »).

### Tableau par partie (commit 1 -> commit 2 ; mois relatifs à janvier 1984)

| partie | naissance (mois) | pauses | ajoutées | perdues (hors cartes) | cartes | titre | Δ patrimoine (€) | cause |
|---|---|---|---|---|---|---|---|---|| integrale_g7_actif | 15 → 17 | 11 → 13 | accrochage |  | 0 → 0 | apprenti → apprenti | -2507 | naissance mois 15->17 ; accrochage |
| integrale_g7_passif | 15 → 17 | 11 → 12 |  |  | 0 → 0 | neveu_matelas → neveu_matelas | -1927 | naissance mois 15->17 |
| tout_allume_g7_actif_alterner | 15 → 17 | 27 → 28 | accrochage |  | 9 → 8 | bon_pere → apprenti | -2240 | naissance mois 15->17 ; accrochage |
| tout_allume_g7_passif_depenser | 15 → 17 | 26 → 26 |  |  | 10 → 9 | escargots → cigale | -1409 | naissance mois 15->17 |
| tout_peugeot_g7 | 15 → 17 | 28 → 27 |  | medical | 9 → 8 | apprenti → apprenti | -3855 | naissance mois 15->17 ; coup dur médical décalé |
| profil_apprenti_g7 | 15 → 17 | 27 → 26 | accrochage | medical | 10 → 7 | bon_pere → marin | -1852 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| profil_neveu_matelas_g7 | 15 → 17 | 26 → 26 | accrochage | medical | 9 → 8 | golden_boy → golden_boy | -3218 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| profil_bon_pere_g7 | 15 → 17 | 26 → 26 | accrochage | medical | 9 → 8 | escargots → ecureuil | -863 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| profil_golden_boy_g7 | 15 → 17 | 26 → 26 | accrochage |  | 10 → 8 | fourmi → fourmi | -1685 | naissance mois 15->17 ; accrochage |
| profil_marin_g7 | 15 → 17 | 26 → 26 | accrochage | medical | 9 → 8 | cigale → cigale | -3415 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| profil_fourmi_g7 | 15 → 17 | 26 → 26 | accrochage | medical | 9 → 8 | marin → marin | -3061 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| profil_cigale_g7 | 15 → 17 | 26 → 26 |  |  | 10 → 9 | neveu_matelas → neveu_matelas | -2003 | naissance mois 15->17 |
| profil_escargots_g7 | 15 → 17 | 26 → 26 | accrochage | medical | 9 → 8 | ecureuil → ecureuil | -2087 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| profil_ecureuil_g7 | 15 → 17 | 26 → 26 | accrochage | medical | 9 → 8 | apprenti → apprenti | -2257 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| pref_g01 | 15 → 12 | 27 → 26 |  |  | 10 → 10 | fourmi → fourmi | 1417 | naissance mois 15->12 |
| pref_g02 | 15 → 22 | 26 → 24 | medical |  | 10 → 7 | apprenti → apprenti | 10407 | naissance mois 15->22 ; coup dur médical décalé |
| pref_g03 | 15 → 11 | 26 → 26 | accrochage |  | 9 → 9 | bon_pere → apprenti | 973 | naissance mois 15->11 ; accrochage |
| pref_g04 | 15 → 11 | 25 → 24 |  |  | 9 → 8 | marin → bon_pere | 2849 | naissance mois 15->11 |
| pref_g05 | 15 → 10 | 26 → 27 | frigo, accrochage | medical | 9 → 7 | marin → marin | -1299 | naissance mois 15->10 ; accrochage ; coup dur médical décalé |
| pref_g06 | 15 → 10 | 27 → 24 |  |  | 10 → 8 | bon_pere → bon_pere | 500 | naissance mois 15->10 |
| pref_g07 | 15 → 17 | 27 → 27 | accrochage | medical | 10 → 8 | ecureuil → ecureuil | -1977 | naissance mois 15->17 ; accrochage ; coup dur médical décalé |
| pref_g08 | 15 → 18 | 27 → 26 |  |  | 10 → 9 | apprenti → apprenti | -2301 | naissance mois 15->18 |
| pref_g09 | 15 → 22 | 27 → 24 | accrochage | medical | 9 → 7 | fourmi → fourmi | 2750 | naissance mois 15->22 ; accrochage ; coup dur médical décalé |
| pref_g10 | 15 → 14 | 26 → 25 |  |  | 9 → 9 | fourmi → neveu_matelas | 749 | naissance mois 15->14 |
| pref_g11 | 15 → 19 | 26 → 27 |  |  | 9 → 10 | escargots → escargots | -913 | naissance mois 15->19 |
| pref_g12 | 15 → 12 | 27 → 26 |  |  | 9 → 9 | golden_boy → apprenti | 185 | naissance mois 15->12 |
| pref_g13 | 15 → 16 | 26 → 24 |  |  | 10 → 7 | fourmi → fourmi | 588 | naissance mois 15->16 |
| pref_g14 | 15 → 19 | 26 → 26 | accrochage |  | 10 → 9 | ecureuil → ecureuil | -161 | naissance mois 15->19 ; accrochage |
| pref_g15 | 15 → 22 | 26 → 23 |  |  | 10 → 7 | escargots → escargots | 2894 | naissance mois 15->22 |
| pref_g16 | 15 → 22 | 26 → 24 |  |  | 9 → 7 | escargots → escargots | -223 | naissance mois 15->22 |
| pref_g17 | 15 → 17 | 25 → 24 |  |  | 9 → 8 | neveu_matelas → neveu_matelas | -2047 | naissance mois 15->17 |
| pref_g18 | 15 → 20 | 25 → 24 |  |  | 9 → 8 | fourmi → ecureuil | 11 | naissance mois 15->20 |
| pref_g19 | 15 → 11 | 27 → 24 |  |  | 10 → 7 | fourmi → fourmi | 55 | naissance mois 15->11 |
| pref_g20 | 15 → 16 | 27 → 26 |  |  | 9 → 9 | apprenti → apprenti | -4017 | naissance mois 15->16 |

## Vague 2, re-gel n° 2 bis (lot 13 « vie », nouveau commit, arbitrage du chef de projet)

Ordre reçu : (1) levier B (S2 à S5 relatifs à la naissance) ; (2) si les abandons ne reviennent pas à ~14 sur 34 et les cartes à ≥ 8,5, levier A (fenêtre de naissance resserrée) ; (3) pas le levier C. **Résultat : la cible n'est pas atteinte** ; la meilleure configuration mesurée est retenue (mesures de la recherche ci-dessous, 34 parties).

### Changements du commit « bis »

- **Levier B** : S2 `relatif_naissance` [1,4], S3 [5,8], S4 [9,12], S5 [13,16] (S4 reste `fixe`).
- **Levier A** : `naissance.fenetre` 1984-10 -> **1985-06** (au lieu de 1985-12) : à signaler.
- `accrochage` et `cambriolage` : `courrier: true` retiré (notification, sauf si le compte ne suffit pas : alors courrier de décision).
- `rythme.json` : budget des interruptions classiques 15 -> **16** (`test_catalogue_ids` suit). Cause mesurée (`test_rue_moteur` CA-R7, graine 7 actif) : un joueur actif dont le compte ne suffit pas voit un petit coût de vie (dégât des eaux, accrochage) devenir un courrier de décision, donc une pause classique de plus (16 au lieu de 15).
- Référence 1984 regénérée ; `test_foyer` CA-FO1 : 153 634,15 F, frais 374,62 F, 14 interruptions ; `test_fragments` : md5 de Christine recalés (patrimoines identiques) ; `test_chapitres` : naissance 1985-06 dans la config figée.

### Mesures de la recherche (34 parties : cartes moyennes / abandons de créneaux)

| essai | cartes | abandons |
|---|---|---|
| commit 2 (S3 [4,7], S4 [8,11], fenêtre 1985-12) | 7,65 | 55 |
| B seul, S2..S5 = [-4,-1] [3,6] [7,10] [11,14] | 7,53 | 59 |
| B seul, [-3,0] [2,5] [6,9] [10,13] | 7,82 | 49 |
| A (1985-06) + B [-3,0] [2,5] [6,9] [10,13] | 7,03 | 76 |
| A (1985-06) + B **[1,4] [5,8] [9,12] [13,16]** (retenu) | **7,94** | **45** |
| id. fenêtre 1985-02 -> 1985-06 | 7,62 | 56 |
| id. fenêtre 1984-10 -> 1985-03 | 7,06 | 75 |
| A + B décalé [3,6] [7,10] [11,14] [15,18] | 7,50 | 60 |
| S2 daté, S3..S5 relatifs, S4 daté large | 7,85 | 48 |

Cause résiduelle : S2 (« Canal+ ») est abandonné dans 23 parties : sa fenêtre (naissance + 1 à 4 mois) tombe sur D04 (assurance-vie, 1 à 3 mois après la naissance) et D03 (emprunt, échéance au mois 13). Les autres créneaux sont revenus à 22 abandons au total (S4 : 6, S5 : 3, S3 : 1).

### Écarts par rapport au commit 1 (34 parties)

- **Pauses** : 25,38 -> 25,09 (-0,29).
- **Cartes : 8,85 -> 7,94 (-0,9)**, 72 cartes de la référence non rejouées ; **abandons 14 -> 45**. Mieux que le commit 2 (7,65 ; 55), mais ni ≥ 8,5 ni ~14 : **cible non atteinte**. Sur la mesure de `test_cadence` (120 parties, C00 comprise, 3 politiques) : 9,10 cartes en moyenne, 117 parties sur 120 à 8 cartes ou plus (3 parties à 7).
- **Titres** : apprenti 6 -> 9, neveu_matelas 3 -> 5, fourmi 7 -> 6, escargots 5 -> 3, ecureuil 3 -> 4, bon père 4 -> 1, golden_boy 2 -> 2, cigale 1 -> 1, marin 3 -> 3.
- **Écarts de patrimoine > 500 €** : 26 parties sur 34 ; colonne « cause » du tableau (naissance décalée, héritage tiré plus tôt, coûts de vie).

### Tests assouplis (réexamen demandé)

- `test_cadence` : cartes 7 à 10 par partie (et non 8 à 10) : 3 parties sur 120 ont 7 cartes. PEL ≤ 08/1984 et D08 au mois tiré ou le suivant : inchangés (justifiés, mesurés).
- `test_accueil` : or au plus tard au mois 11 en 1984 et 1999 à 94 % : inchangés ; niveau branche : 5 parties de tolérance (12 graines) pour l'or au mois 8.
- `test_foyer` C06 ≥ 36/40 et `test_logique` CA-12 sur 12 ans : inchangés (C06 prêtée : voir le niveau complet ; faillite du joueur de test vers le mois 157).

### Tableau par partie (commit 1 -> commit bis ; mois relatifs à janvier 1984 ; « cause » = naissance, coûts ajoutés, créneaux abandonnés)

| partie | naissance (mois) | pauses | ajoutées | perdues (hors cartes) | cartes | titre | Δ patrimoine (€) | cause |
|---|---|---|---|---|---|---|---|---|| integrale_g7_actif | 15 → 14 | 11 → 14 | accrochage, medical |  | 0 → 0 | apprenti → apprenti | -2741 | naissance mois 15->14 ; accrochage  |
| integrale_g7_passif | 15 → 14 | 11 → 12 |  |  | 0 → 0 | neveu_matelas → neveu_matelas | -2237 | naissance mois 15->14  |
| tout_allume_g7_actif_alterner | 15 → 14 | 27 → 27 | accrochage |  | 9 → 7 | bon_pere → apprenti | -2145 | naissance mois 15->14 ; accrochage S2=fenetre S4=fenetre S7=fenetre |
| tout_allume_g7_passif_depenser | 15 → 14 | 26 → 26 |  |  | 10 → 9 | escargots → escargots | -2542 | naissance mois 15->14 S2=fenetre |
| tout_peugeot_g7 | 15 → 14 | 28 → 27 |  | medical | 9 → 8 | apprenti → apprenti | -4953 | naissance mois 15->14 S2=fenetre S7=fenetre |
| profil_apprenti_g7 | 15 → 14 | 27 → 28 | accrochage | medical | 10 → 9 | bon_pere → marin | -2298 | naissance mois 15->14 ; accrochage S2=fenetre |
| profil_neveu_matelas_g7 | 15 → 14 | 26 → 27 | accrochage | medical | 9 → 9 | golden_boy → golden_boy | -2789 | naissance mois 15->14 ; accrochage S2=fenetre |
| profil_bon_pere_g7 | 15 → 14 | 26 → 27 | accrochage | medical | 9 → 9 | escargots → escargots | -1865 | naissance mois 15->14 ; accrochage S2=fenetre |
| profil_golden_boy_g7 | 15 → 14 | 26 → 27 | accrochage |  | 10 → 9 | fourmi → fourmi | -2002 | naissance mois 15->14 ; accrochage S2=fenetre |
| profil_marin_g7 | 15 → 14 | 26 → 27 | accrochage | medical | 9 → 9 | cigale → cigale | -3762 | naissance mois 15->14 ; accrochage S2=fenetre |
| profil_fourmi_g7 | 15 → 14 | 26 → 27 | accrochage | medical | 9 → 9 | marin → marin | -2637 | naissance mois 15->14 ; accrochage S2=fenetre |
| profil_cigale_g7 | 15 → 14 | 26 → 26 |  |  | 10 → 9 | neveu_matelas → neveu_matelas | -1520 | naissance mois 15->14 S2=fenetre |
| profil_escargots_g7 | 15 → 14 | 26 → 27 | accrochage | medical | 9 → 9 | ecureuil → ecureuil | -1875 | naissance mois 15->14 ; accrochage S2=fenetre |
| profil_ecureuil_g7 | 15 → 14 | 26 → 27 | accrochage | medical | 9 → 9 | apprenti → apprenti | -2045 | naissance mois 15->14 ; accrochage S2=fenetre |
| pref_g01 | 15 → 11 | 27 → 24 |  |  | 10 → 8 | fourmi → fourmi | 1154 | naissance mois 15->11 S2=fenetre S5=fenetre |
| pref_g02 | 15 → 17 | 26 → 26 | medical |  | 10 → 9 | apprenti → apprenti | 7626 | naissance mois 15->17 S10=fenetre |
| pref_g03 | 15 → 10 | 26 → 26 | accrochage |  | 9 → 9 | bon_pere → apprenti | 847 | naissance mois 15->10 ; accrochage S2=fenetre |
| pref_g04 | 15 → 10 | 25 → 25 |  |  | 9 → 8 | marin → bon_pere | 2815 | naissance mois 15->10 S2=fenetre S10=projet |
| pref_g05 | 15 → 9 | 26 → 28 | frigo, accrochage | medical | 9 → 8 | marin → marin | -1808 | naissance mois 15->9 ; accrochage ; frigo S2=fenetre S4=fenetre |
| pref_g06 | 15 → 9 | 27 → 24 |  |  | 10 → 8 | bon_pere → golden_boy | 358 | naissance mois 15->9 S2=fenetre S7=fenetre |
| pref_g07 | 15 → 14 | 27 → 28 | accrochage | medical | 10 → 9 | ecureuil → ecureuil | -2332 | naissance mois 15->14 ; accrochage S2=fenetre |
| pref_g08 | 15 → 14 | 27 → 26 |  |  | 10 → 9 | apprenti → apprenti | -2857 | naissance mois 15->14 S2=fenetre |
| pref_g09 | 15 → 17 | 27 → 26 | accrochage | medical | 9 → 9 | fourmi → fourmi | 1285 | naissance mois 15->17 ; accrochage S9=fenetre |
| pref_g10 | 15 → 12 | 26 → 24 |  |  | 9 → 8 | fourmi → neveu_matelas | 290 | naissance mois 15->12 S5=fenetre S10=projet |
| pref_g11 | 15 → 15 | 26 → 26 |  |  | 9 → 9 | escargots → fourmi | -248 |  S4=fenetre |
| pref_g12 | 15 → 11 | 27 → 24 |  |  | 9 → 7 | golden_boy → apprenti | -83 | naissance mois 15->11 S2=fenetre S5=fenetre S10=fenetre |
| pref_g13 | 15 → 13 | 26 → 25 |  |  | 10 → 8 | fourmi → fourmi | 143 | naissance mois 15->13 S2=fenetre S10=fenetre |
| pref_g14 | 15 → 15 | 26 → 25 | accrochage |  | 10 → 8 | ecureuil → ecureuil | -401 | accrochage S4=fenetre S6=fenetre |
| pref_g15 | 15 → 17 | 26 → 25 | cambriolage |  | 10 → 8 | escargots → escargots | 1816 | naissance mois 15->17 ; cambriolage S7=fenetre S10=fenetre |
| pref_g16 | 15 → 16 | 26 → 23 |  |  | 9 → 7 | escargots → neveu_matelas | -150 | naissance mois 15->16 S4=fenetre S6=fenetre S10=projet |
| pref_g17 | 15 → 14 | 25 → 25 |  |  | 9 → 9 | neveu_matelas → neveu_matelas | -2356 | naissance mois 15->14 S10=projet |
| pref_g18 | 15 → 15 | 25 → 24 |  |  | 9 → 8 | fourmi → ecureuil | -597 |  S4=fenetre S10=projet |
| pref_g19 | 15 → 10 | 27 → 24 |  |  | 10 → 7 | fourmi → fourmi | -53 | naissance mois 15->10 S2=fenetre S3=fenetre S7=fenetre |
| pref_g20 | 15 → 13 | 27 → 26 |  |  | 9 → 9 | apprenti → apprenti | -3382 | naissance mois 15->13 S2=fenetre |


## Corrections du lot 13 vie (lot_13_fin V1 à V10, dev-logique)

Aucune règle de jeu modifiée (cours 1984-2003 identiques, `test_reference_1984` inchangé). Seules les références de test ont été recalées, à partir de mesures. Précision V10 : **45 abandons par fenêtre + 5 de S10 par projet** (par fenêtre : S2 23, S4 6, S7 5, S5 3, S6 2, S3 1, S9 1 ; S10 : 4 + 1).

Seule modification de code : `Records.enregistrer` (V2) : une égalité d'écart n'est plus un record (`EPS_EGALITE`, `snappedf` rendait 11.305100000000001 contre 11.3051 relu du fichier) ; test de régression dans `test_records_v2`.

Valeurs de référence changées :
- CA-L7 (`test_projets`) et `recette_rue` : 171 614,05 F / 635,76 F / 11 interruptions -> 153 634,15 F / 374,62 F / 14.
- CA-L6 : parties sous 8 cartes <= 8 -> <= 34 (33 mesurées sur 120 après C1 et C2, 31 avant ; arbitrage 2) ; parties à 6 cartes <= 1 -> <= 10 (8 mesurées) ; aucune à 5 ou moins ; moyenne >= 7,5.
- CA-L3 : fenêtre de la cause de perte m-6..m+1, et cause « chaîne un mois sur deux » acceptée (g37).
- CA-L5 : choix du projet 2 admis en 03 ou 04/1987 si D08 tombe en 01 ou 02/1987 (12 graines sur 40).
- CA-B1 (`test_10a_bis`, R-CADENCE) : exception nommée passage -> vie en 02/1989 (4/200 : Gérard g13, g93, g164, g171).
- CA-B2 : bon_pere (Gérard) <= 38 % (mesuré 37,5), neveu_matelas (Christine) >= 2,0 % (mesuré 2,5).
- CA-B4 : la BNP est la manchette L11, notification de kiosque de plus basse priorité : 57/60 graines (>= 90 %), jamais de pause.
- `test_chapitre_1989` : fenêtre de D08 (`heritage.av.fenetre`) au lieu de l'ancien `d`.
- Jetons `donateur` et `donateur_fait` ajoutés à `JETONS_MOTEUR` des tests de chapitres 1994, 1999, 2004.
- Accueil (`test_accueil`, `recette_accueil`) : seuils identiques à tous les niveaux ; 1984 (arbitrage 2) : or <= mois 8 dans >= 85 % (était 90 %), or <= mois 11 dans 100 % avec cause unique (toute partie au-delà du mois 8 a la naissance au mois 9), or après D02 dans 100 %, or avant D03 et ordre pédagogique dans >= 90 % ; 1999 : tous les produits <= mois 20 dans >= 93 % (était 95 %), <= 24 toujours.
- `recette_rue` : Jean-Mi devant le joueur passif « au plus tard en 10/1986 » (09/1985 à 10/1986 admis ; avant seulement 01/1986 ou 10/1986).
- `recette_titres` : cartes_min 5 -> 4 (fourmi : >= 4 épargnes ; cigale : >= 4 dépenses).
- `recette_foyer` FO2 : 8 à 10 cartes -> 7 à 10 (3 parties sur 120 à 7).
- `recette_routage` : « projet » et « gazette » ont leurs fenêtres : le genre est le kind (le repli sur le courrier reste admis).
- CA-12 (`test_logique`) : tous les mois contrôlés (le saut `m >= 150` est retiré) ; le joueur actif de test vend de la SICAV si son compte passe sous 0.
- R-MIROIR (`test_revenus_subis`) : refondu ; seuils par événement de l'arbitrage 2 en points face à Tata : chômage partiel 0,25, licenciement 0,75, augmentation 0,75, baisse des salaires 1,0, plus le signe de l'écart inchangé sur 20 cas. 4 événements (licenciement, chômage partiel, baisse, augmentation), 5 graines, coussin de 10 000 F (le joueur ne tire plus sur le Livret A à l'échéance d'un projet). Contrôles : écart face à Matelas inchangé au centime ; écart en francs face à Tata = seulement les intérêts du Livret que Tata ne touche pas (identité exacte) ; écart en points face à Tata <= 0,25 uniquement pour le chômage partiel (licenciement 0,58, baisse 0,88, augmentation 0,54 : effet arithmétique x*L/T, imprimés en MESURE).

Mesure de faillite du joueur actif (V9, `test_faillite_mesure`) : 0 faillite sur 400 parties P-REF (200 depuis 1977, 200 depuis 1984).

### Arbitrage 2 (lot_13_fin.md) : corrections C1 et C2, re-gel n° 2 ter

- **C1, PEL au plus tard en 07/1984 dans 100 % des parties.** Diagnostic : l'exception de la cadence « un coup dur juste après une carte garde sa pause » (`Cadence.peut_passer`, lot 04) laissait une voiture tirée au mois 5 passer après la carte du mois 4 ; l'écart de 2 mois repoussait alors D02 (date limite au mois 6) au mois 7 = 08/1984 (3 graines sur 200). L'anticipation « date limite d'une présentation non faite » ne protégeait pas D02 parce que l'exception retournait `true` avant de la consulter. Correctif (`cadence.gd`, `_d02_au_mois_suivant`) : l'exception ne s'applique pas quand D02 est daté du mois suivant ; l'événement ne passe pas ce mois-ci (notification s'il est sans décision, sinon il reste en file). Aucun tirage ajouté ni retiré. `test_cadence` CA-FO2 : PEL <= 07/1984 (la tolérance 08/1984 est retirée) ; `recette_foyer` FO2 : 200/200.
- **C2, doublon de « voiture ».** Cause : `_relire_vie_chapitre` n'espaçait pas le calendrier entier : la panne forcée de la coïncidence d'un krach était relue à la bascule de chapitre alors que celle du démarrage existait déjà (deux pannes forcées le même mois, p. ex. 11/1987 en départ 1977, graines 2, 9, 10, 13, 21...), et le forcé n'était jamais comparé aux aléatoires voisins. Correctif (`etat_partie.gd`) : seconde passe après la relecture, le forcé est gardé (une seule panne forcée par mois), l'aléatoire à moins de l'écart d'un forcé est écarté ; aucun tirage. Test neuf `test_espacement_vie` : 200 graines en parties 1977 -> 2008 et 1984 -> 2003, 0 paire du même type à moins de 24 mois ; exception nommée mesurée (10 puis 10 parties : un aléatoire déjà arrivé, impossible à écarter, suivi de la panne forcée du krach, gardée) ; régressions nommées 1977 g2, g9, g10 et 1984 g5.
- **Re-gel n° 2 ter** (`test_reference_1984`, 34 parties) : une seule partie change, `pref_g11` (voiture du mois 5 : D02 passe du mois 7 au mois 6, patrimoine 17 469,51 -> 17 481,61, 26 interruptions inchangées, titre fourmi inchangé). Garde-fous : cartes 7,94 (>= 7,85), abandons de créneaux inchangés (50 par la mesure du journal, 41 de fenêtre), pauses inchangées (26 pour `pref_g11`) : respectés.
- Cours 1984-2003 : non touchés (aucune donnée de marché modifiée).

Plafonds restant à 100 % non tenus : voir la décision de l'arbitrage 2 (point 1 accepté : or <= mois 11 et cause unique ; or avant D03 >= 90 %).

- **Accueil 1984, seconde cause mesurée (hors plan)** : 4 parties sur 200 (g7, g8, g108, g144) ont l'or au mois 10 sans naissance au mois 9 : un coup dur tiré ("voiture" au mois 8) occupe la pause du mois 8 (R-CADENCE, le coup dur passe avant la file). Le test admet cette cause, nommée et comptée, en plus de la naissance au mois 9 ; toute autre cause reste un KO. Ces 4 graines sont à signaler au chef de projet : le plan annonçait une cause unique.
- Mesures finales : `test_projets` CA-L6 : 33 parties sous 8 cartes (seuil 34), 8 à 6 cartes (seuil 10), 0 à 5 ou moins, moyenne 8,07 ; `test_espacement_vie` : 0 paire sur 400 parties, 20 exceptions nommées ; cours 1978-2003 : md5 d'ensemble des 13 séries `bee84d50de21f60dc1df7bdadf324533` (P1 et P0), inchangé.
- **Ordre pédagogique 1984 assoupli de 100 % à 90 %** (arbitrage 2) : 18 inversions sur 200 parties (D04 assurance-vie avant D03 emprunt), les mêmes 18 parties que « or après D03 » (naissance au mois 9). La seconde cause de l'or tardif (g7, g8, g108, g144 : voiture au mois 8) est admise dans `test_accueil`, nommée et comptée.

## Lot 14, re-gel n° 3 (les actions avant la SICAV)

Changements : `regles.json > accueil > ordre` (`actions` avant `sicav`), suite de 1984 D06 (emprunt vu ; taux fixe depuis 6 mois ou mois 25) puis D05 (actions vues et assurance-vie vue ou aucune naissance ; actions détenues depuis 3 mois ou mois 31), textes D05 / D06 / présentations du monde, carnet des 6 chapitres. Aucune donnée de marché touchée.

Garde-fous sur les 34 parties (base = commit 2, identique à main) : cartes 7,94 -> 7,94 (>= 7,85) ; abandons 50 -> 50 (45 de fenêtre + 5 de projet) ; pauses 25,09 -> 25,00 (24 à 26) ; 20 patrimoines changent (-1 402 à +1 772 €), 4 titres changent.

**Décision (lot_14.md §9, 2026-12-12) :** D05 reste à l'échéance 31 ; CA-R2 `bon_pere` devient 7 % à 25 % (14 à 50 sur 200 ; mesuré 15, contre 24 avant le lot). Plafond et CA-R3 inchangés. Aucun test de `tests/recette/` ne porte ce plancher. Si `bon_pere` passe sous 14, c'est un point d'arrêt.

Références de test recalées (valeurs seulement, graine 7 actif) : `test_foyer` REF_PATRIMOINE_F 153 634,15 -> 154 150,58 F et REF_FRAIS_F 374,62 -> 401,30 F ; mêmes valeurs dans `test_projets` CA-L7 et `recette/test_recette_rue`. `test_reference_1984` : 34 parties refigées.

| partie | D05 SICAV (mois) | D06 actions (mois) | pauses | delta patrimoine (€) | titre |
|---|---|---|---|---|---|
| integrale_g7_actif | 22 -> 25 | 25 -> 22 | 14 -> 14 | +78,72 | apprenti |
| integrale_g7_passif | 25 -> 31 | 31 -> 25 | 12 -> 12 | 0 | neveu_matelas |
| tout_allume_g7_actif_alterner | 24 -> 31 | 31 -> 24 | 27 -> 27 | +71,74 | apprenti |
| tout_allume_g7_passif_depenser | 25 -> 31 | 31 -> 25 | 26 -> 26 | 0 | escargots |
| tout_peugeot_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | 0 | apprenti |
| profil_bon_pere_g7 | 25 -> 31 | 31 -> 25 | 28 -> 28 | +176,79 | marin -> bon_pere |
| profil_golden_boy_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | +251,63 | golden_boy |
| profil_escargots_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | 0 | escargots |
| profil_fourmi_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | 0 | fourmi |
| profil_cigale_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | 0 | cigale |
| profil_marin_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | +192,67 | marin |
| profil_neveu_matelas_g7 | 25 -> 31 | 31 -> 25 | 26 -> 26 | 0 | neveu_matelas |
| profil_ecureuil_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | 0 | ecureuil |
| profil_apprenti_g7 | 25 -> 31 | 31 -> 25 | 27 -> 27 | +71,99 | apprenti |
| pref_g01 | 25 -> 29 | 31 -> 25 | 24 -> 25 | +1458,90 | fourmi |
| pref_g02 | 25 -> 31 | 31 -> 25 | 26 -> 26 | +1409,69 | apprenti |
| pref_g03 | 25 -> 29 | 33 -> 25 | 26 -> 26 | +1771,66 | apprenti -> bon_pere |
| pref_g04 | 25 -> 31 | 29 -> 25 | 25 -> 24 | -1401,91 | bon_pere -> marin |
| pref_g05 | 25 -> 31 | 29 -> 25 | 28 -> 27 | -736,11 | marin -> apprenti |
| pref_g06 | 25 -> 31 | 30 -> 25 | 24 -> 24 | -633,01 | golden_boy |
| pref_g07 | 25 -> 31 | 31 -> 25 | 28 -> 28 | 0 | ecureuil |
| pref_g08 | 25 -> 31 | 31 -> 25 | 26 -> 26 | +58,62 | apprenti |
| pref_g09 | 25 -> 31 | 31 -> 25 | 26 -> 26 | -168,51 | fourmi |
| pref_g10 | 25 -> 31 | 29 -> 25 | 24 -> 24 | -359,29 | neveu_matelas |
| pref_g11 | 25 -> 33 | 33 -> 25 | 26 -> 26 | 0 | fourmi |
| pref_g12 | 25 -> 31 | 29 -> 25 | 24 -> 23 | -190,89 | apprenti |
| pref_g13 | 25 -> 31 | 31 -> 25 | 25 -> 25 | -475,35 | fourmi |
| pref_g14 | 25 -> 31 | 31 -> 25 | 25 -> 25 | 0 | ecureuil |
| pref_g15 | 25 -> 31 | 31 -> 25 | 25 -> 25 | 0 | escargots |
| pref_g16 | 25 -> 31 | 31 -> 25 | 23 -> 23 | +1,87 | neveu_matelas |
| pref_g17 | 25 -> 31 | 31 -> 25 | 25 -> 25 | 0 | neveu_matelas |
| pref_g18 | 25 -> 31 | 31 -> 25 | 24 -> 24 | 0 | ecureuil |
| pref_g19 | 25 -> 29 | 31 -> 25 | 24 -> 24 | +1070,61 | fourmi |
| pref_g20 | 25 -> 31 | 35 -> 25 | 26 -> 25 | -796,86 | apprenti |

Attentes d'ordre mises à jour (commit 3) : `test_demo` (D06 avant D05, actions <= mois 25, SICAV <= mois 31), `test_accueil` (ordre par défaut), `test_catalogue` (`sicav.presentation` exceptée de CA-M3), jeu d'essai `tests/donnees/chapitres/1984/banque.json` (déclencheurs ; D06 `produits: [actions]` comme les données réelles), nouveau `test_ordre_actions` (lourd ; 1 200 parties : actions avant la SICAV 200/200 sur les 6 départs).

### Mesures de l'arbitrage (34 parties de référence, P-REF 200 graines)

Base avant le lot : abandons de fenêtre 45, pauses 25,09, cartes 7,94, `bon_pere` 24/200.

| échéance D05 | abandons de fenêtre (<= 48) | pauses (24-26) | cartes (>= 7,85) | bon_pere /200 |
|---|---|---|---|---|
| 25 | 63 | 24,50 | 7,41 | 21 |
| 27 | 65 | 24,47 | 7,35 | 21 |
| 29 | 65 | 24,47 | 7,35 | 21 |
| **31 (retenu)** | **45** | **25,00** | **7,94** | **15** |
| 32 | 47 | 25,00 | 7,88 | 13 |
| 33 | 46 | 25,03 | 7,91 | 12 |
| 35 | 58 | 24,68 | 7,56 | 12 |

À une échéance de 25 à 30, la SICAV tombe sur le créneau de la carte S5 (abandons de S5 : 3 -> 21 à 29).

### Garde-fous à l'échéance 31 (retenue), tous tenus

- Cartes 7,94 (>= 7,85) ; abandons de fenêtre 45 (<= 48), abandons de projet 5 comptés à part ; pauses 25,00 (24-26).
- PEL (D02) au plus tard en juillet 1984 : 100 % (34 parties, 200 graines, 120 parties de cadence).
- Or 1984 : mois 8 ou avant 178/200 (>= 85 %), mois 11 au plus ; après D02 100 %, avant D03 100 %. 1999 : 189/200 au mois 20 (>= 93 %), max 23 ; or mois 8 ou avant 197/200.
- CA-L6 : 33 parties sous 8 cartes (<= 34), 8 à 6 (<= 10), aucune à 5 ou moins, moyenne 8,09 (>= 7,5).
- R-MIROIR (CA-J2) : vert, inchangé. Titres : de 13 à 50 sur 200, `bon_pere` 15 (>= 14).
- Actions avant la SICAV : 200/200 sur les départs 1977, 1984, 1989, 1994, 1999, 2004.
- Valeurs graine 7 (foyer, projets, recette rue) : 154 150,58 F / 401,30 F / 14 interruptions.
- Cours : md5 `bee84d50de21f60dc1df7bdadf324533` (P1 et P0).

### Références figées recalées après la série complète (valeurs seulement)

- `test_canaux` CA-J3 (REF_20, Christine 1989-1993, patrimoine / frais) : 14 parties sur 20, cause : actions avant la SICAV (le test était vert au commit 2). g1 33946.2286/180.6725 -> 34122.0906/173.0353 ; g2 29884.9556/203.4868 -> 30212.3344/200.8195 ; g3 32980.8570/180.1404 -> 33259.0358/162.9310 ; g4 20828.0533/941.7394 -> 20511.8007/921.6127 ; g5 18826.8786/424.0960 -> 18694.4717/418.3769 ; g6 23871.8780/981.3755 -> 23593.1517/961.7097 ; g8 25437.9683/95.0261 -> 25522.5818/94.8894 ; g9 26123.6274/471.5356 -> 25987.6579/464.9328 ; g10 18445.5847/267.1269 -> 18379.5453/264.7285 ; g12 23484.6203/217.7830 -> 23419.7843/215.4244 ; g13 32158.2868/1045.1575 -> 31866.5651/1026.1764 ; g16 18608.4690/65.6209 -> 18701.4066/64.9543 ; g19 29836.5644/100.9769 -> 29950.9811/101.7586 ; g20 20585.9885/443.8496 -> 20444.2022/437.8812.
- `test_fragments` (Christine, 20 parties, md5 de l'état) : 20 md5 recalculés, 20 patrimoines identiques à la référence précédente. Causes : l'or au carnet (`rang` / `total` des cartes, commit 1 ; vert sur main) puis l'ordre actions / SICAV (commit 3).

- Rang : `pref_g19` passe du rang 3 au rang 2 (titre `fourmi` inchangé), à cause de l'ordre actions / SICAV.
