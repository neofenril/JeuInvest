# 56 : Banquier, vague 2 (lot 13) : 1977-1983, 2004-2008, vie complète

> 2026-12-10. Réponse à `docs/lots/lot_13.md` §2 (ligne docs/56). Contenu pédagogique et historique, aucun conseil d'investissement.
> Certitude : **A** vérifié (texte officiel ou plusieurs sources), **B** probable (une source fiable, ±1 an), **C** reconstitué (ordre de grandeur, à signaler comme tel).
> `docs/sources/` ne contient que `LISEZMOI.md` : toutes les sources ci-dessous sont des recherches web (§6). Ce qui était déjà dans ma base (`docs/connaissances/banquier.md`, `docs/01`, `docs/49`, `docs/54`) est repris avec sa certitude d'origine.
> Convention : F = francs courants ; les valeurs « jeu » sont des propositions prêtes à recopier, pas des faits.

---

## 0. En bref : à retenir et décisions qui reviennent au joueur ou au chef de projet

| N° | Constat | Conséquence |
|---|---|---|
| 1 | **Gérard n'a probablement pas droit au LEP** en 1982-1983 (condition d'impôt sur le revenu, C pour le seuil exact) | LEP = notion / carte « réservé aux revenus modestes » pour Gérard ; ouvrable seulement pour un profil modeste. Décision game designer. |
| 2 | **Monory n'est pas un « bonus de rendement »** : c'est une déduction du revenu imposable (économie = taux marginal × somme investie, soit ≈ 20 à 30 % pour Gérard, C), avec obligation de garder 5 ans (B) | Jouable en une règle simple : « remboursement d'impôt de 25 % des achats nets d'actions / SICAV, plafond 5 000 F (+ 500 F/enfant), versé l'année suivante », ou notion seule. Le jeu ne simule pas l'IR : **choix du game designer** (§1.6). |
| 3 | **Monory a été prorogée d'un an (1982)** (Journal de l'année 1982, B) : `docs/01` et ma base disent « revenus 1978-1981 » | Fenêtre proposée : achats du 01/06/1978 au 31/12/1982 (B). |
| 4 | Avant 06/1983 un **PEL rapporte moins que le Livret A** (4 % puis 5,3 % hors prime, A) | Le PEL de 1977-1983 est un plan « à contre-courant » : à présenter avec son droit au prêt, pas pour son rendement. Le PEL ouvert à partir de 06/1983 (6,30 %) devient intéressant au 01/08/1983. |
| 5 | Salaires : les lignes 1980 et 1985 de `salaires.json` donnent 1983 ≈ 5 860 F au lieu de ≈ 6 250 F (INSEE, B) : −6 % | **Ne pas ajouter de ligne entre 1980 et 1985** (cela déplacerait les salaires de 1984 et casserait `test_reference_1984`). Écart accepté ou override propre au chapitre 1977. |
| 6 | **Gérard à 19 ans en 1977 avec la colonne « technicien »** (≈ 3 540 F nets) gagne 2,7 fois le SMIC net : trop pour un jeune de 19 ans | Proposition : colonne `technicien` × 0,55 en 01/1977, rejoignant 1,00 en 01/1984 (C). Décision game designer / chef de projet. |
| 7 | **2004-2008 : le Livret A ne passe pas de 2,25 à 4 % d'un trait** : 2,25 % (08/2003) → 2,00 % (08/2005) → 2,25 % (02/2006) → 2,75 % (08/2006) → 3,00 % (08/2007) → 3,50 % (02/2008) → 4,00 % (08/2008) (A, JO) | Table §2.1. |
| 8 | `regles.json > impots` : pea5 = 13 % dès 2008 est **2 points trop haut** pour 2008 (PS = 11 % jusqu'à fin 2008, A) ; cto 2005-2007 = 27 % (16 + 11) et non 26 % | Écarts de 1 à 2 points, que je recommande de corriger seulement si le chef de projet accepte un nouveau re-gel (§2.5). |
| 9 | Franchises de `docs/45` : dégât des eaux 0,3 M et malus 0,04 M/mois sont **trop élevés** par rapport au réel | §3.4 : valeurs proposées. |
| 10 | Prix réels des courtiers de 2004-2008 : introuvables en ligne (C) | `frais_en_ligne` 2000-01 (0,50 %, min 3 €) tenable jusqu'en 2007 ; ligne 2008 proposée (C). |

---

## 1. Période 1977-1983

### 1.1 Repères macro (déjà dans `docs/01`, vérifiés)

| Année | Inflation moyenne (IPC) | Livret A moyen de l'année | Remarque | Cert. |
|---|---|---|---|---|
| 1977 | 9,4 % | 6,5 % | | A |
| 1978 | 9,1 % | 6,5 % | | A |
| 1979 | 10,8 % | 6,5 % | | A |
| 1980 | 13,6 % | 7,25 % | | A |
| 1981 | 13,4 % (une source : 13,89 %) | 7,75 % | | A |
| 1982 | 11,8 % | 8,5 % | | A |
| 1983 | 9,6 % | 8,1 % | | A |

Taux monétaire (jour le jour) : 18,5 % le 20/09/1981 (A, Universalis). Taux obligataires 12-14 % au printemps 1982 (INSEE, A). Le **rendement réel du Livret A est négatif de 1977 à 1983** (−2,6 à −6,4 points) : c'est le contexte pédagogique central de ce chapitre.

### 1.2 Livret A : taux et plafonds datés (jeu : ligne par ligne)

| Date | Taux | Cert. | Date | Plafond (F) | Cert. |
|---|---|---|---|---|---|
| 1977-01 → 1980-03 | 6,5 % | A | 15/11/1977 | 38 000 | A |
| ≈ 04/1980 → 15/10/1981 | 7,5 % | B (mois) | 01/09/1978 | 41 000 | A |
| 16/10/1981 → 31/07/1983 | **8,5 %** | A | 1980 (deux étapes) | 45 000 puis 49 000 (le dernier en vigueur à fin 1980 : 49 000, Giscard 1974-1981 « à 49 000 F », A) | B |
| 01/08/1983 | 7,5 % | A | 02/04/1983 | 58 000 | A |

Avant 11/1977 le plafond est de ≈ 25 000 à 31 000 F (valeur de départ du chapitre : **31 000 F en 01/1977, C** ; `docs/01` donne 38 000 F au 15/11/1977 comme première marche connue, A). Intérêts crédités au 31/12, quinzaines (calcul le 1er et le 16), exonérés d'impôt. Test CA-14 : 10 000 F au 01/01/1982 → 10 850 F au 31/12/1982.

### 1.3 PEL et CEL

| Produit | Période d'ouverture | Taux hors prime | Cert. |
|---|---|---|---|
| PEL | 01/1975 → 04/1977 | 4,50 % | A |
| PEL | 05/1977 → 12/1980 | **4,00 %** | A |
| PEL | 01/1981 → 05/1983 | **5,30 %** | A |
| PEL | 06/1983 → 07/1984 | **6,30 %** (≈ 8,25 % prime d'État incluse, C) | A / C |
| CEL | 1977-1983 | environ 2,5 à 3,25 % hors prime (3,25 % cité pour 1985) | C |

- Le taux du PEL est **fixe pour la vie du plan** et dépend de la date d'ouverture (A). Un PEL de 1977-1980 reste à 4 % (+ prime) pendant que le Livret A monte à 8,5 % : bonne illustration de « fixé n'est pas toujours gagné ».
- Pour le jeu : taux prime incluse = hors prime × 1,31 (rapport 8,25 / 6,30, C) : PEL 1977 ≈ 5,25 %, PEL 1981 ≈ 6,95 %, PEL 06/1983 ≈ 8,25 %. Seul le dernier dépasse le Livret A (7,5 % dès le 01/08/1983).
- Prime d'État et droit au prêt (taux de prêt PEL ≈ 6,5 à 10 % selon la date, C) : à présenter en phrase, pas à modéliser.
- Versements : 3 600 F/an minimum (B, déjà retenu pour la démo V2) ; plafond de dépôts non pertinent pour le jeu.

### 1.4 Emprunts d'État et obligations (accessibles au particulier)

| Date | Émission | Détails | Cert. |
|---|---|---|---|
| 01/1973 | Emprunt Giscard 7 % indexé sur le lingot | remboursé 16/01/1988 (A) | A |
| 10/1980 et 01/1981 | Emprunts d'État à **13,80 %** | cités par le rapport du Sénat sur le budget 1982 | A |
| **10/09/1981** | Emprunt d'État **16,75 %**, 6 ans | porté de 8 à 15 Md F, **couvert le jour du lancement** (taux record) | A |
| **1983 (printemps)** | **Emprunt obligatoire** : 10 % de l'impôt sur le revenu des foyers payant plus de 5 000 F d'impôt, prélevé à la fin du 2e trimestre, ≈ 14 Md F | **prêt forcé** : pas un produit d'épargne choisi ; remboursement en 1986 avec intérêts (taux ≈ 11 %, C) | A (principe) / C (taux) |
| 02/12/1983 | Emprunt d'État décembre 1983 (décret n° 83-1026) | taux non lu (403) ; un emprunt « à 13,7 %, 10 ans » est cité pour 1984 par le Journal de l'année | A (existence) / C (13,7 %) |

Valeurs de coupon proposées pour le jeu (taux long de l'année d'émission, à confirmer par docs/57 du boursier) : 1977 ≈ 10,5 %, 1978 ≈ 10 %, 1979 ≈ 11 %, 1980 ≈ 13,8 %, 1981 ≈ **16,75 %** (septembre), 1982 ≈ 15-16 %, 1983 ≈ 13,7 % (tous **B/C**, `docs/01` : « ≈ 16 % en 1981 », B). Emprunts d'État = **obligations à taux fixe et à prix de marché** ; le jeu revend « au nominal à tout moment » (03 §7.3) : simplification à signaler.
Fiscalité des coupons : barème IR ou prélèvement libératoire ≈ 25 % (C) ; le jeu retient 16 % (A6).

### 1.5 Assurance-vie et SICAV

| Sujet | Valeur | Cert. |
|---|---|---|
| Fonds en francs AFER, net de frais de gestion, avant prélèvements | 1977 : **9,78 %** ; 1978 : **10,55 %** (brut 10,31 / 11,08 %) ; 1984 : 12,98 % | A |
| 1979-1983 (interpolation proposée pour le jeu, pas de source lue) | 1979 : 10,9 % ; 1980 : 11,4 % ; 1981 : 11,9 % ; 1982 : 12,4 % ; 1983 : 12,8 % | **C** |
| Fonds « réseau » du jeu | AFER − 0,5 pt (règle `docs/11`) | C |
| Fiscalité des gains (contrats d'avant 1983) | exonérés d'impôt ; réduction d'impôt de 25 % des primes (plafond 4 000 F + 1 000 F/enfant, avant 1996) | B |
| Contrats souscrits dès 1983 | prélèvement libératoire optionnel 45 % (< 2 ans), 25 % (2-4 ans), 15 % (4-6 ans), 0 % ensuite | A / B |
| Succession | contrats d'avant le 20/11/1991 : hors succession et **aucun droit** (RM 3073, JO 06/09/1993) | A |

AV = produit de la **fin des années 1970** : AFER commercialisée à partir de 1976-1977 ; dans le jeu, le fonds en francs est disponible dès 01/1977 (cohérent avec la file : « AV » arrive après le livret, le PEL, l'or et l'emprunt). Le taux garanti n'existe pas : le rendement est « servi » annuellement et ne peut pas baisser une fois acquis (effet cliquet) ; les fonds en francs suivent avec retard les taux longs (lissage).

SICAV : décret du 20/09/1963, premières en 1964 (A) ; lois des 03/01/1979 et 13/07/1979 sur SICAV et FCP (A). **SICAV monétaires (de trésorerie)** : essor au début des années 1980 (date de création non établie : **C, « ≈ 1981-82 »**) ; l'encours des SICAV de trésorerie atteint 424 Md F en 1987 (A). Fiscalité : plus-values des valeurs mobilières (§1.6) ; astuce « monétaire de capitalisation sous le seuil de cession » (B, à ne pas enseigner comme conseil).

### 1.6 Fiscalité de l'actionnaire et loi Monory

| Sujet | Valeur | Cert. |
|---|---|---|
| Plus-values mobilières | loi n° 78-688 du **05/07/1978** : imposables au-delà d'un seuil de cessions ; taux ≈ 15 % (C), seuil C | A (loi) / C |
| Dividendes | barème IR + **avoir fiscal de 50 %** (1965-2004, A) ; abattement sur dividendes 1977-1983 : montant non retrouvé (C) | A / C |
| Jeu | 16 % de 1978 à 1991 (A6, `regles.json`) ; 1977 : ajouter la ligne `{ "de": 1977, "cto": 16, "pea5": null }` (avant 1978 les plus-values n'étaient pas imposées, B : sans effet pratique pour le joueur) | convention |
| Frais de bourse | `regles.json` : 1,3 % min 50 F dès 01/1978. Étendre à **01/1977** (même barème, C : courtage des agents de change ≈ 1 à 1,5 % tout compris) | C |

**Loi Monory** (René Monory, ministre de l'Économie 1977-1981) :

| Paramètre | Valeur | Cert. |
|---|---|---|
| Texte | loi n° 78-741 du 13/07/1978 (A) ; décret n° 78-1065 du 09/11/1978 (cité par Légifrance, non lu) | A / B |
| Mécanisme | **déduction du revenu imposable** de l'excédent net annuel des achats d'actions françaises (et parts de SICAV « Monory », FCP) sur les ventes | A |
| Plafond | **5 000 F par foyer** + 500 F pour chacun des deux premiers enfants à charge, 1 000 F à partir du 3e | A (Larousse 1979) |
| Achats pris en compte | du 01/06/1978 au 31/12/1981 **puis prorogation d'un an (1982)**, 5 000 à 6 000 F selon les sources | A (1978-81) / B (1982) |
| Conservation | 5 ans, sinon reprise de l'avantage | B (décret de 1978, non lu) |
| Succès | 800 000 foyers (1978), ≈ 1 million (1979), davantage en 1980 (V. Giscard d'Estaing, 1981) | A |
| Successeur | CEA (Delors), 1983-1988 : réduction d'impôt de 25 % des achats nets (plafond 7 000 / 14 000 F), 5 ans | B |

Economie d'impôt réelle : plafond 5 000 F × taux marginal (≈ 20 à 30 % pour un salarié moyen) = **1 000 à 1 500 F**, soit 15 à 30 % d'un mois de salaire de Gérard (C). Pas de condition de ressources : un avantage qui profite d'abord aux foyers imposés dans les tranches élevées (à dire en une phrase).

**Jouable ou notion ?** Les deux sont tenables. Version « jouable » minimale proposée : à chaque décembre 1978-1982, remboursement d'impôt de 25 % des achats nets d'actions et de SICAV actions de l'année (plafond 5 000 F, +500 F par enfant), crédité en janvier (C, simplification : 25 % = taux marginal moyen d'un salarié moyen). Texte de bulle : « Simplifié : à l'époque, c'était une déduction du revenu imposable, pas un remboursement. » **Choix reporté au game designer et au chef de projet** (hors périmètre « simulation des impôts »).

### 1.7 LEP (1982)

| Paramètre | Valeur | Cert. |
|---|---|---|
| Création | **loi n° 82-357 du 27/04/1982** ; premier taux connu au 14/01/1983 : 8,50 % | A |
| Taux | à sa création, égal à celui du Livret A (Banque de France), puis Livret A + marge | A / B |
| Public | « personnes aux revenus les plus modestes » : non imposables ou **impôt faible** (un document du Sénat de 1982 cite 1 000 F d'impôt de 1981 ; seuil de 2013 : 770 €) | B (seuil de 1982 : C) |
| Plafond | **versements** 5 000 F l'année d'ouverture puis 10 000 F (MoneyVox) ; autres sources : 10 000 F (01/1983), 20 000 F (04/1984), 30 000 F (11/1991) | **sources contradictoires : C** |
| Fiscalité | intérêts exonérés d'impôt (A, loi de 1982) | A |

**Gérard y a-t-il droit ?** Probablement **non** : en 1982, un technicien seul à ≈ 5 400 F nets par mois (≈ 65 000 F/an) paie bien plus de 1 000 F d'impôt (estimation C). Sylvie est dans le même cas. Le LEP est donc, pour ce profil, une **notion** : « ce placement existe, il n'est pas pour vous : il est réservé aux foyers modestes ». Pour un profil modeste (futur), même mécanique que le Livret A avec plafond propre, taux = Livret A (puis + 0,5 à 1 pt, C). Proposition JSON : `quand "1982-05"`, `reserve_aux_modestes: true`, plafond jeu **10 000 F** (C).

### 1.8 CODEVI (1983)

| Paramètre | Valeur | Cert. |
|---|---|---|
| Création | **loi n° 83-607 du 08/07/1983** (art. 5 à 7) ; décret n° 83-872 du 30/09/1983 ; premières ouvertures **fin 1983** (le premier trimestre de commercialisation : 10/1983, C) | A (textes) / C (mois) |
| Plafond | **10 000 F** à la création (2 sources, B) ; 15 000 F ensuite (date incertaine : 29/07/1991 selon un site, avant 1993 selon une question parlementaire) ; 20 000 F (01/07/1993) ; **30 000 F (décret du 30/09/1994)** ; 4 600 € (2002) | B (10 000) / B (suite) |
| Taux | pas de source lue ; clone du Livret A dans le jeu (`docs/01`) | C |
| Fiscalité | intérêts exonérés d'impôt | A |
| Objet | financer les PME industrielles (« développement industriel ») ; le 01/01/2007 il devient LDD (§2.2) | A |
| Public | tous les contribuables (pas de condition de revenus) | B |

Jeu : `quand "1983-10"`, plafond 10 000 F, taux = Livret A, un seul par personne (A).

### 1.9 Nationalisations de 1982 (une phrase, sans leçon)

Loi du 11/02/1982 (n° 82-155 ; décision du Conseil constitutionnel du 16/01/1982, publiée au JO du 13/02/1982) : **5 groupes industriels** (CGE, Saint-Gobain, Pechiney-Ugine-Kuhlmann, Rhône-Poulenc, Thomson-Brandt), **Paribas et Suez** (compagnies financières), **36 banques** (seuil de 1 Md F de dépôts ; la Compagnie bancaire reste privée) (A). Les actionnaires sont **indemnisés en obligations** émises par l'État ou ses caisses (garantie de l'État sur intérêts et remboursement, intérêts versés chaque semestre à partir du 01/07/1982, coût ≈ 35 Md F) ; les titres sont retirés de la cote (A pour le principe, B pour les détails de durée et taux du titre, non lus).

Texte proposé (notification, sans leçon, 28 mots) : « Février 1982 : l'État nationalise cinq grands groupes industriels et la plupart des banques. Leurs actionnaires reçoivent des obligations en échange de leurs actions. »
Dans le jeu : aucun titre nationalisé n'est suivi (Saint-Gobain absent de 1978 à 1985 : simplification, pas erreur, déjà acté).

### 1.10 Contrôle des changes, IGF, emprunt obligatoire (notions)

| Sujet | Fait | Cert. | Jeu |
|---|---|---|---|
| Contrôle des changes | « devise-titre » 1971-1986 ; renforcé le **20/09/1981** ; allocation touristique limitée à ≈ 2 000 F par personne (« carnet de change ») à partir de **03/1983** | A / B | notification courte, sans mécanique |
| Dévaluations du franc | 04/10/1981 (−3 %, A, Larousse), 06/1982, 03/1983 (dates et taux : boursier) | A / B | docs/57 |
| **IGF** (impôt sur les grandes fortunes) | institué par la loi de finances pour 1982 (loi n° 81-1160 du 30/12/1981), supprimé en 1986 ; remplacé par l'ISF en 1989 ; seuil ≈ 3 MF de patrimoine (B) | A / B | **rien** (Gérard est très loin du seuil) |
| Emprunt obligatoire 1983 | voir §1.4 ; **Gérard n'est pas concerné** (impôt < 5 000 F, C) | A | notion éventuelle, pas de mécanique |

### 1.11 Or (vérification de `regles.json > metaux`)

| Paramètre | Valeur | Cert. |
|---|---|---|
| Taxe forfaitaire (sur le prix de vente, due même à perte) | 4 % depuis le 16/07/1976 ; **6 % dès 01/1981** ; 6,5 % (1985) ; 7 % (1986) | B (`docs/54 §4`) |
| Anonymat | **fin de l'anonymat annoncée le 30/09/1981** (L. Fabius, Universalis, A) ; partiellement rétabli en 1986 (non confirmé) | A / C |
| Pour 1977-1983 | `metaux`: `{ "de": "1976-07", "taux": 4 }`, `{ "de": "1981-01", "taux": 6 }` : **conforme**, rien à changer | B |
| Napoléon 20 F | 6,45 g, 900 ‰, 5,81 g d'or fin ; l'« or des familles » ; or d'investissement sans TVA | A |

Ordre de grandeur de l'écart acheteur/vendeur : 3 à 7 % pour la pièce, 1,5 à 3 % pour le lingot (C) ; entrée de 5 % du jeu : acceptable. **Anonymat à ne pas modéliser** (dit dans `docs/54`). Cours : docs/57.

### 1.12 Salaires, SMIC et `regles.json`

| Repère | Valeur | Cert. |
|---|---|---|
| Salaire net moyen mensuel (INSEE, temps complet) | 3 140 F (1977), ≈ 4 400 F (1980, C), 6 250 F (1983) | B |
| `salaires.json` (smn interpolé) | 1977 ≈ 3 100 F ✓ ; 1980 = 4 300 F ✓ ; 1983 ≈ 5 860 F (−6 % ; à accepter) | A (calcul) |
| SMIC horaire brut (F) | 9,58 (01/07/1977) ; 14,79 (01/12/1980) ; 15,20 (01/03/1981) ; 16,72 (01/06/1981) ; 17,76 (01/11/1981) ; 18,15 (01/01/1982) ; 20,29 (01/12/1982) ; 21,02 (01/03/1983) ; 21,89 (01/07/1983) | A (IPP/INSEE, secondaire) |
| Salaire de départ de Gérard à 19 ans | proposition : 0,55 × technicien en 01/1977 (≈ 1 950 F nets), +1,0 en 01/1984 (valeur calée de 6 790 F, **à ne pas toucher**) | C |
| Médiane des salariés au 01/04/1980 | < 3 330 F/mois (industrie, commerce, services) | A (INSEE) |

Dépenses par décennie (`depenses`, ligne 1970 jusqu'en 1979 puis 1980) : loyer 14 % puis 17 % : plausible (C). Épargne possible de Gérard à 24 % du salaire : élevée pour un jeune de 19 ans seul (à moduler par le game designer ; hors mon périmètre).

---

## 2. Période 2004-2008

### 2.1 Taux réglementés (JO, A : MoneyVox avec références du JO)

| Date d'effet | Livret A | LEP | LEE | CEL | PEL (ouvert à partir du 01/08/2003) |
|---|---|---|---|---|---|
| 01/08/2003 | 2,25 % | 4,25 % | 1,50 % | 1,50 % | **2,50 %** (fixe, jusqu'aux ouvertures de 01/2015) |
| 01/08/2004 | inchangé | 3,25 % | — | inchangé | |
| 01/08/2005 | **2,00 %** | 3,00 % | | 1,25 % | |
| 01/02/2006 | **2,25 %** | 3,25 % | | 1,50 % | |
| 01/08/2006 | **2,75 %** | 3,75 % | 2,00 % | 1,75 % | |
| 01/08/2007 | **3,00 %** | 4,00 % | 2,25 % | 2,00 % | |
| 01/02/2008 | **3,50 %** | 4,25 % | 2,50 % | 2,25 % | |
| 01/08/2008 | **4,00 %** | 4,50 % (nouvelle règle) | 3,00 % | 2,75 % | |

Le Livret A est révisé deux fois par an (1er février, 1er août), formule : moyenne de l'inflation et des taux interbancaires à 2 semaines (arrondi au quart de point) (A). Plafond du Livret A : **15 300 €** (01/01/2002 → 30/09/2012). Le PEL (2,5 %) est dépassé par le Livret A **à partir du 01/08/2006** (2,75 %) : leçon « taux fixe » inversée par rapport à 1977-1983. PEL ouvert après le 12/12/2002 : **prime d'État seulement avec un prêt** (A, `docs/01`).

JSON proposé (`taux_livret_a`) : `[{"de":"2003-08","taux":2.25},{"de":"2005-08","taux":2.0},{"de":"2006-02","taux":2.25},{"de":"2006-08","taux":2.75},{"de":"2007-08","taux":3.0},{"de":"2008-02","taux":3.5},{"de":"2008-08","taux":4.0}]` (A).

### 2.2 LDD (2007), LEP, PERP, PEA

| Produit | Fait | Cert. |
|---|---|---|
| **LDD** | le Codevi devient LDD par une loi de finances de fin 2006 ; **conversion automatique le 01/01/2007** ; décret n° 2007-161 du 06/02/2007 (JO du 08/02/2007) ; plafond **4 600 € → 6 000 €** (effectif en 02/2007) ; taux = taux du Livret A (depuis 2003) ; exonéré d'impôt et de PS ; objet élargi aux travaux d'économies d'énergie | A |
| Distribution | Livret A : Caisse d'épargne, La Poste, Crédit Mutuel (Livret bleu) seulement jusqu'au **31/12/2008** ; LDD (comme Codevi) : toutes les banques (A) ; **loi LME du 04/08/2008** ouvre le Livret A à toutes les banques au 01/01/2009 (A) | A |
| **LEP** | plafond **7 700 €** ; taux table §2.1 ; condition de revenu (impôt n-2) ; exonéré | A / B |
| **PERP** | loi n° 2003-775 du **21/08/2003** (Fillon), lancé début **01/2004** ; cotisations déductibles du revenu imposable dans une limite (≈ 10 % des revenus professionnels, plafonnés ; report sur 3 ans) ; **sortie en rente viagère** à la retraite ; capital pour l'achat de la résidence principale seulement dès 2006 ; capital de 20 % seulement dès 2011 ; frais d'entrée ≈ 3-5 % (C) ; remplacé par le PER individuel le 01/10/2019-2020 | A (loi, rente) / B (déduction) / C (frais) |
| **PEA** | plafond **132 000 €** (01/01/2003 → 2013) ; retrait avant 8 ans = clôture (avant 2019) ; fiscalité après 5 ans : PS seulement | A |

Notion pour le jeu : le PERP est présenté comme **« un placement retraite bloqué : vous déduisez vos versements de vos revenus, vous récupérez à la retraite »** (≤ 30 mots, sans taux). Pas de mécanique en vague 2.

### 2.3 Prélèvements sociaux et seuil de cession

| Période | Prélèvements sociaux (revenus du patrimoine et produits de placement) | Cert. |
|---|---|---|
| 1998 → 06/2004 | 10 % | A |
| 07 → 12/2004 | **10,3 %** (hausse intermédiaire) | A (MoneyVox) |
| **01/2005 → 2008** | **11 %** (CSG 8,2 %, CRDS 0,5 %, PS 2 %, contribution de solidarité 0,3 %) | A |
| 2009-2010 | 12,1 % (+ 1,1 % RSA, 2009) | A |

| Sujet | Valeur | Cert. |
|---|---|---|
| Seuil de cession annuel | 7 650 € (2002) → **15 000 €** (cessions 2003 à 2007) → **25 000 €** (2008 selon IPP, **01/01/2009** selon le BOFiP : à ne pas affirmer) → 25 730 € (2009), 25 830 € (2010), supprimé en 2011 | A (15 000 €) / B (25 000 €) |
| Taux d'imposition des plus-values (en plus des PS) | **16 %** (revenus 2005-2007) puis **18 %** (2008) ; PS 11 % ⇒ **27 %** (2005-07), **29 %** (2008) | A (IPP) |
| Dividendes (réforme de la loi de finances 2004) | avoir fiscal **supprimé au 01/01/2005** ; abattement de 40 % + abattement fixe (1 525 € / 3 050 € en 2006) ; crédit d'impôt de 50 % plafonné ; prélèvement forfaitaire libératoire de **18 %** optionnel dès 2008 | A (avoir fiscal) / B (détails) |

Vérification de `regles.json > impots` (jeu) : 2004 : cto 26 % = 16 + 10 ✓ ; 2005 : cto **26** (réel 27) et pea5 11 ✓ ; 2008 : cto **30** (réel 29, ou 29,1 %) et pea5 **13** (réel **11 %** en 2008, 12,1 % en 2009). Recommandation : **ne pas modifier avant le chapitre** (un re-gel est dû à la vague 2 ; proposer au chef de projet `{ "de": 2005, "cto": 27, "pea5": 11 }` et `{ "de": 2008, "cto": 29, "pea5": 11 }` seulement si accepté : l'écart de 1 à 2 points est pédagogiquement inoffensif).

### 2.4 Assurance-vie (fiscalité 2004-2008)

| Sujet | Valeur | Cert. |
|---|---|---|
| Rachats, contrats de plus de 8 ans | **prélèvement de 7,5 %** après un abattement annuel de **4 600 €** (9 200 € pour un couple) dès le **01/01/2006** (avant : exonération d'impôt sur le revenu après 8 ans pour les contrats de 1990 et plus) ; primes versées avant le 25/09/1997 conservent l'exonération | B (date ±1 an) |
| Rachats avant 8 ans | PL de 35 % (< 4 ans) ou 15 % (4 à 8 ans) | A / B |
| PS | **11 %** (2005-2008), prélevés chaque année sur les fonds en francs/euros | A |
| Succession (primes avant 70 ans) | art. 990 I : **152 500 €** par bénéficiaire hors succession, 20 % au-delà (25 % au-delà de 902 838 € en 2011) | A |
| Primes après 70 ans (art. 757 B) | abattement global **30 500 €** ; au-delà, droits ordinaires | A |
| Conjoint et partenaire de PACS | **exonérés de droits de succession** depuis la loi TEPA du **21/08/2007** (décès à partir du 22/08/2007) | A |
| Rendement des fonds euros | moyenne du marché 4,1 % (2007), 3,9 % (2008) ; AFER net **4,36 % (2008)** ; 2000-2003 : 5,3 / 5,3 / 4,8 / 4,5 (B, `docs/49`) | A (2007, 2008) |
| 2004-2006 | **proposition** : marché ≈ 4,3 % (2004), 4,1 % (2005), 4,0 % (2006) (**C**, non lu) ; le taux est « servi net de frais de gestion » : ne pas soustraire deux fois les frais (`docs/48`) | C |

### 2.5 Courtage : réseau et en ligne (2004-2008)

| Canal | `regles.json` actuel | Réalité 2004-2008 | Proposition 2004-2008 |
|---|---|---|---|
| Réseau (banques traditionnelles) | 0,8 % min 10 € (2000-07) ; 0,5 % min 5 € (2008) | ≈ 0,6 à 1,2 % + minimum 8 à 14 € ; **impôt de bourse ≈ 0,3 % (0,15 % au-delà d'un seuil) supprimé le 01/01/2008** (A) | **inchangé** (C) |
| En ligne | 0,50 % min 3 € (2000-01) | courtiers en ligne (Boursorama, Fortuneo, Bourse Direct, Self Trade) : 698 000 comptes actifs (09/2006, A) ; grilles précises 2004-2008 **introuvables** (C) | 2000-01 tenable jusqu'en 2007 ; **ajouter `{ "de": "2008-01", "taux": 0.30, "min": 3 }`** pour tenir compte de la suppression de l'impôt de bourse (écart de 0,2 point avec le réseau 0,5 %) |

La TTF n'existe pas avant 08/2012. ETF : CAC 40 depuis 01/2001, tous actifs ; **pas de nouveauté de produit** pour les actions entre 2004 et 2008.

### 2.6 Salaires 2004-2008 (`salaires.json`)

| Année | smn jeu (interpolé 2005 → 2010) | Repère INSEE | Cert. |
|---|---|---|---|
| 2004 | ≈ 1 865 € | EQTP privé ≈ 1 840 € (rétro-calculé) | C |
| 2005 | 1 900 € | +1,0 % en euros constants en 2005 (A) | B |
| 2008 | ≈ 2 005 € | **2 069 € net (temps complet, 2008, INSEE, A)** ; EQTP 2009 : **2 042 €** | A |
| 2009 | ≈ 2 046 € | 2 042 € ✓ | A |

Évolution du salaire net moyen en euros courants : **+3,3 % en 2008** (INSEE, A). Conclusion : `salaires.json` est **correct à ±3 %** pour 2004-2008 ; aucune modification demandée. `technicien` 1 900 € en 2005 reste cohérent avec le salaire moyen.

---

## 3. Vie complète

### 3.1 Décès d'un parent : règles par époque (4 phrases par époque, ton sobre, sans conseil)

**Cadre commun (A)** : déclaration de succession dans les **6 mois** ; les droits sont payés au dépôt ; l'assurance-vie échappe à la succession civile (art. L. 132-12 du Code des assurances) ; réserve héréditaire en ligne directe : ½ (1 enfant), ⅔ (2), ¾ (3 et plus) ; le conjoint survivant avec enfants a, avant la loi du 03/12/2001 (en vigueur 07/2002), l'usufruit du quart (A, `docs/46`).

| Époque | Les 4 phrases |
|---|---|
| **1977-1983** | 1. Chaque enfant a droit à sa part sur les biens de ses parents : en ligne directe, l'**abattement est de 175 000 F** par enfant (250 000 F au 01/01/1981, 275 000 F au 01/01/1984, A/B) et **au-delà, les droits commencent à 5 %**. 2. Les donations de la main à la main et les donations enregistrées sont **rappelées sans limite de durée** dans le calcul des droits (jusqu'au 31/12/1991, A). 3. Une assurance-vie souscrite avant le 20/11/1991 **n'entre pas dans la succession** et n'est soumise à **aucun droit** (A). 4. À plusieurs héritiers, tout reste en **indivision** : toute décision (vente de la maison) demande l'accord de tous, et chacun peut demander le partage. |
| **1984-1991** | 1. L'abattement en ligne directe passe à **275 000 F** (01/01/1984), puis 300 000 F (01/01/1992) ; le barème est de **5 / 10 / 15 / 20 %** par tranche (hautes tranches B). 2. Le rappel des donations reste **sans limite** jusqu'au 31/12/1991. 3. L'assurance-vie souscrite avant le 20/11/1991 reste **hors succession** quel que soit son montant ; un concubin ou un neveu, eux, paient **60 % ou 55 %** après un abattement de 10 000 F. 4. L'indivision reste de droit commun, sans règle de majorité : l'unanimité est la règle. |
| **1992-2006** | 1. À partir du 01/01/1992, le **rappel fiscal des donations est de 10 ans** (6 ans de 2006 à 2011 : voir ci-dessous). 2. L'abattement en ligne directe passe à 300 000 F (1992), 46 000 € (2002, après la conversion), **50 000 €** (2005-2006), et la **loi du 23/06/2006** modernise les successions (entrée en vigueur le **01/01/2007**). 3. Les primes d'assurance-vie versées **avant 70 ans** : 152 500 € par bénéficiaire hors succession (art. 990 I, 1998) ; **après 70 ans**, abattement global de 30 500 € (art. 757 B, 1991). 4. Le don de **sommes d'argent** par un parent à un enfant est exonéré dans la limite de **20 000 €** (2004-2005, B), tous les 6 ans (B). |
| **2007-2008** | 1. **Loi TEPA du 21/08/2007** : le **conjoint et le partenaire de PACS sont exonérés** de droits de succession ; l'abattement en ligne directe passe à **150 000 €** par enfant et par parent (décès à compter du 22/08/2007). 2. Les donations sont rappelées pendant **6 ans** (2006 → 07/2011, A) ; le don de sommes d'argent monte à **31 865 €** (TEPA, B). 3. Le **neveu et la nièce** gardent un barème de 55 % après un abattement de **7 967 €** (B) ; le concubin reste à 60 % après 1 594 € (B). 4. L'indivision est assouplie par la loi du 23/06/2006 (en vigueur **01/01/2007**) : certains actes d'administration se décident aux **⅔** des droits indivis (B). |

Frais associés (C, ordre de grandeur) : **obsèques** ≈ 5 000 F (1980), ≈ 9 000 à 10 000 F (1990), ≈ **3 000 à 3 500 €** (2005-2008, B) ; **notaire** (émoluments + débours) ≈ 1,5 à 2,5 % de l'actif pour une petite succession (C).

JSON proposé (fichier `vie.json`, clé `deces_parent.droits`) : `{ "de": 1977, "abattement_ligne_directe": 175000, "devise": "F", "bareme_lignedirecte": [5,10,15,20], "rappel_ans": null, "cert": "B" }`, `{ "de": 1981, "abattement": 250000, "cert": "B" }`, `{ "de": 1984, "abattement": 275000, "cert": "A" }`, `{ "de": 1992, "abattement": 300000, "rappel_ans": 10, "cert": "A" }`, `{ "de": 2002, "abattement": 46000, "devise": "€", "cert": "B" }`, `{ "de": 2005, "abattement": 50000, "cert": "B" }`, `{ "de": 2007, "abattement": 150000, "rappel_ans": 6, "cert": "A" }`. Droits ligne directe 2004-2011 : 5 / 10 / 15 / **20 %** sur l'essentiel de la masse, 30 % et 40 % au-delà d'environ 550 000 € et 900 000 €, 45 % au-delà d'environ 1,8 M€ (B).

**Mécanique de jeu vérifiée contre `docs/45` (§2, ligne 18) :** parent âgé de 75 à 85 ans, héritage de 3 à 8 M sous l'abattement : **0 droit** ✓ (en 1984, 275 000 F = ≈ 40 M de Gérard ; en 2007, 150 000 € = ≈ 75 M). L'assurance-vie parent → enfant n'ajoute rien sous l'abattement (règle d'honnêteté de `docs/38`).

**Contenu pédagogique « gérer le patrimoine des parents de leur vivant »** (une phrase par thème, sans conseil) : donner de son vivant, c'est **réduire plus tôt le patrimoine taxable**, mais le rappel fiscal fait que l'abattement se reconstitue seulement après **10 ans** (1992-2005), **6 ans** (2006-07/2011), **10 ans** (07/2011-08/2012), **15 ans** ensuite ; une assurance-vie souscrite avant 70 ans **sort du calcul** des droits jusqu'à 152 500 € par bénéficiaire (1998) ; un **parent seul qui vit chez ses enfants** peut créer de l'indivision sans que personne l'ait vue venir.

### 3.2 Divorce, séparation et PACS (2 phrases chacun)

| Cas | Deux phrases |
|---|---|
| **Couple non marié** (concubins, 1977-2008) | Aucune procédure : chacun reprend ce qui est à son nom (compte, Livret A, PEL, titres) et le **compte joint** est coupé en deux ; les biens achetés ensemble sont en **indivision** et se partagent à l'amiable ou par un notaire. Aucun juge, aucune pension, aucun droit de partage (C pour les détails fiscaux). |
| **Couple marié** | Régime légal de la **communauté réduite aux acquêts** (depuis le **01/02/1966**, A) : ce qui a été acquis pendant le mariage est partagé **par moitié** ; les biens reçus par héritage ou donation restent **propres**. Le **divorce par consentement mutuel** (loi du **11/07/1975**, en vigueur 01/01/1976, A) puis la réforme du **26/05/2004** (en vigueur **01/01/2005**, A : délai de ≈ 9 à ≈ 3 mois pour le consentement mutuel) ; une **prestation compensatoire** peut être due à l'ex-conjoint (loi de 1975 puis 2000) ; une **pension** pour chaque enfant (jeu : 0,10 M par enfant et par mois, `docs/46`). |
| **PACS** (notion) | Créé par la loi n° 99-944 du **15/11/1999**, il lie deux personnes, sans effet sur le nom ni la filiation ; sa **rupture** est possible à tout moment, sur déclaration. Régime de **l'indivision** par défaut jusqu'au **31/12/2006**, puis **séparation de biens** par défaut à partir du **01/01/2007** (loi de 2006, B) ; imposition commune après 3 ans (1999) puis immédiate (2005, B). |

Coût de la procédure (C, honoraires d'avocat) : divorce amiable ≈ 3 000 à 6 000 F (1980) ; 1 500 à 3 000 € (2005-2008) ; contentieux ≥ 3 000 € (C). Pour le jeu, `docs/46` retient −1 M procédure et −2 M installation (mariés), −2 M (non mariés) : **cohérent** avec ces ordres de grandeur ; un divorce contentieux serait à ≥ 2 M procédure (C).

### 3.3 Mariage et union à l'époque (rappel de contexte)

Mariage civil : frais modestes (livret de famille, ≈ 100 F en 1980) ; fête : voir `docs/39` (0,3 / 1,8 M). Aucun effet fiscal particulier en 1977-1983 (quotient familial, 2 parts), à ne pas modéliser.

### 3.4 Prix des événements de `docs/45` : vérification et valeurs proposées

Unité : **M = salaire net mensuel** du profil. Références absolues, par époque, pour éviter qu'un événement soit trop cher ou trop léger.

| Événement (n° docs/45) | Effet actuel | Réalité (ordre de grandeur) | Verdict / valeur proposée | Cert. |
|---|---|---|---|---|
| 1 La voiture rend l'âme | −0,6 à −1,2 M | 1980 : 2 000 à 5 000 F (embrayage, boîte, joints) ; 2005 : 700 à 1 800 € | **conforme** | C |
| 2 Dentiste | −0,2 à −0,6 M | reste à charge d'une prothèse : 900 à 2 800 F (1980) ; 300 à 900 € (2005) | conforme | C |
| 5 Dégât des eaux | −0,3 M | franchise habitation 1980 ≈ 100-300 F, 2005 ≈ 75-150 € ; le reste pris par l'assurance | **−0,1 M** (franchise + remise en état non couverte) | C |
| 6 Accrochage | −0,4 M, puis −0,04 M/mois × 12 | franchise ≈ 500-800 F (1980) / 150-400 € (2005) ; **bonus-malus : +25 % de prime annuelle** (prime ≈ 1 500-2 500 F en 1980, 450-600 € en 2005) ⇒ ≈ 0,008 à 0,015 M/mois | **−0,25 M puis −0,01 M/mois × 24** | B/C |
| 7 Cambriolage | −0,3 à −0,8 M | franchise + objets non déclarés (C) | conforme | C |
| 11 Voyage annulé | −30 % du prix, 0 si assurance annulation (+4 %) | assurance annulation ≈ 3 à 5 % du voyage (B) | conforme | B |
| 12 Pépin à l'étranger | −0,5 à −1,5 M, 0 si assistance | hospitalisation à l'étranger non couverte : 2 000 à 10 000 F (1980) ; assistance par carte bancaire (Visa Premier : **1980 non, ≈ 1990-1995 oui**, C) | **ne pas utiliser avant 1990** (pas d'assistance par carte de crédit avant) | C |
| 13 Chômage partiel | −25 % × 3-6 mois | chômage partiel indemnisé à **≈ 50 %** du salaire brut (1977-83, indemnité horaire dérisoire avant 1984 : C) ; très rare avant 2008 | voir `docs/49` : 1 % / 3 % ; −20 % | A / C |
| 14 Arrêt maladie | −10 % × 3 mois | indemnités journalières **50 % du salaire (jusqu'au 30e jour), 66 % ensuite** (assurance maladie, B, de mémoire) + délai de carence 3 jours | −10 % : correct pour un salarié de grande entreprise ; **1 à 2 mois de −35 %** pour un salarié sans complément (C) | B / C |
| 15 Naissance | +9 % de dépenses | allocations familiales + prime de naissance ; coût d'un enfant ≈ 15-20 % du budget (C) ; `docs/03` : +12 % −3 % | conforme | A |
| 18 Départ d'un parent | frais d'obsèques −0,5 M (partagés) | **≈ 5 000 F (1980)**, 9-10 000 F (1990), **3 000 à 3 500 € (2007)** ; selon le salaire de Gérard (≈ 4 800 F en 1980 = 1,0 M ; 1 900 € en 2005 = 1,7 M) | **−1,0 M total partagé à 2 = −0,5 M** (1977-1990) ; **−1,7 M total partagé à 2 = −0,85 M** (2004-2008) | B/C |
| 18 Héritage d'un parent | +3 à +8 M, 0 droit sous l'abattement | héritage médian d'un parent d'ouvrier/employé : 20 000 à 120 000 € (INSEE patrimoine, A) ; le jeu choisit 3 à 8 M (= 15 000 à 40 000 F en 1980) : faible mais prudent | **à relever à 5 à 15 M** si le game designer veut un héritage qui compte (hypothèse) | B |
| 19 Séparation | −2 M | déménagement + dépôt de garantie + ameublement ≈ 2 à 3 mois de salaire | conforme | C |

Autres prix datés (pour cartes et projets de 1977-1983 et 2004-2008, sans engagement) : voir `docs/18` pour la méthode ; **tous les prix de détail 1977-1983 sont C** (introuvables en ligne).

---

## 4. Simplifications recommandées et pièges (sans trahir la réalité)

| Sujet | Simplification | Piège à éviter |
|---|---|---|
| Monory | « remboursement » de 25 % ou notion seule | ne pas écrire « rendement garanti » ; rappeler l'obligation de garder 5 ans |
| LEP | notion pour Gérard (revenus trop élevés) | ne pas laisser Gérard l'ouvrir « pour le taux » |
| CODEVI | clone du Livret A, plafond 10 000 F | ne pas écrire que le Codevi « rapporte plus » que le Livret A (rien d'établi) |
| Nationalisations | une phrase, sans leçon | écrire « les actionnaires ont perdu » : faux, indemnisés en obligations |
| IGF, emprunt obligatoire | notions | ne pas faire payer Gérard |
| PEL 1977-1983 | présenter le prêt, pas le rendement | dire qu'un PEL « bat le Livret A » avant 08/1983 |
| 2004-2008 : PS | 11 % partout (2005-2008) | écrire « 12,1 % » avant 2009 |
| 2004-2008 : LDD | renommer le Codevi au 01/01/2007 | écrire « LDD » avant 2007, ou « Codevi » après |
| 2004-2008 : Livret A | distribué par Caisse d'épargne, La Poste, Crédit Mutuel seulement | « livret A de n'importe quelle banque » avant 01/2009 (loi LME) |
| Vie | héritage sous l'abattement : 0 droit | faire payer des droits à un enfant avec un petit héritage ; **concubin 60 %** doit rester la règle pour illustrer |
| Prix | ordres de grandeur C affichés comme tels | présenter un prix de 1980 comme « le prix exact » |

---

## 5. Points d'incertitude (à fiabiliser si le client le demande)

| Sujet | Ce qui manque | Source probable |
|---|---|---|
| Taux AFER 1979-1983 | valeurs interpolées (C) | PDF AFER « tableau comparatif FG » (illisible en ligne) |
| LEP : plafonds et seuil d'impôt de 1982-1983 | sources contradictoires (5 000 / 10 000 / 20 000 / 30 000 F) | JO 1982-1984, décret d'application de la loi du 27/04/1982 |
| Codevi : plafond 15 000 F (date), taux de 1983 | non établi | JO, questions parlementaires de 1984-1991 |
| Monory : prorogation 1982, plafond 6 000 F | une source (Journal de l'année 1982) | Légifrance (loi de finances rectificative de 1981 / 1982) |
| Emprunt d'État 12/1983 | taux et durée non lus (Légifrance 403) | décret n° 83-1026 du 02/12/1983 |
| Taux de l'emprunt obligatoire de 1983 | ≈ 11 % (C) | loi de finances rectificative du 29/04/1983 |
| Abattement sur dividendes 1977-1983, taux des plus-values 1978-1983, seuil de cession | non retrouvés | BOI archivés, CGI art. 92 B, 150-0 A |
| Seuil de cession 2008 (25 000 € en 2008 ou 2009 ?) | IPP et BOFiP divergent | CGI art. 150-0 A historique |
| AV : date exacte de l'abattement 4 600 € / PL 7,5 % (01/01/2006, B) | non trouvé dans les sources en ligne | loi de finances pour 2005 / 2006 |
| Courtage 2004-2008 | grilles non retrouvées | archives web, Le Revenu, Mieux Vivre Votre Argent |
| Prix de détail 1977-1983 | introuvables en ligne | L'Argus, Quid 1980, catalogues |

---

## 6. Sources

Sources consultées (web, 2026-12-10). Aucun document de `docs/sources/` n'était disponible.

- Universalis : [2-30 septembre 1981](https://www.universalis.fr/evenement/2-30-septembre-1981-mesures-economiques-et-financieres/) (emprunt 16,75 %, change, fin de l'anonymat de l'or) ; [2-18 février 1982](https://www.universalis.fr/evenement/2-18-fevrier-1982-entree-en-vigueur-des-nationalisations/) ; [9-30 septembre 1981, projet de loi sur les nationalisations](https://www.universalis.fr/evenement/9-30-septembre-1981-projet-de-loi-sur-les-nationalisations/).
- Larousse, Journal de l'année : [1982, bourse](https://www.larousse.fr/archives/journaux_annee/1982/56/bourse) (Monory prorogée, avoir fiscal, émissions) ; [1979, bourse](https://www.larousse.fr/archives/journaux_annee/1979/64/bourse) (Monory, plafond) ; [1984, économie](https://www.larousse.fr/archives/journaux_annee/1984/49/economie).
- MoneyVox : [taux du Livret A (JO 2003-2009)](https://www.moneyvox.fr/livret-a/taux-interet.php) ; [plafonds du Livret A](https://www.moneyvox.fr/livret-a/plafond.php) ; [historique du LEP](https://moneyvox.fr/livret/epargne-populaire.php) ; [Codevi/LDD](https://www.moneyvox.fr/livret/developpement-durable.php) ; [prélèvements sociaux](https://www.moneyvox.fr/placement/prelevements-sociaux.php).
- La Finance pour tous : [historique des taux PEL et CEL](https://www.lafinancepourtous.com/pratique/credit/credit-immobilier/le-pret-du-pel-et-du-cel/historique-des-taux-de-rendement-et-de-pret-des-pel-et-des-cel/) ; Docteur-Factures : [PEL 1969-1983](https://www.docteur-factures.fr/historique-taux-pel-1983/).
- Banque de France : [la percée historique du LEP](https://www.banque-france.fr/fr/publications-et-statistiques/publications/la-percee-historique-du-livret-depargne-populaire).
- Légifrance : décret n° 83-1026 du 02/12/1983 (emprunt d'État, accès refusé : existence seule) ; Sénat : rapport sur le budget 1982 (emprunts à 13,80 %), documents 1982 sur le LEP.
- INSEE : [note de conjoncture 1983](https://www.insee.fr/fr/statistiques/fichier/1408115/ca_8304.pdf) (emprunt obligatoire) ; salaires 2008-2009 ([Les salaires dans les entreprises en 2008](https://www.insee.fr/fr/statistiques/1287290), [2009](https://www.insee.fr/fr/statistiques/1287431)) ; [IPP, SMIC](https://www.ipp.eu/baremes-ipp/marche-du-travail/marche_travail.salaire_minimum.smic/table) ; [IPP, plus-values](https://baremes.ipp.eu/parameters/impot-sur-le-revenu/impot_revenu.calcul_impot_revenu.pv/table).
- Assemblée nationale (questions écrites) : abattements de succession (1973-1992), Livret A (2006), seuil de cession (2003, 2009), dividendes (2005-2006).
- ToutSurMesFinances : [AFER, historique depuis 1977](https://www.toutsurmesfinances.com/placements/assurance-vie-afer-historique-du-taux-de-rendement-net-du-fonds-garanti-depuis-1977.html) (9,78 % et 10,55 %).
- FranceTransactions : [rendement des fonds euros 2007](https://www.francetransactions.com/assurance-vie/rendement-2007.html) ; MoneyVox : AFER 2008 (4,36 %).
- Vie publique : [loi du 23/06/2006](https://www.vie-publique.fr/dossierlegislatif/JORFDOLE000017758495), [loi du 26/05/2004](https://www.vie-publique.fr/dossierlegislatif/JORFDOLE000017759477).
- Ma base de connaissances : `docs/connaissances/banquier.md`, `docs/01_enveloppes_france.md` (§1.1, §3.3, §4.1-4.4, §7.3), `docs/46`, `docs/49`, `docs/54`.
