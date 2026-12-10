# 57. Boursier : vague 2 (1977-1983, 2004-2008, actions génériques 1977-1993, Jean-Mi, récessions) (commande docs/lots/lot_13.md §2)

Rédigé le 2026-12-10. Certitude : **A** vérifié (source publique), **B** probable (erreur < 5-10 %), **C** reconstitué (10-25 %). Contenu pédagogique, aucun conseil. Aucun document n'était déposé dans `docs/sources/` (dossier vide) : toutes les sources sont web ou de mémoire de marché, signalées ligne à ligne.

## 0. À lire en premier

1. **Raccord 12/1983** : l'indice du jeu (échelle CAC 40, base 1 000 fin 1987, rétropolé INSEE) vaut **552,86** (A, Wikipédia) ; `series.json` porte 552,9. **Le segment 1977-1983 doit se terminer exactement sur 1983-12 = 552,9** : aucun saut. Les clôtures annuelles 1976-1983 sont confirmées (§1.1). Recoupement indépendant : le Journal de l'année 1985 (Larousse) donne 156,7 fin 1983 pour l'indice de la Compagnie des agents de change (base 100 fin 1981) ; 156,7 × 3,52 = 551,6, soit à 0,2 % de 552,9.
2. **Fins de mois 1977-1983 : C (±5 à 8 %)**, ancrées sur les clôtures annuelles (A) et sur des repères Larousse (§1.2). Seuls sont mieux que C : mai 1981 (−32,8 %, B), février 1982 (≈ 368, B), septembre 1983 (+40 % depuis le début de l'année, B), et les décembres (A). **Aucune série mensuelle publique gratuite avant 1990** : ne pas la chercher à nouveau.
3. **Correction proposée à P1** : les points `1981-05` (340, « dev ») et `1981-09` (320) de `periode_p1.json` sont remplacés par **275,6** (mai 1981 : −32,8 % sur le mois, Wikipédia) et **365**. Les autres points existants (1978-02 222, 1978-03 245, 1978-07 300, 1981-04 410, 1981-06 285, 1982-06 345) sont **conservés tels quels**. Rien de 1984 et après n'est touché.
4. **CAC 2004-2008 : A**, fins de mois relevées sur Yahoo `^FCHI` (cours identiques aux clôtures annuelles de `series.json`, vérifié année par année).
5. **Vitrines** : 1977 = **mai 1981** (410,0 → 275,6 → 285,0) ; 2004 = **Lehman / automne 2008** (4 482,6 → 4 032,1 → 3 487,1), avec une variante dont le rappel à 12 mois reste dans la plage (08/2007 → 08/2008, §2.4).
6. **Actions génériques 1977-1993** : ancrage **12/1977 = 24 F** (valeur « bêta pur », C), avec ancrages intermédiaires 12/1983 = 64 F et 12/1988 = 201 F (§3). **Point d'attention moteur** : ajouter des ancrages avant 12/1993 ne doit pas modifier les cours de 1994 et après (flux propre par segment).
7. **Jean-Mi** : 1977-1983 = Peugeot (déjà au catalogue, −58 % de 12/1979 à 12/1982) ; 2004-2008 = série cachée `banque_cachee` (§5).
8. **Récessions** : ajouter **1981, 1983, 2008** (neutre pour les chapitres 1984 et suivants). Ne pas ajouter 1991 (cela changerait le chapitre 1989).

## 1. Chapitre 1977-1983 : l'indice

### 1.1 Clôtures annuelles (A, Wikipédia « CAC 40 », rétropolé INSEE)

| Fin d'année | Indice | Variation | Dividende % (02 §4.2) | Taux long % | Inflation % (01) | Cert. |
|---|---|---|---|---|---|---|
| 1976 | **244,5** (229,0 + 15,52) | — | 6,0 (C) | 10,9 (B) | 9,6 | A (indice) / C |
| 1977 | 229,0 | −6,35 % | 6,5 | 11,0 | 9,4 | A |
| 1978 | 335,5 | +46,53 % | 5,0 | 10,6 | 9,1 | A |
| 1979 | 392,7 | +17,04 % | 4,8 | 10,8 | 10,8 | A |
| 1980 | 422,4 | +7,56 % | 5,0 | 13,8 | 13,6 | A |
| 1981 | 352,1 | −16,64 % | 6,5 | 16,3 | 13,4 | A |
| 1982 | 352,8 | +0,20 % | 6,8 | 16,0 | 11,8 | A |
| 1983 | 552,9 | +56,70 % | 4,8 | 14,4 | 9,6 | A |

À ajouter dans `series.json > annuel` : `"1976": [244.5, 6.0, 10.9]` (le chapitre commence en 01/1977 : il faut un ancrage de départ en 12/1976).

**Mise en garde pour le développeur** : l'indice de la Compagnie des agents de change (Larousse) n'est pas l'indice INSEE. Larousse donne 112 fin 1980 pour 100 fin 1981 (−10,7 % en 1981) contre −16,6 % pour l'indice INSEE rétropolé du jeu. On garde l'INSEE (cohérent avec toute la série) ; les repères Larousse servent à placer les mois (en pourcentages relatifs), pas les niveaux.

### 1.2 Fins de mois 1977-1983 (C, à recopier dans `ancragesIndice`)

Les décembres sont les clôtures annuelles (A). Colonne « Var. » = variation du mois (calculée sur la série).

| Mois | Indice | Var. % | Repère / source |
|---|---|---|---|
| 1976-12 | 244,5 | — | A |
| 1977-01 | 240,0 | −1,8 | |
| 1977-02 | 226,0 | −5,8 | |
| 1977-03 | 210,0 | −7,1 | Municipales des 13 et 20 mars 1977 (victoire de la gauche) : cause plausible (C) |
| 1977-04 | 198,0 | −5,7 | |
| 1977-05 | **189,0** | −4,5 | « Plongeon de mai 1977 » : l'indice tombe « peu au-dessus de 50 » contre 64,6 en début d'année (−22 %), soit la moitié de son niveau de 1961 (Larousse, B) |
| 1977-06 | 200,0 | +5,8 | Rebond technique (Larousse) |
| 1977-07 | 205,0 | +2,5 | Pause (Larousse) |
| 1977-08 | 213,0 | +3,9 | |
| 1977-09 | 228,0 | +7,0 | |
| 1977-10 | 244,0 | +7,0 | Fin octobre : retour au niveau de début d'année, +28 % depuis mai (Larousse : 64,6 ; B) |
| 1977-11 | 241,0 | −1,2 | Pause |
| 1977-12 | **229,0** | −5,0 | « Net repli en fin d'année » (Larousse) ; A |
| 1978-01 | 226,0 | −1,3 | |
| 1978-02 | 222,0 | −1,8 | Point existant (dev, C) |
| 1978-03 | **245,0** | +10,4 | Législatives des 12 et 19 mars 1978 ; Larousse (chronologie de mars 1978) : « remontée spectaculaire de la Bourse, +10 % » (B) |
| 1978-04 | 262,0 | +6,9 | |
| 1978-05 | 280,0 | +6,9 | |
| 1978-06 | 292,0 | +4,3 | Depuis les élections : +31 % (Larousse : « plus de 30 % à la veille de l'été », B) |
| 1978-07 | 300,0 | +2,7 | Point existant ; loi Monory du 13/07/1978 |
| 1978-08 | 308,0 | +2,7 | |
| 1978-09 | 322,0 | +4,5 | « Boom sur toutes les valeurs » (Larousse, septembre 1978) |
| 1978-10 | 320,0 | −0,6 | |
| 1978-11 | 328,0 | +2,5 | |
| 1978-12 | **335,5** | +2,3 | A |
| 1979-01 | 340,0 | +1,3 | Révolution iranienne (départ du chah le 16/01) |
| 1979-02 | 345,0 | +1,5 | |
| 1979-03 | 352,0 | +2,0 | |
| 1979-04 | 358,0 | +1,7 | |
| 1979-05 | 366,0 | +2,2 | |
| 1979-06 | 372,0 | +1,6 | |
| 1979-07 | 378,0 | +1,6 | |
| 1979-08 | 380,0 | +0,5 | |
| 1979-09 | 388,0 | +2,1 | |
| 1979-10 | 372,0 | −4,1 | Tournant monétaire de la Réserve fédérale (06/10/1979) |
| 1979-11 | 380,0 | +2,2 | |
| 1979-12 | **392,7** | +3,3 | A |
| 1980-01 | 398,0 | +1,4 | |
| 1980-02 | 392,0 | −1,5 | |
| 1980-03 | 370,0 | −5,6 | Taux américains à 20 % en avril (Larousse, A) |
| 1980-04 | 372,0 | +0,5 | |
| 1980-05 | 395,0 | +6,2 | |
| 1980-06 | 408,0 | +3,3 | |
| 1980-07 | 418,0 | +2,5 | Taux américains revenus à 10,75 % en juillet ; achats Monory avant la hausse d'été (Larousse, A) |
| 1980-08 | 432,0 | +3,3 | |
| 1980-09 | 450,0 | +4,2 | |
| 1980-10 | **459,0** | +2,0 | Plus haut de l'année début novembre : +17 % depuis janvier (Larousse, B : 120,3) |
| 1980-11 | 445,0 | −3,1 | |
| 1980-12 | **422,4** | −5,1 | Repli de fin d'année (Larousse : 112, soit −7 % depuis le sommet) ; A |
| 1981-01 | 405,0 | −4,1 | « Baisse de janvier » (Larousse) |
| 1981-02 | 415,0 | +2,5 | |
| 1981-03 | 420,0 | +1,2 | « Fin mars, l'indice est à peu près à son niveau de début d'année » (Larousse) |
| 1981-04 | 410,0 | −2,4 | Point existant |
| 1981-05 | **275,6** | **−32,8** | Élection du 10 mai : le 11, les grandes valeurs sont « incotables », ordres de vente par dizaines de milliers de titres (Larousse, Universalis) ; en une semaine −17 % (109,8 → 91) ; **mai 1981 : −32,79 % (Wikipédia, B)** ; plus forte baisse mensuelle de l'indice |
| 1981-06 | **285,0** | +3,4 | Législatives des 14 et 21 juin ; creux du marché « −30 % depuis le 10 mai » (Larousse) ; point existant (A/B) |
| 1981-07 | 318,0 | +11,6 | Rebond d'été, rumeurs sur les nationalisations (Larousse) |
| 1981-08 | 345,0 | +8,5 | |
| 1981-09 | **365,0** | +5,8 | Le marché regagne « les deux tiers de ses pertes » à la faveur de l'été (Larousse, B) ; 20/09 défense du franc (taux à 18,5 %) |
| 1981-10 | 342,0 | −6,3 | 03/10 : réalignement du SME, franc −3 %, mark +5,5 % ; baisse d'automne (Larousse) |
| 1981-11 | 338,0 | −1,2 | |
| 1981-12 | **352,1** | +4,2 | A |
| 1982-01 | 360,0 | +2,2 | |
| 1982-02 | **368,0** | +2,2 | Plus haut de la reprise du début 1982 : 104,6 contre 100 fin 1981 (Larousse, B) ; loi de nationalisation du 11/02/1982 |
| 1982-03 | 361,0 | −1,9 | Marché plus prudent (Larousse) |
| 1982-04 | 364,0 | +0,8 | |
| 1982-05 | 360,0 | −1,1 | |
| 1982-06 | **345,0** | −4,2 | Dévaluation du 12 juin : **les actions baissent aussitôt**, contrairement à l'usage, à cause du blocage des prix et des dividendes (Larousse, A) ; point existant |
| 1982-07 | 338,0 | −2,0 | |
| 1982-08 | 355,0 | +5,0 | +8 % dans la seconde quinzaine d'août ; retour au-dessus de 100 (Larousse, B) |
| 1982-09 | 350,0 | −1,4 | |
| 1982-10 | 346,0 | −1,1 | |
| 1982-11 | 349,0 | +0,9 | |
| 1982-12 | **352,8** | +1,1 | « Année quasi nulle : l'indice finit à son niveau de janvier » (Larousse) ; A |
| 1983-01 | 382,0 | +8,3 | |
| 1983-02 | 395,0 | +3,4 | Création du Second Marché (février 1983, A) |
| 1983-03 | 400,0 | +1,3 | 21/03 : troisième réalignement ; 25/03 : tournant de la rigueur |
| 1983-04 | 432,0 | +8,0 | |
| 1983-05 | 462,0 | +6,9 | |
| 1983-06 | 445,0 | −3,7 | « Accès de faiblesse en juin », puis reprise avant l'été (Larousse, A) |
| 1983-07 | 462,0 | +3,8 | |
| 1983-08 | 478,0 | +3,5 | |
| 1983-09 | **494,0** | +3,3 | « Quelque 40 % à fin septembre » (Larousse) : 352,8 × 1,40 = 494 (B) |
| 1983-10 | 500,0 | +1,2 | |
| 1983-11 | 524,0 | +4,8 | |
| 1983-12 | **552,9** | +5,5 | A ; **raccord avec le segment 1984 existant, sans saut** |

```json
"ancragesIndice_1977_1983": [
  ["1976-12",244.5],
  ["1977-01",240.0],["1977-02",226.0],["1977-03",210.0],["1977-04",198.0],["1977-05",189.0],["1977-06",200.0],
  ["1977-07",205.0],["1977-08",213.0],["1977-09",228.0],["1977-10",244.0],["1977-11",241.0],["1977-12",229.0],
  ["1978-01",226.0],["1978-02",222.0],["1978-03",245.0],["1978-04",262.0],["1978-05",280.0],["1978-06",292.0],
  ["1978-07",300.0],["1978-08",308.0],["1978-09",322.0],["1978-10",320.0],["1978-11",328.0],["1978-12",335.5],
  ["1979-01",340.0],["1979-02",345.0],["1979-03",352.0],["1979-04",358.0],["1979-05",366.0],["1979-06",372.0],
  ["1979-07",378.0],["1979-08",380.0],["1979-09",388.0],["1979-10",372.0],["1979-11",380.0],["1979-12",392.7],
  ["1980-01",398.0],["1980-02",392.0],["1980-03",370.0],["1980-04",372.0],["1980-05",395.0],["1980-06",408.0],
  ["1980-07",418.0],["1980-08",432.0],["1980-09",450.0],["1980-10",459.0],["1980-11",445.0],["1980-12",422.4],
  ["1981-01",405.0],["1981-02",415.0],["1981-03",420.0],["1981-04",410.0],["1981-05",275.6],["1981-06",285.0],
  ["1981-07",318.0],["1981-08",345.0],["1981-09",365.0],["1981-10",342.0],["1981-11",338.0],["1981-12",352.1],
  ["1982-01",360.0],["1982-02",368.0],["1982-03",361.0],["1982-04",364.0],["1982-05",360.0],["1982-06",345.0],
  ["1982-07",338.0],["1982-08",355.0],["1982-09",350.0],["1982-10",346.0],["1982-11",349.0],["1982-12",352.8],
  ["1983-01",382.0],["1983-02",395.0],["1983-03",400.0],["1983-04",432.0],["1983-05",462.0],["1983-06",445.0],
  ["1983-07",462.0],["1983-08",478.0],["1983-09",494.0],["1983-10",500.0],["1983-11",524.0],["1983-12",552.9]
],
"moisCrise_1977_1983": ["1977-03", "1977-05", "1980-03", "1981-05", "1981-06", "1981-07", "1982-06", "1983-04"]
```

Contrôles : 1977 −6,35 %, 1978 +46,5 %, 1979 +17,0 %, 1980 +7,6 %, 1981 −16,6 %, 1982 +0,2 %, 1983 +56,7 % (clôtures de décembre exactes). Septembre 1983 = +40,0 % depuis fin 1982 ; juin 1978 = +31,5 % depuis février. Si le moteur pondère le pont brownien entre ancrages mensuels, la volatilité résiduelle doit rester faible (les mois sont déjà fixés) ; `moisCrise` ne sert qu'aux mois sans ancrage.

### 1.3 Dividende et taux
Aucune correction : colonnes 2 et 3 du §1.1 reprises de 02 §4.2 (B). Le rendement du dividende de 6,5 % en 1977 puis 5,0 % en 1978 reflète la hausse des cours (+46 %), pas une baisse des dividendes. Rappel pédagogique (A) : en 1980, avec une inflation de 13,6 %, un indice à +7,6 % + dividende de 5,0 % donne ≈ +12,6 % nominal : **rendement réel ≈ −1 %** (hors impôt).

### 1.4 Événements datés et leur signe (1977-1983)

| Date | Événement | Signe | Effet sur la série (mois) | Cert. |
|---|---|---|---|---|
| 13 et 20/03/1977 | Municipales : la gauche l'emporte dans les grandes villes | − | 03/1977 : −7,1 % (cause à confirmer, C) | A (fait) / C (lien) |
| 05/1977 | « Plongeon de mai » (flottement du franc, plan de lutte contre les plus-values) | − | −22 % depuis le début de l'année | B |
| 12 et 19/03/1978 | Législatives : la majorité conserve le pouvoir, les menaces de nationalisation reculent | **+** | 03/1978 : +10,4 % ; +31 % en quatre mois | A (fait) / B |
| 13/07/1978 | **Loi Monory** : déduction du revenu imposable des achats d'actions françaises (5 000 F + 500 F par enfant, Larousse) | + | « Effet mécanique haussier indéniable » avant l'été 1980 (Larousse) | A (loi) / C (effet) |
| 01/1979 - 12/1979 | Second choc pétrolier (révolution iranienne, hausses de l'OPEP) | − pour le pouvoir d'achat, **+ nominal** | 1979 : +17,0 % nominal pour 10,8 % d'inflation | A |
| 06/10/1979 | « Coup de Volcker » : taux américains à 20 % en 1980 | − | 10/1979 : −4,1 % | A (fait) |
| 21/01/1980 | **Or : record de séance ≈ 850 $ (≈ 550 €)** ; fin janvier ≈ 653 $ | + (or) | Or : +28 % en janvier (en €), −23 % en mars | A |
| 03/1980 | Taux américains à 20 % (avril) | − | 03/1980 : −5,6 % | A |
| 22/09/1980 | Guerre Iran-Irak (l'or dépasse 700 $) | − | | A |
| 11/1980 | Plus haut de l'année : +17 % depuis janvier | + | | B |
| 10 et 11/05/1981 | **Élection de François Mitterrand** ; le 11, grandes valeurs « incotables » (pas de suspension formelle documentée) ; le franc est attaqué | **−** | **05/1981 : −32,8 %** ; −17 % en une semaine ; creux en juin | A (fait) / B |
| 14 et 21/06/1981 | Législatives : majorité socialiste | − | 06/1981 : creux, +3,4 % sur le mois | A |
| 07 - 09/1981 | Rebond d'été | + | +28 % de juin à septembre | B |
| 03/10/1981 | Réalignement du SME : franc −3 %, mark +5,5 % | − | 10/1981 : −6,3 % | A |
| 11/02/1982 | **Loi de nationalisation** (cinq groupes industriels, Paribas, Suez, 36 banques) ; cours des titres alignés sur les valeurs d'indemnisation | neutre / + | 02/1982 : +2,2 % (« hausse de misère ») | A (loi) |
| 12/06/1982 | **Dévaluation** du franc (≈ −5,75 % face au mark) et blocage des prix et des dividendes | − | 06/1982 : −4,2 % ; les actions baissent aussitôt | A |
| 08/1982 | Mesures Delors sur l'épargne (crédit d'impôt à la place de l'avoir fiscal, plus-values à 15 %) | + | +8 % en seconde quinzaine d'août | B |
| 02/1983 | **Second Marché** (valeurs moyennes) | + | | A |
| 21 et 25/03/1983 | Troisième réalignement, **tournant de la rigueur** (plan Delors) | **+** | 03/1983 : +1,3 % puis 04/1983 : +8,0 % | A (fait) / B |
| 06/1983 | « Accès de faiblesse » | − | 06/1983 : −3,7 % | A |
| Automne 1983 | Marché à règlement mensuel (le marché au comptant et le terme se rapprochent) | neutre | | A |
| 1983 | Année : **+56,7 %** (+40 % à fin septembre) | + | | A |

Règles pour les textes (A8, A5) : au présent, sans issue. Les trois dernières lignes du tableau (rebond, rigueur) sont des leçons de bilan, jamais de manchette.

### 1.5 Vitrine du chapitre 1977 : mai 1981

| | Valeur |
|---|---|
| Courbe (3 fins de mois) | `["1981-04","1981-05","1981-06"]` = **410,0 → 275,6 → 285,0** |
| Variation | mai 1981 **−32,8 %** ; avril → juin **−30,5 %** |
| Rappel à 12 mois (1982-05) | 360,0 : **+30,6 %** depuis le creux de mai (−12,2 % depuis avril) ; C |
| Fin du chapitre (1983-12) | 552,9 : **×2,0** depuis le creux (+101 %) |
| Mention | « Fins de mois seulement : le 11 mai, plusieurs grandes valeurs sont restées sans cotation. » |
| Leçon (proposition) | Le risque politique peut faire chuter tout le marché d'un coup ; celui qui vend au creux n'est pas là pour le rebond (+30 % en un an). |

Textes calculés sur la série (comme `1994/vitrine.json`) : contrôle de test `1981-05 = −32,8 %`. **Variante** si le game designer préfère l'or : `or_mensuel` 1979-12 = 333 € → 1980-01 = 426 € (+28 %) → 1980-03 = 326 € (−23 %) ; rappel 12/1980 : 406 €. Je recommande mai 1981 : plus de lien avec l'indice du jeu et un rappel à 12 mois net.

## 2. Chapitre 2004-2008 : l'indice

### 2.1 Fins de mois (A : Yahoo Finance `^FCHI`, pas mensuel, consulté le 2026-12-10 ; décembres identiques à `series.json`)

```json
"ancragesIndice_2004_2008": [
  ["2003-12",3557.90],
  ["2004-01",3638.44],["2004-02",3725.44],["2004-03",3625.23],["2004-04",3674.28],["2004-05",3669.63],["2004-06",3732.99],
  ["2004-07",3647.10],["2004-08",3594.28],["2004-09",3640.61],["2004-10",3706.82],["2004-11",3753.75],["2004-12",3821.16],
  ["2005-01",3913.69],["2005-02",4027.16],["2005-03",4067.78],["2005-04",3911.71],["2005-05",4120.73],["2005-06",4229.35],
  ["2005-07",4451.74],["2005-08",4399.36],["2005-09",4600.02],["2005-10",4436.45],["2005-11",4567.41],["2005-12",4715.23],
  ["2006-01",4947.99],["2006-02",5000.45],["2006-03",5220.85],["2006-04",5188.40],["2006-05",4930.18],["2006-06",4965.96],
  ["2006-07",5009.42],["2006-08",5165.04],["2006-09",5250.01],["2006-10",5348.73],["2006-11",5327.64],["2006-12",5541.76],
  ["2007-01",5608.31],["2007-02",5516.32],["2007-03",5634.16],["2007-04",5960.04],["2007-05",6104.00],["2007-06",6054.93],
  ["2007-07",5751.08],["2007-08",5662.70],["2007-09",5715.69],["2007-10",5847.95],["2007-11",5670.57],["2007-12",5614.08],
  ["2008-01",4869.79],["2008-02",4790.66],["2008-03",4707.07],["2008-04",4996.54],["2008-05",5014.28],["2008-06",4434.85],
  ["2008-07",4392.36],["2008-08",4482.60],["2008-09",4032.10],["2008-10",3487.07],["2008-11",3262.68],["2008-12",3217.97]
],
"moisCrise_2004_2008": ["2008-01", "2008-06", "2008-09", "2008-10", "2008-11"]
```

Contrôles : 2004 +7,40 % ; 2005 +23,40 % ; 2006 +17,53 % ; 2007 +1,31 % ; 2008 −42,68 % (A). 12/2003 = 3 557,9 est le dernier point du chapitre 1999-2003. **À noter** : si le moteur reste en pont brownien entre ancrages, donner les 60 ancrages en dur (CA-10), sans aléa résiduel. Dividende (02 §4.2) : 3,1 / 2,9 / 3,0 / 3,3 / 5,6 % ; taux long : 4,1 / 3,4 / 3,8 / 4,3 / 4,2 % (BdF, moyennes ; 2004 = 4,10 %, B) ; inflation 01 : 2,1 / 1,8 / 1,6 / 1,5 / 2,8 %.

### 2.2 Événements datés (signe, variation du mois)

| Date | Événement | Signe | Mois | Cert. |
|---|---|---|---|---|
| 11/03/2004 | Attentats de Madrid | − | 03/2004 : −2,7 % | A (fait) |
| 29/05/2005 | Référendum sur la Constitution européenne : « non » | **neutre** | 05/2005 : **+5,3 %** (le marché ne réagit pas) | A |
| 08-09/2005 | Ouragan Katrina, pétrole > 70 $ | − (faible) | 10/2005 : −3,6 % | B |
| 05/2006 | Repli des marchés émergents et craintes sur les taux | − | 05/2006 : −5,0 % | A |
| 27/02/2007 | Chute de la Bourse de Shanghai (−8,8 %) | − (faible) | 02/2007 : −1,6 % | A |
| 04/2007 | Fusions-acquisitions, euphorie | + | 04/2007 : +5,8 % ; **plus haut de séance 6 168 le 01/06/2007** | A |
| **09/08/2007** | **BNP Paribas gèle trois fonds** investis dans des crédits immobiliers américains ; la BCE injecte 95 Md€ en un jour | **−** | 07/2007 : −5,0 % ; 08/2007 : −1,5 % | A |
| 10/2007 | Rebond, nouveaux records américains | + | 10/2007 : +2,3 % | A |
| 21/01/2008 | Chute mondiale : CAC −6,83 % en séance ; Fed −0,75 pt le 22 | − | **01/2008 : −13,3 %** | A (séance : B) |
| 24/01/2008 | Société Générale annonce une perte de 4,9 Md€ (affaire Kerviel) | − (valeur) | | A |
| 16/03/2008 | Bear Stearns sauvée par JPMorgan | − | 03/2008 : −1,7 % puis 04/2008 : +6,2 % | A |
| 11/07/2008 | Pétrole à 147 $ | − | 06/2008 : **−11,6 %** | A |
| 07/09/2008 | Fannie Mae et Freddie Mac placées sous tutelle | − | | A |
| **15/09/2008** | **Faillite de Lehman Brothers** ; AIG sauvée le 16 ; Dexia et Fortis recapitalisées fin septembre-début octobre | **−** | **09/2008 : −10,1 %** | A |
| 06/10/2008 | **−9,04 %** (record de séance de l'année) | − | **10/2008 : −13,5 %** | A |
| 13/10/2008 | **+11,18 %** : plan européen de garantie des banques (360 Md€ en France) | + | 11/2008 : −6,4 % | A |
| 12/2008 | Fin de plage | | −1,4 % ; 2008 : **−42,7 %** | A |

### 2.3 Après la plage (pour le bilan final, A)
Plus bas de clôture : **2 519 le 09/03/2009** (−21,7 % sous le niveau de fin 2008 ; −59 % depuis le plus haut de juin 2007) ; **fin 2009 : 3 936,3 (+22,3 %)**. Le bilan de 12/2008 peut dire, sans conseil : « un an après un krach, la Bourse peut être plus haute ou plus basse » et, si le client veut l'issue, citer +22,3 % pour 2009 dans l'écran de fin (jamais dans une manchette de la partie).

### 2.4 Vitrine du chapitre 2004

| | Option recommandée (Lehman) | Variante avec rappel dans la plage (08/2007) |
|---|---|---|
| Courbe | `["2008-08","2008-09","2008-10"]` = **4 482,6 → 4 032,1 → 3 487,1** | `["2007-06","2007-07","2007-08"]` = 6 054,9 → 5 751,1 → 5 662,7 |
| Variation | −10,1 % puis −13,5 % ; **−22,2 %** en deux mois | −5,0 % puis −1,5 % ; −6,5 % |
| Étapes (pause) | 09/2008 notification (Lehman), 10/2008 pause | 08/2007 pause (« les fonds gelés ») |
| Rappel à 12 mois | **hors plage** : remplacer par la ligne de bilan du §2.3 | **08/2008 : 4 482,6 = −20,8 %** depuis 08/2007, dans la plage |
| Atout | L'événement majeur du chapitre ; le joueur qui tient en 2008 le vit | Le krach arrive **après** l'alerte : leçon « le signal n'est pas le krach » |

Je recommande de **garder les deux** comme deux étapes de la même vitrine : 08/2007 (alerte discrète, −1,5 %, `pause` possible), puis 09-10/2008 (courbe à 3 points). Le rappel à 12 mois de l'alerte tombe en 08/2008 et montre −20,8 %. Contrôles de test : 2008-09 −10,1 %, 2008-10 −13,5 %, 2007-08 −1,5 % (A). Fin de partie en 12/2008 au creux (Q-J2) : sans problème côté données.

## 3. Actions génériques 1977-1993 et 2004-2008 (série `actions`)

Définition inchangée (docs/53 §3) : `log(prix) = bêta × log(indice) + résidu`, bêta 1,1, `volSpe` 0,22, `ecartDiv` 0.

### 3.1 Ancrage 12/1977 et suite

Prix « bêta pur » = 300 F × (indice / 2 268,2)^1,1 (valeurs C, **choix de jeu : le niveau absolu d'une action générique n'est pas un cours**) :

| Date | Indice | Prix « bêta pur » (F) | Ancrage proposé |
|---|---|---|---|
| 1976-12 | 244,5 | 25,9 | 26 (si le chapitre commence en 01/1977) |
| **1977-12** | 229,0 | **24,1** | **24** |
| 1983-12 | 552,9 | 63,5 | **64** |
| 1984-12 | 640,0 | 74,6 | |
| 1985-12 | 937,8 | 113,5 | |
| 1986-12 | 1 403,5 | 176,9 | |
| 1987-12 | 1 000,0 | 121,9 | |
| 1988-12 | 1 573,9 | 200,7 | **201** |
| 1989-12 | 2 001,1 | 261,4 | |
| 1990-12 | 1 517,9 | 192,8 | |
| 1991-12 | 1 765,7 | 227,7 | |
| 1992-12 | 1 857,8 | 240,9 | |
| 1993-12 | 2 268,2 | 300,0 | 300 (existant) |

```json
"actions": {
  "beta": 1.1, "volSpe": 0.22, "ecartDiv": 0, "dispo": "1977-01",
  "ancrages": [["1976-12",26],["1977-12",24],["1983-12",64],["1988-12",201],["1993-12",300],["1998-12",551],["2003-12",492]]
}
```

- Pourquoi des ancrages tous les cinq ans : sans eux, avec 16 ans entre 12/1977 et 12/1993, l'écart-type du résidu atteint ≈ ±55 % (0,22 × √16 × 0,6) : même risque que docs/53 §3.2 (le joueur conclurait « casino » ou « facile »). Les trois ancrages intermédiaires tombent aux fins de chapitre (1977, 1984, 1989 débutent en janvier).
- Un prix de 24 F est très bas, sans conséquence : le courtage minimal (50 F) s'applique, ce qui sert la pédagogie des frais ; le joueur raisonne en montant, non en nombre de titres.
- **Point d'attention moteur** : cette série doit être calculée par **segments à flux propre** (1977-1983, 1984-1993, 1994-1998, 1999-2003, 2004-2008), pour que les cours de 1994 et suivants ne changent pas. À vérifier par l'empreinte du chapitre 1994.
- Références réelles des titres nommés (existants, C) : Peugeot 350 F (12/1977) → 850 F (12/1993), ×2,4 ; Elf 72 → 410, ×5,7 ; L'Oréal 85 → 1 230, ×14 ; indice ×9,9. La série générique (×12,5 avec le bêta de 1,1) est donc un « bon dossier » moyen : voulu.
- **Dividendes** : rendement de marché + 0 (1977-1983 : 6,5 / 5,0 / 4,8 / 5,0 / 6,5 / 6,8 / 4,8 %).

### 3.2 2004-2008 (en euros)
12/2003 = 492 F = **75,0 €** (492 / 6,55957). Prix « bêta pur » : 12/2004 81,1 € ; 12/2005 102,2 € ; 12/2006 122,1 € ; 12/2007 123,9 € ; **12/2008 67,2 €**.

```json
"ancrages": [["2003-12",75.0],["2008-12",67.0]]
```
(C ; −10,7 % sur cinq ans pour un indice à −9,6 %, avec le bêta 1,1.)

## 4. L'or : fins de mois 1977-1983 et 2004-2008

Construction : dollars de fin de mois (mémoire du fixing de Londres, ±3 %) × change dollar/franc de fin de mois (interpolé entre les clôtures de décembre de docs/53, avec les accidents connus : saut de mai 1981, creux de 1983) ÷ 6,55957. **Les décembres sont ceux de docs/53 (B) et priment.** 1977-1983 : **C+ (±4 à 6 %)**, décembres B.

```json
"or_mensuel_1977_1983": {
  "1976-12": 102,
  "1977-01":100,"1977-02":107,"1977-03":111,"1977-04":110,"1977-05":107,"1977-06":104,"1977-07":106,"1977-08":107,"1977-09":112,"1977-10":116,"1977-11":117,"1977-12":118,
  "1978-01":126,"1978-02":130,"1978-03":130,"1978-04":124,"1978-05":130,"1978-06":130,"1978-07":136,"1978-08":145,"1978-09":151,"1978-10":167,"1978-11":133,"1978-12":155,
  "1979-01":160,"1979-02":171,"1979-03":164,"1979-04":165,"1979-05":185,"1979-06":187,"1979-07":197,"1979-08":209,"1979-09":262,"1979-10":250,"1979-11":271,"1979-12":333,
  "1980-01":426,"1980-02":418,"1980-03":326,"1980-04":344,"1980-05":356,"1980-06":402,"1980-07":434,"1980-08":426,"1980-09":458,"1980-10":430,"1980-11":431,"1980-12":406,
  "1981-01":403,"1981-02":377,"1981-03":387,"1981-04":368,"1981-05":397,"1981-06":368,"1981-07":360,"1981-08":375,"1981-09":369,"1981-10":360,"1981-11":351,"1981-12":350,
  "1982-01":351,"1982-02":339,"1982-03":308,"1982-04":339,"1982-05":315,"1982-06":319,"1982-07":352,"1982-08":414,"1982-09":465,"1982-10":446,"1982-11":452,"1982-12":468,
  "1983-01":524,"1983-02":457,"1983-03":480,"1983-04":490,"1983-05":507,"1983-06":485,"1983-07":506,"1983-08":503,"1983-09":495,"1983-10":475,"1983-11":506,"1983-12":469
}
```

Repères (dollars de séance ou de fin de mois, B) : 1977 = 165 $ ; 1978 = 226 $ ; **1979 = 512 $** (×2,3 en un an, deuxième choc pétrolier) ; **21/01/1980 ≈ 850 $** puis 494 $ fin mars (−42 % en dollars en deux mois) ; 1981 = 397,5 $ ; 1982 = 457 $ ; 1983 = 382 $. En euros : or ×2,9 de 1978 à 1980 (155 → 406, +162 %), puis 406 → 350 (−14 %) en 1981 ; la hausse du dollar (4,5 → 5,8 F) a amorti la chute en francs : **−33 % en dollars, −14 % en euros**. Ordre de grandeur de la prime de vente chez un changeur ou l'écart acheteur-vendeur : voir docs/54 (banquier).

2004-2008 (**B−**, contrats à terme Yahoo `GC=F` ÷ `EURUSD=X`, 8 mois manquants comblés de mémoire : 2004-02, 2004-08, 2005-05, 2006-01, 2006-10, 2007-04, 2007-07, 2008-06 ; les contrats à terme dépassent le comptant d'environ 0,5 à 1 % ; décembres épinglés sur docs/53) :

```json
"or_mensuel_2004_2008": {
  "2004-01":323,"2004-02":317,"2004-03":347,"2004-04":323,"2004-05":323,"2004-06":322,"2004-07":325,"2004-08":333,"2004-09":337,"2004-10":334,"2004-11":339,"2004-12":320,
  "2005-01":323,"2005-02":330,"2005-03":331,"2005-04":337,"2005-05":339,"2005-06":361,"2005-07":355,"2005-08":352,"2005-09":390,"2005-10":388,"2005-11":419,"2005-12":435,
  "2006-01":468,"2006-02":471,"2006-03":480,"2006-04":516,"2006-05":501,"2006-06":480,"2006-07":497,"2006-08":489,"2006-09":472,"2006-10":495,"2006-11":488,"2006-12":480,
  "2007-01":501,"2007-02":506,"2007-03":496,"2007-04":496,"2007-05":491,"2007-06":479,"2007-07":486,"2007-08":493,"2007-09":521,"2007-10":547,"2007-11":532,"2007-12":566,
  "2008-01":621,"2008-02":640,"2008-03":581,"2008-04":552,"2008-05":570,"2008-06":590,"2008-07":586,"2008-08":564,"2008-09":620,"2008-10":564,"2008-11":644,"2008-12":625
}
```

Repères : or **+89 % de 12/2003 à 12/2008** (330 → 625 €) contre indice −9,6 % ; **septembre 2008 : 620 €**, puis octobre **564 € (−9 %)** : en pleine panique l'or a lui aussi reculé, avant de remonter (644 € en novembre) : ne pas écrire « l'or monte toujours en crise ». Maximum de séance en dollars en mars 2008 (≈ 1 000 $), en euros en janvier-février 2008 (≈ 640 €).

## 5. Série cachée pour Jean-Mi

### 5.1 1977-1983
Pas de série nouvelle : **Peugeot** (déjà dans `periode_p1.json`, ancrages annuels C) : 12/1977 350 F ; 12/1978 420 ; **12/1979 450** ; 12/1980 300 ; 12/1981 220 ; **12/1982 190** ; 12/1983 210. Achat par Jean-Mi à fin 1979 → −58 % à fin 1982, alors que l'indice fait −10 % (392,7 → 352,8). Contexte A : Peugeot rachète Chrysler Europe en 1978 et perd de l'argent de 1980 à 1985 (pas de dividende versé en 1984-1986, `divNul` existant). **Mise en garde** : le titre « Peugeot » doit rester cohérent avec « vendeur chez Peugeot » du plan 1984 (docs/55 §8) : le conserver sous son nom dans ce chapitre, `fin` seulement en 1977-12 pour les chapitres suivants.

### 5.2 2004-2008 : `banque_cachee`
Une banque française très en vogue de 2005 à mi-2007, puis frappée par la crise (aucun nom dans le jeu). Cours trimestriels, **ajustés des opérations sur le capital** (augmentation de capital de 2008, Yahoo, **B/C** ; les niveaux d'avant 03/2008 sont donc d'environ 20 % plus bas que le cours affiché à l'époque, ce qui ne change pas les variations).

```json
"banque_cachee": {
  "cache": true, "beta": 1.3, "volSpe": 0.25, "ecartDiv": 0.5,
  "ancrages": [["2003-12",63.84],["2004-03",62.18],["2004-06",62.72],["2004-09",64.91],["2004-12",71.30],
    ["2005-03",71.34],["2005-06",78.22],["2005-09",90.33],["2005-12",106.23],
    ["2006-03",107.39],["2006-06",112.57],["2006-09",113.02],["2006-12",113.77],
    ["2007-03",129.36],["2007-06",105.76],["2007-09",94.33],["2007-12",67.39],
    ["2008-03",63.31],["2008-06",62.65],["2008-09",31.64],["2008-12",31.23]]
}
```

Scénario Jean-Mi proposé (au game designer) : achat **en 03/2007 à 129,4** (plus haut) → 12/2008 : **31,2 (−76 %)** ; achat en 06/2007 : −70 %. Pendant ce temps l'indice fait −42 % (de 5 634 à 3 218) : la perte propre du titre (bêta effectif ≈ 1,35 de 12/2007 à 12/2008) rappelle la **concentration sur un secteur**. Dividendes : réels réduits en 2008-2009 (non modélisés, hors enjeu). **Avertissement** : un joueur peut retenir « les banques sont dangereuses » ; le texte doit parler de concentration et de moment d'achat.

## 6. Années de récession (chômage partiel, `series.json > recessions`)

Croissance annuelle du PIB en volume (INSEE, comptes nationaux, **B** : de mémoire, révisions possibles de ±0,3 point) : 1977 +3,1 ; 1978 +3,8 ; 1979 +3,3 ; 1980 +1,6 ; **1981 +1,0** ; 1982 +2,5 ; **1983 +1,1** ; 1984 +1,4 ; 1991 +1,0 ; 1992 +1,6 ; **1993 −0,6 à −0,9** ; 2001 +2,0 ; 2002 +1,1 ; 2003 +0,8 ; 2004 +2,8 ; 2005 +1,6 ; 2006 +2,4 ; 2007 +2,4 ; **2008 +0,2 à +0,3** (récession technique dès le deuxième trimestre : trois trimestres négatifs consécutifs, B).

Aucune année du chapitre 1977-1983 n'est en recul du PIB au sens strict : le fléau est le chômage de masse (≈ 4,5 % de la population active en 1977 → ≈ 8,5 % en 1983, B) et les restructurations (sidérurgie, automobile, charbon), qui justifient une fréquence de licenciements élevée. Proposition :

```json
"recessions": [1981, 1983, 1993, 2002, 2003, 2008]
```

Ajouts : **1981, 1983, 2008** (croissance ≤ 1,1 % ou récession technique ; C/B). **Ne pas ajouter 1991 (+1,0 %)** : cela changerait le chapitre 1989-1993 déjà livré. Les trois années ajoutées n'appartiennent à aucun chapitre existant (1984 et suivants) : sans effet sur les repères actuels.

## 7. SICAV monétaire 2004-2008 (pour `taux_nets`)
Euribor 3 mois moyen (A/B) : 2004 2,11 ; 2005 2,19 ; 2006 3,08 ; 2007 4,28 ; 2008 4,64 %. Net de frais (−0,7 point, comme docs/50 §5, C) : `"2004": 1.4, "2005": 1.5, "2006": 2.4, "2007": 3.6, "2008": 3.9`. Aucune SICAV monétaire en 1977-1980 (apparition vers 1981-1982, B) : à ne pas proposer avant son lancement.

## 8. Ce qui reste incertain

| Sujet | État | Piste |
|---|---|---|
| Fins de mois 1977-1983 (hors décembres, mai 1981) | C (±5-8 %) | Annuaire Desfossés, Journal de l'année Larousse (éditions 1978-1984, bilans mensuels), archives de la Compagnie des agents de change |
| Écart indice INSEE (jeu) et indice de la Compagnie des agents de change (Larousse) : −16,6 % contre −10,7 % en 1981 | non expliqué | À corriger si un relevé INSEE est déposé dans `docs/sources/` |
| Or mensuel 1977-1983 et changes dollar/franc | C+ | Banque de France, LBMA (licence) |
| Or mensuel 2004-2008 | B− (contrats à terme, 8 trous) | Fixing LBMA, World Gold Council |
| Série `banque_cachee` | B/C (ajustée de l'augmentation de capital) | Document de référence 2008 de l'émetteur |
| Rendement du dividende 1976 (6,0 %) et taux long 1976 (10,9 %) | C / B | 02 §4.2, BdF |
| Croissance du PIB par année | B (mémoire INSEE) | Comptes nationaux INSEE, série 1949-2009 |
| Suspension formelle des cotations le 11/05/1981 | non confirmée (cotations « impossibles » : A) | Larousse, Universalis ; ne pas écrire « suspendues » |

## Sources

- [Wikipédia, CAC 40 (tableau des clôtures annuelles rétropolées, 1977-1984 et 2004-2008 ; mai 1981 −32,79 %)](https://en.wikipedia.org/wiki/CAC_40) et [version française](https://fr.wikipedia.org/wiki/CAC_40) : consultés le 2026-12-10.
- [Yahoo Finance `^FCHI`, pas mensuel, 2003-12 à 2009-01](https://query2.finance.yahoo.com/v8/finance/chart/%5EFCHI?period1=1070236800&period2=1231113600&interval=1mo) ; [`GC=F`](https://query2.finance.yahoo.com/v8/finance/chart/GC%3DF?period1=1070236800&period2=1231113600&interval=1mo) ; [`EURUSD=X`](https://query2.finance.yahoo.com/v8/finance/chart/EURUSD%3DX?period1=1070236800&period2=1231113600&interval=1mo) ; [`GLE.PA`, pas trimestriel](https://query2.finance.yahoo.com/v8/finance/chart/GLE.PA?period1=1070236800&period2=1231113600&interval=3mo).
- Larousse, Journal de l'année : [Bourse 1977-1981](https://www.larousse.fr/archives/journaux_annee/perspectives/10_Bourse), [édition 1978, « L'heure du soulagement »](https://www.larousse.fr/archives/journaux_annee/1978/56/bourse), [édition 1981, « Le grand tournant »](https://www.larousse.fr/archives/journaux_annee/1981/54/bourse), [édition 1982, mai 1981](https://www.larousse.fr/archives/journaux_annee/1982/56/bourse), [édition 1982, 1er semestre](https://www.larousse.fr/archives/journaux_annee/1982/57/bourse), [2e semestre 1982, « Le temps des blocages »](https://www.larousse.fr/archives/journaux_annee/fin_1982/28/bourse), [édition 1984, Économie](https://www.larousse.fr/archives/journaux_annee/1984/48/economie), [chronologie de mars 1978](https://www.larousse.fr/archives/journaux_annee/1978/chrono/1978-03).
- [Universalis, 10-29 mai 1981](https://www.universalis.fr/evenement/10-29-mai-1981-election-de-francois-mitterrand-a-la-presidence-de-la-republique/) (baisse de près de 20 % ; cotations impossibles).
- Séries précédentes du projet : `docs/02_rouages_bourse.md` §4.2 et §4.4, `docs/53_boursier_or_actions.md`, `docs/50_boursier_1994_2003.md`, `godot/data/series.json`, `godot/data/periode_p1.json`.
- Chronologie 2004-2008 (Madrid, Katrina, BNP Paribas du 09/08/2007, Kerviel, Lehman, plan de garantie des banques d'octobre 2008) : de mémoire de marché, recoupée avec les variations mensuelles ci-dessus ; non revérifiée source par source.
- Les repères de croissance, d'Euribor, de chômage et les changes dollar/franc sont de mémoire (B/C).
