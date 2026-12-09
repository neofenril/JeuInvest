# 48. Objectif de partie et curseur (game designer, 2026-12-09)

> Demande du joueur (docs/10, 07/12 et 08/12) : au début, choisir un objectif parmi 2-3 ; un curseur dit tout au long de la partie si l'on va dans la bonne direction ou si l'on se plante. **Le curseur ne suit que l'objectif** : record face à Tata Livret, titres, étoiles et humeur (basique) **inchangés**. Aucun conseil : le curseur décrit une trajectoire, il ne nomme jamais un produit à acheter.
> Statut : proposition à valider par le client et le joueur. **Révisé le 09/12 d'après docs/49 §5 (banquier) et docs/50 §8 (boursier)** : assurance-vie sans double déduction des frais, actions en **taux réel** (inflation + 5 pts) au lieu de « emprunt d'État + 3 pts », SICAV monétaire et ETF ajoutés, phrase de fin quand le marché fait moins que l'hypothèse. Certitude des hypothèses : C.

## 0. Principe directeur : le curseur juge les choix, pas la chance

Le curseur est calculé **uniquement sur des grandeurs que le marché ne bouge pas** : soldes des produits sans cours (compte, Livret A, PEL, emprunt au nominal, assurance-vie), et **sommes versées** (prix d'achat) des lignes de marché, jamais leur cours du jour. Un krach ou la vitrine du Golfe ne déplacent donc pas l'aiguille ; **vendre pendant le krach, si** (c'est une décision). Le résultat réel (marché compris) se lit au bilan final, comme aujourd'hui.
Message permanent du panneau : « Le curseur juge vos choix, pas les humeurs de la Bourse. Le résultat, lui, se lit à la fin. »

## 1. Les 3 objectifs et le texte du choix

Écran affiché **juste après COMMENCER** de la pop-up de début (nouvelle partie et « Rejouer autrement », jamais à la reprise). Temps figé. Choix obligatoire, **définitif pour la partie**. Le bloc « VOTRE OBJECTIF » de `intro.json` devient : « Vous le choisissez à l'écran suivant. Faire mieux que Tata Livret reste le record, et un titre vous attend à la fin. »

**Titre** : « QUEL EST VOTRE OBJECTIF ? » — **sous-titre** : « Un curseur vous dira, mois après mois, si vous allez dans la bonne direction. »

| id | Picto | Nom | Texte (≤ 25 mots) | « Le curseur regarde » |
|---|---|---|---|---|
| `dormir` | lune | **Dormir tranquille** | Une réserve pour les coups durs, une épargne qui ne fond pas avec les prix, et peu de montagnes russes. | Votre réserve, l'inflation, la part de placements qui montent et descendent. |
| `toit` | maison (icône `maison` existante) | **Un toit à vous** | Réunir l'apport d'un logement : {montant} en {date}. | L'argent que vous pourrez sortir à temps, face au calendrier. |
| `fructifier` | pousse | **Faire fructifier** | Que votre argent travaille mieux que celui de Tata Livret, sur la durée. | Ce que vos placements devraient rapporter, frais compris, face au Livret A. |

Bouton : « CHOISIR ». Tout au vouvoiement, aucun prénom, aucun accord de genre (neutre sans gabarit). `{montant}` / `{date}` : apport P2C du chapitre de départ (90 000 F, décembre 1988 ; 110 000 F, décembre 1993 ; 130 000 F, décembre 1998 ; 22 000 € = 144 311 F, décembre 2003 : docs/51, C).

## 2. Mesures, formule du curseur, fréquence

### 2.1 Briques communes (logique, `objectifs.gd`, fonctions statiques comme `Titres`)
- **M** = `salaire_base` du mois (unité « mois de salaire » des événements de vie, docs/45).
- **RES** = (compte courant + Livret A) / M.
- **Base au versé** = cc + Livret A + PEL + emprunt (nominal) + assurance-vie + SCPI (parts × prix d'achat) + **versé** des actions, SICAV, titres du PEA, escargots. Apports immobiliers réalisés exclus.
- **PR** (part risquée) = versé (actions + SICAV + titres PEA + escargots) / base au versé.
- **TA** (taux attendu, %/an) = moyenne des taux ci-dessous pondérée par la base au versé (`data/objectifs.json`, remplaçables) :

| Ligne | Taux attendu (hypothèse du jeu) | Cert. |
|---|---|---|
| Compte courant | 0 | A |
| Livret A | `Marche.taux_livret` du mois | A |
| PEL | taux **prime comprise**, fixé à l'ouverture (8,25 % en 1984 ; 6,00 % 1986-02/1994 ; 5,25 % 02/1994-01/1997 ; ensuite ≈ 1,35 × taux hors prime, docs/49 §4.2) | A/C |
| Emprunt d'État | taux de la ligne détenue (fixé à l'achat) | B |
| Assurance-vie | taux servi de l'année, **déjà net des frais de gestion** (ne rien retrancher) − frais d'entrée du produit étalés sur 8 ans (4 % → 0,5 pt/an) | B |
| SCPI | taux de loyer du moment − 1 pt (frais d'entrée de 10 % étalés sur 10 ans) | B/C |
| SICAV monétaire | taux de la SICAV monétaire du mois (série du jeu), sans prime | B |
| Actions, SICAV actions, titres du PEA | **INF + 5 pts** (rendement réel de long terme, **dividendes compris**) − frais de gestion annuels − frais d'entrée ou courtage d'achat étalés sur 5 ans ; une action qui pèse > 50 % du risqué : 3,5 pts au lieu de 5 sur cette ligne | C |
| ETF (dès 2001) | INF + 5 − 0,25 (gestion) − courtage étalé sur 5 ans | B/C |
| Escargots, diamants, télécartes, start-up (cartes arnaques) | −20 % | C |

- **INF** = `Marche.inflation(année − 1)` (jamais une donnée future).
- **LIV** = `Marche.taux_livret` du mois.
- **Pourquoi le taux réel** (docs/50 §8, docs/49 §5) : « emprunt d'État + 3 pts » donnait 12 % aux actions en 1989-1993 (OAT à 8-9 %) et rendait la zone verte gagnée d'avance au premier achat d'action ; la prime réalisée varie de + 9 pts (1984-1993) à + 1,8 pt (1994-2003). Avec INF + 5, une action n'est jamais attendue au-dessus d'un emprunt d'État quand les taux réels sont hauts (1990 : 8,6 % contre 9,9 %), le curseur ne pousse pas vers la Bourse, et **les frais redeviennent décisifs** (SICAV à 1,5 %/an en 1995 : orange ; deux actions à parts égales : vert ; une seule action : orange).
- **Tolérance** : le curseur ne compare jamais le réalisé à l'attendu (§0) ; les années où la Bourse fait moins que l'hypothèse ne colorent pas l'aiguille. Le panneau porte la mention : « Hypothèses du jeu, avant impôts, sur longue période : sur 5 ans, l'écart réel peut être bien plus grand, ou négatif. » (jamais de chiffre d'une décennie future, A5).

### 2.2 Valeur v de chaque objectif

| Objectif | Valeur v | Bornes de l'aiguille [min, rouge, vert, max] |
|---|---|---|
| `dormir` | v = 50 × min(RES / 3, 1) + 25 × clamp(1 + (TA − INF) / 2, 0, 1) + 25 × (1 − clamp((PR − 0,25) / 0,25, 0, 1)) | [0, 50, 80, 100] |
| `toit` | r = PRÊT / ATT ; PRÊT = cc + Livret A + PEL + emprunt + assurance-vie + 0,8 × SCPI au versé + c × versé risqué − montant du projet en cours **autre que l'apport** ; c = 1 à ≥ 60 mois de l'échéance, 0,75 de 24 à 59, 0,5 sous 24 ; ATT = montant × (m − m0 + 1) / (mD − m0 + 1) | [0,5 ; 0,75 ; 0,95 ; 1,1] |
| `fructifier` | E = TA − LIV (points/an) ; **plafonné à l'orange si RES < 1** | [−2, 0, +1, +3] |

- **Position de l'aiguille** (0-100) : linéaire par morceaux, min → 0, seuil rouge → 33, seuil vert → 67, max → 100. Zones : **rouge** < 33 « Vous vous plantez » ; **orange** 33-67 « À surveiller » ; **vert** ≥ 67 « Bonne direction ».
- **Hystérésis** : changer de zone exige de dépasser le seuil de 3 points de position.
- Repères de calibrage : tout sur Livret A avec 3 M de réserve → `dormir` orange en 1984 (≈ 75 : le Livret A rapporte moins que l'inflation de 1983, vrai et instructif), vert quand l'inflation retombe (1985-1986 ; à vérifier sur les séries du jeu) ; `fructifier` orange (E = 0) ; tout sur le compte → `fructifier` rouge ; PEL ou emprunt d'État de 1984 → `fructifier` vert **sans aucune action** (le curseur ne pousse pas vers la Bourse) ; 1995, SICAV actions seule : E ≈ + 0,3 (orange, frais) ; deux actions à parts égales : E ≈ + 1,9 (vert) ; une seule action : E ≈ + 0,4 (orange) ; 2001, ETF : E ≈ + 3,4 (vert).

### 2.3 Objectif `toit` : étapes
- Une étape par chapitre traversé : la cible est l'option **P2C** du chapitre (1984 : 90 000 F en 12/1988, m0 = mois de départ ; 1989 : 110 000 F en 12/1993, m0 = 01/1989).
- Carte de choix P2 : P2C porte la mention « ★ votre objectif » (aucun autre effet). Option ≠ P2C choisie : étape **écartée**, curseur gris « Objectif écarté pour ce chapitre » jusqu'à l'étape suivante. Message : « Vous avez choisi {court} : l'apport du logement attendra. »
- Étape **atteinte** = P2C à l'état `realise` (non reportable : pas de cas de report).
- Choisir P1C (Super 5, 30 000 F) fait reculer PRÊT de 30 000 F **le mois du choix** : c'est le dilemme principal de cet objectif.

### 2.4 Fréquence
- Recalcul **à chaque fin de mois** et **juste après chaque décision résolue** (ordre, versement automatique réglé, carte, projet) : l'aiguille bouge tout de suite, c'est le retour principal.
- Les 3 premiers mois : aiguille visible, aucun message, mois non comptés au bilan (le banquier n'a encore rien présenté).

## 3. Règle anti-injustice

1. **Marché neutralisé par construction** (§0) : cours, krach, vitrine n'entrent dans aucune formule. Les ventes, elles, changent la base au versé : une vente de panique fait bouger l'aiguille.
2. **Mois subi** : une baisse de zone survenue un mois **sans décision du joueur** où a eu lieu un événement de vie négatif payé, un changement de salaire (licenciement, baisse, docs/10 du 07/12) ou la mise à jour de janvier (taux, inflation) est classée **subie** :
   - libellé gris « Coup dur encaissé » à la place de la zone, pendant **6 mois** au plus (pas de compte à rebours affiché) ; l'aiguille montre la vraie position ;
   - message neutre (§4.2) ; jamais « Vous vous plantez » ;
   - la grâce cesse dès que l'aiguille revient au-dessus du seuil, ou au bout de 6 mois (zone réelle, message ordinaire).
3. **Décision** (pour 2.) = ordre d'achat ou de vente, réglage d'un versement automatique, choix de carte ou de projet, le mois même. Les versements automatiques déjà réglés ne sont pas des décisions du mois, mais ils ne déclenchent jamais la grâce (ils sont le fruit d'un choix).
4. Le curseur n'agit sur rien : ni argent, ni humeur, ni record, ni titre, ni témoins (R-MIROIR intact).

## 4. Affichage et retours au joueur

### 4.1 Curseur permanent (dev-interface, emplacement final : UX)
- **Bandeau du haut, à côté de l'écart face à Tata Livret**, une ligne : picto de l'objectif 16 × 16 + barre à 3 couleurs (rouge / orange / vert) + aiguille triangulaire ; au PC, le libellé de zone à droite.
- Téléphone (1280×720, 1440×648) : picto + barre seulement, zone tactile ≥ 48 px ; le libellé passe dans le panneau. Forme doublée pour les daltoniens : picto de zone « ! » / « ~ » / « ✓ » au bout de la barre.
- Toucher / cliquer : **panneau** (pas une pause du temps de jeu) : nom de l'objectif, cible (`toit` : « 62 400 F mobilisables sur 58 000 F attendus à cette date »), **3 lignes de constat** au plus (✓ ou ✗, phrases de §4.2), et la phrase de §0.
- Animation : l'aiguille glisse en 0,4 s après une décision ; changement de zone = la barre clignote 2 fois.

### 4.2 Messages de changement de zone
Notification **sans pause**, source « maison », hors R-CADENCE, entrée d'historique ; **au plus une tous les 3 mois** (les autres changements restent visibles sur la barre), jamais deux le même mois qu'une autre notification d'objectif. Titre : « Objectif : {zone} ». Texte = constat du critère le plus faible, **descriptif, sans produit ni verbe d'achat** :

| Clé | Texte |
|---|---|
| `dormir.reserve` | Moins de {n} mois de salaire sur le compte et le Livret A : un coup dur vous obligerait à vendre. |
| `dormir.inflation` | Votre épargne devrait rapporter moins que la hausse des prix ({inf}) : elle fond doucement. |
| `dormir.risque` | Plus d'un quart de votre épargne monte et descend avec la Bourse : le sommeil s'en ressent. |
| `dormir.vert` | Réserve, inflation, risque : tout est en place. |
| `toit.retard` | Mobilisable à temps : {pret} sur {att} attendus à cette date. |
| `toit.horizon` | À moins de 2 ans du but, les placements en Bourse ne comptent que pour moitié : ils peuvent perdre un tiers en quelques semaines. |
| `toit.projet` | {court} passe avant : l'apport recule de {montant}. |
| `toit.vert` | L'apport suit le calendrier. |
| `fructifier.dort` | {part} de votre argent dort sur le compte courant : il ne rapporte rien. |
| `fructifier.rouge` | Vos placements devraient rapporter moins que le Livret A ({liv}), frais compris. |
| `fructifier.orange` | Vos placements devraient rapporter à peu près comme le Livret A : Tata Livret n'est pas loin. |
| `fructifier.reserve` | Sans un mois de salaire de côté, un coup dur vous ferait vendre au mauvais moment. |
| `fructifier.vert` | Vos placements visent {ecart} de plus par an que le Livret A, frais compris. Reste à tenir dans la durée. |
| `subi.vie` | Coup dur : la réserve a servi, c'est son rôle. |
| `subi.taux` | Nouvelle année, nouveaux taux : votre trajectoire a bougé sans vous. |

### 4.3 Carte de passage (01/1989) et bilan de fin
- Carte de passage : une ligne « Votre objectif : {zone} » (`toit` : « Apport du T3 : atteint / manqué / écarté »). Aucune pause ajoutée.
- Écran de fin : bloc **VOTRE OBJECTIF** (sous le récap, 3 lignes) : verdict + « {n} mois sur {total} en bonne direction » + une phrase.
  - `dormir`, `fructifier` : **atteint** = zone finale verte et ≥ 60 % des mois comptés en vert ; **manqué** = zone finale rouge et < 30 % en vert ; sinon **en partie**.
  - `toit` : atteint = toutes les étapes vécues atteintes ; en partie = au moins une ; manqué = aucune.
  - Phrase `fructifier` (le cœur pédagogique) : « Vos choix visaient {E} de plus par an que le Livret A. Résultat réel face à Tata Livret : {ecart_reel}. Le marché a fait le reste, en bien ou en mal. »
  - Variante si E > 0 et écart réel < 0 : « Vos choix visaient {E} de plus par an que le Livret A ; sur cette période, la Bourse a fait moins que l'hypothèse. Une prime se juge sur quinze ans et plus. »

## 5. Rejouabilité et pédagogie

- **Rejouabilité** : 3 objectifs × 2 départs = 6 parties qui ne se jouent pas pareil ; chaque objectif change les décisions qui comptent (`dormir` : réserve et coups durs ; `toit` : P1 contre l'apport, PEL, horizon ; `fructifier` : argent qui dort, frais, tenir au krach). Le record reste commun, l'objectif donne une raison de rejouer autrement.
- **Pédagogie** (une leçon forte par objectif) : réserve de précaution et inflation ; **l'argent d'un projet proche ne va pas en Bourse** (coefficient c) ; rendement attendu, frais, et surtout **la différence entre une bonne décision et un bon résultat** (curseur immobile pendant le krach, vente de panique qui le fait reculer).
- Garde-fous respectés : aucun market timing récompensé (les cours n'entrent pas), aucune annonce de krach, aucun produit nommé dans les messages, `fructifier` vert possible sans action.

| Élément | Plaisir | Pédagogie | Coût |
|---|---|---|---|
| Écran de choix | moyen | moyen | faible |
| Calcul + messages (`objectifs.gd`, `objectifs.json`) | fort | fort | moyen |
| Curseur du bandeau + panneau | fort | moyen | moyen |
| Bloc du bilan + ligne de passage | moyen | fort | faible |

## 6. Critères d'acceptation (tests)

1. Nouvelle partie et « Rejouer autrement » : écran de choix après COMMENCER ; jamais à la reprise ; `objectif` sauvegardé ; sauvegarde sans champ → curseur masqué, aucune erreur. `config.objectif` (`""` par défaut en test : les 1 797 vérifications existantes ne bougent pas).
2. **Neutralité du marché** : même partie (graine, `vie_reference`, stratégie à ordres datés) jouée avec les cours réels puis avec des cours modifiés (krach deux fois plus fort, et sans krach) : série des positions **identique** mois par mois pour les 3 objectifs.
3. Vente de toutes les actions en 11/1987 (stratégie test) : `fructifier` recule (E diminue) ; `dormir` ne recule pas.
4. Stratégie « tout sur le compte » : `fructifier` rouge dès le 4e mois ; « tout au Livret A » : `fructifier` orange sur toute la partie, `dormir` orange en 1984 puis vert dès 1985 une fois RES ≥ 3 (inflation de la série du jeu).
5. `toit` : choix de P1C → PRÊT baisse de 30 000 F le mois même ; P2 ≠ P2C → étape écartée ; P2C réalisé → étape atteinte.
6. Mois subi (coup dur forcé sans décision qui fait passer sous le seuil) : libellé « Coup dur encaissé », aucun texte « Vous vous plantez » pendant 6 mois ou jusqu'au retour au-dessus du seuil.
7. Notifications d'objectif : jamais de pause, ≤ 1 par période de 3 mois, aucune pendant les 3 premiers mois, aucune pour une variation sans changement de zone (hystérésis 3 points).
8. **Aucun effet de jeu** : la même partie jouée avec chacun des 3 objectifs donne le même patrimoine, le même écart face à Tata Livret, le même titre, la même humeur.
9. Textes : aucun nom de produit du catalogue ni prénom dans `objectifs.json > messages` (test de balayage) ; rendu correct pour un joueur et une joueuse.
10. Position toujours dans [0, 100] ; bilan : verdict conforme aux règles de §4.3 sur des séries fabriquées.
10 bis. Taux attendus (§2.1) : une assurance-vie de 1994 vaut 7,7 − 0,5 = 7,2 % (aucune déduction des frais de gestion) ; en 1990, une action détenue avec d'autres vaut INF(1989) + 5 − 0,26 et reste **sous** un emprunt d'État de 1990 ; aucune formule des actions ne lit l'emprunt d'État ; repères de §2.2 (SICAV seule 1995 orange, deux actions 1995 vert, ETF 2001 vert) vérifiés sur la série du jeu.
11. Captures (recette ciblée) : curseur lisible et sans chevauchement en 1920×1080, 1440×648, 1280×720 ; panneau et bloc de fin au téléphone.

## 7. Risques et ce que je ne fais pas

**Risques**
1. **Le curseur devient un conseiller** (le joueur « optimise la jauge »). Parade : hypothèses affichées dans le panneau, messages descriptifs, aucun aperçu avant décision, `fructifier` vert atteignable par des produits sûrs selon l'époque.
2. **Incompréhension « vert mais j'ai perdu »** au krach (ou l'inverse). C'est la leçon voulue, mais elle doit être dite : phrase permanente du panneau et phrase de fin de §4.3. À vérifier sur les premiers essais du joueur.
3. **Calibrage** : le rendement réel de 5 pts, le seuil RES = 3 M et le coefficient c décident des couleurs. Tout est en données (`objectifs.json` : `reel_actions` 5, `reel_concentre` 3,5, `etalement_entree_ans` 5, `etalement_av_ans` 8) ; un essai sur 8 parties types (3 objectifs × départs 1984, 1989, 1994, 1999, en tournant) avant export.

**Ce que je ne fais pas**
- Pas d'aperçu « effet sur votre objectif » dans la modale d'ordre (ce serait du conseil).
- Pas de changement d'objectif en cours de partie (option possible plus tard : à la carte de passage).
- Aucun lien avec le record, les titres, les étoiles, l'humeur ou l'argent ; pas de nouvelle pause ; pas de son.
- Pas de 4e objectif ni de sous-objectifs ; pas de collection d'objectifs atteints sur l'écran titre (option à soumettre au client, coût faible).
