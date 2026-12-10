# 58. Game design, vague 2 : chapitres 1977-1983 et 2004-2008, vie complète, rythme, docs/55 §8

> Game designer, 2026-12-10. Commande : `docs/lots/lot_13.md` §2 (ligne docs/58). Format : contrat de chapitre v2 (`lot_11.md` §4 + `lot_12.md` §4.1), exemple normatif `data/chapitres/1989/` ; modèle de rédaction : docs/51.
> Décisions appliquées : carrière sans aucun choix (07/12) ; humeur « basique » (08/12) ; actions individuelles = une famille, l'or tôt dans chaque partie, une pop-up par produit quel que soit le départ (09/12) ; un rival n'utilise que des produits accessibles au joueur ; pas de leçon sur les privatisations ni les nationalisations ; mariage 70 %, jumeaux 1/6, divorce et décès d'un parent admis (18/11) ; feu vert pour enchaîner (09/12).
> **Valeurs d'époque** (taux, plafonds, salaires, prix, cours, abattements, dates de lois) : **non écrites ici**. Elles viennent de docs/56 (banquier) et docs/57 (boursier) ; le texte les cite ainsi : ‹docs/56 : objet›. Les **montants de jeu** (cartes, projets, événements) sont en **M** = mois de salaire du profil à la date (convention de docs/45), certitude C ; le développeur les convertit en francs avec le M de `salaires.json` (révisé par docs/56) au mois préféré du créneau, arrondi à 100 F (50 F sous 1 000 F). Si docs/56 donne un prix d'époque pour un objet, il prime.
> Écriture : vouvoiement ; titres de carte ≤ 5 mots, textes ≤ 30 mots, passages ≤ 15 mots, banquier ≤ 60 mots, « pourquoi » ≤ 15 mots ; montants par `{prix_a}` / `{prix_b}` ; aucun prénom en dur ; aucun verbe accordé avec `{prenoms}` ; jamais « achetez / vendez / c'est le moment / auriez dû » ; rien d'annoncé avant sa date (A5). Dates historiques : A sauf mention ; à recouper par docs/56-57.

---

## 0. En bref

