# 55. Game design : actions individuelles génériques et or (1994-2003), vitrine « bulle », plan pour 1984-1993

> Game designer, 2026-12-09. Commande : `docs/lots/lot_12.md` §1 (experts) et §0.3, §0.4, §5.3. Sources : docs/10 (09/12 : J7 actions génériques, J8 or, J1 bulle), docs/48 révisé, docs/50, docs/51, code lu (`titres.gd`, `krach.gd`, `etat_partie.gd`).
> **Prime sur docs/51** pour les points listés au §7 ; prime sur docs/48 §2.1-2.2 pour l'or et les actions génériques (§5). Ne change aucune décision du §0 de lot_12, sauf 4 écarts signalés **[ÉCART]** avec leur raison.
> Certitude : A vérifié, B probable, C reconstitué. Textes : vouvoiement, banquier ≤ 60 mots, passages ≤ 15, « pourquoi » ≤ 15, « un an après » ≤ 30.

---

## 0. En bref

| # | Décision proposée | Plaisir | Pédagogie | Coût |
|---|---|---|---|---|
| 1 | Jean-Mi garde ses deux histoires (BNP 1998, France Télécom 2000-2003) sur séries cotées non achetables ; un `texte_long` dit qu'il a fait **ce que la banque vous propose aussi** (actions en direct), mais sur une seule entreprise | fort (le rival porte le drame de l'action unique que la famille générique n'a plus) | fort (concentration) | nul (données) |
| 2 | France Télécom 1997 : **kiosque**, pas message de la banque **[ÉCART]** | — | moyen (un banquier qui nomme une action ressemble à un tuyau) | nul |
| 3 | NB6 (or) en **1996-01** au lieu de 1995-10 **[ÉCART]** ; AB6 2000-09 gardé, échéance 2000-11 | faible | fort (pas d'« or refuge » présenté juste après une baisse) | nul |
| 4 | Or : taux attendu **INF − 1** (prime de 5 % étalée sur 5 ans, réel ≈ 0), compté dans la part risquée, taxe de vente hors calcul (« avant impôts ») | — | fort | nul (`objectifs.json`) |
| 5 | **G1** : l'or hors du krach (instantané, ventes « déserteur », concentration) | — | fort (vendre son or n'est pas déserter la Bourse) | faible (4 conditions) |
| 6 | Vitrine « bulle » 2002-09 : textes vérifiés ; « un an après » 2003-09 cite le creux de mars 2003 ; `golden_boy` 1994 et 1999 reformulés pour rester vrais sur une série aléatoire | moyen | **fort** (anti-timing) | nul |
| 7 | Exemples stables « Peugeot, L'Oréal, Michelin, Saint-Gobain » (noms inchangés 1950-2020) **[ÉCART]** (BNP devient BNP Paribas en 2000) | — | faible | nul |
| 8 | Série `actions` = **petit panier** (avis : `volSpe` ≈ 0,15 plutôt que 0,25 ; à trancher par docs/53) **[ÉCART, avis]** | moyen (rejouabilité sans loterie) | moyen | nul |
| 9 | Plan de génériser 1984-1993 au re-gel : titres nommés `fin` 1977-12 (cotés, vendables), Jean-Mi garde Peugeot, Saint-Gobain 1986 → kiosque, ≈ 3,5 dev-j | moyen | fort (cohérence 1984 → 2003) | moyen |

