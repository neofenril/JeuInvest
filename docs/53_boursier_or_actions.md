# 53. Boursier : l'or, les actions individuelles génériques, France Télécom cachée (commande docs/lots/lot_12.md §0.3-0.4, retour du joueur du 09/12/2026)

Rédigé le 2026-12-09. Certitude : **A** vérifié, **B** probable (erreur < 5-10 %), **C** reconstitué (10-25 %). Contenu pédagogique, aucun conseil.

## 0. À lire en premier

1. **L'or** : fins d'année 1950-2025 en euros par once troy (§1) et fins de mois 1994-2003 (§2), prêts à recopier dans `series.json > or` et `or_mensuel`. Les cours en **dollars** de fin d'année sont de **mémoire de marché, recoupés** (fixing LBMA du soir, ou marché libre avant 1968) : **B** de 1970 à 2025, **C** avant 1970. Les changes sont des clôtures de fin d'année (B), donc les euros sont **B** (±3 %) ; avant 1960 et pour les mois 1994-2003, voir les réserves ci-dessous.
2. **Fins de mois 1994-2003 : C+ (±3 à 5 %)**, pas B. Je n'ai trouvé en ligne ni le fixing LBMA (licence), ni une série mensuelle gratuite complète : Yahoo (`GC=F`) ne couvre qu'à partir de 08/2000 avec des trous (cohérent avec mes valeurs à ±1 %), et les pages MetalCharts ne donnent que des moyennes mensuelles. Les clôtures de décembre sont, elles, **B** et recoupées avec le lot (1993 : 352 €, 1994 : 312 €, 1995 : 289 €, 1998 : 247 €, 1999 : 289 €).
3. **Écarts avec les valeurs provisoires du lot §0.4** : 1996 **293** (au lieu de 295, change 5,20), 2000 **290** (au lieu de 295, change 0,9423), 2001 **314** (au lieu de 313). Les autres coïncident (1993 352, 1994 312, 1995 289, 1997 265, 1998 247, 1999 289, 2002 331, 2003 330 au lieu de 331).
4. **Actions génériques (§3)** : le plan du lot (bêta 1,1 ; volatilité propre 0,25 ; 300 F) est **confirmé avec deux réserves** : volatilité propre ramenée à **0,22** et **ancrage des deux fins de chapitre (12/1998, 12/2003) sur la valeur « bêta pur »**, pour qu'une trajectoire déterministe ne fasse pas fuir le titre à ×0,4 ou ×2,5 de l'indice.
5. **France Télécom cachée (§4)** : ancrages 1998-2003 prêts à recopier (en euros et en francs). **Correction à `ecartDiv` : −1,0 et non +2,0** (le dividende réel était de 1 € par action pour un cours de 60 à 180 €).

## 1. L'or : fins d'année 1950-2025

### 1.1 Méthode et règles de lecture

- Prix de l'**once troy** (31,1035 g ; un lingot de 1 kg = 32,15 onces ; un Napoléon de 20 F = 5,806 g d'or fin = 0,1867 once, souvent côté **avec prime**).
- `€ = dollars × (F par dollar) ÷ 6,55957` jusqu'en 1998 ; `€ = dollars ÷ (dollars par euro)` dès 1999. Francs lourds uniquement (les anciens francs d'avant 1960 sont divisés par 100). Pour des francs, **multiplier l'euro par 6,55957** (§1.3).
- **Convention** : clôture de fin d'année (fixing du dernier jour ouvré). Avant 1968, le prix du dollar est administré (35 $ depuis 1934 ; le « pool de l'or » de Londres tient le marché jusqu'en 03/1968) : **le prix reste 35 $ de 1950 à 1967** ; le marché libre parisien affichait en réalité une prime de quelques points. Entre 1968 et 1971, double marché puis flottement (A). Le taux de change des francs avant 1958 est de 3,50 F lourds par dollar (350 anciens francs), puis 4,937 de la dévaluation de 12/1958 à celle de 08/1969.
- Prix **international**, pas un prix de détail français : prime, commission et taxe forfaitaire (7 % / 7,5 %) ne sont pas comprises (docs/54, banquier).
- **Dévaluation de 1969** (−12,5 %) et **changes flottants 1973-1998** : l'or en francs monte plus vite que l'or en dollars quand le franc baisse (1981-1984, dollar fort : 350 → 469 → 451 €).