| | 1977-1983 « Les années inflation » | 2004-2008 « Le crédit roi » |
|---|---|---|
| Départ | Gérard, 19 ans, technicien débutant, en couple non marié avec {conjoint} (Q-J1 : **défaut confirmé**) | Christine, 49 ans, mariée ; aînée partie, cadet étudiant (un seul profil) |
| Continuité | — (premier chapitre) ; arrive en 1984 tel que le chapitre 1984 l'attend (§3) | Gérard 46-50 ans, enfant(s) de 1985 aux études ; Christine venue de 1999 |
| Marché à pause | **vitrine de l'or 1980** (fièvre puis chute) ; **mai 1981** (pause sobre, krach du chapitre) ; « un an après » 05/1982 | **vitrine d'octobre 2008** ; aucun « un an après » (fin de plage) : épilogue au bilan (Q-J2 : **défaut confirmé**, 4 garde-fous) |
| Nouveautés | or vedette, **LEP 1982**, **CODEVI 1983**, Monory (notion), service militaire (événement subi) | PERP (notion), LDD 2007 (nom daté du CODEVI), TEPA 2007, garantie des dépôts 2008, crédit renouvelable (carte) |
| Jean-Mi | saison 0 : **tout en or en 01/1980**, revendu dans la baisse → « j'attends le bon tuyau » (raccord parfait avec 1984) | saison 5 : **tout sur l'action de sa banque (Natixis, série cachée)** en 12/2006 |
| Cartes | 16 écrites, 12 créneaux, 10 à 13 jouées | 14 écrites, 10 créneaux, 7 à 10 jouées |
| Projets | P1 (Maroc en 2 CV, États-Unis, R4 neuve) ; P2 dont **P2C = apport d'un studio** (`toit`) | P1 (croisière, New York, voiture à bas prix) ; P2 dont P2B coup de pouce à l'enfant, **P2C = apport de la maison au bord de la mer** (`toit`) |
| Pauses | 29 à 34 (84 mois) | Christine 22-27 ; Gérard 18-23 (cause : pas d'« un an après ») |

| Proposition | Plaisir | Pédagogie | Coût |
|---|---|---|---|
| Chapitre 1977 (données) | fort (7 ans, une époque très typée, humour d'époque) | **fort** (inflation, taux réels, or, élections et Bourse) | moyen (≈ 8 dev-j, prévu) |
| Vitrine de l'or 1980 + Jean-Mi « tout en or » | fort (récit lisible, chute spectaculaire) | fort (un refuge n'est pas sans risque, l'or ne verse rien) | faible à moyen (demandes M1, M2) |
| Service militaire (revenu subi, 75 %) | fort (surprise, humour « la quille ! ») | moyen (baisse de revenu prévisible) | faible (type `revenu` + `periode`) |
| Chapitre 2004 (données) | moyen à fort (2008, objets d'époque) | **fort** (crédit, krach, transmission) | moyen (≈ 7,5 dev-j, prévu) |
| Fin au creux de 2008 avec épilogue | moyen (fin forte, mais sombre) | fort si garde-fous (personne ne sait) | faible (demande M5) |
| Décès d'un parent en 2 temps (survivant, puis succession) | fort en sens | **fort** (conjoint survivant, délais, indivision, « et chez vous ? ») | moyen (M8) |
| Séparation sobre, sans lien d'humeur dans la probabilité | faible en plaisir, fort en sens | fort (mariage / concubinage, au nom de qui) | moyen à fort (M8 : partage, filtre de cartes) |
| Naissance, héritage, oncle Raymond en fenêtre | fort (rejouabilité) | neutre (mêmes leçons) | faible à moyen (M7) |

---

## 1. Règles communes

| Règle | Contenu |
|---|---|
| Ids 1977 | cartes `E00-E15`, créneaux `ET1-ET12`, présentations et messages `EB…`, passages `EP01-`, réactives `ER01-`, kiosque `EK01-`, projets `P1`, `P2` |
| Ids 2004 | cartes `U00-U13`, créneaux `UT1-UT10`, `UB…`, `UP01-`, `UR01-`, `UK01-`, `P1`, `P2` |
| Humeur | bloc `humeur` de 1989 recopié (−3..+3, usure du positif en janvier) ; `c00` = E00 / U00, `max` 2. Rien d'autre. |
| Textes communs | `textes`, `boutons`, `penalites`, `_ordre_vente` des projets ; `versements`, `frais_pedagogie`, `references` de la banque : recopiés de 1999 (2004) et de 1989 (1977, en francs). |
| Escargots | bloc `escargots` de `foyer.json` (une carte de placement qui perd toujours ; non recopiée chez les témoins). |
| R-MIROIR | tous les événements de vie et de revenu sont recopiés chez les témoins (≤ 0,25 point, J6). |
| Titres | mêmes id, ordre, conditions (`titres.gd`) ; seuls noms, « pourquoi » et paramètres changent. |
| Accroche | `titre.accroche` de **tous** les chapitres : « Ma rue, de 1977 à aujourd'hui » (au lieu de 1978). |

---

## 2. Chapitre 1977-1983 « Les années inflation »

### 2.1 `chapitre.json`

| Champ | Valeur | Cert. |
|---|---|---|
| `config` | `periode` P1, `profil` technicien (âge 20 en 01/1978 : 19 ans au départ, déjà dans `salaires.json`), `debut` 1977-01, `fin` 1983-12, `banquier` true, `naissances_aleatoires` false. **Ni bloc `naissance` ni bloc `mariage`** (§3) | C |
| `graine_test` | 11 | — |
| `depart_F` | `cc` ≈ 1,5 M (comme 1984), `livret` 0 (R-DÉPART : à égalité avec Tata) ; M de 01/1977 ‹docs/56 : salaire technicien 1977› | C |
| `vitesse_depart` | 1 | — |
| `moments` | 1978-03, 1980-01, 1980-03, 1981-05, 1982-05, 1982-07, 1983-03, 1983-12 | — |
| `cadence.budgets` | 1989 × 84/60 : `classiques` 21, `cartes` 14, `projets` 6, `gazette` 1 (à remesurer) | C |
| `banquier.nom` | M. LEFRANC (jeune conseiller : même portrait) | — |
| `journal` | LA GAZETTE, `prix` ‹docs/56 : prix d'un quotidien 1977›, `prix_dates` si docs/56 donne une hausse | B |
| `titre` | accroche §1 ; sous-titre « Les années inflation · janvier 1977 – décembre 1983 » | — |
| `continuite`, `passage` | aucun (premier chapitre) | — |

`index.json` (socle) : nom « Les années inflation ».

### 2.2 `intro.json`

| Bloc | Texte |
|---|---|
| titre / sous-titre / bouton | `{DATE}` / « Votre vie d'épargnant commence » / COMMENCER |
| QUI VOUS ÊTES | « Vous êtes {prenom}, 19 ans, jeune technicien. Vous venez d'emménager avec {conjoint}, sans être mariés. Vous gagnez {salaire} par mois et démarrez avec {depart} sur votre compte. » |
| CE QUI VOUS ATTEND | « Sept ans de vie, de 1977 à 1983 : un premier chez-vous, des prix qui montent vite, peut-être l'armée. M. Lefranc vous présentera ses placements. L'or et la Bourse auront leurs fièvres. » |
| VOTRE OBJECTIF | texte de 1994 (docs/48 §1) |
| COMMENT JOUER | identique à 1984 |

### 2.3 `catalogue.json` (produits nés dans le chapitre)

| id | type | naissance | Contenu | Cert. |
|---|---|---|---|---|
| `lep` | livret paramétré (demande M6) | ‹docs/56 : création du LEP, 1982› | taux, plafond, condition de revenu ‹docs/56› ; fiche : « Un livret sans impôt réservé aux revenus modestes, mieux rémunéré que le Livret A, avec un plafond plus bas. » | A/B |
| `codevi` | livret paramétré (M6) | ‹docs/56 : CODEVI, 1983› | taux, plafond ‹docs/56› ; `nom` daté [[1983-10, « CODEVI »], [2007-01, « Livret de développement durable »]], `court` [« CODEVI », « LDD »] ; fiche : « Un second livret sans impôt, disponible à tout moment ; l'argent sert à financer l'industrie. » | A/B |
| `sicav_monetaire` | (monde) | ‹docs/56 : naissance› | si née après 01/1977 : présentée à sa naissance par la file, sans pause | — |

Repli si M6 est refusée : LEP et CODEVI deviennent des **messages** (notion), sans produit.

### 2.4 `marche.json`

Segment 1977-01 → 1983-12, graine 19770101 ; ancrages mensuels de l'indice, raccord au 12/1983 sans saut (C3) ‹docs/57› ; série `actions` ancrée en **12/1976** et **qui retombe sur son ancrage de 1993-12** (§7) ‹docs/57› ; série `or` mensuelle 1977-1983 ‹docs/57› ; `evenements` du §2.7 ; `contexte` vide. Aucun cours de 1984 et après ne bouge (au bit).

### 2.5 `banque.json`

**Présentations** : la file d'accueil du monde fait tout (livret, pel, or, emprunt, av, sicav, actions, scpi ; sicav_monetaire sans pause si elle naît plus tard). Le chapitre ne déclare que les textes qui priment sur ceux du monde :

| id | produit | quand | mode | titre | texte (≤ 60 mots) | Cert. |
|---|---|---|---|---|---|---|
| EB1 | or | (file) | jouable | L'OR | « Les Français aiment l'or : pièces de vingt francs, les napoléons, et lingots, achetés au guichet. L'or ne verse ni intérêt ni dividende : il ne gagne que si son prix monte, et il peut baisser longtemps. Comptez une prime à l'achat et une taxe sur le prix de vente. » | B (pratiques), ‹docs/56 : anonymat, taxe› |
| EB2 | lep | mois qui suit la naissance | jouable si ‹docs/56 : Gérard y a droit› | LIVRET D'ÉPARGNE POPULAIRE | « Nouveau : le Livret d'épargne populaire, réservé aux revenus modestes. Sans impôt, il rapporte plus que le Livret A et vise à protéger votre épargne de la hausse des prix. Son plafond est plus bas. » | A/B |
| EB2 bis | lep | idem | message (si pas de droit) | LE LEP | « Un nouveau livret, le LEP, est réservé aux revenus modestes. Avec votre salaire, vous n'y avez pas droit : le Livret A reste votre livret sans impôt. » | A/B |
| EB3 | codevi | mois qui suit la naissance | message (sans pause) | LE CODEVI | « Nouveau : le CODEVI, un second livret sans impôt, disponible à tout moment, avec son propre plafond. L'argent déposé finance l'industrie française. » | A/B |

- EB1 `bouton` ACHETER, `compare` [livret], `risque` true ; `plus` : « L'or protège parfois de la hausse des prix, parfois non : son cours dépend de la peur et du dollar. Simplifié : le jeu suit le cours de fin de mois de l'once. »
- `ordre_carnet` : livret, lep, codevi, pel, emprunt, av, sicav, sicav_monetaire, actions, scpi, or.
- `heritage` : **aucun** (D6). `accueil.sauf` : aucun.

**Messages datés** (banque, sans pause ; valeurs ‹docs/56›) :

| d | titre | texte | Cert. |
|---|---|---|---|
| ‹docs/56› | Le Livret A change de taux | gabarits existants (hausses et baisses de 1977-1983) | A |
| 1978-07 | La loi Monory | « Une nouvelle loi permet de déduire de votre revenu imposable, dans une limite annuelle, les achats nets d'actions françaises. Le jeu ne simule pas l'impôt sur le revenu : un avantage fiscal ne change pas le risque d'un placement. » | A (loi du 13/07/1978) |
| 1980-01 | Les prix flambent | « En un an, les prix ont monté de {inflation} % : sur votre compte courant, votre argent perd autant. Votre Livret A rapporte {taux_livret} % : un taux qui ne suffit pas toujours à suivre les prix. » (gabarits : demande M12) | A |
| 1981-10 | Des taux records | « L'État emprunte maintenant à {taux_emprunt} % sur dix ans, un niveau jamais vu. Mais les prix montent aussi de {inflation} % par an : ce que l'on gagne vraiment, c'est l'écart entre les deux. » | A |
| 1982-02 | Les nationalisations | « Plusieurs grands groupes et banques passent à l'État. Leurs actionnaires sont indemnisés ‹docs/56 : forme de l'indemnisation, une phrase›. Vos placements ne changent pas. » (sans leçon) | A |
| 1983-03 | Le contrôle des changes | « Pour voyager hors de France, vos devises sont désormais limitées ‹docs/56 : montant›. Vos placements en France ne changent pas. » | A |

IGF 1982 : rien côté banque (pas pour ce profil) ; une bulle de Tonton Matelas (§2.8).

### 2.6 `foyer.json` : cartes (prix en M, C)

`nature` : a = `depense`, b = `epargne` sauf mention ; humeur a / b entre parenthèses.

| id | Titre | Texte (≤ 30 mots) | a : libellé, prix (hum.), réplique | b : libellé, prix (hum.), réplique | pourquoi (≤ 15 mots) |
|---|---|---|---|---|---|
| E00 | {Proche} fait la tête | {Proche} ne vous parle plus depuis trois jours. Un week-end à Honfleur, juste tous les deux ? | Partir à Honfleur, 0,4 M (zero), « Les petits ports… merci. » | Faire profil bas, 0 (0), « Je ne boude pas. Je réfléchis. » | comme C00 |
| E01 | Les vacances 79 | {Proche} veut le Club Med, comme dans « Les Bronzés ». Votre cousin prête sa caravane pour l'Ardèche. | Club Med, 1,3 M (+1), « On se croirait au cinéma ! » | L'Ardèche, 0,3 M (−1), « La caravane sent le renfermé… » | comme C01 |
| E02 | La chaîne hi-fi | Ampli, platine, deux enceintes : la chaîne de vos rêves coûte {prix_a}. Ou le vieil électrophone de vos parents ? | L'acheter, 1,0 M (+1), « Enfin le vrai son ! » | L'électrophone, 0 (−1), « Il grésille, ton électrophone. » | Très écouté, un achat plaisir coûte peu par heure ; oublié, beaucoup. |
| E03 | Les premiers meubles | Votre premier logement à deux est presque vide. Des meubles neufs en magasin : {prix_a}. Ou chiner chez Emmaüs et dans les greniers ? | Le neuf, 1,2 M (+1), « Tout est neuf, tout est beau ! » | Chiner, 0,2 M (0), « Ce buffet a du caractère. » | L'occasion meuble aussi bien ; la différence reste dans l'épargne. |
| E04 | La télé couleur | Le Tour de France passe en couleur chez les voisins. Un téléviseur couleur : {prix_a}. Ou le noir et blanc offert par vos parents ? | La couleur, 1,5 M (+1), « Le maillot jaune est jaune ! » | Le noir et blanc, 0 (−1), « Tout est gris… » | Les prix de l'électronique baissent vite : attendre coûte souvent moins. |
| E05 | Les chinchillas | Un démarcheur propose un élevage de chinchillas à la maison : « petits rachetés, {promesse} par an garantis ». Mise de départ : {prix_a}. *(placement ; `gabarits.promesse` « 40 % »)* | Se lancer, 1,2 M, `neutre` (+1), « Ils sont si doux ! » | Refuser, 0, `neutre` (−1), « Tu rates une affaire. » | Un rachat « garanti » ne vaut que ce que vaut celui qui le promet. |
| E06 | Le permis | {Proche} veut passer son permis : vingt leçons d'auto-école, {prix_a}. Ou le code d'abord, et la conduite l'an prochain ? | Les leçons, 0,6 M (+1), « Attention, j'arrive ! » | Le code d'abord, 0,1 M (−1), « Encore le bus… » | Une dépense utile se prépare : prévue, elle ne déséquilibre rien. |
| E07 | La chasse au gaspi | Le fioul flambe. Double vitrage et isolation : {prix_a}, et la facture de chauffage baisse chaque hiver. Ou des boudins de porte ? | Isoler, 1,5 M, `neutre` (+1), `salaire` {pct 1, des 1980-10}, « Enfin au chaud ! » | Les boudins, 0,05 M, `neutre` (−1), « On gèle, avec tes boudins. » | Une dépense qui fait économiser se juge comme un placement. |
| E08 | Le Mundial | La France joue la Coupe du monde en Espagne. Un car de supporters pour suivre les Bleus cet été : {prix_a}. Ou les matchs chez les voisins ? | Le car, 0,8 M (+1), « Allez les Bleus ! » | Les voisins, 0 (0), « Chez eux, la bière est fraîche. » | Un grand événement pousse à l'achat : l'envie passe, la facture reste. |
| E09 | Le baladeur | Tout le monde court avec un baladeur à cassettes sur les oreilles. Le vôtre : {prix_a}. Ou le transistor de la cuisine ? | Le baladeur, 0,3 M (+1), « Je n'entends plus rien, c'est génial ! » | Le transistor, 0 (0), « Il marche très bien. » | Les petites dépenses de mode s'additionnent vite sur une année. |
| E10 | La vieille moto | Votre vieille moto prend la poussière au garage. Un voisin en offre {prix_a}. On la vend ? *(type revenu)* | La vendre, 0,4 M, `epargne`, sens `revenu` (+1), « Enfin de la place au garage ! » | La garder, 0, `neutre` (−1), « Elle redémarrera, un jour… » | Un objet qui dort perd de sa valeur ; vendu, il devient épargne. |
| E11 | Le congélateur | Un grand congélateur : {prix_a}. Acheter en gros coûte moins cher, encore faut-il le remplir. Ou le petit freezer du frigo ? | L'acheter, 0,8 M (+1), « Des réserves pour l'hiver ! » | Le freezer, 0 (0), « On fera les courses plus souvent. » | Un achat « qui fait économiser » ne rapporte que s'il sert vraiment. |
| E12 | Le témoin | Votre meilleur ami se marie et vous êtes son témoin. Une tenue neuve et le cadeau : {prix_a}. Ou une tenue louée et un cadeau simple ? | Le neuf, 0,6 M (+1), « Quelle allure, à la mairie ! » | La location, 0,15 M (0), « Personne n'a vu la différence. » | Les fêtes des autres sont un vrai poste du budget. |
| E13 | L'Interrail | Un mois de train à travers l'Europe avec le pass Interrail : {prix_a} pour deux. Ou le camping à la plage, comme chaque année ? | L'Europe, 0,9 M (+1), « Venise, Vienne, Amsterdam ! » | La plage, 0,3 M (−1), « Encore la même plage… » | Un même été coûte du simple au triple : le budget fixe le choix. |
| E14 | Les vacances 83 | Le franc est dévalué et les devises des touristes sont limitées. L'Espagne avec un budget serré, ou la Bretagne ? | L'Espagne, 0,9 M (+1), « Olé, même à petit budget ! » | La Bretagne, 0,4 M (0), « Sous la pluie, c'est beau aussi. » | Quand la monnaie baisse, l'étranger coûte plus cher. |
| E15 | L'anniversaire | Cinq ans ensemble ! Un grand restaurant pour fêter ça : {prix_a}. Ou un pique-nique au bord de l'eau ? | Le restaurant, 0,3 M (+1), « Un dîner inoubliable. » | Le pique-nique, 0 (0), « Le pique-nique, c'est nous. » | Un budget « plaisir » prévu évite de regretter la fête. |

Repères d'époque (B sauf mention) : « Les Bronzés » (11/1978, A), télévision couleur en diffusion large fin des années 1970, Walkman en France vers 1980, « chasse au gaspi » (1979-1980), Coupe du monde en Espagne (06-07/1982, A), contrôle des changes des touristes (03/1983, A), élevages de chinchillas vendus par démarchage (années 1970).
E07 : l'effet `salaire` (champ existant, recopié chez les témoins) représente l'économie de chauffage, R-MIROIR neutre ; si le champ n'existe plus, E07 sans effet de salaire (la phrase « pourquoi » suffit).

`escargots` : `carte` E05, `choix` a, `delai` 12, `rendu_F` = 10 % de la mise (C), titre « Des nouvelles des chinchillas », texte « Le démarcheur a disparu et personne ne rachète les petits. Les cages repartent pour {rendu} sur {prete}. Un rachat « garanti » n'engage que celui qui le promet. »

**Créneaux** (aucun le mois d'une pause datée ni le mois d'avant ; la file d'accueil occupe les mois impairs 1 à 15) :

| id | fenêtre | préféré | candidates | particularité |
|---|---|---|---|---|
| ET1 | 1978-05 → 1978-08 | 1978-07 | E13, E03 | |
| ET2 | 1978-10 → 1979-01 | 1978-12 | E04, E02 | |
| ET3 | 1979-03 → 1979-04 | 1979-04 | E01, E13 | `sauf_echeance_projet` 1979-06 |
| ET4 | 1979-10 → 1979-12 | 1979-11 | E07 | `fixe` |
| ET5 | 1980-06 → 1980-08 | 1980-07 | E05 | `fixe` (nouvelles en 07/1981) |
| ET6 | 1980-12 → 1981-03 | 1981-01 | E09, E11 | |
| ET7 | 1981-08 → 1981-11 | 1981-09 | E12, E06 | |
| ET8 | 1981-12 → 1982-01 | 1982-01 | E10, E11 | |
| ET9 | 1982-03 → 1982-03 | 1982-03 | E08 | `fixe` |
| ET10 | 1982-09 → 1983-01 | 1982-11 | E15, E02 | `sauf_echeance_projet` 1982-09 |
| ET11 | 1983-04 → 1983-06 | 1983-05 | E14 | `fixe` |
| ET12 | 1983-07 → 1983-10 | 1983-08 | E11, E15 | |

Ordre de retrait si les pauses dépassent 34 ou les cartes 13 : ET6, puis ET10.

### 2.7 `projets.json` (montants en M, C)

| Projet | Fenêtre / préféré | Option | Nom | court | montant | échéance | icône | sous | réplique |
|---|---|---|---|---|---|---|---|---|---|
| P1 « Le projet du foyer » | 1977-04 → 07 / 06 | P1A | Le Maroc en 2 CV | le Maroc | 1,5 M | 1979-06 | grece | Trois semaines de route, tente comprise | « Le désert, à deux ! » |
| | | P1B | Les États-Unis | les États-Unis | 3 M | 1979-06 | grece | Un vol à bas prix, trois semaines en car | « New York, enfin ! » |
| | | P1C | Une Renault 4 neuve | la R4 | 4,5 M | 1979-06 | voiture | Apport comptant ; la mobylette est vendue | « Une voiture à nous ! » |
| P2 « Le projet suivant » | 1980-09 → 11 / 10 | P2A | La Grèce en voilier | la Grèce | 2 M | 1981-07 | club_med | Deux semaines d'îles en îles | « Les îles, à la voile ! » |
| | | P2B | La caravane | la caravane | 4 M | 1982-09 | break | D'occasion, pour toutes les vacances à venir | « Notre maison sur roues ! » |
| | | P2C | Un studio à nous : l'apport | l'apport du studio | 8 M | 1983-12 | maison | Apport comptant ; un PEL de 4 ans y aide | « Nos clés, enfin ! » |

- P2C : `objectif` « toit », `reportable` false, `dans_patrimoine` true, `ligne_patrimoine` « Apport du studio », `detail` : « Un PEL ouvert quatre ans plus tôt verse une prime d'État et ouvre droit à un prêt au taux fixé dès l'ouverture : précieux quand les taux de crédit sont très hauts. » (A).
- Repère `toit` : à 24 % d'épargne pendant 84 mois (≈ 20 M), 8 M en 12/1983 est atteignable sans P1C et sans laisser l'apport en actions en 1981-1983 ; avec P1C et P2B, difficile : dilemme voulu.
- Continuité : en 1984, la ligne « Apport du studio » reste un actif ; le P2C de 1984 (apport d'un T3) devient « un logement plus grand ». Cohérent.
- Réactives ER02 `par_projet` : P1A « Le Maroc en 2 CV ? Vous êtes fous ! » ; P1B « L'Amérique ! Rapportez-moi un jean. » ; P1C « Une R4 neuve ! Toute la rue en parle. » ; P2A « La Grèce ! Rapportez-moi de l'ouzo. » ; P2B « Une caravane ! Vous partez quand ? »

### 2.8 `vitrine.json`, `krach.json` (décision : l'or ET mai 1981)

Arbitrage de la vitrine (lot_13 §1.2) : **la vitrine avec courbe est l'or (1980)** : sans politique, liée à la vedette du chapitre, elle enseigne qu'un refuge peut chuter et ne rapporte rien. **Mai 1981 est l'étape à pause qui porte le krach du chapitre** (instantané, titres, « un an après ») : texte factuel et sobre, **sans leçon sur les nationalisations** ; sa leçon rappelle que la Bourse avait bondi après l'élection de 1978 (les deux sens, aucun parti pris). Valeurs ‹docs/57›, signes vérifiés par le test.

| mois | pause | gravité | titre | texte | courbe / leçon |
|---|---|---|---|---|---|
| 1978-03 | non (« + ») | hausse | La Bourse s'envole | Après les élections législatives, la Bourse de Paris gagne {variation} % en mars. | — |
| 1980-01 | non | — | La fièvre de l'or | Révolution en Iran, prix qui flambent : tout le monde achète de l'or. Son cours a bondi de {variation} % en janvier. *(série `or`, M1)* | — |
| 1980-03 | **oui (vitrine)** | baisse | L'or dégringole | La fièvre retombe : fin mars, l'once vaut {variation} % de moins qu'en janvier. Ceux qui ont acheté au plus haut ont perdu gros. *(série `or`, M1 ; mois exact ‹docs/57›)* | courbe 1979-12, 1980-01, 1980-03 ‹docs/57› ; mention « Fins de mois seulement : entre deux, le cours a fait des allers-retours. » ; leçon : « Un refuge n'est pas sans risque : l'or ne verse rien et peut baisser des années. » |
| 1981-05 | **oui** (« - », sobre) | baisse | Une élection, une secousse | Après l'élection présidentielle, la Bourse de Paris recule de {variation} % en mai. Les cotations de plusieurs valeurs ont été suspendues. *(suspension : ‹docs/57›)* | leçon : « Une élection peut secouer la Bourse dans un sens comme dans l'autre : en 1978, elle avait bondi. » |
| 1982-06 | non | baisse ou hausse ‹docs/57› | Le franc dévalué | Le franc est dévalué, prix et salaires sont bloqués. La Bourse de Paris varie de {variation} % en juin. | — |

`krach.json` : `mois_krach` **1981-05**, `mois_un_an_apres` **1982-05**, `jours` [], titre « MAI 1981, UN AN APRÈS », `garde_fou` « Un seul exemple, pas une règle. », `mention` « Exemple : vous n'aviez ni actions ni SICAV en mai 1981. », `exemple` comme 1984, `renfort_part` 0,5. Texte selon le signe ‹docs/57› (le test vérifie celui retenu) :
- si 05/1982 > 05/1981 : « Un an après, la Bourse est repassée au-dessus de son niveau de mai 1981. Personne ne le savait d'avance : un an, c'est court pour des actions. »
- sinon : « Un an après, la Bourse est encore plus bas qu'en mai 1981. Personne ne sait d'avance quand une baisse s'arrête : un an, c'est court pour des actions. »

Coup dur de la tempête (§5) : 1 à 3 mois après `mois_krach` (1981-06 → 08).

### 2.9 `rue.json`, `temoins.json` : Jean-Mi, saison 0 (8 passages, 5 ★)

Récit : copain de lycée, il garde tout sur son compte « parce que les prix montent trop vite » ; la fièvre de l'or le fait tout acheter en napoléons en janvier 1980, comptant ; il revend dans la baisse ; il jure d'attendre « le bon tuyau » : c'est **exactement** sa règle de 1984. Produit accessible au joueur (or présenté avant le mois 9).

`temoins.json > jeanmi` : `regle` « Garde tout sur son compte : les prix montent trop vite. » ; `regle_apres` « Tout en or, payé comptant. » ; `plan` : `titre` **or** (demande M2), `ouverture` 1980-01, `couverture_part` 0,9, `couverture_min` 0, `levier` 1,0, `report_mensuel` 0, `renfort` 2099-12 / 0, `liquidation` = fin de mois du **creux de l'or en francs** entre 1981-06 et 1982-12 ‹docs/57› (provisoire 1982-06), `voiture` et `remboursement` inertes. `devant` « Même après mon or, je suis devant ? Il s'est passé quoi chez vous ? » ; `derriere` « De l'or acheté dans la fièvre, revendu dans la peur. Bravo à vous. » ; `rang_premier_mois` 1980-02. **J2** : derrière Tata d'au moins 10 % en 12/1983 (200 graines) ; si l'or en francs remonte trop vite en 1983 ‹docs/57›, avancer la liquidation au creux, jamais un levier.
Repli si M2 est refusée : aucun plan (Jean-Mi reste sur son compte, J2 tenue par construction) ; passages inchangés sauf EP11 « J'ai failli tout mettre en or. Ouf. »

| id | mois | qui | ★ / persistant / long | texte (≤ 15 mots) |
|---|---|---|---|---|
| EP01 | 1977-02 | lopez | ★, long | Bienvenue dans la rue ! Ici, chacun a sa façon de garder ses sous. |
| EP02 | 1977-09 | jeanmi | | Les prix montent tous les mois. Mon argent, je le garde sous la main. |
| EP03 | 1978-06 | matelas | | Les banques ? Mon matelas n'a jamais fait faillite. |
| EP04 | 1979-03 | jeanmi | ★, persistant | Le pétrole flambe, le franc fond. Il paraît que l'or, lui, ne perd jamais. |
| EP05 | 1979-11 | jeanmi | | Mon beau-frère a doublé sa mise en napoléons. Et moi, rien ! |
| EP06 | 1980-01 | jeanmi | ★, persistant | C'est décidé : tout en napoléons, comptant ! L'or, c'est éternel. |
| EP07 | 1980-05 | jeanmi | | L'or baisse ? Une petite correction. Je ne vends pas. |
| EP08 | 1980-09 | livret | | Mon Livret A ne brille pas, mais il ne fait pas de chute. |
| EP09 | 1981-09 | lopez | | Le TGV relie Paris à Lyon. Le monde va trop vite ! |
| EP10 | 1981-11 | jeanmi | ★, persistant | L'or n'en finit plus de baisser. J'en ai des sueurs froides. |
| EP11 | liquidation (≈ 1982-06) | jeanmi | ★, persistant, long | J'ai tout revendu. Entre la baisse, la prime et la taxe… |
| EP12 | 1982-10 | matelas | | Un impôt sur les grandes fortunes ? Mon matelas n'est pas assez épais. |
| EP13 | 1983-04 | jeanmi | ★, persistant | Plus jamais l'or. J'attends le prochain bon tuyau, le vrai. |
| EP14 | 1983-06 | lopez | | Noah a gagné Roland-Garros ! Toute la rue a pleuré. |

Jean-Mi : EP02, 04, 05, 06, 07, 10, 11, 13 = 8 ; ★ EP04, 06, 10, 11, 13 = 5 (+ EP01). Aucune bulle en 1981-05 (mois sobre).
- EP01 `texte_long` : « Tata Livret met tout sur son Livret A. Tonton Matelas garde tout sur son compte. Jean-Mi, votre copain de lycée, attend de savoir quoi faire. Mêmes revenus que vous : seule change la façon de placer. Le classement est dans « Mon argent ». »
- EP11 `texte_long` : « Jean-Mi a acheté de l'or au sommet de la fièvre, puis l'a revendu dans la baisse : prime à l'achat, taxe à la vente, et la chute entre les deux. Un refuge peut aussi faire perdre. »
- ER01 (`achat_action`) : « Actionnaire ? Mon oncle dit que la Bourse, c'est pour les riches. »
- `etapes_jeanmi` : attend « garde son argent », position « tout en or », liquide « a tout revendu ».

**Kiosque** (sans pause) :

| id | mois | texte | Cert. |
|---|---|---|---|
| EK01 | 1977-02 | Le Centre Pompidou ouvre ses portes à Paris | A |
| EK02 | 1978-03 | Législatives : la majorité sortante l'emporte | A |
| EK03 | 1979-02 | Révolution en Iran : le prix du pétrole s'envole | A |
| EK04 | 1979-06 | Premières élections européennes au suffrage universel | A |
| EK05 | 1980-01 | L'or bat tous ses records | A |
| EK06 | 1981-05 | François Mitterrand élu président de la République | A |
| EK07 | 1981-09 | Le TGV relie Paris à Lyon | A |
| EK08 | 1982-02 | Nationalisations : cinq groupes industriels et trente-neuf banques passent à l'État | A |
| EK09 | 1982-06 | Le franc dévalué ; prix et salaires bloqués quatre mois | A |
| EK10 | 1982-07 | Séville : les Bleus éliminés aux tirs au but | A |
| EK11 | 1983-03 | Troisième dévaluation : les touristes limités en devises | A |
| EK12 | 1983-06 | Yannick Noah remporte Roland-Garros | A |

### 2.10 `evenements_vie.json` (1977-1983)

Types du monde (§5.2). Années de récession ‹docs/57› (1980-1981 ? 1983 ?). Revenus subis : **aucun effet permanent** dans ce chapitre (Gérard arrive en 1984 au salaire de la table, §3).

| type | freq (récession) | effet | pause | Texte (≤ 30 mots) |
|---|---|---|---|---|
| `service_militaire` | 50 %/an, `periode` [1977-04, 1979-02] (≈ 75 % des parties, une fois au plus : 23 mois < écart de 24) | revenu −40 %, 12 mois | ■ | « Appelé sous les drapeaux : douze mois de service militaire. Votre paye devient une solde : votre revenu baisse de {pct} pendant {duree}. {Proche} tient la maison. » ; `titre` « Le service militaire » ; `titre_fin` « La quille ! » ; `texte_fin` « Service terminé : vous retrouvez votre poste et votre salaire. » |
| `prime` | 20 % | gain 0,5 à 1 M | ◐ | texte de 1984 |
| `chomage_partiel` | 1 % (4 %) | −20 à −15 %, 2 à 5 mois | ■ | texte de 1994 |
| `licenciement` | 0,5 % (2 %) | −30 %, 4 à 8 mois, `indemnite_mois` [1, 2] | ■ | texte de 1999 |

Sans `baisse_salaires` ni `augmentation` (indexation des salaires : la table suit déjà les prix). Le `service_militaire` est la grande surprise du chapitre : dilemme vécu avec P1 (projet à payer pendant la solde). Certitude : fréquence C (exemptions ‹docs/56 si connu›), baisse C.

### 2.11 `titres.json` (1977-1983)

| id | nom | nom_f | pourquoi (≤ 15 mots) |
|---|---|---|---|
| bon_pere | Le pionnier de l'épargne | La pionnière de l'épargne | Inflation, chocs, dévaluations : votre argent a travaillé, sans coup de tête. |
| golden_boy | Le déserteur de 1981 | La déserteuse de 1981 | Vendu dans la baisse de 1981 : la reprise s'est faite sans vous. |
| escargots | L'éleveur de chinchillas | L'éleveuse de chinchillas | « Petits rachetés », promettait-on : personne n'a racheté. |
| fourmi | La fourmi de la chasse au gaspi | La fourmi de la chasse au gaspi | Bien épargner, c'est aussi savoir dépenser pour les siens. |
| cigale | La cigale des Bronzés | La cigale des Bronzés | Vous avez profité de chaque saison ; votre épargne, elle, a moins grossi. |
| marin | Le flegmatique de 1981 | La flegmatique de 1981 | Vous avez gardé vos actions dans la baisse de 1981. |
| neveu_matelas | Le neveu de Tonton Matelas | La nièce de Tonton Matelas | Avec l'inflation de ces années-là, vos billets ont fondu. |
| ecureuil | L'écureuil des années inflation | L'écureuil des années inflation | Sûr et sans frais ; mais les prix montaient plus vite que le Livret A. |
| apprenti | L'apprenti épargnant | L'apprentie épargnante | Aucun style marqué cette fois : rejouez pour tenter une autre voie. |

`parametres` (départ du calibrage) : comme 1984, `fenetre_vente_krach` [1981-05, 1981-11], `vente_apres_krach` 0,50 **si** l'indice de 12/1983 dépasse le cours des mois de vente ‹docs/57› (sinon 0 : le titre blâmerait à tort), `marin_ligne_max` à recalibrer (une ligne `actions`), `ecart_min` par la mesure. Le « pourquoi » d'`ecureuil` n'est gardé que si ‹docs/56› confirme Livret A < inflation sur l'essentiel de 1977-1983 (sinon : « Sûr et sans frais : sans risque, mais sans surprise. »).

### 2.12 Calendrier de référence (départ 1977 ; ■ pause, ○ sans pause)

| Mois | Événement | | Mois | Événement |
|---|---|---|---|---|
| 1977-02 → 1978-04 | ■ file : livret, pel, **or (≤ 1977-09)**, emprunt, av, sicav, actions, scpi (mois impairs) | | 1981-05 | ■ **mai 1981** (krach) ; ○ EK06 |
| 1977-06 | ■ choix P1 (la cadence le place entre deux) | | 1981-06/08 | ■ coup dur de la tempête |
| 1977-04 → 1979-02 | ■ service militaire (75 %) puis ○ la quille | | 1981-07 | ■ échéance P2A ; ○ nouvelles des chinchillas |
| 1978-03 | ○ La Bourse s'envole | | 1981-08/11 | ■ ET7 (○ taux records 10) |
| 1978-05/08 | ■ ET1 (○ Monory 07) | | 1981-12/01 | ■ ET8 (○ nationalisations 02) |
| 1978-10/01 | ■ ET2 | | 1982-03 | ■ ET9 Mundial |
| 1979-03/04 | ■ ET3 | | 1982-05 | ■ un an après |
| 1979-06 | ■ échéance P1 | | 1982-07 | ■ LEP (ou ○) ; ○ dévaluation 06 |
| 1979-10/12 | ■ ET4 chasse au gaspi | | 1982-09 | ■ échéance P2B |
| 1980-01 | ○ fièvre de l'or, prix qui flambent, EP06 | | 1982-09/01 | ■ ET10 |
| 1980-03 | ■ **vitrine de l'or** | | 1983-03 | ○ contrôle des changes |
| 1980-06/08 | ■ ET5 chinchillas | | 1983-04/06 | ■ ET11 vacances 83 |
| 1980-10 | ■ choix P2 | | 1983-07/10 | ■ ET12 (○ CODEVI 11) |
| 1980-12/03 | ■ ET6 | | 1983-12 | ■ échéance P2C |

Total : file 8 + projets 4 + marché 3 + LEP 0-1 + cartes 10-12 + vie 4-6 ≈ **30 à 33** (≈ 22-24 pour 60 mois). Durée ≈ 11 min de défilement + pauses ≈ 20-23 min ; COURRIER raccourcit.

---

## 3. Continuité 1977 → 1984 (Q-J1 : défaut « en couple » confirmé)

Vérifié contre `data/chapitres/1984/**` : rien ne casse **si** on tient ces 5 règles.

| # | Risque | Règle |
|---|---|---|
| R1 | D04 (assurance-vie à la naissance, « {conjointe}, qui n'est pas votre épouse ») sauté par R-UNE-FOIS si l'AV a été vue en 1977-1983 : la scène la plus aimée disparaît | **D04 rejouée même si l'AV est vue** (demande M4) avec `texte_deja_vu` : « Félicitations pour {enfants} ! Une question délicate : si vous disparaissiez, {conjointe}, qui n'est pas votre épouse, n'hériterait de rien par succession. Une assurance-vie, elle, va à qui vous désignez, hors succession : {conjointe} recevrait {e}. » (ticket inchangé). Sans effet pour un départ 1984 (référence intacte). |
| R2 | Gérard marié avant 1984 : texte de D04 et intro faux | **aucun bloc `mariage`** en 1977-1983 |
| R3 | Naissance avant 1984 : la naissance ancrée de 1984 deviendrait la 2e | **aucun bloc `naissance`**, `naissances_aleatoires` false (Gérard a moins de 25 ans) |
| R4 | Séparation avant 1989 : les cartes de 1984 nomment Sylvie en dur | séparation **interdite avant 1989-01** pour Gérard (§5.4) |
| R5 | Salaire de 1984 décalé par un effet permanent | aucun revenu permanent en 1977-1983 (§2.10) |

Le reste continue sans écart : produits vus sautés (D01-D03, D05, D06, or, SCPI), cartes et projets de 1984 présents, humeur, objectif, Jean-Mi (sa règle de 1984 prolonge EP13), titre et record du chapitre 1977 mesurés en 12/1983.
Écarts dans les fichiers de 1984 (colonne dev-logique principal, re-gel n° 2 sauf mention) : `banque.json > presentations > D04` (`texte_deja_vu`, `rejouer_si_vu`, sans effet sur la référence) ; `chapitre.json > passage.texte_attente` (neuf, sans effet sur la référence) : « Sept ans à deux déjà : de nouveaux placements, de nouveaux projets, peut-être une famille. »
Point d'attention (plaisir) : un joueur venu de 1977 arrive en 1984 avec bien plus d'argent qu'un nouveau départ ; les dilemmes de 1984 restent mesurés en M (cartes) et le P2C de 1977 a absorbé une partie de l'épargne : accepté, comme le passage 1984 → 1989.
Q-J1, autre choix (célibataire qui rencontre {conjoint}) : plus amusant (une rencontre en cours de partie) mais exige R-SEUL : à garder pour la création de partie (vague 3).

---

## 4. Chapitre 2004-2008 « Le crédit roi »

### 4.1 Profil de départ (un seul) : Christine, 49 ans

Choix : **Christine** (même foyer que 1989-1999), parce que son âge porte les leçons du chapitre : krach à dix ans de la retraite, parents âgés (décès d'un parent, transmission), enfants qui s'envolent, PERP. Coût faible (profil existant). Autre choix pour la vague 3 : Aurélie, sa fille, 23 ans, premier emploi (Q-GD3).

| Champ `chapitre.json` | Valeur | Cert. |
|---|---|---|
| `config` | comme 1999 sauf `debut` 2004-01, `fin` 2008-12, `age` 49, `annees_ensemble` 25, `enfants_initiaux` [{Aurélie, 23, `a_charge` false}, {Julien, 20}] (demande M9 ; repli : les deux à charge) | C |
| `depart_F` | `cc` ≈ 1 M, `livret` ≈ 5 M (comme 1999) | C |
| `moments` | 2005-05, 2006-07, 2007-08, 2008-01, 2008-09, 2008-10, 2008-12 | — |
| `banquier.nom` | MME MOREL | — |
| `journal` | `prix` ‹docs/56 : prix d'un quotidien 2004›, `prix_dates` si hausse | B |
| `passage.texte_attente` | « Cinq ans de plus : les enfants prennent leur envol, les parents vieillissent. » | — |
| `titre` | sous-titre « Le crédit roi · janvier 2004 – décembre 2008 » (titre sans « krach » : A5) | — |

`intro.json` : QUI VOUS ÊTES « Vous êtes {prenom}, 49 ans, secrétaire de direction, marié{e} à {conjoint}. Votre aînée travaille, le cadet fait ses études. Vous gagnez {salaire} par mois et démarrez avec {depart} sur votre compte, plus un Livret A garni. » ; CE QUI VOUS ATTEND « Cinq ans de vie, de 2004 à 2008 : des enfants qui s'envolent, des parents qui vieillissent, des projets pour l'après. Mme Morel vous présentera ses placements. Les marchés auront leurs secousses. » ; OBJECTIF et COMMENT JOUER comme 1999.

### 4.2 Continuité

- **Gérard** : 46 ans en 01/2004 (31 en 01/1989), 50 en 2008 ; enfant(s) né(s) en 1984-1985 : 18-24 ans (cartes « enfant » = études) ; mariage : table par âge (40-49 : 40 %) s'il n'a pas eu lieu ; naissance impossible.
- **Christine venue de 1999** : 49 ans ; donation des parents déjà reçue (2000-10).
- Tous : PEL anciens à leur taux, Mme Morel, Jean-Mi « au Livret A » depuis 2003.

### 4.3 `banque.json`

Aucune présentation propre (file d'accueil du monde pour Christine ; rien de neuf pour Gérard : le LDD est un nom daté du CODEVI). `heritage` absent. Messages datés (sans pause, valeurs ‹docs/56›) :

| d | titre | texte | Cert. |
|---|---|---|---|
| 2004-03 | Le PERP | « Un nouveau plan, le PERP, sert à épargner pour la retraite : les versements réduisent l'impôt sur le revenu, mais l'argent reste bloqué jusqu'à la retraite, sauf exceptions. Le jeu ne simule pas l'impôt : présenté pour mémoire. » | A |
| ‹docs/56› | Prélèvements sociaux | « Les prélèvements sociaux sur les gains de l'épargne passent à ‹docs/56› %. Le Livret A, le LEP et le LDD restent exonérés. » | A |
| ‹docs/56 : 2005-08 à 2008-08› | Le Livret A change de taux | un message par changement, gabarits existants (hausse et baisse) | A |
| 2007-01 | Le CODEVI devient le LDD | « Le CODEVI s'appelle désormais Livret de développement durable. Son plafond passe à ‹docs/56›. Rien ne change pour l'argent déjà placé. » | A |
| 2007-08 | Succession : le conjoint exonéré | « Depuis le 22 août, un époux ou un partenaire de PACS ne paie plus aucun droit de succession. L'abattement par enfant passe à ‹docs/56›. Un concubin, lui, reste taxé comme un étranger. » | A |
| 2008-10 | Vos dépôts sont garantis | « Vos dépôts sont garantis jusqu'à ‹docs/56› par banque et par personne ; le Livret A et le LDD, par l'État. Vos actions et vos fonds restent à vous, même si la banque fait faillite. » | A/B |
| 2008-12 | Le Livret A partout | « Au 1er janvier 2009, toutes les banques pourront distribuer le Livret A. » | A |

### 4.4 `foyer.json` : cartes (prix en M, C)

| id | Titre | Texte (≤ 30 mots) | a | b | pourquoi (≤ 15 mots) |
|---|---|---|---|---|---|
| U00 | {Proche} fait la tête | {Proche} ne vous parle plus depuis trois jours. Un week-end à Lisbonne, avec un vol à bas prix ? | Partir à Lisbonne, 0,4 M (zero), « Les tramways jaunes… merci. » | Faire profil bas, 0 (0), « Je ne boude pas. Je médite. » | comme H00 |
| U01 | L'écran plat | La Coupe du monde approche. Un téléviseur à écran plat : {prix_a}. Ou le gros téléviseur du salon, qui marche encore ? | L'écran plat, 1,0 M (+1), « Les Bleus en grand ! » | Le vieux, 0 (0), « Il marche, il est juste… épais. » | Le prix des écrans baisse chaque année : attendre coûte moins. |
| U02 | La box internet | Une box : internet, téléphone et télévision pour un prix fixe, {prix_a} par an. Ou garder vos trois abonnements séparés ? | La box, 0,3 M, `epargne` (+1), « Deux cents chaînes ! » | Les trois abonnements, 0,4 M, `depense` (0), « On garde nos habitudes. » | Un abonnement se compare à l'année : regrouper peut coûter moins. |
| U03 | Le GPS | Un GPS pour la voiture : {prix_a}. Ou la bonne vieille carte routière dans la boîte à gants ? | Le GPS, 0,25 M (+1), « Dans trois cents mètres, à droite ! » | La carte, 0 (0), « Elle ne tombe jamais en panne. » | Une nouveauté coûte cher la première année, puis son prix fond. |
| U04 | La carte du magasin | Le lave-linge rend l'âme. Le magasin propose sa carte : payer en vingt fois, intérêts compris, {prix_a}. Ou comptant, {prix_b} ? | En vingt fois, 0,5 M × (1 + coût d'un crédit renouvelable sur 20 mois ‹docs/56 : TAEG 2005›), `depense` (0), « Vingt petites fois, ça ne se sent pas. » | Comptant, 0,5 M, `epargne` (0), « Payé, c'est payé. » | Payer en plusieurs fois a un prix : les intérêts, pour rien de plus. |
| U05 | Le site miracle | Un site internet promet {promesse} par mois en jouant sur les devises, « sans risque ». Dépôt minimum : {prix_a}. *(placement ; `promesse` « 2 % »)* | Placer, 1,0 M, `neutre` (+1), « Il y a des témoignages en vidéo ! » | Refuser, 0, `neutre` (−1), « Le collègue dit que ça marche. » | Un rendement élevé « sans risque » n'existe pas. |
| U06 | Un anniversaire rond | Un anniversaire rond approche. Une grande fête avec toute la famille : {prix_a}. Ou un dîner à la maison ? | La fête, 0,8 M (+1), « Tout le monde était là ! » | Le dîner, 0,1 M (0), « L'essentiel était là. » | Une fête unique, c'est un choix de valeurs, pas de calcul. |
| U07 | Erasmus | Un an d'Erasmus à Barcelone pour {prenoms} : un appartement en ville coûterait {prix_a} pour l'année. Ou la colocation à six ? *(requiert_enfant)* | L'appartement, 2,0 M (+1), « Une chambre à soi, quel luxe ! » | La colocation, 0,7 M (0), « Six colocataires, une salle de bains… » | Les études se financent comme un projet, des années à l'avance. |
| U08 | Le week-end à Rome | Des vols à bas prix pour Rome, à peine plus chers qu'un plein d'essence. Un week-end à deux : {prix_a}. Ou le jardin ? | Rome, 0,35 M (+1), « Le Colisée, en vrai ! » | Le jardin, 0 (−1), « Le jardin, encore… » | Le billet n'est qu'une partie du prix : hôtel et repas font l'addition. |
| U09 | Le téléphone tactile | Le premier téléphone tactile arrive en France : {prix_a} avec un an d'abonnement. Ou le vieux portable à clapet ? | Le tactile, 0,5 M (+1), « Internet dans la poche ! » | Le clapet, 0 (0), « Il téléphone, c'est déjà ça. » | Un abonnement se reconduit seul : son vrai prix, c'est l'année. |
| U10 | La console | Pour Noël, une console où l'on joue en bougeant les bras : {prix_a}. Ou les jeux de société du placard ? | La console, 0,15 M (+1), « Tennis au salon ! » | Les jeux, 0 (0), « Le Monopoly, c'est éternel. » | Prévus dans le budget, les petits plaisirs ne pèsent pas. |
| U11 | Les petites annonces | Un site de petites annonces gratuites fait fureur. Le vélo d'appartement et la vieille commode y trouveraient preneur. On les met en ligne ? *(type revenu)* | Tout vendre, 0,3 M, `epargne`, sens `revenu` (−1), « Pas ma commode ! » | On garde tout, 0, `neutre` (+1), « On garde tout. » | L'argent dort aussi dans les placards. |
| U12 | La salle de bains | La douche fuit : il faut refaire la salle de bains. Le carrelage italien : {prix_a}. Ou le premier prix, posé le week-end ? | L'italien, 1,2 M (+1), « Un vrai hôtel ! » | Le premier prix, 0,5 M (0), « Plus de fuite, c'est l'essentiel. » | Quand la dépense est inévitable, l'épargne se fait sur la gamme. |
| U13 | Le mariage du neveu | Votre neveu se marie. La liste au grand magasin : {prix_a}. Ou une enveloppe plus modeste ? | La liste, 0,3 M (+1), « Il était ravi ! » | L'enveloppe, 0,1 M (0), « C'est l'intention qui compte. » | Un plafond de cadeaux fixé d'avance évite les surprises. |

Repères (A) : Coupe du monde 06-07/2006 ; TNT 03/2005 ; console à détection de mouvement 12/2006 ; téléphone tactile en France 11/2007 ; sites de petites annonces gratuites (B, 2006) ; « L'Auberge espagnole » (2002). U04 : `_simplifie` « le jeu prélève le coût total d'un coup ». U02 est le cas rare où l'option « nouvelle » coûte moins : elle casse le réflexe « dépense = faute ».
`escargots` : `carte` U05, `choix` a, `delai` 10, `rendu_F` 0, titre « Des nouvelles du site », texte « Le site a fermé du jour au lendemain. Sur vos {prete}, rien n'est revenu. Un placement non autorisé n'offre aucun recours. »

| id | fenêtre | préféré | candidates | particularité |
|---|---|---|---|---|
| UT1 | 2004-05 → 2004-08 | 2004-06 | U08, U02 | |
| UT2 | 2004-10 → 2005-01 | 2004-11 | U02, U13 | |
| UT3 | 2005-04 → 2005-07 | 2005-05 | U07, U08 | |
| UT4 | 2005-10 → 2006-01 | 2005-11 | U04, U12 | |
| UT5 | 2006-04 → 2006-05 | 2006-05 | U01 | `fixe` |
| UT6 | 2006-08 → 2006-10 | 2006-09 | U05 | `fixe` (nouvelles en 07/2007) |
| UT7 | 2006-11 → 2007-01 | 2006-12 | U10, U03 | |
| UT8 | 2007-04 → 2007-06 | 2007-05 | U06, U11 | |
| UT9 | 2007-11 → 2008-02 | 2007-12 | U09, U12 | |
| UT10 | 2008-04 → 2008-08 | 2008-05 | U13, U11 | |

Ordre de retrait : UT7, puis UT2. Christine : la file d'accueil (≈ 10 produits, mois impairs 1 à 19) évince UT1-UT3 ; si sa moyenne de cartes passe sous 6,5, allonger UT3-UT4 (comme A en 1994), jamais ajouter de pause.

### 4.5 `projets.json` (M, C)

| Projet | Fenêtre / préféré | Option | Nom | court | montant | échéance | icône | sous | réplique |
|---|---|---|---|---|---|---|---|---|---|
| P1 | 2004-02 → 04 / 03 | P1A | La croisière | la croisière | 2 M | 2006-04 | club_med | Une semaine en Méditerranée, escales comprises | « Six pays en sept jours ! » |
| | | P1B | New York | New York | 3 M | 2006-04 | grece | Dix jours entre les gratte-ciel | « Manhattan, enfin ! » |
| | | P1C | Une voiture neuve à petit prix | la voiture | 4 M | 2006-04 | voiture | Apport comptant ; l'ancienne est reprise | « Neuve, et pas ruineuse ! » |
| P2 | 2007-01 → 02 / 02 | P2A | L'Italie en train | l'Italie | 2 M | 2007-07 | club_med | Deux semaines, de Venise à Naples | « La dolce vita ! » |
| | | P2B | Un coup de pouce pour {prenoms} | le coup de pouce | 4 M | 2008-03 | break | Caution, meubles et premiers loyers | « Merci, on viendra dîner ! » |
| | | P2C | La maison au bord de la mer : l'apport | l'apport de la maison | 12 M | 2008-12 | maison | Apport comptant ; un PEL de 4 ans y aide | « Les vacances, et un jour la retraite, ici ! » |

- P2B `detail` : « Aider un enfant, c'est lui faire une donation : en ligne directe, un abattement ‹docs/56› évite tout droit. » (le premier projet qui **transmet**).
- P2C : `objectif` « toit », `reportable` false, `dans_patrimoine` true, `ligne_patrimoine` « Apport de la maison », `detail` : « Un PEL ouvert quatre ans plus tôt ouvre droit à un prêt à taux fixé dès l'ouverture. L'argent d'un achat proche se garde à l'abri des secousses. »
- Repère `toit` : réalisable sans P1C et sans laisser l'apport en actions en 2007-2008 (c = 0,5 sous 24 mois) ; avec l'apport en actions, la crise d'octobre peut le faire manquer : la leçon du coefficient est **vécue** en 2008.
- Réactives UR02 : P1A « Une croisière ! Envoyez-moi une carte. » ; P1B « New York ! Rapportez-moi un bonnet. » ; P1C « Une voiture neuve ! Toute la rue en parle. » ; P2A « L'Italie ! Rapportez-moi du parmesan. » ; P2B « Vous aidez le petit ? Le mien vit encore chez moi. »

### 4.6 Vitrine, `krach.json`, fin au creux (Q-J2)

| mois | pause | gravité | titre | texte | courbe / leçon |
|---|---|---|---|---|---|
| 2007-08 | non | baisse | Des fonds gelés | Le 9 août, une grande banque française gèle trois fonds exposés aux crédits immobiliers américains à risque. La Bourse de Paris recule de {variation} % en août. | — |
| 2008-01 | non | baisse | Janvier noir | Les Bourses du monde chutent, et une banque française découvre des pertes géantes cachées par un de ses traders. Paris perd {variation} % en janvier. | — |
| 2008-09 | non | baisse | Lehman Brothers | Le 15 septembre, la banque américaine Lehman Brothers fait faillite. La Bourse de Paris recule de {variation} % en septembre. | — |
| 2008-10 | **oui (vitrine)** | baisse | La crise financière | Les banques ne se prêtent plus entre elles ; les États les sauvent une à une. Fin octobre, l'indice est à {indice} points, loin sous son sommet de 2007. | courbe ‹docs/57 : sommet 2007 en fin de mois›, 2008-09, 2008-10 ; mention fins de mois ; leçon « Une crise partie d'un recoin du crédit peut toucher toutes les Bourses : on ne place en actions que l'argent qui peut attendre des années. » |

`krach.json` : `mois_krach` **2008-10**, `jours` [], **pas de `mois_un_an_apres`** (demande M5), bloc **`sans_suite`** lu par le bilan final quand la partie finit avant `mois_krach` + 12 : titre « LA CRISE, ET APRÈS ? », texte « Votre partie s'arrête au creux de la crise. En décembre 2008, personne ne sait si la Bourse sera plus haut ou plus bas dans un an : après d'autres krachs, elle a parfois vite rebondi, parfois non. » Instantané de 2008-10 **sauvegardé** (pour un futur « un an après » joué dans le chapitre 2009, contrat v3).

**Q-J2 : défaut confirmé** (fin en 12/2008). Arrêter en 12/2007 fausserait le bilan dans l'autre sens (fin au sommet) et retirerait le krach le plus connu. Garde-fous : (1) `golden_boy` éteint (`vente_apres_krach` 0 : vendre en octobre paraît malin en décembre ; le blâmer serait faux, le féliciter récompenserait le timing) ; (2) `marin` avec `marin_ecart_min` (comme 1999), « pourquoi » qui ne prétend rien ; (3) épilogue `sans_suite` ; (4) l'objectif ne lit aucun cours (docs/48) : un krach de fin de partie ne le fait pas manquer.

Coup dur de la tempête : 2008-11 ou 2008-12 (1 à 2 mois, fin de plage).

### 4.7 Jean-Mi, saison 5 (8 passages, 5 ★)

Récit : ruiné deux fois par une seule action, il jure « Livret A, rien d'autre », voit tout le monde acheter à crédit, puis sa banque lui vend l'action qu'elle introduit en Bourse : il met tout dessus en 12/2006, comptant ; 2008 la fait fondre. Série **cachée** `natixis` (docs/57 : ancrages ; repli : « l'action de sa banque », sans nom). Leçon : un conseiller peut aussi vendre les produits de sa maison (vœu du joueur : le réseau n'est pas indispensable).

`plan` : `titre` natixis, `ouverture` 2006-12, `couverture_part` 0,9, `levier` 1,0, `liquidation` 2008-11, reste inerte ; `regle` « Livret A, rien d'autre. Plus jamais la Bourse. » ; `regle_apres` « Tout sur l'action de sa banque, comptant. » ; `devant` « Même avec mes Natixis, je suis devant ? Il s'est passé quoi chez vous ? » ; `derriere` « Trois fois un seul panier. La prochaine fois, j'écoute Tata. » ; `rang_premier_mois` 2007-01 ; **J2** : derrière Tata d'au moins 10 % en 12/2008.

| id | mois | qui | ★ | texte (≤ 15 mots) |
|---|---|---|---|---|
| UP01 | 2004-02 | lopez | ★, long | Cinq ans de plus : Jean-Mi jure qu'on ne l'y reprendra plus ! |
| UP02 | 2004-09 | jeanmi | | Livret A, rien d'autre. Ma tension s'en porte mieux. |
| UP03 | 2005-03 | jeanmi | | Mon voisin de bureau double sa mise sur internet. Pas moi : vacciné. |
| UP04 | 2005-11 | jeanmi | ★, persistant | Tout le monde achète un appartement à crédit. Les prix doublent, paraît-il. |
| UP05 | 2006-06 | matelas | | Le Livret A change encore de taux ? Mon matelas, jamais. |
| UP06 | 2006-12 | jeanmi | ★, persistant | Ma banque m'a vendu des Natixis : « un placement de père de famille ». Tout dessus ! |
| UP07 | 2007-06 | jeanmi | | Natixis stagne. Ma conseillère dit qu'il faut être patient. |
| UP08 | 2007-09 | jeanmi | ★ | Les subprimes ? Jamais entendu parler. Ça se mange ? |
| UP09 | 2008-02 | livret | | Mon Livret A remonte encore. Et vos actions, en janvier ? |
| UP10 | 2008-06 | jeanmi | ★, persistant | Natixis s'effondre. Je n'ose plus ouvrir mon relevé. |
| UP11 | 2008-11 | jeanmi | ★, persistant, long | Il me reste des miettes. Et ma banque me propose un autre placement maison ! |
| UP12 | 2008-12 | lopez | | Madoff : même les plus riches se sont fait avoir ! |

Jean-Mi : UP02, 03, 04, 06, 07, 08, 10, 11 = 8 ; ★ UP04, 06, 08, 10, 11 = 5 (UP06 et UP11 : 14 mots). UP01 `texte_long` : « Tata Livret met tout sur son Livret A. Tonton Matelas garde tout sur son compte. Jean-Mi, ruiné deux fois par une seule action, s'est mis au Livret A. Mêmes revenus que vous : seule change la façon de placer. Le classement est dans « Mon argent ». » UP11 `texte_long` : « Jean-Mi a tout mis sur une seule action, celle que sa banque lui proposait. Un conseiller peut aussi vendre les produits de sa maison : la décision et le risque restent les vôtres. » UR01 (`achat_action`) : « Actionnaire, à votre âge ? Moi, je suis vacciné. »

**Kiosque** : UK01 2005-01 « Un tsunami dévaste l'océan Indien » (A, sobre) ; UK02 2005-05 « Le non l'emporte au référendum sur la Constitution européenne » (A) ; UK03 2006-07 « Coupe du monde : les Bleus battus en finale » (A) ; UK04 2006-11 « Natixis entre en Bourse : la ruée des petits porteurs » (B) ; UK05 2007-05 « Nicolas Sarkozy élu président de la République » (A) ; UK06 2007-08 « Crédits immobiliers américains : la crise des « subprimes » inquiète » (A) ; UK07 2007-11 « Le premier téléphone tactile arrive en France » (A) ; UK08 2008-01 « Un trader fait perdre des milliards à une grande banque » (A) ; UK09 2008-09 « Lehman Brothers fait faillite » (A) ; UK10 2008-12 « Affaire Madoff : la plus grande escroquerie de l'histoire » (A).

### 4.8 `evenements_vie.json` (2004-2008) et `titres.json`

Types du monde (§5.2) ; récession 2008 ‹docs/57› ; revenus : ceux de 1999 sans `gel_35h` (licenciement −30 %, 5 à 12 mois, `indemnite_mois` [1, 3] ; chômage partiel ; baisse ; augmentation) ; prime 15 %. Naissance : bloc présent, inerte (âges). Mariage : table de 1999.

| id | nom | nom_f | pourquoi (≤ 15 mots) |
|---|---|---|---|
| bon_pere | Le sage des années crédit | La sage des années crédit | Crédit facile, crise mondiale : le foyer a tenu le cap, sans coup de tête. |
| golden_boy | Le déserteur de 2008 | La déserteuse de 2008 | *(éteint : `vente_apres_krach` 0, exclusion motivée)* |
| escargots | Le trader du dimanche | La trader du dimanche | « Sans risque », promettait le site : il a fermé. |
| fourmi | La fourmi du low cost | La fourmi du low cost | Bien épargner, c'est aussi savoir dépenser pour les siens. |
| cigale | La cigale de l'écran plat | La cigale de l'écran plat | Vous avez profité de chaque saison ; votre épargne, elle, a moins grossi. |
| marin | Le flegmatique de 2008 | La flegmatique de 2008 | Vous avez gardé vos actions dans la crise : la suite reste à écrire. |
| neveu_matelas | Le neveu de Tonton Matelas | La nièce de Tonton Matelas | Sur votre compte courant, vos euros n'ont rien rapporté en cinq ans. |
| ecureuil | Le fidèle du Livret A | La fidèle du Livret A | Sûr et sans frais : sans risque, et sans mauvaise surprise en 2008. |
| apprenti | L'investisseur en rodage | L'investisseuse en rodage | Aucun style marqué cette fois : rejouez pour tenter une autre voie. |

`parametres` : `fenetre_vente_krach` [2008-10, 2008-12], `vente_apres_krach` 0, `marin_ecart_min` par la mesure (jamais plus de 10 points derrière Tata), `ecart_min` par la mesure, autres comme 1999.

### 4.9 Calendrier (Gérard qui continue)

2004-01 ■ passage ; 03 ■ choix P1 ; UT1-UT10 ■ ; 2005-05 ○ UK02 ; 2006-04 ■ échéance P1 ; 2007-01 ○ LDD ; 2007-02 ■ choix P2 ; 2007-07 ■ échéance P2A ; 2007-08 ○ fonds gelés, TEPA ; 2008-01 ○ janvier noir ; 2008-03 ■ échéance P2B ; 2008-09 ○ Lehman ; **2008-10 ■ vitrine** (○ garantie) ; 2008-11/12 ■ coup dur ; 2008-12 ■ échéance P2C, bilan, épilogue.
Total Gérard ≈ passage 1 + projets 4 + marché 1 + cartes 8-10 + vie 3-5 ≈ **18 à 21** (sous 19-24 : cause unique, aucun « un an après » ; **pas de pause ajoutée pour la mesure**, règle de lot_12 §10.3). Christine : + file ≈ 10 − cartes évincées ≈ **23 à 27**.

---

## 5. Vie complète (révision de docs/45 ; prime sur docs/45 §2, §2 bis, §3.3, §4)

### 5.1 Principes

1. Seuls le marché et les faits d'époque gardent leur date ; tout événement de vie a une **date tirée** (graine de la partie, flux propres, calendrier tiré au départ de chaque chapitre et sauvegardé).
2. **Aucun couplage carrière** (supprimé, D1 du lot 11). **Aucun lien d'humeur dans une probabilité** (humeur « basique », 08/12 ; une humeur basse vient de refus de dépense : la lier à la séparation punirait l'épargne). Lien « faible » = **dans le texte seulement** (§5.4). Écart à lot_13 §1.1 signalé : Q-GD1.
3. R-MIROIR étendue à tous les types (témoins : même événement, partage proportionnel) ; aucun héritage ni rentrée ≥ 3 M dans les 6 mois avant une étape de vitrine à pause.
4. `vie_reference` (calendrier de référence) pour `test_reference_1984`, `graine_test` et les captures : les vraies parties ne l'utilisent jamais.
5. Données : un fichier du monde `data/evenements_vie.json` (types communs, budget, lourds) + un **fragment** par chapitre (revenus d'époque, naissance, mariage, prénoms) : demande M10 (le contrat dit aujourd'hui « fichier entier »).

### 5.2 Catalogue du monde (M, probabilité par an, C ; montants d'époque ‹docs/56› s'ils existent)

| id | Titre | Proba | Effet | Pause | Texte (≤ 30 mots) |
|---|---|---|---|---|---|
| voiture | La voiture rend l'âme | 15 % | −0,6 à 1,2 M | ■ | existant |
| medical | Frais de dentiste | 10 % | −0,2 à 0,6 M | ○ | existant |
| prime | Prime exceptionnelle | par chapitre | +0,5 à 2 M | ◐ | existant |
| frigo | Le réfrigérateur lâche | 10 % | −0,3 à 0,5 M | ○ | Le réfrigérateur a rendu l'âme pendant la nuit. Le remplacer coûte {montant}. |
| degat_eaux | Dégât des eaux | 5 % | −0,3 M | ◐ | Une fuite chez le voisin du dessus a abîmé votre plafond. L'assurance paie, sauf la franchise : {montant}. |
| accrochage | L'accrochage | 4 % (voiture) | −0,8 M | ■ | Un accrochage sur un parking : votre assurance joue, mais franchise et malus vous coûtent {montant}. |
| cambriolage | Le cambriolage | 2 % | −0,3 à 0,8 M | ■ | Des cambrioleurs sont passés. L'assurance rembourse en partie ; objets non déclarés et franchise : il vous en coûte {montant}. |
| heures_sup | Heures supplémentaires | 8 % (salarié, hors récession) | +0,3 à 0,6 M | ○ | Gros carnet de commandes : vos heures supplémentaires rapportent {montant} ce mois-ci. |
| trop_percu | Un trop-perçu | 4 % | +0,2 à 0,4 M | ○ | Les impôts vous remboursent un trop-perçu : {montant} sur votre compte. |
| mariage_cousin | Un mariage dans la famille | 6 % | −0,15 à 0,3 M | ○ | Votre cousine se marie. Cadeau, tenue et voyage jusqu'à la noce : {montant}. |
| arret_maladie | L'arrêt maladie | 2 % (salarié) | revenu −10 %, 3 mois | ◐ | Un mauvais lumbago : trois mois d'arrêt. Indemnités et mutuelle comprises, votre revenu baisse de {pct} pendant {duree}. |
| coup_dur_tempete | (titre du type tiré) | 1 par chapitre à krach | −0,8 à 1,2 M ; type tiré parmi voiture, dégât des eaux, accrochage, cambriolage | ■ | texte du type ; date `mois_krach` + 1 à 3 (remplace `coincidenceApresMois`) |

`parAn` 1-3 et `pool` inchangés ; `ecartRepetitionMois` 24. Exclus : jeux d'argent, tuyau gagnant d'un proche, maladie grave, décès d'un enfant ou du conjoint.

### 5.3 Ancrés de 1984-1993 (survenue garantie, date en fenêtre ; fichiers de 1984 et 1989, re-gel n° 2)

| Événement | Fenêtre | Contraintes | Effet sur la leçon |
|---|---|---|---|
| Naissance de Gérard | **1984-10 → 1985-12** (15 mois), jumeaux **1/6** | créneau S3 (C04 poussette, C05 fête) **relatif** à la naissance + 3 à 6 mois (M7) ; repli : S3 candidates [C04, C05, C08] ; `moments` sans 1985-04 | D04 suit la naissance (déclencheur existant, + 1 à 3 mois) : la leçon AV / concubinage reste intacte, seule sa date bouge |
| Héritage de l'aîné (D08) | **1986-06 → 1988-09**, hors 1987-04 → 1987-11 (6 mois avant le krach et le mois d'après) et hors ± 1 mois de 1988-02 (P2B, S10) | toujours **après D04** (AV présentée) ; nom tiré : tante Odette, tante Josiane, oncle Marcel, tante Lucienne (jeton `{aine}`, M7) ; montant et comparaison inchangés ; `moments` sans 1988-04 | même leçon AV / succession ; plus tôt, l'héritage peut financer P2 : choix plus riche |
| Oncle Raymond (1989) | **1990-11 → 1992-01**, hors ± 1 mois de 1991-09 | jamais dans les 6 mois avant l'étape SME (1992-08) | inchangée |
| Mariage, promotion de 1990 | fenêtres existantes | — | — |

Texte D08 neutre en genre : « {prenom}, toutes mes condoléances pour {aine}. Son assurance-vie vous désignait : {av_montant}, versés ce mois-ci, sans un centime de droits. Par sa succession, l'État aurait pris {droits} : un neveu est peu favorisé. Il vous serait resté {succ_net}, six mois plus tard. » ; titre `{AINE}` (majuscules).

### 5.4 Événements lourds (au plus 1 par chapitre ; jamais deux chapitres de suite ; ≥ 6 mois d'une étape de vitrine à pause ; mois `sobre` : aucune bulle de voisin ce mois et le suivant)

**Décès d'un parent** (`deces_parent`). Parents du joueur seulement ; années de naissance (C) : Gérard 1931 et 1934, Christine 1927 et 1930. Probabilité par parent et par an selon l'âge : < 65 ans 1 %, 65-74 2 %, 75-84 5 %, ≥ 85 12 % (docs/45 ; ‹docs/56 : table de mortalité› si fournie). Effets (M, C) :

| Cas | Survenue | Effet | Textes |
|---|---|---|---|
| Premier décès | l'autre parent vit | obsèques −0,3 M (part) ; **aucun héritage** | titre « Un deuil » ; texte « {Parent} nous a quittés, à {age} ans. {Parent_survivant} garde la maison et l'usage des biens : votre part viendra plus tard. » (≤ 30) |
| Second décès, a (25 %) | dernier parent | obsèques −0,3 M ; **assurance-vie** du parent : +2 à 4 M le mois suivant (○) | « {Parent} nous a quittés, à {age} ans. » puis ○ « {Parent} avait une assurance-vie à votre nom : {montant} versés en quelques semaines, hors succession. » |
| Second décès, b (45 %) | idem | **succession** : +2 à 6 M **six mois plus tard** (○, M8 `gain_differe_mois`) | ○ « Succession réglée chez le notaire : {montant} sur votre compte. En ligne directe, sous l'abattement, aucun droit à payer. » |
| Second décès, c (30 %) | idem | **maison en indivision** : rien tout de suite ; vente 12 à 24 mois plus tard : +3 à 6 M (○) | ■ « La maison de vos parents revient à leurs enfants, en indivision : rien ne se décide sans l'accord de tous. » puis ○ « La maison de vos parents est vendue : votre part, {montant}. » |

Note de transmission (banquier, même modale, ≤ 60 mots ; règles d'époque ‹docs/56›), en deux temps :
- **Ce qui aurait aidé** (premier décès) : « Au premier décès, le conjoint survivant garde souvent l'usage de la maison ; les enfants héritent plus tard, parfois en indivision. Une donation de leur vivant, une assurance-vie qui vous désigne et des papiers bien rangés évitent des mois de démarches. »
- **Et chez vous ?** (selon la situation du joueur, CA-V4) :
  - non mariés, sans AV : « Et chez vous ? Vous n'êtes pas mariés : si vous disparaissiez, {proche} n'hériterait de rien par succession. Une assurance-vie, elle, va à qui vous désignez. »
  - non mariés, avec AV : « Et chez vous ? Vous n'êtes pas mariés, mais votre assurance-vie ira à qui vous avez désigné, hors succession. »
  - mariés, sans AV : « Et chez vous ? Vous êtes mariés : {proche} et vos enfants hériteraient, avec des abattements ‹docs/56 : par date, conjoint exonéré depuis 08/2007›. Une assurance-vie transmettrait en plus, hors succession. »
  - mariés, avec AV : « Et chez vous ? Vous êtes mariés et votre assurance-vie désigne ses bénéficiaires : une part de votre patrimoine est déjà organisée. »
  - seul (après séparation), avec enfants : « Et chez vous ? Vos enfants hériteraient de tout, à parts égales, sous l'abattement en ligne directe. »
- Donation de 1999 (2000-10) après un décès : jeton `{donateur}` = « vos parents » / « votre mère » / « votre père » (M11) ; plus de donation si les deux sont décédés.

**Séparation** (`separation`) : **1 %/an** (C ; docs/45 disait 1,5 % avec la carrière), couple depuis ≥ 3 ans, jamais dans les 12 mois d'une naissance ou d'un mariage, **au plus une par partie**, **Gérard jamais avant 1989-01** (§3 R4), jamais le chapitre d'un décès. Probabilité **indépendante de l'humeur** (Q-GD1). Effets (C) : déménagement −1 M ; mariés : biens acquis pendant le mariage partagés par moitié (instantané du patrimoine au mariage, M8 ; mariés avant le départ : tout est réputé acquis) ; non mariés : chacun garde ce qui est à son nom (les placements du joueur), le compte courant est coupé en deux ; épargne possible −8 points (un seul revenu, deux logements) ; enfants : dépenses inchangées (garde partagée simplifiée) ; proche retiré : humeur et C00 éteintes, cartes dont le texte contient `{Proche}`, `{proche}` ou `{conjoint}` écartées au profit d'une autre candidate (sinon créneau vide), mariage impossible ensuite, `passage.texte_attente_seul` (M8). Témoins : même séparation, même partage proportionnel.
Textes : titre « La séparation » ; « {Proche} et vous avez décidé de vous séparer. Chacun reprend sa route ; reste à partager ce que vous avez construit. » + si humeur fâchée : « Les derniers mois avaient été tendus. » ; note du banquier : mariés « Mariés sans contrat, vous partagez par moitié ce que vous avez acquis pendant le mariage : {part}. Ce que chacun avait avant reste à lui. Il faut aussi deux logements : vos dépenses augmentent. » ; non mariés « Sans mariage, chacun garde ce qui est à son nom ; le compte commun est coupé en deux. {Proche} repart avec peu : le concubinage ne protège pas. Il faut aussi deux logements. » (règles ‹docs/56›). Aucun humour, aucune bulle de voisin.

**Option P2 (non lancée par défaut)** : `envol` (premier enfant de 22-25 ans) : « Premier salaire, premier appartement pour {enfant} : vos dépenses de vie courante baissent de {cout} par mois. » (−9 %, ○) ; bonne nouvelle qui pose la question « que faire de l'épargne en plus ? ». Coût moyen (jeton `{enfant}`, effet inverse de la naissance).

### 5.5 Budget de malchance (par chapitre, au prorata de sa durée ; R-MIROIR compris)

| Règle | 60 mois | 84 mois |
|---|---|---|
| Coûts imprévus (A + coup dur de la tempête) | 1,5 à 4,5 M | 2,1 à 6,3 M |
| Gros coups (≥ 1 M), ≥ 9 mois d'écart | ≤ 2 | ≤ 3 |
| Jamais 3 coûts en 12 mois glissants ; ≥ 1 bonne nouvelle par 24 mois ; ≥ 1 événement par 12 mois | oui | oui |
| Revenu amputé (licenciement, chômage partiel, arrêt maladie ; service militaire à part) | ≤ 1 épisode | ≤ 1 |
| Lourds (décès d'un parent, séparation) | ≤ 1, hors budget de coûts | ≤ 1 |

---

## 6. Effet sur le rythme et repères de calibrage

**Effet attendu de la vie complète** (même graines, avant / après) : nouveaux types surtout ○ ; ■ nouveaux : accrochage, cambriolage (≈ +0,3 pause par 60 mois), lourds (≈ +0,1 à +0,6 selon l'âge des parents) ; naissance, héritage, coup dur : déplacés, pas ajoutés. **Tolérance : +0,5 pause en moyenne par chapitre au plus ; cartes : −0,3 au plus.** Au-delà, dans l'ordre : relever `seuilCourrierM` (◐ → notification), puis `plafond_interruptions`, puis retirer un créneau (ordre de chaque chapitre) ; jamais retirer une présentation, une vitrine ou un projet.

| Chapitre | Profil | Pauses | Cartes | Titres (chacun 3-25 % sauf mention) |
|---|---|---|---|---|
| 1977 | Gérard (départ) | **29-34** | **10-13** | `golden_boy` / `marin` dans la règle si `vente_apres_krach` 0,5 est vrai sur la série, sinon `golden_boy` exclu (raison imprimée) ; `apprenti` ≤ 35 % |
| 1984 | départ | mesure de main après re-gel n° 1 ± 0,5 (plafond 28 ; aujourd'hui ≈ 27, `reference_1984.md`) | 6-10 (CA-L6 amendé) | CA-R3 amendé maintenu |
| 1984 | Gérard venu de 1977 | **19-24** (D01-D03, D05, D06, or, SCPI sautés ; D04 rejouée) | 8-10 | `apprenti` sans plancher |
| 1989 | Christine / Gérard | 22-26 / 19-24 | 5-7 / 7-9 | inchangé |
| 1994 | Christine / Gérard | 22-26 (file ≤ 24 mois) / 19-24 | ≥ 6,5 / 7-10 | exclusions de lot_12 §10.3 maintenues |
| 1999 | Christine / Gérard | 22-26 / 19-24 | 7-10 | `apprenti` ≤ 30 %, `marin_ecart_min` |
| 2004 | Christine (départ) | **22-27** (file de 10 produits) | **6,5-10** | `golden_boy` exclu (éteint) ; `apprenti` ≤ 35 % |
| 2004 | Gérard / Christine qui continuent | **18-23** (cause : aucun « un an après ») | 7-10 | idem |

Toujours : R-MIROIR ≤ 0,25 point ; Jean-Mi derrière Tata d'au moins 10 % en fin de chaque chapitre ; jamais deux pauses de suite hors exceptions ; or présenté dans les 9 premiers mois (1977 : ≤ 1977-09) ; durée d'un chapitre de 60 mois ≈ 20 min à ×1 (1977 : ≈ 22 min).

---

## 7. docs/55 §8 : confirmations et corrections (13-generique)

| Point de docs/55 §8 | Verdict | Correction |
|---|---|---|
| Titres nommés `fin` « 1977-12 » | **Corrigé** | `fin` **« 1976-12 »** : la partie commence désormais en 01/1977 ; avec 1977-12, Elf, L'Oréal, Peugeot… seraient achetables pendant toute l'année 1977. |
| Série `actions` ancrée en 12/1977 | **Corrigé** | ancrage **12/1976** ‹docs/57› (cotée dès 1977-01) ; trajectoire 1977-1993 tirée dans son flux propre et **raccordée à l'ancrage existant de 1993-12**, pour que ses cours de 1994-2003 restent identiques au bit. |
| Exemples « Peugeot, L'Oréal, BNP, Saint-Gobain » (et « Michelin, Saint-Gobain » de l'écart 7) | **Corrigé** | `exemples` = **« Peugeot, L'Oréal, Michelin »** pour toutes les dates : BNP n'est cotée qu'en 10/1993 et Saint-Gobain est nationalisée de 1982 à 1986. Le texte de D06 (1984) ne cite pas BNP ; NB1 (1994) peut le garder. |
| D06 → `actions` ; D07 Saint-Gobain → kiosque 1986-11 ; B3 → `actions` ; B5 BNP → kiosque | Confirmé | — |
| Jean-Mi 1984 « vendeur chez Peugeot » (`plan.titre` peugeot explicite) | Confirmé | sa saison 0 (or, 1977-1983) prolonge sa règle « attend le bon tuyau ». |
| Dividendes nommés → une ligne ; relevé en 4 cas testé sur sauvegarde d'essai | Confirmé | — |
| `strategie_test.gd`, `marin_ligne_max` 1984/1989 | Confirmé | recalibrer aussi 1977 (même règle). |
| SCPI et SICAV monétaire dans la file de 1984 (`accueil.sauf` vidé) | Confirmé | SICAV monétaire : seulement si née avant 1984 ‹docs/56›, sinon à sa naissance. |
| Or avant 1994 (option) | **Caduc** | fait au lot 12 (file d'accueil). |
| Coût ≈ 3,5 dev-j | Confirmé | + 0,2 dev-j pour `exemples` et `fin` 1976-12. |

---

## 8. Demandes au moteur (arbitrage du chef de projet)

| # | Demande | Pour | Coût | Repli |
|---|---|---|---|---|
| M1 | `vitrine.json > etapes[i].serie: "or"` : `{variation}` et `courbe` calculés sur la série de l'or | vitrine 1980 | faible | étape sans courbe, texte sans chiffre ; si refus total : mai 1981 devient la seule vitrine |
| M2 | `plan.titre: "or"` (valorisation par la série de l'or, sans taxe) | Jean-Mi 1980 | faible (à vérifier) | pas de plan (§2.9) |
| M4 | présentation `rejouer_si_vu` + `texte_deja_vu` | D04 pour un départ 1977 | faible | D04 perdue pour un départ 1977 (à éviter) |
| M5 | `krach.json > mois_un_an_apres` facultatif ; bloc `sans_suite {titre, texte}` lu par le bilan final ; instantané sauvegardé | 2004 | faible | « un an après » absent, sans épilogue |
| M6 | produit de type livret paramétré (taux et plafond datés, condition de revenu) | LEP, CODEVI | moyen | messages (notion) |
| M7 | naissance en fenêtre, créneau `relatif_naissance`, héritage en fenêtre avec exclusions, jeton `{aine}` / `{AINE}` | vie, 1984-1993 | faible à moyen | dates fixes (contraire au joueur) |
| M8 | `deces_parent` (premier / second, 3 variantes, `gain_differe_mois`, note à cas), `separation` (partage, instantané au mariage, filtre de cartes par jetons, `texte_attente_seul`), `sobre` sur un événement de vie | vie | moyen à fort | décès sans variante (succession b seule) ; séparation reportée |
| M9 | `enfants_initiaux[i].a_charge` | 2004 | faible | les deux à charge (épargne 12 %) |
| M10 | `evenements_vie.json` du monde + fragment de chapitre | vie | moyen | copie des types communs dans chaque chapitre |
| M11 | jeton `{donateur}` | donation 1999 | faible | donation inchangée même après un décès (incohérent) |
| M12 | gabarits `{inflation}`, `{taux_livret}`, `{taux_emprunt}` dans les messages datés | 1977 | faible (à vérifier) | textes sans valeur |
| M13 | accroche « Ma rue, de 1977 à aujourd'hui » dans les `chapitre.json` | tous | nul | — |

---

## 9. Questions (non bloquantes ; le défaut s'applique)

1. **Q-GD1** séparation : probabilité indépendante de l'humeur, lien seulement dans le texte (défaut) — plutôt que +0,25 point par année fâchée, qui punirait les refus de dépense.
2. **Q-GD2** vitrine 1977 : l'or 1980 avec courbe + mai 1981 sobre (défaut) — plutôt que mai 1981 seule.
3. **Q-GD3** profil 2004 : Christine 49 ans (défaut) — sa fille Aurélie, 23 ans, à la création de partie (vague 3).
4. **Q-GD4** service militaire en 1977-1979 (défaut : oui, ≈ 75 % des parties).
5. **Q-GD5** Natixis nommée dans les textes de Jean-Mi et le kiosque (défaut : oui, comme une nouvelle, jamais achetable) — sinon « l'action de sa banque ».