Ce que le joueur perd avec la famille unique : le choix « quelle entreprise ? » (une décision sans enjeu réel, il l'a dit). Ce qu'il garde : la décision **actions en direct ou fonds**, plus lisible, et le drame d'une seule action, porté par Jean-Mi.

---

## 1. Principes retenus

1. **Une famille, une ligne.** `actions` compte comme une seule ligne partout : concentration de l'objectif (> 50 % du risqué : 3,5 pts), `ligne_max_krach` des titres (`marin`), barres du krach. Un joueur « tout en actions individuelles » n'est donc jamais `marin` ni « diversifié » : la diversification passe par SICAV, PEA de SICAV, tracker. C'est la leçon voulue (lot_12 §0.3.6), elle est vraie dans la vie (un particulier en direct détient peu de lignes).
2. **Les lignes nommées encore détenues** (Gérard venu de 1984/1989) restent des lignes distinctes : Peugeot 40 % + actions 40 % + SICAV 20 % n'est pas pénalisé. Il a réellement diversifié ; aucune fusion de lignes.
3. **Un rival n'utilise que des produits accessibles au joueur** : Jean-Mi achète des actions **en direct, comptant** (BNP, France Télécom). Le joueur peut faire la même chose avec la famille ; seule la série diffère (une entreprise contre un panier). On le dit dans un `texte_long`, jamais « vous auriez pu acheter BNP ».
4. **L'or n'est pas la Bourse.** Il compte dans la part risquée (objectifs, `dormir`, `toit`) car son cours varie, mais **pas** dans les mécaniques du krach (titres `golden_boy` / `marin`, instantané, « tout vendre »). Il ne se distingue d'une arnaque (télécartes N06, « une cote n'est pas un prix ») que par une chose, à dire au joueur : **son cours est public, chaque jour**.
5. **Rien n'invite à acheter l'or « parce que la Bourse baisse »** : aucune présentation d'or dans les 3 mois qui suivent une pause de marché ; aucun texte « valeur refuge » sans la phrase « il peut baisser des années durant ».
6. Sur la série du jeu (C, lot_12 §0.4.4), l'or est **la meilleure contre-illustration du mythe** : acheté en 01/1996 à ≈ 290 €/once, il vaut 247 en 12/1998 (−15 %, −19 % prime comprise) et 331 en 12/2003 (+14 %, ≈ 0 après prime et taxe de vente) ; le Livret A a fait ≈ +25 % sur la même durée. En 1999-2003 il tient pendant que la Bourse perd la moitié : la diversification sans gagnant évident.

---

## 2. Chapitre 1994-1998 (équipe A) : écarts par fichier

