# Lot 12 : vague 1 (chapitres 1994-1998 et 1999-2003, objectif et curseur, actions individuelles génériques, or, décor 1994-2003)

> Chef de projet, 2026-12-09. `main` = b17f6fe (lot 11 fusionné, 1 610 vérifications au niveau complet).
> Sources qui priment : `docs/10_retours_joueur.md` (07/12, 08/12, **09/12 : actions individuelles et or, réponses aux 6 questions**), `reprise.md`. Contenus : docs/48 (objectif, révisé), docs/49 (banquier), docs/50 (boursier ; la correction 1990-1993 est son **§7**, appelée « §6 » dans `reprise.md` d'après le n° de la commande), docs/51 (game designer, chapitres 1994 et 1999, demandes D1-D12), docs/52 (UX). Contrat de chapitre v1 : `lot_11.md` §4, amendé au §4 ci-dessous (v2).
> Objectif : (1) le joueur traverse **1984 → 2003** (deux chapitres neufs, départs possibles en 1994 et 1999), choisit un **objectif** suivi par un **curseur** ; à partir de 1994 la Bourse « en direct » est **une seule famille, les actions individuelles** (exemples : Peugeot, L'Oréal…), et **l'or** entre au catalogue ; frais en agence / en ligne à l'écran, tracker CAC 40, euro, décor des années 1990 ; (2) export 0.8 après l'intégration 12-F.
> Hors périmètre : vie complète (docs/45), décès d'un parent, re-gel de 1984, génériques et or **avant 1994** (re-gel de la vague 2), création de partie, mort, étoiles, sauvegarde manuelle, tabac, export avant 12-F.

## 0. Décisions

### 0.1 Réponses du joueur du 09/12 (priment sur docs/51 et sur mes défauts)

| # | Réponse | Effet dans ce lot |
|---|---|---|
| J1 | Vitrine de 1999 = **l'éclatement de la bulle internet 2000-2002** ; le 11 septembre au mieux une notification sobre | §5.3 (B) : vitrine 2002-09, « un an après » 2003-09, `golden_boy` de 1999 réactivé |
| J2 | Mme Morel reprend le dossier en **mars 2002** | D8 accepté (socle, interface, ville) |
| J3 | **Indemnité de licenciement** (1 à 3 mois) et **gel des salaires 35 h** (1999-2002) à jouer | moteur (socle) + données 1989, 1994, 1999 |
| J4 | Curseur en **talon** sous la barre haute | docs/52 §2 tel quel |
| J5 | Titre acheté en agence, vendu en ligne : accepté | aucune règle de suivi par canal |
| J6 | R-MIROIR : écart face à Tata Livret ≤ **0,25 point** | tolérance de tous les tests de licenciement forcé (M4 du lot 11 clos) |
| J7 | **Plus de liste d'actions individuelles** : une famille « actions individuelles », exemples en sous-texte | §0.3 |
| J8 | **L'or** (matières premières, valeur phare l'or) comme famille de produits | §0.4 |

### 0.2 Arbitrage des demandes au moteur de docs/51 §4 (D2 n'existe pas dans docs/51)

| # | Décision | Où |
|---|---|---|
| D1 | **Accepté** : `temoins.json > jeanmi > plan.titre` (défaut `peugeot`). Le titre peut être une **série cachée** (`cache: true`, §0.3) | socle |
| D3 | **Refusé** (basique) : une seule phase. Licenciement 1994-1998 = −33 % sur 8 à 14 mois + indemnité ; le texte dit la dégressivité en mots | A |
| D4 | **Accepté** (J3) : `periode: [de, a]` sur un type de vie (gel 35 h) | socle |
| D5 | **Accepté** : `heritage.comparaison_succession` facultative (ticket à une colonne) | socle |
| D6 | **Accepté** : `banque.json > heritage` facultatif (aujourd'hui `banquier.gd` l. 420, 432, 700 plantent sans lui) | socle |
| D7 | **Accepté** : noms datés `elf` (TotalFinaElf 2000-03, Total 2003-05) et `bnp` (BNP Paribas 2000-05) dans `data/produits.json` ; + `Produits.court(id, a)` daté comme `nom` | socle |
| D8 | **Accepté** (J2) : `chapitre.json > banquier.relais {d, nom, portrait}` ; `Banquier.identite(a) -> {nom, portrait}` | socle → interface, ville |
| D9 | **Accepté** : noms « La Bourse pour tous », « L'euro et la bulle » dans `index.json` | socle |
| D10 | **Accepté (option)** : `chapitre.json > journal.prix_dates [[AAAA-MM, "1,10 €"]]` ; `Donnees.prix_journal(a)` | socle → interface |
| D11 | **Accepté sous la forme `sobre`** : une étape de `vitrine.json` avec `"sobre": true` ⇒ aucune bulle de voisin (passage, réactive) ce mois et le suivant, et `sobre` transmis au contenu (ville : Gazette sans animation de choc ; interface : aucune secousse) | socle → ville, interface |
| D12 | **Déjà fait** (vérifié : `banquier.gd` `_presentations_message`, notification sans pause) ; A et B le vérifient par test | — |

### 0.3 Actions individuelles génériques (J7) : décision du chef de projet, à confirmer par docs/55 et docs/53 sans bloquer

1. **À partir du chapitre 1994** seulement : un produit unique **`actions`** « Actions individuelles » (type `action`, défini dans le monde : `data/produits.json` + `periode_p1.json`), présenté par le banquier comme une famille (« acheter directement des actions d'entreprises cotées, par exemple Peugeot, L'Oréal, BNP ou Saint-Gobain »), champ `exemples` affiché en sous-texte, aucun détail par valeur. Série : une action représentative, bêta 1,1, `volSpe` 0,25, ancrage de départ `["1993-12", 300]` F (C, valeurs de docs/53 quand il arrive), dividendes = marché + `ecartDiv` 0.
2. **1984-1993 inchangés** (Elf, L'Oréal, Peugeot, Saint-Gobain, BNP, privatisation de Saint-Gobain, Jean-Mi 1987) : génériser avant 1994 changerait `test_reference_1984` (stratégies d'achat de `strategie_test.gd` l. 224, Peugeot de Jean-Mi, offre Saint-Gobain) → **incompatible avec le gel ; reporté au re-gel conscient de la vague 2 (C')**. La 0.8 montrera donc des titres nommés jusqu'en 1993 et la famille ensuite : écart assumé et dit au joueur.
3. Les titres nommés reçoivent `fin: "1993-12"` au catalogue : après cette date ils ne sont **plus achetables** ni présentés, mais une ligne détenue reste cotée, verse ses dividendes et se **vend** (tuile « détenu » dans le carnet, bouton VENDRE seul). Pas de conversion automatique (prix de revient, fiscalité).
4. **Séries cachées** : un produit de marché avec `cache: true` est coté mais n'existe ni au catalogue ni au carnet ; seul Jean-Mi peut le suivre (D1). Jean-Mi garde son récit : BNP (série existante) en 1998, France Télécom (série cachée définie par B) en 2000-2003. Les textes peuvent **nommer** une valeur comme exemple ou comme nouvelle (kiosque, voisins), jamais comme produit achetable.
5. France Télécom n'est plus un produit du joueur : NB4 devient un message daté de contexte (A).
6. Objectif « Faire fructifier » : `actions` compte comme **une ligne** : au-delà de 50 % du risqué, 3,5 points (docs/48) ; c'est la leçon de diversification (fonds, tracker). Titres : règles inchangées (`marin_ligne_max` s'applique à la ligne `actions`).

### 0.4 L'or (J8) : décision du chef de projet, valeurs C en attendant docs/53 (boursier) et docs/54 (banquier)

1. Produit **`or`** « L'or (pièces et lingots) », court « Or », famille matières premières, défini dans le monde (`data/produits.json`, `naissance` 1950-01). **Remplacé par §0.6** : présenté tôt dans **chaque** partie, dès 1984 (plus de NB6 ni d'AB6).
2. Moteur : produit de type `sicav` paramétré (comme le tracker, D6 du lot 11 ; l'interface le montre déjà) avec `suit: "or"` : sa valeur suit **le cours de l'or** (`series.json > or`, prix en € par once, fin d'année ; `or_mensuel` facultatif), interpolé géométriquement **sans tirage aléatoire** (aucune série existante ne bouge). `entree` 5 % (prime et commission, C), `gestion` 0, aucun dividende, ni PEA ni assurance-vie, canal sans effet.
3. Fiscalité à la vente : **taxe forfaitaire** sur le prix de vente (7 % jusqu'en 1995, 7,5 % dès 1996 avec la CRDS ; C, `regles.json > metaux`), à la place de l'impôt sur les plus-values.
4. Valeurs provisoires (C, € par once, fin d'année, calculées sur l'once en dollars et le change de fin d'année) : 1983 486, 1984 452, 1985 377, 1986 385, 1987 394, 1988 379, 1989 354, 1990 302, 1991 279, 1992 280, 1993 352, 1994 312, 1995 289, 1996 295, 1997 265, 1998 247, 1999 289, 2000 295, 2001 313, 2002 330, 2003 331. Remplacées par docs/53 (série 1950-2025, mensuels 1994-2003) **sans changer le code**.
5. Objectif : taux attendu de l'or = INF + 0 − entrée étalée sur 5 ans (rendement réel de long terme ≈ 0, C) ; l'or compte dans la part risquée (PR). À confirmer par docs/55.

### 0.5 Autres décisions

| # | Décision |
|---|---|
| E1 | `test_reference_1984` **inchangé**, bloquant pour toutes les branches **sauf `lot/12-accueil`** (§0.6 : re-gel conscient). Seules exceptions tolérées dans `data/chapitres/1984/**` : la clé `"objectif": "toit"` sur P2C et le bloc « VOTRE OBJECTIF » de `intro.json` (objectif-L) ; si l'une bouge la référence : point d'arrêt. |
| E2 | Correction du marché 1990-1993 (docs/50 §7.2) dans 12-objectif (dev-logique) : ancrages, `moisCrise` 1992-09 → 1992-08, étape SME de la vitrine 1989 déplacée en **1992-08** (courbe 1992-05/07/08), notification sans pause 1992-09 « Le oui l'emporte à 51 % : la Bourse rebondit », `moments` 1992-09 → 1992-08 ; Golfe 1 965 / 1 690 / 1 472 et 09/1991 = 1 880,6 se recalculent seuls ; le texte « un an après » du Golfe reste vrai (1 880,6 < 1 965 : à revérifier par le test). |
| E3 | J6 de 1989 (M5 du lot 11) : repère de cartes de Christine ramené à **5 à 7** (mesure 5,4) ; aucune carte ajoutée. |
| E4 | `regles.json > impots` : `pea5` **10 %** de 1998 à 2004, 11 % dès 2005 (docs/49 §4.4) ; aucun effet avant 1998. |
| E5 | Nom du tracker : « Tracker CAC 40 » de 2001-01 à 2004-12, puis « ETF CAC 40 » (nom daté) ; nom de marque jamais affiché (docs/52 Q2). Fiche du courtage en ligne sans « seul » : « … La décision vous revient. » (Q3). Écran beige à la fenêtre : décor daté seul (Q5). |
| E6 | Panneau du curseur : l'hypothèse affichée est celle de docs/48 révisé (`objectifs.json`), pas « emprunt d'État + 3 pts » (maquette périmée de docs/52 §2.6). |
| E7 | Pas de pause en plus pour l'or et les actions génériques au-delà du budget : A et B retirent un créneau (ordre de docs/51) si la mesure dépasse 26 pauses. |

### 0.6 Accueil des produits (joueur, 09/12 au soir, verbatim en fin de docs/10) : prime sur §0.4.1 et sur les `quand` de docs/51

Demande : « introduire l'or assez tôt dans les parties » ; aucun produit à date fixe ; quelle que soit la date de départ, le joueur voit la pop-up de **chaque** produit.

Constat (code lu, `banquier.gd` l. 245-273) : les présentations sont déjà relatives au début du chapitre, et un « rattrapage » existe, mais il est propre à chaque chapitre (`banque.json > rattrapage`, liste partielle, une tous les 2 mois sur 24 mois) et ne couvre pas les produits qu'un chapitre déclare à un `quand` lointain (SCPI au mois 14, PEA au mois 17 pour une partie qui part en 1994). Décision :

1. **Règle d'accueil, unique et du monde** (`regles.json > accueil`) : au départ **et à chaque passage de chapitre**, tout produit **disponible** à cette date (`naissance` ≤ date, `fin` non passée, ni `cache`) et **pas encore présenté** entre dans une file, dans l'**ordre pédagogique** du monde ; un produit par mois à partir du mois 1, file vidée en **12 mois au plus** ; jamais deux pauses de la banque le même mois ; les dates entrent dans l'anticipation de la cadence (`dates_connues`).
2. Ordre pédagogique par défaut (docs/55 peut le changer, en données) : livret, pel, **or**, emprunt, av, sicav, actions (ou les titres nommés avant 1994, en une seule présentation comme B3), pea, scpi, etf_cac40 ; sans pause (notification) : sicav_monetaire, courtage_en_ligne.
3. Texte : la présentation que le chapitre déclare pour ce produit (son `quand` est alors **ignoré** si le produit est né avant le début du chapitre), sinon la présentation du monde (`produits.json > <id>.presentation {titre, texte, ticket, plus}`, neuve, écrite pour l'or et les actions d'après docs/54), sinon la fiche (R_ actuel).
4. Produits nés **pendant** la partie (PEA 1992, courtage en ligne 1998, tracker 2001…) : présentés au `quand` du chapitre s'il en déclare un, sinon au mois qui suit leur naissance.
5. 1984 : la suite D01-D07 de Gérard (déjà relative au départ) reste ; l'or y entre par la file d'accueil (vers le 3e mois). Le bloc `rattrapage` des chapitres disparaît (contrat v2 : clé refusée).
6. **L'or dès 1984 change la partie de référence** → **re-gel conscient de `test_reference_1984`** dans ce lot (procédure de `feuille_de_route_v3.md` §4) : commit 1 = mécanique d'accueil avec l'or absent, référence **identique** (preuve de non-régression) ; commit 2 = or présent, référence régénérée + journal `docs/lots/reference_1984.md` (chaque écart expliqué). Les actions génériques avant 1994 restent pour la vague 2 (second re-gel, déjà prévu avec la vie complète).
7. Ce travail est une branche à part, **`lot/12-accueil`**, faite par l'agent du socle **après** la fusion de `lot/12-socle` (S1-S4 inchangés).
- **CA-AC1** : départs 1984, 1989, 1994, 1999 (200 graines chacun) : chaque produit disponible au départ est présenté (pop-up ou notification) dans les 12 premiers mois, dans l'ordre ; l'or l'est avant le 6e mois ; jamais deux pauses de la banque le même mois ; Gérard 1984 → 2003 : `actions` présentée dans les 12 mois qui suivent 01/1994.
- **CA-AC2** : commit 1 : `test_reference_1984` identique ; commit 2 : référence régénérée, journal écrit, toutes les différences expliquées par l'or (pause, achat de la stratégie) ; je valide le journal avant la recette (point d'arrêt).
- **CA-AC3** : mesures de 1984 et 1989 (pauses, cartes, titres) relancées et dans les tolérances proposées, que je valide.

## 1. Branches, worktrees, agents

| Branche (worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\…`) | Créée depuis | Agent (base de connaissances) | dev-j |
|---|---|---|---|
| `lot/12-socle` (`lot12-socle`) | `main` maintenant | dev-logique (`dev-logique.md`) | ≈ 4 |
| `lot/12-a` (`lot12-a`) | `main` maintenant | dev-logique, instance A (`dev-logique_1994.md`, neuve) | ≈ 7,5 |
| `lot/12-b` (`lot12-b`) | `main` maintenant | dev-logique, instance B (`dev-logique_1999.md`, neuve) | ≈ 8,5 |
| `lot/12-accueil` (`lot12-accueil`) | `main` **après fusion du socle** | l'agent du socle, qui continue (`dev-logique.md`) | ≈ 3,5 |
| `lot/12-objectif` (`lot12-objectif`) | `main` **après fusion du socle** | dev-logique, instance objectif (`dev-logique_objectif.md`, neuve), puis dev-interface (étape I2) | ≈ 5 + 4 |
| `lot/12-interface` (`lot12-interface`) | `main` **après fusion du socle** | dev-interface (`dev-interface.md`) | ≈ 4 |
| `lot/12-decor` (`lot12-decor`) | `main` **après fusion du socle** | dev-ville (`dev-ville.md`) | ≈ 6,5 |

```
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot12-socle -b lot/12-socle main
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot12-a -b lot/12-a main
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot12-b -b lot/12-b main
# après la fusion de lot/12-socle dans main :
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot12-accueil -b lot/12-accueil main
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot12-objectif -b lot/12-objectif main
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot12-interface -b lot/12-interface main
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot12-decor -b lot/12-decor main
```

**Experts (en parallèle du créneau 1, non bloquants : les défauts du §0 s'appliquent en attendant)** :
- **docs/53 boursier** : série du cours de l'or 1950-2025 (fin d'année, € par once, francs convertis ; certitude) et fins de mois 1994-2003 ; paramètres de la série `actions` (bêta, volatilité propre, ancrage) ; avis sur `cache` pour France Télécom 1999-2003 (ancrages € ×6,55957 → F).
- **docs/54 banquier** : l'or pour un particulier français 1950-2026 (napoléon, lingot, prime, frais d'achat et de vente, taxe forfaitaire et option plus-values par date, anonymat, emprunt Pinay indexé sur l'or à signaler pour plus tard) ; textes de présentation (≤ 60 mots) de la famille « actions individuelles » et de l'or ; fiche de l'or (≤ 30 mots).
- **docs/55 game designer** : conséquences des actions génériques et de l'or (Jean-Mi, titres, objectif, ordre et espacement de la file d'accueil §0.6, plan de génériser 1984-1993 au re-gel), vitrine « bulle » de 1999 (relire §5.3 ci-dessous), taux attendu de l'or.
- Ce qu'ils changent arrive par les données (A, B, socle ou objectif-L selon le fichier) avant la recette de la branche concernée, sinon à 12-F.

## 2. Ordre de lancement (2 actifs, 3 au plus)

| Créneau | Actifs | Condition de fin |
|---|---|---|
| 1 | **socle ∥ A ∥ B** (+ 3 experts courts) | socle : OK du testeur (recette courte) → fusion dans `main` |
| 2 | A ∥ B (phase 2 après `git merge main`) ∥ **accueil** (agent du socle) | accueil : OK du testeur → fusion dans `main` (re-gel) |
| 3 | A ∥ B (phase 3 : `git merge main`, calibrage final avec l'accueil) ∥ **objectif-L** | A, B : remise au testeur |
| 4 | **interface** ∥ objectif-L (suite, `git merge main` avant sa remise : nouvelle référence de 1984) ; recettes A puis B | objectif-L remis |
| 5 | **objectif-I** (même branche, après `git merge lot/12-interface` une fois celle-ci OK) ∥ **décor** ; corrections A/B | remises |
| 6 | **12-F** : intégration, recette complète, série de captures, exe + APK, export 0.8 | |

- **A et B, phase 1** (sans le socle) : tout ce qui ne dépend pas des clés neuves : `foyer.json`, `projets.json`, `intro.json`, `rue.json` (hors Jean-Mi), `titres.json`, `vitrine.json`, `krach.json`, `chapitre.json` (hors `banquier.relais`, `journal.prix_dates`), `evenements_vie.json` (hors `indemnite_mois`, `periode`), textes. **Phase 2** (après fusion du socle dans `main` puis `git merge main` dans la branche, fait par le coordinateur) : `banque.json` (actions, or, héritage), `temoins.json` (plan.titre), `marche.json`, clés neuves, tests. **Phase 3** (après fusion de `lot/12-accueil`) : calibrage des pauses et des cartes avec la file d'accueil (premiers 12 mois chargés : pas de créneau de carte ni de choix de projet les mois de la file si la mesure dépasse 26 pauses). Les tests du contrat peuvent être rouges entre deux phases : seul l'état remis compte.
- `lot/12-interface` d'abord, `lot/12-objectif` ensuite pour dev-interface (même agent, deux branches successives : aucun conflit).

## 3. Carte de propriété (tout fichier absent est interdit ; chemins relatifs à `godot/`)

| Fichiers | Propriétaire |
|---|---|
| `scripts/logique/**` (dont `etat_partie.gd`, `banquier.gd`, `quartier.gd`, `produits.gd`, `donnees.gd`, `marche.gd`, `strategie_test.gd`), `scripts/partie.gd`, `data/produits.json`, `data/periode_p1.json`, `data/series.json`, `data/regles.json`, `data/chapitres/index.json` (noms), `data/chapitres/1989/**`, `tests/niveaux.txt`, `tests/test_contrat_chapitres.gd`, `tests/donnees/**`, tests logiques existants touchés, `tests/test_socle12.gd` (neuf) | **socle** (puis rendus) |
| `scripts/logique/banquier.gd`, `cadence.gd`, `strategie_test.gd`, `data/regles.json`, `data/produits.json`, `data/series.json`, `data/chapitres/1984/banque.json`, `1989/banque.json`, `tests/test_reference_1984.gd` **et ses valeurs** (re-gel), `tests/test_accueil.gd` (neuf), tests logiques touchés par le re-gel, `docs/lots/reference_1984.md` (neuf) | **accueil** (après le socle). Un besoin dans un autre fichier de `scripts/logique/` (ex. `etat_partie.gd`) : point d'arrêt, je l'attribue |
| `data/chapitres/1994/**`, `tests/test_chapitre_1994.gd` (neuf) | **A** |
| `data/chapitres/1999/**`, `tests/test_chapitre_1999.gd` (neuf) | **B** |
| `scripts/logique/objectifs.gd` (neuf, `class_name Objectifs`), `data/objectifs.json` (neuf), `scripts/logique/**` **sauf les fichiers de l'accueil**, `partie.gd`, `data/periode_p1.json`, `data/chapitres/1989/**`, `data/chapitres/1984/projets.json` et `1984/intro.json` (E1 seulement), `data/chapitres/1989/vitrine.json`, `tests/test_objectifs.gd` (neuf), tests logiques touchés | **objectif-L** (après le socle) |
| `scripts/ui/**`, `scripts/principal.gd`, `project.godot`, `scripts/outils/**` (scénarios hors ville), `data/pixel/ui/icones.txt`, `capture.ps1`, `capture_interface.ps1`, `tests/test_interface.gd`, `test_partie.gd`, `test_ecran.gd` | **interface** puis **objectif-I** (même agent, successif) |
| `scripts/ville/**`, `sequences.gd`, `juice.gd`, `scripts/pixel/**`, `data/themes/**` (dont `1990.json` neuf), `data/pixel/**` hors `ui/icones.txt` (dont `ville/morel.txt` neuf), `data/chapitres/index.json` (**ligne `themes` seulement**), `scenarios/ville.gd`, `tests/test_rue*.gd`, `capture_ville.ps1` | **décor** |
| `tests/recette/**`, `docs/lots/lot_12_recette.md` | testeur |

Interdits à tous : `tests/test_reference_1984.gd` et ses valeurs ; `data/chapitres/1984/**` hors E1 ; un fichier d'une autre colonne. Point d'arrêt sinon (compte rendu avec la signature voulue).

## 4. Interfaces et contrat v2 (figés avant le lancement)

### 4.1 Contrat de chapitre v2 (amendements à `lot_11.md` §4 ; je recopie le tout dans `docs/lots/contrat_chapitre.md` à la fusion du socle)

Clés acceptées en plus (D7 du lot 11 : tout le reste reste refusé) :
- `chapitre.json` : `banquier.relais {d: "AAAA-MM", nom, portrait}` ; `journal.prix_dates [[AAAA-MM, texte]]`.
- `banque.json` : `heritage` facultatif ; `heritage.comparaison_succession` facultative.
- `evenements_vie.json > types.<id>` : `periode [AAAA-MM, AAAA-MM]` ; `revenu[0].indemnite_mois [min, max]` (gain unique au mois de l'événement, en mois de salaire) ; jeton de texte `{indemnite}`.
- `vitrine.json > etapes[i].sobre` (booléen) ; `courbe` à mois non consécutifs.
- `temoins.json > jeanmi > plan.titre`.
- `marche.json > produits.<id>.cache` (booléen) pour un produit neuf ; ancrages dans la **devise du produit** (F pour les titres de P1 : un cours en euros se multiplie par 6,55957).
- C4 : un produit dont `fin` est passée ne peut pas être présenté ; un produit `cache` ne peut ni être présenté ni figurer au carnet.

### 4.2 Socle → tous (signatures)

```
Produits.court(id: String, a: int) -> String              # nom court daté, même règle que Produits.nom
Produits.achetable(id: String, a: int) -> bool            # faux après « fin » ou si cache
Banquier.identite(a: int) -> Dictionary                   # {"nom": "M. LEFRANC", "portrait": "lefranc"} ; relais à sa date
Donnees.prix_journal(a: int) -> String                    # journal.prix, ou prix_dates à la date
# Contenu d'une étape de vitrine ou de notification de marché : c["sobre"] = true si l'étape l'est
# Événement de revenu : n["revenu"] = {"pct", "jusqua", "indemnite": montant €}  (indemnite 0 si aucune)
# Catalogue : "fin": "AAAA-MM" (titres nommés : 1993-12) ; "exemples": ["Peugeot", "L'Oréal", "BNP", "Saint-Gobain"] (actions)
# Or : produit "or" (type "sicav", "suit": "or", "famille": "or", "entree" 5, "gestion" 0, "pea" false)
```

### 4.3 Objectif-L → objectif-I

```
config["objectif"] : "" | "dormir" | "toit" | "fructifier"     # "" par défaut (tests, anciennes sauvegardes) : rien n'est affiché
Partie.choisir_objectif(id: String) -> void                    # après COMMENCER de l'intro ; entrée d'historique ; recalcul
Partie.objectif_change(etat: Dictionary)                       # signal : fin de mois et après chaque décision résolue
Objectifs.choix(e: EtatPartie) -> Array                         # 3 × {id, nom, texte, regarde, picto} (toit : {montant}, {date} rendus)
Objectifs.etat(e: EtatPartie) -> Dictionary                     # {} si aucun objectif ; sinon :
  {id, nom, picto, position: float 0-100, zone: "rouge"|"orange"|"vert"|"grace"|"ecarte"|"rodage",
   libelle, constats: [{ok: bool, texte}], cible: String (toit, sinon ""), phrase, hypotheses, rodage_jusqua: int}
# Notification : {"type": "objectif", "source": "maison", "pause": false, "titre", "texte", "objectif": id, "zone"}
# Bilan : bilan["objectif"] = {id, nom, verdict: "atteint"|"en_partie"|"manque", mois_vert, mois_comptes, phrase,
#         etapes: [{annee, etat: "atteinte"|"manquee"|"ecartee"}]}  (absent si aucun objectif)
# Carte de passage : contenu["objectif_ligne"] (String, "" si aucun)
```

## 5. Tâches et critères d'acceptation

### 5.1 Socle (dev-logique), `lot/12-socle`, ≈ 4 dev-j

1. **S1 demandes au moteur** D1, D4, D5, D6, D7 (+ `Produits.court`), D8, D9, D10, D11 (`sobre`), indemnité (`indemnite_mois`, **sans tirage aléatoire de plus** : montant tiré de l'un des nombres déjà tirés), R-MIROIR de l'indemnité (les témoins la reçoivent).
2. **S2 actions génériques** (§0.3) : produit `actions` (monde), `fin` des titres nommés, `cache`, `Produits.achetable`, ordres refusés après `fin` (vente permise), `StrategieTest` : après `fin`, ses achats d'actions vont sur `actions` (**rien ne change avant 1994**).
3. **S3 or** (§0.4) : `series.json > or`, `regles.json > metaux`, `suit: "or"` dans `marche.gd` (sans tirage), taxe forfaitaire à la vente, produit `or` au catalogue (`naissance` 1950-01, aucune règle qui l'interdise avant 1994 ; sa présentation viendra de `lot/12-accueil`), valeurs de l'or dès 1983 (§0.4.4).
4. **S4** contrat v2 dans `test_contrat_chapitres` (§4.1) ; `tests/niveaux.txt` : `test_chapitre_1994 lourd 1994`, `test_chapitre_1999 lourd 1999` ; données 1989 : `indemnite_mois [1, 3]` sur le licenciement ; tolérance R-MIROIR 0,25 point (J6) ; repère de cartes de Christine 5 à 7 (E3) ; `pea5` (E4).
- **CA-S1** : `test_socle12` couvre chaque demande : Jean-Mi suit `plan.titre` (bnp et une série `cache` d'essai) ; un type à `periode` n'est jamais tiré hors période (1 000 graines) ; chapitre sans héritage et héritage sans comparaison jouables de bout en bout ; `Produits.nom/court("elf", 2001-01)` = TotalFinaElf ; `Banquier.identite` change à la date du relais ; `prix_journal` ; étape `sobre` : 0 bulle de voisin ce mois et le suivant, `c["sobre"]` présent ; indemnité versée une fois, au joueur et aux 3 témoins.
- **CA-S2** : après 1993-12, un achat d'`elf` est refusé avec un message, une vente acceptée, le dividende versé ; `actions` achetable dès 1994-01 une fois présenté ; aucun produit `cache` dans `Banquier.produits_vus` ni dans le carnet.
- **CA-S3** : la valeur de `or` suit `series.json > or` à 0,1 % près aux fins d'année ; achat à 5 % d'entrée, vente taxée au taux de la date ; **aucun cours existant ne change** (indice et titres 1978-2003 identiques au bit à `main` sur les squelettes ouverts).
- **CA-S4** : `test_reference_1984` identique ; `test_contrat_chapitres` vert sur les 4 chapitres et rouge (message clair) sur un chapitre d'essai par clé neuve mal formée ; R-MIROIR ≤ 0,25 point (si non tenu : point d'arrêt, je tranche) ; `tests.ps1 -Niveau branche -Chapitre 1989` vert, ≤ 300 s.

### 5.2 Équipe A (dev-logique A), `lot/12-a` : chapitre 1994-1998, ≈ 7,5 dev-j

Contenu = **docs/51 §2**, avec ces écarts (priment) :
- **Actions** : NB1 présente **`actions`** (titre « ACTIONS INDIVIDUELLES », texte banquier fourni par docs/54, sinon : « Acheter des actions en direct, c'est devenir copropriétaire d'une entreprise : Peugeot, L'Oréal, BNP… Dividendes possibles, mais une seule entreprise peut chuter seule. Chaque ordre coûte 1,3 %, au moins 50 F. »). `ordre_carnet` sans titres nommés (`actions` à leur place, puis `or`). Aucun `catalogue.json` pour France Télécom : NB4 devient un **message daté** de contexte (12/1997, sans produit).
- **Or** : **aucune présentation** dans le chapitre (§0.6 : la file d'accueil du monde la fait). **Accueil (§0.6)** : pas de bloc `rattrapage` ; NB1 (actions), NB2 (SCPI), NB3 (PEA) restent comme **textes** (leur `quand` ne joue plus pour une partie qui part en 1994) ; seuls les produits nés pendant le chapitre gardent un `quand` utile (NB5, 11/1998).
- Licenciement : −33 % sur 8 à 14 mois, `indemnite_mois [1, 3]`, texte qui dit la dégressivité en mots et `{indemnite}`. Chômage partiel −15 %, 2-5 mois (docs/51).
- Pas d'`heritage` (D6). Jean-Mi : `plan.titre` « bnp » (série existante, toujours cotée). Fiche NB5 : « … La décision vous revient. » (E5).
- `intro.json` : bloc VOTRE OBJECTIF de docs/48 §1 ; P2C `"objectif": "toit"`.
- `marche.json` : segment 1994-01 → 1998-12, graine 19940101, `ancragesIndice` de docs/50 §1.1 (60 mois ; clé déjà fusionnée par `Donnees`, vérifié) ; ancrages de `bnp` (docs/50 §4.2 : ajusté × 2 × 6,55957 → F) et des titres nommés encore détenus (docs/50 §4.4 : L'Oréal, Saint-Gobain 12/1998 ; Elf et Peugeot sur l'indice) ; l'or et `actions` n'ont pas d'ancrage ici.
- **CA-A1** : `test_contrat_chapitres` vert ; textes dans les longueurs, aucun prénom en dur, `_certitude` partout.
- **CA-A2** (200 graines P-REF, départ Christine 1994 et Gérard 1984 → 1998) : cartes 7 à 10, pauses 22 à 26, fréquences de revenu à ± 20 %, jamais deux effets négatifs actifs, R-MIROIR ≤ 0,25 point, mariage selon la table ± 7 points ; chaque titre entre 3 % et 25 % (valeurs retenues imprimées).
- **CA-A3** : signes de `{variation}` conformes (krach 1994-09, Asie 1997-10, Russie 1998-08/09) ; « un an après » 1995-09 négatif ; Jean-Mi derrière Tata d'au moins 10 % en 12/1998 ; 8 passages Jean-Mi, 5 ★.
- **CA-A4** : aucun titre nommé présenté ni achetable ; `actions` et `or` présentés une fois (Gérard et Christine) ; NB5 (11/1998) sans pause et ouvre le canal en ligne (D12) ; toit : Christine sans P1C ni actions atteint l'apport sur ≥ 60 % des graines, avec P1C sur ≤ 30 %.
- **CA-A5** : `test_reference_1984` identique ; `tests.ps1 -Niveau branche -Chapitre 1994` vert.

### 5.3 Équipe B (dev-logique B), `lot/12-b` : chapitre 1999-2003, ≈ 8,5 dev-j

Contenu = **docs/51 §3**, avec ces écarts (priment) :
- **Vitrine = la bulle internet (J1)** :
  - 2000-11 « Les valeurs internet plongent » (notification, docs/51) ; 2001-08 notification « La Bourse glisse » ;
  - **2001-09 « 11 septembre » : notification sans pause, `"sobre": true`**, texte de docs/51 ; aucun passage de voisin en 2001-09 et 2001-10 ;
  - 2002-07 « La confiance s'effondre » (notification) ;
  - **2002-09 vitrine à pause** « La bulle a éclaté » : texte « Internet, télécoms, médias : la nouvelle économie a fondu. Fin septembre, l'indice est à {indice} points, moins de la moitié de son niveau de l'été 2000. » ; `courbe` ["2000-08", "2001-09", "2002-09"] (6 625 / 4 079 / 2 777) ; mention « Fins de mois seulement : entre deux, la Bourse a fait des allers-retours. » ; leçon « Une bulle ne se reconnaît qu'après coup : on ne place en actions que l'argent qui peut attendre des années. » ;
  - 2003-03 « La guerre en Irak » (notification).
  - `krach.json` : `mois_krach` **2002-09**, `mois_un_an_apres` **2003-09**, titre « LA BULLE, UN AN APRÈS », texte « Un an après, la Bourse a regagné du terrain depuis septembre 2002, sans retrouver ses sommets. Personne ne sait d'avance quand une baisse s'arrête. » (3 135 > 2 777 : signe positif vérifié par le test).
  - `titres.json` : `golden_boy` réactivé, « Le déserteur de la bulle » / « La déserteuse de la bulle », pourquoi « Vendu au creux de 2002 : la reprise de 2003 s'est faite sans vous. », `vente_apres_krach` 0,5, `fenetre_vente_krach` [2002-09, 2003-03] ; `marin` « Le flegmatique de la bulle » / « La flegmatique de la bulle ». Chaque titre 3 % à 25 % (plus d'exception).
  - `moments` : 1999-12, 2000-04, 2001-01, 2001-09, 2002-09, 2003-09, 2003-12. Créneau AT10 ramené à 2003-04 → 2003-07 (pas le mois avant 2003-09).
- **Actions** : AB1 présente `actions` (texte de A ; Gérard l'a déjà vue en 1994 : rattrapage seulement pour Christine). **France Télécom = série cachée** dans `marche.json` (`cache: true`, `dispo` 1999-01, ancrages docs/50 §4.3-4.4 en F : 12/1999 ≈ 115 €, 03/2000 180 €, …, 06/2003 21,36 €) ; Jean-Mi `plan.titre` « france_telecom ». Aucun titre nommé présenté.
- `marche.json` : segment 1999-01 → 2003-12, graine 19990101, `ancragesIndice` de docs/50 §1.1 (60 mois), ancrages de `bnp` (docs/50 §4.2) et des titres nommés encore détenus (docs/50 §4.3-4.4, en F).
- **Or** : **aucune présentation** dans le chapitre (§0.6). **Accueil** : pas de bloc `rattrapage` ; AB1-AB4 restent comme textes ; AB2 (courtage en ligne, né en 1998) devient une notification de la file pour un départ en 1999 ; seul AB5 (tracker, né en 2001) garde un `quand` utile.
- **Tracker** : `catalogue.json` `etf_cac40` (type `sicav`, `entree` 0, `gestion` 0,25, `courtage` true, `pea` true, `naissance` 2001-01, `nom` daté [["2001-01", "Tracker CAC 40"], ["2005-01", "ETF CAC 40"]], `court` idem) ; AB5 comme docs/51.
- **Revenus** : licenciement −30 %, 5 à 12 mois, `indemnite_mois [1, 3]` ; **`gel_35h`** (docs/51 §3.9 : 8 %/an, `periode` ["1999-01", "2002-12"], −1,5 % permanent) ; autres types comme docs/51.
- **Mme Morel** : `banquier.relais {"d": "2002-03", "nom": "MME MOREL", "portrait": "morel"}` + message daté 2002-03 de docs/51 (option D8, retenue).
- `journal.prix` « 7 F », `prix_dates` [["2002-01", "1,10 €"]]. Donation 2000-04 sans `comparaison_succession` (D5). Fiche AB2 sans « seul » (E5). `intro.json` et P2C comme A.
- Sur la branche, Gérard 1984 → 2003 traverse le **squelette** 1994 (ouvert pour les tests) ; la vraie suite 1994 → 1999 est vérifiée à 12-F.
- **CA-B1** à **B5** : comme CA-A1 à A5 transposés (départ Christine 1999, Gérard 1984 → 2003 ; Jean-Mi derrière Tata d'au moins 10 % en 12/2003 ; « un an après » 2003-09 positif ; aucune bulle de voisin en 2001-09/10 ; aucun ETF avant 2001-01, aucun ordre en ligne avant AB2 ou NB5, aucun euro fiduciaire avant 2002-01 ; montants 2002-2003 affichés ronds : 1 100 €, 750 €, 3 000 €, 8 000 €, 22 000 € ; `Banquier.identite(2002-03)` = Mme Morel ; gel 35 h jamais hors 1999-2002).

### 5.4 Objectif-L (dev-logique), `lot/12-objectif` étape L, ≈ 5 dev-j

1. **O1** moteur de docs/48 (§2, §3, §4.2, §4.3) : `Objectifs`, `data/objectifs.json` (taux, seuils, messages, hypothèses), sauvegarde (migration douce : champ absent → ""), contrat §4.3 ; taux attendus de `actions` (une ligne), `or` (§0.4.5), tracker.
2. **O2** E1 : P2C de 1984 et 1989 `"objectif": "toit"`, bloc VOTRE OBJECTIF des intros 1984 et 1989.
3. **O3** E2 : correction du marché 1990-1993 et vitrine 1989 ; mesures de 1989 relancées (tolérances proposées dans le compte rendu, validées par moi).
- **CA-O1** : les CA 1 à 10 bis de docs/48 §6, en tests nommés dans `test_objectifs` (neutralité du marché : série de positions identique avec krach doublé et sans krach ; aucun effet de jeu : même patrimoine, écart, titre, humeur pour les 3 objectifs ; grâce « Coup dur encaissé » ; ≤ 1 notification par 3 mois, aucune les 3 premiers mois, aucune pause ; balayage des messages sans nom de produit ni prénom).
- **CA-O2** : `test_reference_1984` identique ; `config.objectif` "" ⇒ résultats de tous les tests existants inchangés.
- **CA-O3** : vitrine 1989 : étape SME en 1992-08 avec un `{variation}` négatif, notification 1992-09 positive ; Golfe −14,0 % puis −12,9 % ; « un an après » du Golfe toujours sous juillet 1990 ; `-Niveau branche -Chapitre 1989` vert.

### 5.5 Interface (dev-interface), `lot/12-interface`, ≈ 4 dev-j, puis Objectif-I (même agent), `lot/12-objectif` étape I, ≈ 4 dev-j

`lot/12-interface` (docs/52 §3, §4 ; §0.3, §0.4) :
1. **I1 canal** : sélecteur « EN AGENCE / EN LIGNE » (docs/52 §3) pour `actions`, titres nommés détenus, tracker ; relevé de décembre « dont en agence · en ligne ».
2. **I2 tracker** : fiche, mention pédagogique, cadre « hypothèse » (docs/52 §4).
3. **I3 actions génériques** : tuile et fiche « ACTIONS INDIVIDUELLES » avec la ligne d'exemples ; titres nommés après `fin` : tuile « détenu », VENDRE seul, absents sinon ; aucun produit `cache` affiché.
4. **I4 or** : tuile (famille or, picto lingot 32 × 32 et 16 × 16), fiche (pas de critère « revenus », frais d'entrée, taxe à la vente), ordre sans sélecteur de canal.
5. **I5** noms datés à l'écran (`Produits.nom/court(id, a)` partout où un nom de produit s'affiche) ; `Banquier.identite(a)` dans `Noms` et `Portrait` (portrait `morel_*` s'il existe, sinon repli `lefranc_*`, sans erreur) ; `Donnees.prix_journal(a)` ; `c["sobre"]` : aucune secousse ni effet sur la modale ou la notification.
- **CA-I1** à **I5** : captures `banque_canal` (achat, vente), `fiche_tracker`, `carnet_1995` (actions, or, titres nommés détenus), `fiche_or`, `banquier_2002` (nom Mme Morel), au PC 1920 × 1080 et 1440 × 648 ; avant 1998 l'ordre est identique au pixel à `main` (capture `banque_ordre`) ; `test_interface` vert ; aucune erreur de script.

Objectif-I (après objectif-L remis **et** `lot/12-interface` OK, fusionnée par le coordinateur dans `lot/12-objectif`) : écran de choix (docs/52 §1), talon et panneau (§2, hypothèses de `objectifs.json`, E6), notification (§2.7), bloc de fin et ligne de passage (§5), icônes (§1.5).
- **CA-I6** : captures `objectif_choix`, `objectif_talon` (3 zones + grâce + écarté), `objectif_panneau`, `fin_objectif` (atteint, en partie, manqué ; PC serré et téléphone) aux 3 formats ; rien hors écran, cibles ≥ `cible_min` ; jamais à la reprise ; sans objectif (`""`) les captures existantes ne changent pas (notifications à leur place).

### 5.6 Décor (dev-ville), `lot/12-decor`, ≈ 6,5 dev-j

docs/52 §6 en entier (thème « 1990 », 0 couleur ajoutée, variantes datées, véhicules V1-V5, B1-B6, O, P, L), ligne `themes` de `index.json` `{ "de": "1994-01", "theme": "1990" }`, **Mme Morel** (grille `data/pixel/ville/morel.txt` : portrait 48 × 48 aux mêmes expressions que `lefranc` + figurine à la fenêtre et devant la banque, choisie par `Banquier.identite(a)["portrait"]`), **`sobre`** : Gazette sans animation de choc, bâtiment média éteint en noir le temps de la notification ; personnages du foyer selon les profils 1994 et 1999 (âges de docs/51).
- **CA-V1** : `RUE theme=1990 couleurs_hors_palette=0 ancres_identiques=oui` ; `rue_theme_1980` identique à `main` au pixel ; captures `rue_theme_1990` (jour, nuit, orage, hiver), `rue_1990_euro` (01/2002), `rue_1990_pub` (une par affiche), `rue_morel` (2002-03), `rue_sobre` (2001-09).
- **CA-V2** : changement de thème derrière la carte de passage de 01/1994 ; départ direct 1994 et 1999 en thème « 1990 » ; aucune erreur de script ; `test_rue` vert.

## 6. Recettes (testeur)

| Passage | Quoi | Type |
|---|---|---|
| R12-socle | CA-S1 à S4, `-Niveau branche -Chapitre 1989` | courte, tout de suite (elle débloque le créneau 2) |
| R12-A, R12-B | CA-A / CA-B, `-Niveau branche -Chapitre <id>`, `capture_interface.ps1 -Etape chapitre -Chapitre <id>` au PC (relecture des textes : débordement, jeton, genre) | courtes |
| R12-C | `lot/12-objectif` (= interface + objectif-L + objectif-I) puis `lot/12-decor` : CA-O, CA-I, CA-V, captures ciblées aux 3 formats | une recette groupée, courte |
| 12-F | `lot/12-integration` (A, B, objectif, décor fusionnés `--no-ff` depuis `main`) : `tests.ps1 -Recette -Delai 700` (seul Godot actif), Gérard 1984 → 2003 et départs 1984, 1989, 1994, 1999 joués bout à bout avec lecture des erreurs, raccord du marché 12/1998 (C3) et de France Télécom, « parcours de chapitre » 1994 et 1999 aux 3 formats, série complète de captures, exe + APK | complète, une fois |

KO limité à : test rouge, erreur de script, chiffre faux, contrat ou sauvegarde cassés, pédagogie fausse, information cachée ou illisible, hors périmètre. Le reste → liste de peaufinage. Corrections à 12-F : par le propriétaire du fichier, sur `lot/12-integration`.

## 7. Calendrier et consommation

| | Avant les demandes du 09/12 | Avec (actions génériques, or, indemnité, gel 35 h, Mme Morel, bulle) |
|---|---|---|
| dev-j de la vague 1 | ≈ 31 | **≈ 44** (socle 4, accueil 3,5, A 8, B 9, objectif-L 5, interface 4 + 4, décor 6,5) |
| Lancements d'agents (vague 1 + 12-F) | ≈ 16 | **≈ 23** (+ 3 experts, + socle, + accueil, + 2 recettes) |
| Fenêtres de 5 h jusqu'à la 0.8 | ≈ 4-5 | **≈ 6-7** |

Chemin critique : socle (≈ 4) → accueil (≈ 3,5) → calibrage final A/B (≈ 1) ∥ objectif-L (≈ 5) → objectif-I (≈ 4) → 12-F (≈ 3) ≈ 16-19 dev-j + recettes. L'accueil (§0.6) seul coûte ≈ +4,5 dev-j et ≈ +0,5 à 1 fenêtre.

## 8. Points d'arrêt

1. Fichier hors de sa colonne (§3).
2. `test_reference_1984` bouge.
3. R-MIROIR > 0,25 point (J6) ; mesures de 1989 après E2 hors des repères (je valide les tolérances).
4. Un chapitre a besoin d'une clé que le contrat v2 refuse (demande au socle ou à objectif-L, que j'arbitre).
5. docs/53-55 contredit une décision du §0.3-0.4 au point de changer du code : je tranche, sinon valeurs reportées à 12-F.

## 9. Briefs prêts à copier (le coordinateur les colle tels quels)

### 9.1 dev-logique, socle

> Lot 12, branche `lot/12-socle`, worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot12-socle`. Lis `CLAUDE.md`, ta base `docs/connaissances/dev-logique.md`, le socle `developpeur.md`, puis `docs/lots/lot_12.md` §0, §3, §4, §5.1 (ta tâche), et docs/51 §4, docs/49 §2-4, docs/50 §4. Fais S1 à S4 et tiens CA-S1 à S4. Fichiers : ta colonne du §3 seulement. `test_reference_1984` ne doit pas bouger (bloquant). Tests ciblés : `outils\tests.ps1 -Niveau branche -Chapitre 1989` et ton `test_socle12` ; une fois le complet si le temps le permet. Commite en local, sans push. Compte rendu : fichiers modifiés (comparés au §3), valeurs de tests changées (avant → après, pourquoi), écarts d'interface au §4.2, non vérifié. Mets ta base à jour.

### 9.1 bis Agent du socle, suite : `lot/12-accueil` (après la fusion du socle)

> Lot 12, branche `lot/12-accueil` (depuis `main` après la fusion de `lot/12-socle`), worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot12-accueil`. Lis `docs/lots/lot_12.md` §0.6 (ta tâche), §3 (ta ligne « accueil »), `feuille_de_route_v3.md` §4 (re-gel conscient), docs/55 s'il existe. Fais la file d'accueil du monde et l'or dès 1984 ; tiens CA-AC1 à AC3. Re-gel en **deux commits** : (1) mécanique, or absent, `test_reference_1984` identique ; (2) or présent, référence régénérée, journal `docs/lots/reference_1984.md`. **Point d'arrêt après le commit 2** : envoie le journal et les mesures de 1984 et 1989 dans ton compte rendu, je valide avant la recette. Un objectif-L travaille en parallèle sur les autres fichiers de `scripts/logique/` : ne sors pas de ta ligne. Tests : `-Niveau branche -Chapitre 1989`, `test_accueil`, `test_reference_1984`. Commite en local, sans push. Base à jour.

### 9.2 dev-logique, équipe A (chapitre 1994-1998)

> Lot 12, branche `lot/12-a`, worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot12-a`. Tu es l'instance A de dev-logique : crée et utilise la base `docs/connaissances/dev-logique_1994.md` (lis aussi `dev-logique.md` et `developpeur.md`, sans les modifier). Lis `CLAUDE.md`, `docs/lots/lot_12.md` §0, §2, §3, §4.1, §5.2, le contrat `docs/lots/lot_11.md` §4 (exemple normatif : `data/chapitres/1989/`), docs/51 §1-2 (ton contenu), docs/50 §1-4, docs/49 §1-2. Tu écris **seulement** `godot/data/chapitres/1994/**` (le squelette est remplacé ; garde `ouvert: false` jusqu'à 12-F sauf consigne contraire) et `godot/tests/test_chapitre_1994.gd`. Les écarts du §5.2 priment sur docs/51. Phase 1 : tout ce qui ne dépend pas des clés neuves du socle. Phase 2 : quand le coordinateur a fusionné `main` (avec le socle) dans ta branche : banque, Jean-Mi, marché, clés neuves, calibrage. Un besoin hors de tes fichiers = « demande au moteur » dans ton compte rendu (jamais de code). Tests : `outils\tests.ps1 -Niveau branche -Chapitre 1994`. Commite en local, sans push. Compte rendu : mesures (pauses, cartes, titres, toit, Jean-Mi), valeurs retenues, demandes, non vérifié.

### 9.3 dev-logique, équipe B (chapitre 1999-2003)

> Lot 12, branche `lot/12-b`, worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot12-b`. Tu es l'instance B de dev-logique : crée et utilise la base `docs/connaissances/dev-logique_1999.md` (lis aussi `dev-logique.md` et `developpeur.md`, sans les modifier). Lis `CLAUDE.md`, `docs/lots/lot_12.md` §0, §2, §3, §4.1, §5.3, le contrat `docs/lots/lot_11.md` §4 (exemple normatif : `data/chapitres/1989/`), docs/51 §1 et §3 (ton contenu), docs/50 §1-4, docs/49 §1-4. **La vitrine est la bulle internet (§5.3), pas le 11 septembre.** Tu écris **seulement** `godot/data/chapitres/1999/**` (le squelette est remplacé ; `ouvert: false` jusqu'à 12-F) et `godot/tests/test_chapitre_1999.gd`. Les écarts du §5.3 priment sur docs/51. Sur ta branche, Gérard traverse le squelette de 1994 (`Donnees.ouvrir_pour_test`). Phases 1 et 2 comme l'équipe A (§2). Un besoin hors de tes fichiers = « demande au moteur » dans ton compte rendu. Tests : `outils\tests.ps1 -Niveau branche -Chapitre 1999`. Commite en local, sans push. Compte rendu : mesures, valeurs retenues, demandes, non vérifié.

### 9.4 dev-logique, objectif-L (après la fusion du socle)

> Lot 12, branche `lot/12-objectif` (créée depuis `main` après le socle), worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot12-objectif`. Tu es l'instance « objectif » de dev-logique : crée et utilise la base `docs/connaissances/dev-logique_objectif.md` (lis `dev-logique.md` et `developpeur.md` sans les modifier ; l'agent de l'accueil travaille en même temps sur `banquier.gd`, `cadence.gd`, `strategie_test.gd`, `regles.json`, `produits.json`, `series.json` et `test_reference_1984` : ne les touche pas ; fais `git merge main` avant ta remise quand l'accueil y est). Lis `CLAUDE.md`, `docs/lots/lot_12.md` §0, §3, §4.3, §5.4, docs/48 en entier (révisé), docs/49 §5, docs/50 §7-8, docs/55 s'il existe. Fais O1 à O3 et tiens CA-O1 à O3 ; le contrat §4.3 est figé (l'interface le lira) : tout écart = point d'arrêt. `test_reference_1984` bloquant (E1). Tests : `-Niveau branche -Chapitre 1989` + `test_objectifs`. Commite en local, sans push ; laisse la branche propre pour dev-interface. Compte rendu : tolérances 1989 proposées (avant → après), écarts au §4.3, non vérifié. Base à jour.

### 9.5 dev-interface, `lot/12-interface` puis objectif-I

> Lot 12. Étape 1 : branche `lot/12-interface`, worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot12-interface`. Lis `CLAUDE.md`, `dev-interface.md`, `developpeur.md`, `docs/lots/lot_12.md` §0, §3, §4.2, §5.5, docs/52 §3, §4, §7. Fais I1 à I5, tiens CA-I1 à I5. Captures ciblées au PC et en 1440 × 648 (`capture_interface.ps1`), pas de série complète. Commite en local, sans push. Étape 2 (nouveau lancement, quand le coordinateur te le dit) : branche `lot/12-objectif` (objectif-L remis, `lot/12-interface` déjà fusionnée dedans), lis aussi docs/48 §1, §4 et docs/52 §1, §2, §5 ; fais l'objectif-I, tiens CA-I6 aux 3 formats. Le contrat §4.3 est figé : un manque = point d'arrêt. Comptes rendus : fichiers modifiés, captures relues, non vérifié. Base à jour.

### 9.6 dev-ville, décor

> Lot 12, branche `lot/12-decor` (depuis `main` après le socle), worktree `C:\Users\arthu\Documents\temp\JeuClaude_lots\lot12-decor`. Lis `CLAUDE.md`, `dev-ville.md`, `developpeur.md`, `docs/lots/lot_12.md` §0.2 (D8, D11), §3, §5.6, docs/52 §6 en entier, docs/16 (bible pixel), docs/51 §2.3 et §3.3 (âges du foyer). Fais le thème « 1990 », Mme Morel (portrait et figurine choisis par `Banquier.identite(a)["portrait"]`) et l'effet `sobre`. Seule ligne de `index.json` permise : `themes`. Tiens CA-V1 et CA-V2 ; captures `capture_ville.ps1` ciblées (pas la série complète). Commite en local, sans push. Compte rendu : captures relues, coûts réels, non vérifié. Base à jour.

### 9.7 Experts (lancés par le coordinateur, en parallèle du créneau 1)

> **Boursier (docs/53)** : à la demande du joueur (docs/10 du 09/12), (1) cours de l'or 1950-2025 en fin d'année (€ par once, francs convertis à 6,55957 ; certitude A/B/C) et fins de mois 1994-2003 ; (2) paramètres d'une série unique « actions individuelles » à partir de 1994 (bêta, volatilité propre, ancrage de 12/1993, dividendes « marché + écart ») ; (3) avis sur France Télécom en série cachée suivie par Jean-Mi seulement (ancrages en F). Lis `docs/lots/lot_12.md` §0.3-0.4. Valeurs prêtes à recopier dans `series.json > or`.
> **Banquier (docs/54)** : l'or pour un particulier français 1950-2026 (formes : napoléon, lingot ; prime et frais d'achat / de vente ; taxe forfaitaire et option plus-values avec leurs dates et taux ; ce qu'il ne faut pas modéliser) ; textes : présentation de la famille « actions individuelles » (≤ 60 mots, exemples Peugeot, L'Oréal…), présentation de l'or (≤ 60 mots), fiche de l'or (≤ 30 mots), sans conseil ni prénom. Lis `docs/lots/lot_12.md` §0.3-0.4.
> **Game designer (docs/55)** : conséquences des actions génériques et de l'or pour 1994-2003 (Jean-Mi, titres, objectif « Faire fructifier » et taux attendu de l'or, **ordre pédagogique et espacement de la file d'accueil** de `lot_12.md` §0.6 pour chaque départ, pauses des 12 premiers mois) ; relis la vitrine « bulle » de 1999 (`lot_12.md` §5.3) ; plan de génériser 1984-1993 au re-gel de la vague 2 (Saint-Gobain, Peugeot de Jean-Mi, dividendes nommés). Format : écarts à appliquer, par fichier.

## 10. Validation (rempli par le chef de projet)

- [x] socle (fusionné, bc59a16) · [ ] accueil · [ ] A · [ ] B · [ ] objectif · [ ] interface · [ ] décor · [ ] 12-F · [ ] export 0.8
- Décision :

### 10.1 Point d'arrêt `lot/12-accueil` (09/12, commits a839344 et 880e3f2) : journal **non validé**, correction avant recette

- **Commit 1 validé** (référence identique : la mécanique seule ne change rien). **Commit 2 non validé** : dans 32 parties sur 34, la pause R_or (mois 4) prend le créneau de la première carte de dilemme (C01/C02), qui est perdue ; écarts de patrimoine −4,1 k€ à +3,1 k€, 4 titres changent. Effet de bord de la cadence, non voulu ; CA-AC2 (« toutes les différences expliquées par l'or ») n'est pas tenu au sens du plan : la différence vient de la carte perdue.
- **Cause** : en 1984, avec `ecart_min` 2, les mois 0 à 7 n'ont que 4 créneaux (0, 2, 4, 6), tous pris : D01 (0), choix du projet P1 (fenêtre 02-04/1984, ≈ mois 2), carte S1 (mois 4), D02 (échéance mois 6). L'or ne peut entrer avant le mois 8 sans chasser quelqu'un. De plus la file compte D02 comme un rang « occupé » sans l'attendre : l'or (3e de l'ordre) passe **avant** le PEL (2e), ce qui contredit déjà « dans l'ordre » de CA-AC1.
- **Options écartées** : (a) décalage fixe `accueil.debut` propre à 1984 : nombre magique, ne suit pas un D02 précoce ; (c) or au mois 2 pour tous : chasse le choix P1 au mois 3-4, la carte est perdue quand même ; or au mois 1 : interdit par la cadence (jamais deux mois de suite) ; enchaînement à 1 mois derrière D02 (or au mois 7) : rendrait 1984-1988 plus dense, ce que le joueur ne veut pas.
- **Retenu : (b) généralisé par l'ordre.** Dans un chapitre à suite (`declencheurs`, 1984 seulement), une case non déclarée de la file (l'or) n'est proposée **qu'une fois vues les présentations déclarées qui la précèdent dans l'ordre** (D02 = pel) ; D03 (emprunt, après l'or dans l'ordre) n'est proposée **qu'une fois l'or vu** (ou son produit indisponible). Échéance de R_or inchangée (`mini(m + 3, …)`, ≤ mois 10). Cadence inchangée (écart 2). Résultat attendu chez Gérard : D02 au mois 6, or au **mois 8 (septembre 1984)**, plus tôt si le PEL est présenté plus tôt. Les chapitres sans `declencheurs` (1989, 1994, 1999) ne changent pas.
- **CA-AC1 amendé** : « l'or l'est avant le 6e mois » vaut pour 1989, 1994, 1999 ; **départ 1984 : l'or est présenté juste après le PEL (D02) et avant l'emprunt d'État (D03), au plus tard au 10e mois (mois relatif ≤ 9, octobre 1984)**. Le vœu du joueur (« assez tôt ») est tenu : 9e mois sur une partie de 10 à 20 ans.
- **Second re-gel accepté** : commit 3 sur la même branche (le commit 2 reste dans l'historique), référence régénérée, journal `reference_1984.md` réécrit (or au mois N, causes des écarts). Nouveaux critères :
  - **CA-AC4** : sur les 34 parties de la référence, **aucune carte de dilemme perdue ni ajoutée** par rapport au commit 1 (même liste de cartes jouées, même mois à ± 1 sauf décalage expliqué ligne par ligne) ; les écarts restants (pause décalée des mois 8-10, D03 décalé) sont listés et expliqués ; patrimoine : tout écart > 500 € expliqué nommément.
  - **CA-AC5** : 200 graines de 1984 (P-REF) : R_or au plus tard au mois 9 dans 100 % des parties (distribution des mois imprimée), toujours après D02 et avant D03, et jamais au mois de la carte S1 quand cette carte était jouée au commit 1 ; nombre moyen de cartes jouées à ± 0,05 de la mesure du commit 1 ; jamais deux pauses le même mois ni deux mois de suite (hors exceptions marché/panne et carte/coup dur) ; repères de pauses, cartes et titres de 1984 dans les tolérances du lot 11.
  - **CA-AC6** : mesures 1989, 1994, 1999 (accueil) **identiques** à celles du commit 2 (le changement ne touche que les chapitres à `declencheurs`).
- **Trois points annexes** : (1) franchise de compte courant de 2 mois de salaire dans le moteur d'objectif (`franchise_cc_mois`) : **validée** comme écart documenté à docs/48 §2.1, donnée éditable ; à vérifier dans `test_objectifs` : « tout sur le compte » (cc > 2 M) reste rouge en `fructifier`, et une base au versé nulle (tout sous la franchise) donne une position définie (orange), sans division par zéro ; confirmation du game designer à 12-F, non bloquante. (2) Repère « PEL 1984 → `fructifier` vert » de docs/48 §2.2 : **faux, on corrige le repère, pas la formule** (PEL 8,25 % contre Livret A 7,5 % : E ≈ + 0,75, orange ; vert seulement après la baisse du Livret A, ou avec un emprunt d'État de 1984, E ≈ + 6) ; le repère est réécrit dans docs/48 par le game designer à 12-F, `test_objectifs` teste la valeur réelle (orange) en 1984 et le vert de l'emprunt d'État. (3) Tolérance R-MIROIR 0,26 dans `test_revenus_subis` (M5 de la recette du socle) : **J6 reste 0,25** ; le test compare l'écart arrondi au centième (≤ 0,25 après arrondi), plus de 0,26 écrit en dur ; correction à 12-F par l'agent qui détient le fichier, non bloquante.

### 10.2 Arbitrage après la recette KO (`lot_12_accueil_recette.md`, 5ab1603) et la correction A1 (bc2e9b0), 10/12

Principes (coordinateur, délégation du joueur) : or tôt dans **chaque** partie, une pop-up par produit quel que soit le départ, jamais deux pauses de banque consécutives, pas de rafale ; un calibrage de 1984 peut être amendé si la cause est analysée et documentée ; aucun plafond assoupli sans cause.

**Validé dans bc2e9b0** : `accueil.ecart_min` 2 (la file respecte R-CADENCE ; la contradiction A1 est tranchée pour R-CADENCE, pas d'exception « accueil consécutif ») ; départ de la file au mois 2 après une carte de passage, mois 1 au départ de partie ; SICAV monétaire en notification (`mode: message`) ; `test_projets` CA-L7 recalé (169 947,55 F, 635,76 F, 12 interruptions) ; corrections du journal (M2) et de la base (M3). **À reprendre** : texte du courtage en ligne (M4) : « … La décision vous revient. » (E5), pas « À vous de choisir. ».

**(1) Fenêtre et ordre (CA-AC1 amendé, remplace celui du §0.6 et du §10.1)**
- Ordre inchangé (livret, pel, or, emprunt, av, sicav, actions, pea, scpi, etf_cac40). Avancer l'or avant le PEL ne gagnerait que 2 mois en 1989+ et demanderait un ordre propre à 1984 (clé de contrat neuve) : refusé. Livret au mois 0 : aucun créneau gagné (P1 date ferme au mois 3 impose les mois impairs) : refusé. PEA sans pause : contraire au vœu « une pop-up par produit » : refusé.
- **`accueil.fenetre` = 20** (10 éléments, P1 compris, sur les mois impairs 1 à 19 en 1994/1999 : c'est l'arithmétique de la cadence, pas un retard).
- **CA-AC1** : départs 1989, 1994, 1999 (200 graines) : chaque produit disponible au départ est présenté (pop-up, ou notification pour les « sans pause ») ; dans l'ordre (0 inversion) ; **au plus tard au mois 20 dans ≥ 98 % des parties et au mois 24 dans 100 %** (le reste : coup dur ou marché sur le créneau, imprimé) ; produits sans pause annoncés au plus tard au mois 18 ; **or au mois relatif ≤ 8 (9 premiers mois) dans ≥ 95 % et ≤ 9 dans 100 %** ; jamais deux pauses le même mois ni deux mois de suite (hors exceptions existantes marché → panne, carte → coup dur). **Départ 1984** : or après D02 et avant D03, **≤ 8 dans ≥ 90 %** (mesuré 94 %), **≤ 10 dans 100 %** (mesuré 8/200 au mois 10 : coup dur au mois 8, cause vérifiée par le testeur). Gérard 1984 → 2003 : `actions` dans les 12 mois après 01/1994 (inchangé). CA-AC6 (§10.1) est caduc : les mesures 1989+ changent avec `ecart_min` 2.

**(2) 1984 : D03 reste derrière l'or ; trois critères amendés, chiffres et cause à l'appui**
- Remettre D03 à son mois d'origine (8) renverrait l'or au mois 10-12 chez le joueur actif (hors du principe « or tôt ») sans libérer de créneau : l'or ajoute une pause dans une période déjà pleine (mois 6 à 13 : D02, or, D03, coup dur, carte S2) ; les pauses passent de 26,23 à 27,14 par partie. On garde la règle du §10.1 et on amende, la cause étant unique et analysée (saturation des mois 6 à 13 ; décalage de 2 mois de D03/D05/D06 chez le joueur actif).
- **CA-L3** (`test_projets`) : « aucun coup dur de 1984 ne devient notification cartes allumées » → **au plus 6 cas sur l'échantillon du test (mesuré 6)**, chacun imprimé avec la pause qui occupe le créneau ; **chaque cas doit avoir R_or ou D03 dans les 3 mois précédents** ; un seul cas sans cette cause = KO.
- **CA-L6** (`test_projets`, 120 parties « tout allumé ») : « 7 à 10 cartes, au plus 2 parties à 7 » → **6 à 10 cartes, au plus 8 parties sous 8 cartes, au plus 1 partie à 6** (mesuré 7 à 7 cartes + 1 à 6) ; chaque partie sous 8 cartes imprimée avec la carte perdue et son créneau.
- **CA-R3** (`test_titres_mesures`) : amendement **seulement pour la combinaison « actif alterner moins_cher »** : titre dominant **≤ 75 %** (mesuré `apprenti` 70 %), à condition que le développeur imprime la distribution des titres avant (main) / après pour cette combinaison et montre que l'écart vient du décalage D03/D05/D06 (premiers achats plus tard) ; toutes les autres combinaisons restent ≤ 50 %. Si la cause est autre : point d'arrêt. Recalibrage des titres prévu à la vague 2 (docs/55 §8).
- Ces amendements sont consignés dans `reference_1984.md` (section « Critères amendés », avant → après, cause).

**(3) Répartition**
- **dev accueil (même branche, commit 5)** : fenêtre 20 et CA-AC1 ci-dessus dans `test_accueil` ; amendements CA-L3, CA-L6, CA-R3 avec impressions de cause ; texte du courtage (E5) ; journal ; **`tests.ps1 -Niveau complet -Delai 700` vert avant remise** ; puis recette (passage 2).
- **Squelettes `data/chapitres/1994/banque.json` et `1999/banque.json`** (SICAV monétaire en `message`) : changement **validé sur le fond**, toléré sur cette branche (les tests de l'accueil en ont besoin) ; ces fichiers appartiennent à A et B : à la fusion, **leurs versions priment**. **Phase 3 de A et B** (après `git merge main` avec l'accueil) : la SICAV monétaire est une notification (`mode: message`) ou n'est pas déclarée (la file l'annonce) ; aucun `rattrapage` ; recalibrage de CA-A2 (pauses 22 à 26, cartes 7 à 10) **avec la file d'accueil de 20 mois** : si les pauses sortent du repère, mesure avant / après et point d'arrêt, pas de plafond relevé d'office. `1989/banque.json` reste dans la colonne de l'accueil.

### 10.3 Phase 3 de A (682154b) et B (6117897) : décisions, phase 4, intégration 12-F (10/12)

main = abb60b8 (socle, accueil, objectif, interface, décor). La branche d'intégration s'appelle **`lot/12-f`** (remplace `lot/12-integration` du §6).

**(c) Décisions de contenu**
1. **Pauses de Gérard (joueur qui continue)** : 19,6 en 1994-1998, 20,1 en 1999-2003, cible 22-26. Cause analysée : R-UNE-FOIS (Gérard a déjà vu les produits : 1 présentation au lieu de ≈ 9 chez Christine) et SICAV monétaire passée en notification ; même avec 9 cartes sur 9, il plafonne à 21,1 (A). **Pas de pause ajoutée pour la mesure** (une vitrine « hausse 1996 » ne servirait que le chiffre et ajouterait aussi une pause chez Christine). **Repère « joueur qui continue » : 19 à 24 pauses par chapitre** (1994 et 1999) ; départ du chapitre (Christine) : 22-26 inchangé. Idée pour la vague 2 (game designer, pas ce lot) : un « rendez-vous des 10 ans » du banquier pour un joueur qui continue (échéance de l'emprunt d'État de 1985, risque de réinvestissement).
2. **Krach de 1994 : gardé en 09/1994, à pause** (il porte le seul « un an après » négatif de 1984-2003, docs/55). Conséquences acceptées : (a) **CA-AC1, départ 1994** : le krach (mois 8) et « un an après » (mois 20) sont deux pauses datées dans la fenêtre : dernier produit de la file **≤ 24 dans 100 % des parties** (la règle « ≤ 20 dans 98 % » ne vaut pas pour 1994) ; (b) **titres de Christine 1994** : `golden_boy` et `marin` sont impossibles par construction (rien de risqué n'est présenté avant le mois 8) : exclus de la règle 3-25 % pour un départ en 1994 (raison imprimée), **`apprenti` ≤ 35 %** pour ce départ (mesuré 34 %, cause : 2 titres sur 9 hors d'atteinte) ; ils restent dans la règle pour Gérard. `apprenti` (titre par défaut) : pas de plancher de 3 % pour un joueur qui continue (Gérard 2 % : normal).
3. **Cartes de Christine 1994 (6,65 pour 7)** : cause = la file d'accueil (20 mois) occupe les créneaux du début. A allonge les fenêtres des cartes de 1994-1995 (comme B l'a fait) ; cible moyenne ≥ 7,0 ; si l'allongement ne suffit pas, repère **6,5 à 10 pour un départ en 1994**, cause imprimée (même nature que E3 de 1989).
4. **`marin` en 1999 (0 %, structurel : CAC 12/2003 < 12/1998)** : nouveau paramètre **`marin_ecart_min`** (titres.gd, défaut 0,0, comportement inchangé ailleurs) ; 1999 : valeur choisie par mesure pour `marin` 3-25 %, **jamais plus de 10 points derrière Tata** ; « pourquoi » qui ne prétend pas battre Tata : « Vous avez gardé vos actions au creux de 2002. Fin 2003, tout n'est pas regagné : la patience se juge sur plus de cinq ans. » Si 3 % est inatteignable à −10 points : `marin` exclu pour 1999, raison imprimée. Ensuite : `apprenti` de Christine 1999 ≤ 30 % (mesuré 29 %, à remesurer après `marin`) ; `bon_pere` de Gérard 1999 (28 %) ramené ≤ 25 % par `ecart_min` de `1999/titres.json`.
5. **Validés (B)** : donation en 2000-10 (au lieu de 2000-04, raison à écrire dans `_certitude`/note) ; fenêtres de cartes allongées ; projet logement 30 000 € (apport atteint 93 % sans Scénic, 12 % avec : conforme à CA-A4 transposé).

**(a) Phase 4 courte (données et tests de leur colonne seulement, ≈ 0,5 dev-j chacun, en parallèle)**
- **A** : point 3 (fenêtres des cartes) ; repères de `test_chapitre_1994` : Gérard 19-24 pauses, Christine 22-26, cartes ≥ 7,0 (ou 6,5 selon le point 3), titres selon le point 2, file ≤ 24 au départ 1994 ; `git merge main` (accueil : fenêtre 20, écart 2) avant mesure ; `-Niveau branche -Chapitre 1994` vert hors `test_socle12` (empreintes : 12-F).
- **B** : `ecart_min` de `bon_pere` 1999 ; repères de `test_chapitre_1999` : Gérard 19-24 ; texte du « pourquoi » de `marin` (point 4) ; donation 2000-10 expliquée ; `git merge main` avant mesure ; `-Niveau branche -Chapitre 1999` vert hors ce qui attend 12-F (EXTRAS_V2, test_catalogue, C3, `marin`).
- Recettes R12-A et R12-B **regroupées dans la recette de 12-F** (gain d'un passage) ; A et B ne poussent pas ; leurs branches sont fusionnées dans `lot/12-f` par l'intégrateur.

**(b) Intégration `lot/12-f` (depuis main abb60b8), intégrateur = dev-logique (l'agent du socle et de l'accueil)**
- Ordre : `merge --no-ff lot/12-a` → tests → `merge --no-ff lot/12-b` → tests → corrections → `merge --no-ff lot/12-f-interface` et `lot/12-f-decor` → tests complets.
- Pendant 12-F, l'intégrateur détient **tous** les fichiers logiques, données et tests (`data/chapitres/1994/**` et `1999/**` compris : A et B sont clos).
- Liste : `gel_35h` dans EXTRAS_V2 (`test_contrat_chapitres`) ; C3 L'Oréal/Saint-Gobain (après A) ; `test_catalogue` (19 produits, vérifier la liste) ; `test_socle12` : 7 empreintes md5 recalées **avec preuve** que seuls les cours 1994-2003 changent (1978-1993 identiques au bit, CA-S3) ; `marin_ecart_min` (point 4) ; table de rachat de l'assurance-vie datée dans `data/produits.json` (seuil de 8 ans pour les contrats ouverts dès 1990 ; taux et dates **recopiés de docs/01 ou docs/54**, source citée, `_certitude` ; règle actuelle inchangée pour les contrats d'avant ; s'il manque une valeur sourcée : point d'arrêt, je saisis le banquier) ; taux de la SICAV monétaire 1994-1998 : vérifier qu'ils existent (le socle dit les avoir ajoutés), sinon point d'arrêt ; `test_accueil` à 200 graines (1989 : or ≤ 8 dans ≥ 95 %) ; raccord du marché 12/1998 et de France Télécom ; **`ouvert: true`** des chapitres 1994 et 1999 ; `tests.ps1 -Recette -Delai 700` vert (seul Godot actif) ; Gérard 1984 → 2003 et départs 1984/1989/1994/1999 joués bout à bout sans erreur de script.
- **En parallèle (fichiers disjoints, branches depuis main)** : dev-interface `lot/12-f-interface` (relais Mme Morel branché dans `Portrait.gd` : portrait `morel_*` dès 2002-03, repli sans erreur) ; dev-ville `lot/12-f-decor` (thème « 1990 » changé derrière la carte de passage de 01/1994, mineure A1 de la recette décor ; retouches typographiques « .COM » et lampadaire).
- **Après l'intégrateur, sur `lot/12-f`** : dev-interface : écran de départ à 4 chapitres et « parcours de chapitre » 1994 et 1999 aux 3 formats (captures relues) ; testeur : harnais de recette adapté à l'écran de choix de l'objectif (son fichier), puis **recette complète 12-F** (tests `-Recette`, parties bout à bout, série complète de captures `capture_interface.ps1 -Serie` et `capture_ville.ps1 -Serie`, exe + APK) ; KO → l'intégrateur (logique/données), dev-interface, dev-ville selon le fichier.
- Validation du chef de projet → fusion dans main, tests relancés, push → **export 0.8** (exe + APK) par le coordinateur.