### 1.2 Tableau annuel (prêt à recopier)

Colonnes : `usd` = once en dollars (fin d'année) ; `fx` = F par dollar (≤ 1998) ou dollars par euro (≥ 1999) ; `eur` = once en € (à recopier) ; cert.

| Année | usd | fx | eur | Cert. | Remarque |
|---|---|---|---|---|---|
| 1950 | 35,0 | 3,50 | 19 | C | Prix officiel ; franc lourd ; marché libre un peu plus haut |
| 1951-1957 | 35,0 | 3,50 | 19 | C | Idem, chaque année |
| 1958 | 35,0 | 4,937 | 26 | C | Dévaluation de décembre 1958 (nouveau franc 01/1960) |
| 1959-1967 | 35,0 | 4,937 | 26 | C | Prix officiel inchangé ; 1960 : « nouveau franc » |
| 1968 | 41,9 | 4,937 | 32 | B | Fin du pool de l'or, double marché (03/1968) |
| 1969 | 35,2 | 5,55 | 30 | C | Dévaluation française (08/1969) |
| 1970 | 37,4 | 5,52 | 31 | B | |
| 1971 | 43,5 | 5,12 | 34 | B | Fin de la convertibilité (15/08/1971) |
| 1972 | 65,2 | 5,04 | 50 | B | |
| 1973 | 112,25 | 4,52 | 77 | B | Choc pétrolier |
| 1974 | 186,5 | 4,85 | 138 | B | Américains autorisés à détenir de l'or (31/12/1974) |
| 1975 | 140,25 | 4,49 | 96 | B | Repli |
| 1976 | 134,5 | 4,97 | 102 | B | |
| 1977 | 164,95 | 4,70 | 118 | B | |
| 1978 | 226 | 4,51 | 155 | B | |
| 1979 | 512 | 4,26 | 333 | B | Deuxième choc pétrolier |
| 1980 | 589,75 | 4,52 | 406 | B | Pic de séance à ≈ 850 $ (01/1980) |
| 1981 | 397,5 | 5,77 | 350 | B | Dollar fort, Volcker |
| 1982 | 456,9 | 6,72 | 468 | B | |
| 1983 | 382,4 | 8,04 | 469 | B | Sommet en francs |
| 1984 | 308,3 | 9,60 | 451 | B | Dollar à 9,6 F |
| 1985 | 326,8 | 7,60 | 379 | B | |
| 1986 | 390,9 | 6,40 | 381 | B | |
| 1987 | 486,5 | 5,35 | 397 | B | |
| 1988 | 410,25 | 6,00 | 375 | B | |
| 1989 | 401,0 | 5,78 | 353 | B | |
| 1990 | 385,0 | 5,10 | 299 | B | |
| 1991 | 353,6 | 5,65 | 305 | B | |
| 1992 | 333,25 | 5,30 | 269 | B | |
| 1993 | 391,75 | 5,90 | 352 | B | Raccord avec le lot (352) |
| 1994 | 383,25 | 5,34 | 312 | B | |
| 1995 | 387,0 | 4,90 | 289 | B | |
| 1996 | 369,25 | 5,20 | 293 | B | |
| 1997 | 290,2 | 5,99 | 265 | B | Ventes des banques centrales |
| 1998 | 287,8 | 5,622 | 247 | B | |
| 1999 | 290,25 | 1,0046 | 289 | B | Accords de Washington (26/09/1999), pic de séance à 338 $ le 06/10 |
| 2000 | 273,65 | 0,9423 | 290 | B | |
| 2001 | 276,5 | 0,8813 | 314 | B | Plus bas du marché baissier : 252 $ (08/1999), 255 $ (07/2001) |
| 2002 | 347,2 | 1,0487 | 331 | B | |
| 2003 | 416,25 | 1,2630 | 330 | B | Le dollar baisse, l'or en euros stagne |
| 2004 | 435,6 | 1,3621 | 320 | B | |
| 2005 | 513,0 | 1,1797 | 435 | B | |
| 2006 | 632,0 | 1,3170 | 480 | B | |
| 2007 | 833,75 | 1,4729 | 566 | B | |
| 2008 | 869,75 | 1,3917 | 625 | B | |
| 2009 | 1 087,5 | 1,4406 | 755 | B | |
| 2010 | 1 405,5 | 1,3362 | 1 052 | B | |
| 2011 | 1 531 | 1,2939 | 1 183 | B | Pic de séance 1 920 $ (09/2011) |
| 2012 | 1 657,5 | 1,3194 | 1 256 | B | |
| 2013 | 1 204,5 | 1,3791 | 873 | B | −28 % en euros, pire année depuis 1981 |
| 2014 | 1 199,25 | 1,2141 | 988 | B | |
| 2015 | 1 060 | 1,0887 | 974 | B | Plus bas du creux (≈ 1 050 $) |
| 2016 | 1 145,9 | 1,0541 | 1 087 | B | |
| 2017 | 1 291 | 1,1993 | 1 076 | B | |
| 2018 | 1 279 | 1,1450 | 1 117 | B | |
| 2019 | 1 523 | 1,1234 | 1 356 | B | |
| 2020 | 1 887,6 | 1,2271 | 1 538 | B | Covid : record de 2 067 $ (08/2020) |
| 2021 | 1 806,25 | 1,1326 | 1 595 | B | |
| 2022 | 1 812,35 | 1,0666 | 1 699 | B | Inflation : or stable en dollars, + 6 % en euros |
| 2023 | 2 062,4 | 1,1050 | 1 866 | B | |
| 2024 | 2 609,35 | 1,0389 | 2 512 | B | |
| 2025 | 4 325 | 1,174 | 3 684 | B | Records successifs au-delà de 4 000 $ (10/2025) ; contrat à terme Yahoo fin 2025 : 4 341 $ (A, ±1 %) |

### 1.3 `series.json > or` (à recopier)

Valeurs en **€ par once**, clôture de fin d'année. Pour le moteur (interpolation géométrique), 1950-1957 et 1958-1967 sont des paliers : un seul changement de niveau (dévaluation de 1958) ; l'interpolation produit alors une pente artificielle en 1958 : la présenter comme « prix fixe » dans les textes si le chapitre l'utilise un jour.

```json
"or": {
  "1949": 19, "1950": 19, "1951": 19, "1952": 19, "1953": 19, "1954": 19, "1955": 19, "1956": 19, "1957": 19,
  "1958": 26, "1959": 26, "1960": 26, "1961": 26, "1962": 26, "1963": 26, "1964": 26, "1965": 26, "1966": 26, "1967": 26,
  "1968": 32, "1969": 30, "1970": 31, "1971": 34, "1972": 50, "1973": 77, "1974": 138, "1975": 96, "1976": 102, "1977": 118,
  "1978": 155, "1979": 333, "1980": 406, "1981": 350, "1982": 468, "1983": 469, "1984": 451, "1985": 379, "1986": 381, "1987": 397,
  "1988": 375, "1989": 353, "1990": 299, "1991": 305, "1992": 269, "1993": 352, "1994": 312, "1995": 289, "1996": 293, "1997": 265,
  "1998": 247, "1999": 289, "2000": 290, "2001": 314, "2002": 331, "2003": 330, "2004": 320, "2005": 435, "2006": 480, "2007": 566,
  "2008": 625, "2009": 755, "2010": 1052, "2011": 1183, "2012": 1256, "2013": 873, "2014": 988, "2015": 974, "2016": 1087, "2017": 1076,
  "2018": 1117, "2019": 1356, "2020": 1538, "2021": 1595, "2022": 1699, "2023": 1866, "2024": 2512, "2025": 3684
}
```

(1949 = 19 pour l'ancrage de départ d'une partie 1950.) Équivalents en francs pour les chapitres en francs : ×6,55957 (1993 : 2 309 F ; 1994 : 2 047 F ; 1995 : 1 896 F ; 1996 : 1 922 F ; 1997 : 1 738 F ; 1998 : 1 620 F). Contrôle : `or(1998)` en F = 247 × 6,55957 = **1 620 F** ≈ 287,8 $ × 5,622.

### 1.4 Repères pédagogiques (B)

| Période | Variation en € | Inflation approx. | Enseignement |
|---|---|---|---|
| 1983 → 2001 | 469 → 314 (**−33 %**) | ≈ ×1,85 | L'or perd ≈ **60 % de pouvoir d'achat** en 18 ans : il ne produit ni intérêt ni dividende |
| 1979 → 1980 | 333 → 406 (+22 %), pic de séance en janvier 1980 | 13,6 % en 1980 | La flambée de 1979-1980 et la chute de 1981 (−14 % en €, −33 % en $) |
| 2001 → 2011 | 314 → 1 183 (×3,8) | ≈ ×1,2 | La décennie dorée : crise financière, taux bas |
| 2011 → 2015 | 1 183 → 974 (−18 %) ; 1 256 → 873 en 2013 | faible | Il peut baisser fort après une flambée |
| 2015 → 2025 | 974 → 3 684 (×3,8) | ≈ ×1,25 | Inflation 2022, achats des banques centrales, tensions géopolitiques |

Série à rapprocher de l'indice : 1993 → 2003, CAC ×1,57, or en € ×0,94 (352 → 330).
Avertissement jeu : ne pas écrire « l'or protège toujours de l'inflation » : de 1983 à 2001 il l'a mal fait, de 2001 à 2011 il l'a battue largement.

## 2. L'or : fins de mois 1994-2003 (`or_mensuel`, C+, ±3 à 5 %)

Construction : dollars en fin de mois (mémoire du fixing LBMA, recoupée avec Yahoo à partir de 08/2000 et avec les moyennes mensuelles de MetalCharts pour 1994-1999) × change mensuel (dollar/franc fin de mois jusqu'en 1998, dollar/euro dès 1999, valeurs de ±1 %). **Les décembres sont B** ; les autres mois, **C+**. Les trous de Yahoo (2000-01 à 07, 2001-04 et 07, 2002-09, 2003-06) sont remplis de mémoire.

```json
"or_mensuel": [
  ["1993-12",352],
  ["1994-01",342],["1994-02",340],["1994-03",341],["1994-04",319],["1994-05",319],["1994-06",320],
  ["1994-07",310],["1994-08",309],["1994-09",312],["1994-10",304],["1994-11",310],["1994-12",312],
  ["1995-01",300],["1995-02",290],["1995-03",284],["1995-04",289],["1995-05",284],["1995-06",286],
  ["1995-07",285],["1995-08",288],["1995-09",286],["1995-10",288],["1995-11",289],["1995-12",289],
  ["1996-01",306],["1996-02",302],["1996-03",299],["1996-04",299],["1996-05",303],["1996-06",297],
  ["1996-07",298],["1996-08",304],["1996-09",298],["1996-10",299],["1996-11",294],["1996-12",293],
  ["1997-01",298],["1997-02",302],["1997-03",310],["1997-04",302],["1997-05",299],["1997-06",298],
  ["1997-07",296],["1997-08",306],["1997-09",292],["1997-10",286],["1997-11",271],["1997-12",265],
  ["1998-01",267],["1998-02",272],["1998-03",279],["1998-04",289],["1998-05",278],["1998-06",275],
  ["1998-07",269],["1998-08",254],["1998-09",255],["1998-10",247],["1998-11",258],["1998-12",247],
  ["1999-01",254],["1999-02",261],["1999-03",259],["1999-04",270],["1999-05",263],["1999-06",253],
  ["1999-07",249],["1999-08",244],["1999-09",285],["1999-10",291],["1999-11",290],["1999-12",289],
  ["2000-01",293],["2000-02",305],["2000-03",288],["2000-04",304],["2000-05",292],["2000-06",303],
  ["2000-07",297],["2000-08",308],["2000-09",310],["2000-10",311],["2000-11",309],["2000-12",290],
  ["2001-01",285],["2001-02",289],["2001-03",292],["2001-04",297],["2001-05",314],["2001-06",319],
  ["2001-07",303],["2001-08",300],["2001-09",322],["2001-10",310],["2001-11",310],["2001-12",314],
  ["2002-01",329],["2002-02",340],["2002-03",347],["2002-04",342],["2002-05",343],["2002-06",321],
  ["2002-07",310],["2002-08",318],["2002-09",331],["2002-10",322],["2002-11",319],["2002-12",331],
  ["2003-01",342],["2003-02",325],["2003-03",309],["2003-04",303],["2003-05",306],["2003-06",301],
  ["2003-07",314],["2003-08",344],["2003-09",332],["2003-10",330],["2003-11",333],["2003-12",330]
]
```

Repères narratifs de la période (cours exprimés en $ du 28/09/1998 à 2003) :

| Mois | Fait | Cert. |
|---|---|---|
| 1997-11 | Chute de l'or à ≈ 296 $ après la vente d'or par l'Australie et la Suisse (fin d'année : 290 $) | B |
| 1998-08 | Creux en euros-francs : 254 € au moment du krach russe (l'or ne joue pas son rôle de refuge ce mois-là) | B |
| 1999-05 | Le Trésor britannique annonce la vente de 415 tonnes (07/05/1999) : l'or tombe à 252 $ en août (plus bas depuis 20 ans) | A |
| 1999-09 | Accords de Washington (26/09/1999) : plafond des ventes des banques centrales : +25 % en deux semaines (299 € fin septembre ; 338 $ le 06/10) | A |
| 2001-09 | 11 septembre : refuge (+7 % en $) | B |
| 2002-12 | 347 $ : or au plus haut depuis 1996 ; en euros, le recul du dollar le masque (331 €) | B |
| 2003-08 | 375 $, 344 € : pic de l'été | C+ |

Pas de `moisCrise` : aucun tirage aléatoire, la série est déterministe.

## 3. Actions individuelles génériques à partir de 1994 (série unique `actions`)

### 3.1 Avis sur le plan du lot

| Paramètre | Lot §0.3 | Avis | Justification |
|---|---|---|---|
| `beta` | 1,1 | **1,1 confirmé** | Une valeur isolée, hors banques et pétrole, est moins stable que l'indice (valeurs cycliques, financières). Moyenne des quatre titres de docs/03 §7.2 : 1,1 (Peugeot 1,3, L'Oréal 0,8, Saint-Gobain 1,2, BNP 1,2). |
| `volSpe` (annuelle) | 0,25 | **0,22** | L'écart-type annuel d'une action française isolée par rapport au CAC 40 était de **20 à 25 %** (B, ordre de grandeur d'études : valeurs non financières) ; 0,22 laisse l'indice porter la crise. |
| Ancrage de départ | 300 F à 12/1993 | **300 F confirmé** | Prix de référence plausible (ordre de grandeur de BNP à 290 F). C : le chiffre est un choix de jeu, pas un cours. |
| Ancrages de fin | non prévus | **12/1998 = 551 F et 12/2003 = 492 F** | Voir §3.2. |
| Dividendes | marché + `ecartDiv` 0 | **confirmé** | Rendement du marché : 3,4 / 3,5 / 3,0 / 2,4 / 2,0 / 1,6 / 1,8 / 2,4 / 3,6 / 3,2 % (1994-2003, B, docs/50 §1.3). Pas de `divNul`. |

### 3.2 Valeurs prêtes à recopier

Définition : `log(prix) = bêta × log(indice) + résidu`, avec l'indice de docs/50 et 12/1993 = 2 268,2.

```json
"actions": {
  "beta": 1.1,
  "volSpe": 0.22,
  "ecartDiv": 0,
  "ancrages": [["1993-12", 300], ["1998-12", 551], ["2003-12", 492]]
}
```

Prix « sans résidu » (indice puissance 1,1, 300 F à 12/1993) : **valeurs de contrôle (C), non des ancrages** : 12/1994 : 244 ; 12/1995 : 243 ; 12/1996 : 307 ; 12/1997 : 408 ; 12/1998 : **551** ; 12/1999 : 868 (= 132 €) ; 12/2000 : 863 ; 12/2001 : 657 ; 12/2002 : 418 ; 12/2003 : **492**.
Le résidu (pont brownien, graine du chapitre) s'écarte de ces valeurs entre deux ancrages (écart-type maximal ≈ 0,22 × √2,5 ≈ ±35 % à mi-parcours de chaque chapitre) et revient à zéro aux deux fins de chapitre.

Pourquoi ancrer les fins de chapitre :
- Sans ancrage, l'écart cumulé après 5 ans a un écart-type de ± 0,22 × √5 ≈ **±49 %** : une trajectoire déterministe pourrait donner ×0,45 ou ×2,5 par rapport à l'indice. Le joueur conclurait « les actions sont un casino » ou « il suffit de choisir des actions », deux erreurs opposées à la leçon visée (les actions individuelles ont une espérance proche du marché, mais **une dispersion bien plus grande**).
- Tout le monde (joueur, Cousin Indice, Tata Livret) reste comparable aux fins de chapitre : le bilan reste compréhensible.
- À contrôler par `test_actions_bornes` : à 12/1996 et 12/2001, la série doit rester entre ×0,7 et ×1,4 de la courbe « sans résidu » (non bloquant).

Contrôles chiffrés :
- 12/1993 → 12/2003 : CAC ×1,57 (prix) ; `actions` ×1,64 (300 → 551 à 12/1998, puis 551 → 492 à 12/2003 : le second chapitre est négatif en prix, comme le CAC sur 12/1998-12/2003 ×0,90). Avec dividendes réinvestis (≈ 2,8 %/an en moyenne) : ≈ ×2,1 pour `actions` ; ≈ ×2,07 pour le CAC en rendement total (B). Un écart de 1,8 point par an entre actions individuelles et tracker (prime de long terme observée 1994-2003, docs/50) n'est **pas** modélisé : c'est volontaire (prime nulle = « choisir une action n'est pas gratuit »).
- Bêta 1,1 : en 2000-2002 (CAC −49 % de 12/1999 à 12/2002), `actions` perd ≈ 52 % (868 → 418).

### 3.3 Ce que le texte doit dire (rappel docs/10 du 09/12)

Famille et non liste. Exemples en sous-texte, sans détail par valeur : « acheter directement des actions d'entreprises cotées, par exemple Peugeot, L'Oréal, BNP ou Saint-Gobain ». Message pédagogique à porter dans l'aide (B) : une action seule peut faire **−50 % ou +100 %** sans que l'indice bouge autant (exemples : France Télécom −96 % de mars 2000 à septembre 2002, L'Oréal à peu près stable ; Alcatel −97 % ; voir docs/50 §4) ; le tracker ou la SICAV évite ce risque propre à une entreprise.

## 4. France Télécom en série cachée (Jean-Mi seulement, 1998-2003)

### 4.1 Avis

- **Pas de produit** : la série `cache: true` suffit, Jean-Mi y achète en 03/2000 (plus haut : 180 € en fin de mois ; pic de séance 219 € le 02-03/03/2000, A) et y perd. **Aucune règle bêta utile entre les ancrages** : France Télécom a perdu 96 % de 03/2000 à 09/2002 (bêta effectif ≈ 3,7 sur le CAC) ; utiliser des ancrages trimestriels et un résidu faible entre eux.
- **Unité** : les ancrages d'avant 2002 sont donnés **en euros et en francs** (×6,55957), à choisir selon l'unité d'affichage du chapitre 1999-2003 (le lot garde les francs pour Jean-Mi, d'où la colonne F).
- **Facteur de division** : aucun (A14 : pas de division de nominal). Le cours de 1997 est de 27,75 € (182 F, A), non ajusté : rien à corriger.
- Pour les `moments` du chapitre 1994-1998 : l'offre grand public du **20/10/1997** (27,75 €) reste un **texte** (kiosque, voisins) ; ancrage 12/1997 (≈ 31 €, C ±15 %) fourni si une partie à cheval est jouée.

### 4.2 Ancrages (€ ajustés = cours de l'époque, fins de trimestre sauf mention)

| Date | € | F (×6,55957) | Cert. | Remarque |
|---|---|---|---|---|
| 1997-10 (IPO, 20/10) | 27,75 | 182 | A | Prix d'offre |
| 1997-12 | 31 | 203 | C (±15 %) | De mémoire |
| 1998-12 | 60 | 394 | C (±15 %) | Ancrage de départ du chapitre 1999-2003 |
| 1999-12 | 115 | 754 | C (±10 %) | Cours de clôture ≈ 113-117 ; 132 € fin 01/2000 (B) |
| 2000-03 | 180,0 | 1 181 | B | Pic de séance : 219 € ; fin de mois 180 € |
| 2000-06 | 146,4 | 960 | B | |
| 2000-09 | 121,4 | 796 | B | |
| 2000-12 | 91,95 | 603 | B | |
| 2001-03 | 66,35 | 435 | B | |
| 2001-06 | 56,3 | 369 | B | |
| 2001-09 | 34,62 | 227 | B | |
| 2001-12 | 44,9 | 295 | B | |
| 2002-03 | 34,7 | 228 | B | |
| 2002-06 | 9,43 | 62 | B | Dette ≈ 70 Md€ (05/2002, B) |
| 2002-09 | 6,94 | 46 | B | Plus bas de fin de mois (séance : ≈ 6,94-7, A/B) |
| 2002-12 | 16,68 | 109 | B | Rebond après le plan de sauvetage de Thierry Breton |
| 2003-03 | 18,69 | 123 | B | |
| 2003-06 | 21,36 | 140 | B | |
| 2003-09 | 19,75 | 130 | B | |
| 2003-12 | 22,66 | 149 | B | |

Format `series.json > produits.francetelecom` (ou clé choisie par le socle) en €, au choix du dev :

```json
"francetelecom": {
  "cache": true, "beta": 1.5, "volSpe": 0.35, "ecartDiv": -1.0, "divNul": [2003],
  "ancrages": [["1998-12",60],["1999-12",115],["2000-03",180],["2000-06",146.4],["2000-09",121.4],["2000-12",91.95],
    ["2001-03",66.35],["2001-06",56.3],["2001-09",34.62],["2001-12",44.9],["2002-03",34.7],["2002-06",9.43],
    ["2002-09",6.94],["2002-12",16.68],["2003-03",18.69],["2003-06",21.36],["2003-09",19.75],["2003-12",22.66]]
}
```

Variante francs (pour un chapitre affiché en F avant 2002) : 394 ; 754 ; 1181 ; 960 ; 796 ; 603 ; 435 ; 369 ; 227 ; 295 ; 228 ; 62 ; 46 ; 109 ; 123 ; 140 ; 130 ; 149.

### 4.3 Dividendes (correction de docs/50 §4.5)

- Réel : **1,00 € par action** versés en 2000, 2001 et 2002 (B), **aucun** en 2003 (exercice 2002 : perte de ≈ 20 Md€, A). Avoir fiscal de 50 % en plus (non modélisé ici).
- Rendement réel sur le cours de mai : ≈ 0,6 % (2000), ≈ 1,7 % (2001), ≈ 6 % (2002, cours effondré).
- La règle « marché + 2,0 » donnerait 3,8 % puis 4,4 % puis 5,6 % : **trop élevé en 2000-2001** (dividende d'environ 7 € sur un cours de 160 € au lieu de 1 €). **`ecartDiv` = −1,0** donne 0,8 % / 1,4 % / 2,6 %, plus fidèle aux deux premières années ; 2002 reste sous-estimé (hors enjeu : Jean-Mi n'est pas un produit). `divNul` = [2003] (A/B).
- Conséquence pédagogique conservée : un titre célèbre pour son dividende modeste et sa dette (70 Md€) ; le dividende ne protège pas de la chute du cours.

### 4.4 Jean-Mi : ce que ces chiffres impliquent

- Achat à 180 € (03/2000), vente à 6,94 € (09/2002) ou détention : **−96 %**, soit 100 000 F devenus 3 900 F. En revanche Jean-Mi n'a **pas** besoin d'acheter au pic : un achat en 12/1999 à 115 € donne déjà −94 % à 6,94.
- Avertissement (à signaler au chef de projet) : un joueur peut déduire « tout le monde a perdu avec France Télécom » alors que beaucoup l'avaient achetée à 27,75 € (1997) et n'ont presque rien perdu à 22 € (2003) : le message juste est celui de la **concentration** et du **moment d'achat**, pas de la valeur elle-même.

## 5. Ce qui reste incertain (C) et comment le fiabiliser

| Sujet | État | Piste |
|---|---|---|
| Fins de mois de l'or 1994-2003 | C+ (±3-5 %) ; décembres B | Fixing LBMA PM (licence) ; World Gold Council, Banque de France (cours de l'or fin de mois) ; archives du Comité du marché de l'or |
| Or avant 1970 | C (prix officiel 35 $ ; marché libre de Paris avec prime) | Cours du lingot à la Bourse de Paris (annuaire Desfossés) |
| Or 1968-1971 | B/C (marché libre en transition) | Idem |
| Change dollar/franc fin de mois 1994-1998 | C (±2 %) | Banque de France, Euronext, séries INSEE |
| Ancrages 12/1997, 12/1998, 12/1999 de France Télécom | C | Document de référence France Télécom 2000 (historique boursier) |
| 300 F de départ de `actions` | choix de jeu | — |
| Prime de long terme des actions isolées | B/C | Dimson-Marsh-Staunton (Credit Suisse Global Investment Returns Yearbook, France) |

## Sources

- [Yahoo Finance, `GC=F` (contrat à terme sur l'or), pas mensuel](https://query2.finance.yahoo.com/v8/finance/chart/GC%3DF?period1=946684800&period2=1072915200&interval=1mo) : consulté le 09/12/2026 ; à partir de 08/2000, avec des trous ; 2025 (Yahoo : 4 341 $).
- [Yahoo Finance, EUR/USD, 12/2003](https://query2.finance.yahoo.com/v8/finance/chart/EURUSD%3DX?period1=852076800&period2=1072915200&interval=1mo) : 1,2590 (clôture mensuelle 12/2003) ; le reste est la parité de fin d'année de la BCE (mémoire de marché).
- [MetalCharts, historique de l'or 1994, 1995, 1996, 1997, 1999](https://metalcharts.org/gold-price-history/1996) : moyennes mensuelles ; clôtures d'année 384 / 388 / 369 / 296 / 288 $ (moyennes, non LBMA ; légers écarts avec mon fixing 383,25 / 387,0 / 369,25 / 290,2 / 290,25).
- [LBMA, Gold Price (données historiques sous licence)](https://www.lbma.org.uk) : référence ; non téléchargée.
- [World Gold Council, Goldhub, prix de l'or](https://www.gold.org/goldhub/data/gold-prices) : référence ; non téléchargée (accès restreint).
- Séries de l'indice et des titres : `docs/50_boursier_1994_2003.md` (Yahoo `^FCHI`, boerse.de).
- Fed (FEDS Notes, août 2025, réévaluations de réserves) : confirme le contexte monétaire ; Fed 1999 : décembre 1999 à 288 $.
- Changes dollar/franc : médiane de mémoire de marché recoupée avec les parités du Système monétaire européen ; **non vérifiés par source en ligne**.