### 2.1 `chapitre.json`
- `passage.texte_attente` (≤ 15 mots, vu par Gérard seulement, dit l'écart assumé) : « Le franc vit ses dernières années ; à la banque, les actions deviennent une seule famille. » (15 mots).
- `moments` : inchangés (1994-09, 1995-09, 1996-04, 1997-10, 1998-08, 1998-09, 1998-12).

### 2.2 `banque.json`
| Élément | Valeur |
|---|---|
| **NB1** | `produit` `actions`, `quand` 5 → `echeance` 7, jouable, titre « ACTIONS INDIVIDUELLES », `compare` [sicav], `risque` true. Texte docs/54 (repli lot_12 §5.2). **Vu aussi par Gérard** (produit neuf `actions`, R-UNE-FOIS) : c'est voulu, c'est là qu'il apprend le changement. `plus` (≤ 60 mots) : « Une entreprise peut aussi réduire ou supprimer son dividende une mauvaise année. Ici, vos actions en direct forment une seule ligne : un petit panier de quelques entreprises, qui s'écarte de l'indice en bien ou en mal. Les titres que vous détenez déjà restent à vous. » (la leçon « dividende nul » de Peugeot ne s'applique plus à la famille : elle passe dans ce texte). |
| **NB4** | **retiré de `banque.json`** **[ÉCART]** : un banquier qui annonce une action nommée ressemble à un conseil. Remplacé par le kiosque NK09 (§2.3). NP08 (Jean-Mi, 1997-12) inchangé. |
| **NB6** | `produit` `or`, `quand` **24 → `echeance` 25 (1996-01 → 1996-02)** **[ÉCART]**, jouable, titre « L'OR », bouton ACHETER, `compare` [livret, actions], `risque` true, ticket [« Ni intérêt ni dividende », « 5 % à l'achat, taxe à la vente »]. Texte docs/54 ; contrainte : contenir « cours public » et « peut baisser des années ». Repli (≤ 60 mots) : « L'or ne verse ni intérêt ni dividende. Son cours est public et change chaque jour : il peut monter quand la Bourse baisse, mais aussi baisser des années durant. Pièces et lingots se paient avec une prime à l'achat ; à la vente, une taxe est prélevée sur le prix. » `plus` : « Contrairement à un objet de collection, l'or a un prix connu de tous et se revend facilement. Mais il ne rapporte rien en attendant. » |
| Pourquoi 1996-01 | 1995-10 (lot_12) suit d'un mois « un an après » 1995-09 (deux mois de suite : interdit par R-CADENCE, il glisserait sur NT4) et présenterait l'or juste après une baisse (invitation au market timing « refuge »). 1996-01 : marché calme, aucune pause en 12/1995 si NT4 tombe en 11, 1996-03 libre avant l'échéance P1 de 04. |
| NT4 (`foyer.json`) | fenêtre **1995-11 → 1995-12** (au lieu de 02/1996), pour libérer 1996-01/02. |
| `ordre_carnet` | livret, pel, sicav_monetaire, emprunt, av, sicav, scpi, pea, **actions, or** ; les lignes nommées détenues s'affichent ensuite (tuile « détenu », I3). |
| `versements.eligibles` | **sans `or`** (G2) : un achat mensuel paierait 5 % de prime chaque mois ; ni réaliste (pièces), ni pédagogique. `actions` : comme les titres nommés avant (règle du moteur). |
| `rattrapage.ordre` (Christine) | inchangé (l'or est un produit neuf, présenté par NB6 à tous). |

### 2.3 `rue.json`, `temoins.json`
- `temoins.json > jeanmi > plan.titre` « bnp » (D1), inchangé. Série BNP cotée, non achetable (`fin` 1993-12) : conforme au principe 3.
- **NP11** (1998-06, ★) : ajouter `long` + `texte_long` : « Jean-Mi achète des actions en direct, comme la banque vous le propose, mais toutes d'une seule entreprise, avec toutes ses économies. »
- **NK09** (kiosque, 1997-10) : « France Télécom entre en Bourse : près de quatre millions d'actionnaires » (A date 20/10/1997 ; B pour 4 millions). Aucun produit, aucun prix.
- Réactive NR01 (`achat_action`) : se déclenche sur `actions` (type `action`) ; jamais sur l'or (type `sicav`), vérifié dans `etat_partie.gd` l. 591. Inchangée.

### 2.4 `titres.json` (paramètres, à recalibrer par A)
| id | Écart |
|---|---|
| `golden_boy` | « pourquoi » : « Vendu dans le krach des obligations : fin 1998, la Bourse valait le double. » (13 mots ; vrai sur l'indice : 3 942,7 / 1 879,3 = ×2,1, A). L'ancien « la baisse est devenue une perte » est faux pour Gérard, dont les titres achetés avant 1994 étaient en gain. |
| `marin` | `marin_ligne_max` 0,60 gardé ; `actions` = une ligne (§1.1). Si `marin` < 3 % des parties : 0,70 avant toute autre retouche. |
| `ecureuil` | `produits_surs` [livret, pel] inchangé : détenir de l'or l'exclut (voulu : l'or n'est pas sûr). |
| Repères | chaque titre 3-25 % sur 200 graines ; la série `actions` aléatoire change les distributions : recalibrer `ecart_min` d'abord. |

---

## 3. Chapitre 1999-2003 (équipe B) : écarts par fichier

### 3.1 `vitrine.json` (bulle, J1 ; relu, conforme à lot_12 §5.3 avec 2 retouches)
| mois | pause | Écart / contrôle |
|---|---|---|
| 1999-12 | non | « L'an 2000 en fanfare » de docs/51 gardé : il installe l'euphorie sans rien annoncer (A5 respecté). |
| 2000-11 | non | texte docs/51 inchangé (−7,3 %). |
| 2001-08 | non | « La Bourse glisse » inchangé (−7,8 %, A). |
| 2001-09 | non, `sobre` | texte docs/51 ; **ni courbe ni leçon** (elles passent en 2002-09) ; aucun passage ni réactive en 2001-09/10 (D11). |
| 2002-07 | non | « La confiance s'effondre » (−12,4 %, A/B). |
| **2002-09** | **oui (vitrine)** | texte et leçon de lot_12 §5.3, inchangés ; contrôle : 2 777,4 < ½ × 6 625,4 (A) ; `{variation}` −17,5 % (pire mois de la période, A). |
| 2003-03 | non | « La guerre en Irak » inchangé (−60,5 % depuis 08/2000, A). |

### 3.2 `krach.json`
- `mois_krach` 2002-09, `mois_un_an_apres` 2003-09, titre « LA BULLE, UN AN APRÈS » (lot_12).
- **Texte** (29 mots, remplace celui de lot_12) : « Un an après, la Bourse a regagné du terrain, sans retrouver ses sommets. Elle était pourtant descendue plus bas, en mars 2003 : nul ne sait où une baisse s'arrête. » Contrôles (test) : 3 135,0 > 2 777,4 ; 2 618,5 (2003-03) < 2 777,4 ; 3 135,0 < 6 625,4 (A).
- Pourquoi : sur une partie 1984 → 2003, quatre « un an après » sur cinq donnent « Renforcer » devant (1988, 1991, 1999 au kiosque, 2003) ; seul 1995 dit l'inverse. La mention du creux de mars 2003 casse la règle « la vitrine, c'est le point bas ». Garde-fou « Un seul exemple, pas une règle. » obligatoire.
- `exemple` : 2 000 F (affiché en euros en 2003 : ≈ 300 €), `renfort_part` 0,5 : inchangés.

### 3.3 `titres.json`
| id | Écart |
|---|---|
| `golden_boy` | réactivé (lot_12) ; « pourquoi » remplacé par : « Vendu dans la chute de 2002-2003 : la Bourse est repartie, sans vous. » (12 mots). Il parle de l'indice (vrai : 12/2003 = 3 557,9 > tout cours de la fenêtre [2002-09, 2003-03]) et non de « votre » ligne : avec une série `actions` aléatoire, « la reprise s'est faite sans vous » pourrait être faux pour la ligne du joueur (erreur déjà commise, base §6). Test : indice de fin de chapitre > max de l'indice sur la fenêtre. |
| `marin` | « Le flegmatique de la bulle » (lot_12), « pourquoi » docs/51 « Trois ans de baisse : vous n'avez pas quitté le navire. » |
| Exception | supprimée : chaque titre 3-25 %. |

### 3.4 `banque.json`
| Élément | Valeur |
|---|---|
| AB1 | `actions` (texte et `plus` de NB1), Christine seulement (Gérard l'a vue en 1994). |
| AB5 (tracker) | `compare` **[sicav, actions]** (au lieu de [sicav]) : la fiche montre côte à côte fonds actif, panier d'actions en direct et indice. Nom affiché « Tracker CAC 40 » (E5), jamais de marque (docs/51 §3.6 « Lyxor » périmé). |
| **AB6** | `or`, `quand` 20 → **`echeance` 22** (2000-09 → 2000-11), Christine seulement, texte et ticket de NB6. Pourquoi l'échéance à 22 : AB4 (PEA) glisse souvent en 2000-08 (AT4 `fixe` en 06-07) ; 2000-09 serait alors le mois suivant. Victime attendue : le créneau AT5 pour Christine (A03 revient en AT6). Pas de récompense de timing : or acheté en 09/2000 ≈ 314 €, 12/2003 331 €, prime et taxe comprises ≈ −7 %. |
| `versements.eligibles` | sans `or` (G2). |
| `ordre_carnet` | … pea, actions, etf_cac40, or. |

### 3.5 `rue.json`, `temoins.json`
- `plan.titre` « france_telecom » (série `cache`, B) : inchangé. `regle_apres` « Tout sur une seule action, en ligne, comptant. »
- **AP04** (2000-03, ★) : ajouter `long` + `texte_long` : « Jean-Mi passe par un courtier en ligne, comme vous le pouvez depuis 1998 : toutes ses économies sur une seule action, comptant. »
- AP10 `texte_long` (docs/51) gardé : compare France Télécom (−88 %) à l'indice (−51 %), pas au produit du joueur.
- **AK10** (kiosque, 1999-07) : « L'or au plus bas depuis vingt ans : Londres vend ses lingots » (A : enchères britanniques dès 07/1999, once ≈ 252 $ le 20/07/1999). Contexte pour qui détient de l'or depuis 1996 ; aucune pause.

### 3.6 `chapitre.json`
- `moments` (lot_12) : 1999-12, 2000-04, 2001-01, 2001-09, 2002-09, 2003-09, 2003-12. AT10 en 2003-04 → 2003-07.

---

## 4. Monde (socle ou 12-F) : écarts et demandes

| # | Fichier / code | Écart | Coût |
|---|---|---|---|
| G1 | `krach.gd` `instantane`, `titres.gd` `noter_vente` et `ligne_max_krach`, vente « tout vendre » du krach (`etat_partie.gd` l. 685) | Ignorer les produits `famille == "or"` (comme `monetaire` dans `instantane`). Sans G1 : une vente d'or en 2002-09 compterait pour `golden_boy` (« déserteur de la bulle » pour avoir vendu son or), l'or serait vendu par « Vendre » au krach et ses barres calculées avec l'impôt des SICAV au lieu de la taxe forfaitaire. Il reste dans la vente automatique des projets et dans le patrimoine. | faible (≈ 0,3 dev-j) |
| G2 | `banque.json` 1994, 1999 | `or` absent de `versements.eligibles` (données des chapitres). | nul |
| G3 | `data/produits.json > actions > exemples` | **[ÉCART]** `["Peugeot", "L'Oréal", "Michelin", "Saint-Gobain"]` : noms stables de 1950 à 2020 (A), aucun nom daté à gérer (BNP → BNP Paribas 2000-05) ; Jean-Mi n'a pas besoin que BNP soit cité (le mot « exemple » suffit). Après 2021 (Peugeot → Stellantis) : à revoir avec le chapitre concerné. | nul |
| G4 | `marche.json` / série `actions` | Avis : le joueur lit « des actions », au pluriel ; une série à `volSpe` 0,25 se comporte comme **une** entreprise (écarts de ± 30 % à l'indice sur 2 ans, tirés au sort par graine). ≈ 0,15 (≈ 3 lignes) donne de la variété entre parties sans loterie et protège les textes calculés. Décision au boursier (docs/53). | nul |
| G5 | test socle ou chapitre | « Renforcer » au krach chez Gérard qui détient des titres nommés : les barres simulent un achat de titres nommés (hypothèse, sans ordre réel) ; l'achat réel passe par le formulaire et refuse les titres après `fin`. À vérifier : aucun message d'erreur, barres calculées. | test seul |

---

## 5. Objectif (`data/objectifs.json`, objectif-L) et amendements à docs/48

### 5.1 Taux attendus
| Ligne | Taux | Cert. |
|---|---|---|
| `actions` | INF + 5 − courtage d'achat / 5 ; **3,5 au lieu de 5 si la ligne `actions` > 50 % du versé risqué** (une ligne, §1.1) | C |
| Titres nommés détenus | inchangé (une ligne chacun) | C |
| **`or`** | **INF + 0 − 1,0** (prime de 5 % étalée sur 5 ans) ; aucune prime de risque, aucun revenu ; taxe de vente **non comptée** (règle « avant impôts » du panneau, comme l'impôt sur les plus-values des actions) | C |
| `etf_cac40` | INF + 5 − 0,25 − courtage / 5 (docs/48) | B/C |

- **PR** (docs/48 §2.1) : versé (actions + SICAV + titres PEA + **or** + escargots) / base au versé. `toit` : l'or entre dans le « versé risqué » avec le coefficient c. `dormir` : l'or pèse dans PR et tire TA − INF vers le bas (il ne « protège » pas une réserve).
- L'or au-delà de 50 % du risqué n'est pas pénalisé (pas une action) ; aucun contournement : 50/50 actions/or en 1995 donne TA ≈ 3,6 < LIV 4,5, pire que des actions seules.

### 5.2 Repères recalculés (série du jeu : INF 1994 = 1,7, 1995 = 1,8, 1999 = 0,5, 2000 = 1,7 ; E = taux − LIV si tout le placé est sur la ligne)
| Cas | E | Zone |
|---|---|---|
| 1995, actions individuelles seules (agence 1,3 %) | 4,94 − 4,5 = **+0,4** | orange |
| 1995, SICAV seule | 4,8 − 4,5 = +0,3 | orange |
| 1995, actions + SICAV à parts égales | 5,62 − 4,5 = **+1,1** | vert (limite) |
| 1995, emprunt d'État (≈ 7,5 %, B) | ≈ +3 | vert **sans action** |
| 1996-01, or seul | 0,8 − 4,5 = **−3,7** | rouge |
| 2000-09, or seul | −0,5 − 3,0 = −3,5 | rouge |
| 2001, tracker en ligne | 6,31 − 3,0 = **+3,3** | vert |
| 2001, actions individuelles seules en ligne | 5,06 − 3,0 = +2,1 | vert : limite connue, la concentration se lit dans `dormir`, pas dans `fructifier` |

Remplacent, dans docs/48 §2.2 et CA 10 bis, « deux actions à parts égales : vert » (impossible à partir de 1994).

### 5.3 Hypothèses du panneau (E6 ; aucune n'apparaît dans les messages)
- « Actions en direct : inflation + 5 points par an, dividendes compris, moins les frais ; 3,5 points si elles font plus de la moitié de vos placements risqués. »
- « Or : l'inflation, sans plus, moins la prime d'achat étalée sur 5 ans. Ni intérêt ni dividende. »

---

## 6. Calendrier et pauses

| Profil | docs/51 | Écarts | Mesure attendue | Si > 26 (E7) |
|---|---|---|---|---|
| Gérard 1994 | 22-25 | + NB1 (actions, neuve pour lui), + NB6 (or) ; NB4 devient kiosque (était sans pause) | 24-27 | retirer NT7, puis NT3 |
| Christine 1994 | 25-27 | + NB6 | 26-28 | NT7, NT3 |
| Gérard 1999 | 22-25 | 11 septembre sans pause (−1), vitrine 2002-09 (+1), « un an après » 2003-09 au lieu de 2002-09 (0) | 22-25 | — |
| Christine 1999 | 25-27 | + AB6 ; AT5 souvent évincé | 25-27 | AT7, puis AT3 |

Placements (R-CADENCE : jamais deux mois de suite) : NB1 en 1994-06/07 (1994-08 précède le krach du 09) ; NB6 1996-01/02 (NT4 resserré en 1995-11/12, échéance P1 en 04) ; AB6 2000-09 → 11 (après AB4, avant AB5 de 2001-01). Aucune présentation d'or dans les 3 mois qui suivent une pause de marché (1994-09, 1995-09, 1997-10, 1998-09, 2002-09) : à ajouter aux tests A et B.

---

## 7. Adaptation de docs/51 (sections périmées ; docs/51 n'est pas réécrit, ce tableau prime)

| docs/51 | Remplacé par |
|---|---|
| §0 tableau : vitrine 11 septembre, « un an après » 09/2002, France Télécom au catalogue | vitrine bulle 2002-09, « un an après » 2003-09 (§3.1-3.2) ; FT = série cachée + kiosque |
| §2.6 NB1 (5 titres), NB4, `ordre_carnet`, `catalogue.json` France Télécom | §2.2 (NB1 `actions`, NB4 retiré, NB6 ajouté, carnet) ; FT dans `marche.json` `cache` (équipe B) |
| §2.8 NP11 ; kiosque | §2.3 (`texte_long`, NK09) |
| §2.10 `golden_boy` « pourquoi » | §2.4 |
| §2.11 calendrier | §6 (+ NB1 Gérard, NB6 1996-01, NT4 1995-11/12, NB4 → NK09 1997-10) |
| §3.6 AB1 (6 titres), AB5 `compare`, nom « Lyxor » | §3.4 |
| §3.7 vitrine 11 septembre, `krach.json` « LE 11 SEPTEMBRE, UN AN APRÈS » | §3.1-3.2 |
| §3.8 AP04 ; kiosque | §3.5 (`texte_long`, AK10) |
| §3.10 `golden_boy` éteint, exception 0 % | §3.3 |
| §3.11 calendrier : 2001-09 ■ vitrine, 2002-09 ■ un an après | 2001-09 ○ sobre, 2002-09 ■ vitrine, 2003-09 ■ un an après |
| §5.3 exception `golden_boy` ; §5.4 « un an après » 2002 négatif | aucune exception ; 2003-09 positif et 2003-03 < 2002-09 |
| §6 « L'Oréal la résistance, France Télécom porte la bulle » (titres du joueur) | la bulle est portée par l'indice, Jean-Mi et les kiosques ; le joueur n'a qu'une famille |

---

## 8. Plan : génériser 1984-1993 au re-gel conscient de la vague 2 (C')

Objectif : une seule règle de 1984 à 2003 ; `test_reference_1984` **réécrit une fois**, valeurs nouvelles consignées.

| Fichier | Écart | Effet |
|---|---|---|
| `data/produits.json` | elf, loreal, peugeot, saintgobain, bnp : `fin` **« 1977-12 »** (jamais achetables, toujours cotés, dividendes versés). Pas `cache` : une ancienne sauvegarde qui détient Peugeot garde sa tuile « détenu » et VENDRE (C4 interdirait `cache` au carnet). | aucune conversion ; sauvegardes lisibles |
| `periode_p1.json` / `marche.json` 1984 | série `actions` dès 1978 (ancrage 12/1977 à fournir par le boursier) ; le krach de 1987 la touche par l'indice (bêta 1,1). Les séries nommées restent (Jean-Mi, anciennes sauvegardes, barres). | courbes du Lundi noir inchangées (indice) |
| `1984/banque.json` | D06 → `actions`, titre « ACTIONS INDIVIDUELLES », `plus` de NB1 sans la phrase « titres que vous détenez déjà ». **D07 Saint-Gobain supprimée** : kiosque 1986-11 « Saint-Gobain privatisé : plus d'un million et demi de souscripteurs » (B) + passage Lopez existant si l'un en parle. `ordre_carnet`, `compare` (D07 citait les 3 titres). | −1 pause en 11/1986 (tunnel 1986-87 : ne rien ajouter, le joueur trouvait 1984-88 assez dense) |
| `1984/temoins.json` | `plan.titre` « peugeot » écrit explicitement : Jean-Mi, **vendeur chez Peugeot**, achète les actions de son employeur ; le récit y gagne (erreur classique de concentration). | inchangé à l'écran |
| `1984/rue.json` | passages qui citent Peugeot comme nouvelle : gardés ; réactive `achat_action` : sur `actions`. | — |
| `1984/titres.json`, `1989/titres.json` | `marin_ligne_max` à recalibrer (une ligne `actions`) ; « pourquoi » qui parlent de « votre » ligne : relire contre une série aléatoire. | 3-25 % à remesurer |
| `1989/banque.json` | B3 → `actions` (rattrapage Christine) ; **B5 BNP 10/1993 → kiosque** (« La BNP privatisée », A ; pas de leçon sur les privatisations, décision du 18/11). | −0 pause (B5 était sans pause) |
| Dividendes nommés (`notif_dividendes`, relevé en 4 cas) | une ligne « Actions individuelles » ; le cas « dividende nul » ne se produit plus avec la famille (`ecartDiv` 0, aucun `divNul`) : la leçon passe dans le `plus` de D06. Les 4 cas du relevé restent testés avec une ligne nommée détenue (sauvegarde d'essai). | perte d'un moment pédagogique, assumée |
| `strategie_test.gd` | l. 224 : `["elf","loreal","peugeot"]` → `actions` ; `_tout_peugeot` → « tout sur actions » (même rôle de test : concentration). | référence réécrite |
| docs/48 §2.2, CA 10 bis | repères « deux actions » → « actions + SICAV » (§5.2). | — |
| Or avant 1994 (option) | présentation de l'or dans le chapitre 1984 (le Français et le napoléon, prime, taxe) : à placer **hors** des 3 mois suivant 10/1987 ; l'or de 1984 à 1993 baisse en francs (C, à confirmer par docs/53) : même leçon que 1996. Décision du joueur. | +1 pause |

Coût estimé : socle 1 dev-j, données 1984 et 1989 1 dev-j, re-gel et tests 1 dev-j, recalibrage des titres 0,5 dev-j ≈ **3,5 dev-j**. Prérequis : aucune branche ouverte sur `data/chapitres/1984/**`.

---

## 9. Questions au client et au joueur

1. **[ÉCART 2]** France Télécom 1997 en kiosque plutôt qu'en message de la banque : d'accord ?
2. **[ÉCART 3]** Or présenté en 01/1996 (et non 10/1995, juste après « un an après ») : d'accord ?
3. **[ÉCART 7]** Exemples « Peugeot, L'Oréal, Michelin, Saint-Gobain » (sans BNP, dont le nom change en 2000) ?
4. **[ÉCART 8]** La famille se comporte comme un petit panier (≈ 3 entreprises) plutôt que comme une seule ? (à trancher avec docs/53)
5. Re-gel de la vague 2 : présenter l'or dès 1984 (option §8) ?
