# 52. UX : objectif et curseur, canaux de frais, ETF, décor 1994-2003 (ux-designer, 2026-12-09)

> Sources : docs/48 (objectif + curseur, game designer), docs/49 §2-3 (canaux, ETF, banquier), lot_11 §3 (API `canaux_ouverts`, `devis_frais`, `Produits.nom`), docs/16 (bible pixel), docs/36 §9-11 (thèmes de décor), docs/40 §1.3 (décor 1989-1993), code lu : `hud.gd` (barre haute et replis), `choix_depart.gd`, `modales.gd`, `panneau_banque.gd`, `modale_releve_fin.gd`, `icones.txt`, `palette.gd`.
> Destinataires : dev-interface (§1 à §5, §7), dev-ville (§6), chef de projet (§8).
> Parti pris : **basique**. Rien de neuf qui ne serve à lire l'objectif ou les frais ; on réutilise les cadres, boutons, notifications et la mécanique des thèmes déjà en place.
> Unités : px **virtuels** (base 1 920 × 1 080 ; téléphones simulés 1 440 × 648 et 1 280 × 720) ; 1 texel d'interface = 3 px virtuels ; pixels d'art du monde pour §6.

---

## 0. En bref

| # | Décision | Écart à la source |
|---|---|---|
| 1 | Écran « QUEL EST VOTRE OBJECTIF ? » : 3 cartes côte à côte (PC et téléphone), aucune présélectionnée, choisir = toucher une carte puis CHOISIR. | Conforme à docs/48 §1. |
| 2 | Le curseur est un **talon** accroché **sous** la barre haute, à gauche, sous la date : picto 16 × 16 + barre à 3 zones + aiguille + glyphe de zone (+ libellé au PC). | **Écart** à docs/48 §4.1 (« à côté de Tata Livret ») : la rangée de la barre n'a plus de place (§2.1). |
| 3 | Daltonisme : zone dite par **4 indices** (position de l'aiguille, glyphe `!` `~` `✓`, libellé, couleur). | Conforme. |
| 4 | Canal de frais : **deux boutons côte à côte dans l'ordre**, chacun avec ses frais (« EN AGENCE · 260 F » / « EN LIGNE · 140 F »), seulement pour actions et tracker et seulement si le canal en ligne est ouvert. | Libellés : « en agence » plutôt que « réseau ». |
| 5 | ETF : nom daté « TRACKER CAC 40 » puis « ETF CAC 40 » (à confirmer), fiche SICAV habituelle + une phrase « il copie le CAC 40 ». | Proposition. |
| 6 | Fin : bloc « VOTRE OBJECTIF » à 3 lignes, verdict avec les mêmes glyphes que le curseur. | Conforme à docs/48 §4.3. |
| 7 | Décor 1994-2003 = **un seul thème « 1990 »** (chapitres 1994 et 1999), **0 couleur ajoutée** à la palette de 67, signature : le **panneau 4 × 3** du pignon dont l'affiche raconte la décennie (Minitel → portable → « .com » → euro). | Thème « 1990 » de docs/36 §11 précisé. |

---

## 1. Écran de choix de l'objectif

### 1.1 Enchaînement
Pop-up de début (`modale_intro`) → **COMMENCER** → cet écran (même voile sombre 0,65, temps toujours figé) → **CHOISIR** → la carte se referme, le picto vole vers le talon (§2.5), le temps démarre. Nouvelle partie et « Rejouer autrement » seulement ; jamais à la reprise. Pas de RETOUR, pas de fermeture par clic extérieur ni par Échap (choix obligatoire) ; rien d'autre ne s'ouvre par-dessus.
Entrée d'historique (source maison) : « Objectif choisi : Dormir tranquille ».

### 1.2 PC 1 920 × 1 080
Panneau `Style.panneau(22)` de 1 500 × ≈ 780, centré, marges 40 / 28 (même construction que `ChoixDepart`).

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                      QUEL EST VOTRE OBJECTIF ?        (Pixelify 44, ambre)    │
│   Un curseur vous dira, mois après mois, si vous allez dans la bonne direction.│
│                                                       (Atkinson 24, zinc clair)│
│ ┌──────────────────────┐ ┌──────────────────────┐ ┌──────────────────────┐    │
│ │ 1                    │ │ 2                    │ │ 3                    │    │
│ │       (lune)         │ │      (maison)        │ │       (pousse)       │    │
│ │      96 × 96         │ │      96 × 96         │ │       96 × 96        │    │
│ │  DORMIR TRANQUILLE   │ │    UN TOIT À VOUS    │ │  FAIRE FRUCTIFIER    │    │
│ │                      │ │                      │ │                      │    │
│ │ Une réserve pour les │ │ Réunir l'apport d'un │ │ Que votre argent     │    │
│ │ coups durs, une      │ │ logement : 90 000 F  │ │ travaille mieux que  │    │
│ │ épargne qui ne fond  │ │ en décembre 1988.    │ │ celui de Tata Livret,│    │
│ │ pas avec les prix…   │ │                      │ │ sur la durée.        │    │
│ │ ──────────────────── │ │ ──────────────────── │ │ ──────────────────── │    │
│ │ LE CURSEUR REGARDE   │ │ LE CURSEUR REGARDE   │ │ LE CURSEUR REGARDE   │    │
│ │ Votre réserve,       │ │ L'argent que vous    │ │ Ce que vos placements│    │
│ │ l'inflation, la part │ │ pourrez sortir à     │ │ devraient rapporter, │    │
│ │ qui monte et descend.│ │ temps, face au       │ │ frais compris, face  │    │
│ │                      │ │ calendrier.          │ │ au Livret A.         │    │
│ └──────────────────────┘ └──────────────────────┘ └──────────────────────┘    │
│      Faire mieux que Tata Livret reste le record, quel que soit l'objectif.   │
│                         [        CHOISIR        ]  (grisé tant que rien n'est choisi) │
└──────────────────────────────────────────────────────────────────────────────┘
```

- Cartes : `Button` 460 × 520, **style `BoutonSecondaire` pour les trois** (principe 11 : aucune n'est mise en avant ; ne pas reprendre le « BoutonPrincipal » du 1er rang de `ChoixDepart`).
- Contenu de carte, **mêmes lignes dans le même ordre** (principe 23) : chiffre-raccourci (Atkinson 20, zinc clair, PC seulement), picto 32 × 32 ×3, nom (Pixelify 36, crème), texte (Atkinson 24, crème, ≤ 25 mots, centré), filet d'1 texel ardoise, « LE CURSEUR REGARDE » (petites capitales Atkinson 20, zinc clair), phrase (Atkinson 20, crème). Textes : docs/48 §1, au vouvoiement, sans accord de genre.
- Hauteur de carte fixe = la plus haute des trois (les filets s'alignent).
- Ligne sous les cartes : rappel du record (Atkinson 20, zinc clair), pour couper court à « l'objectif remplace-t-il le record ? ».

### 1.3 Téléphone 1 440 × 648 et 1 280 × 720
Même écran, panneau pleine largeur (`vue.x − 40`), marges 24 / 12. Ce qui change :

| Élément | PC | Téléphone |
|---|---|---|
| Titre | 44 | 36 |
| Sous-titre | 24 | 22, une ligne (coupé par « … » au pire : jamais) |
| Picto | 32 × 32 ×3 (96) | **16 × 16 ×3 (48)** |
| Nom | Pixelify 36 | Pixelify 30 |
| Texte / « regarde » | 24 / 20 | 22 / 20 (minimum) |
| Chiffre-raccourci | oui | non |
| Ligne du record | oui | **non** (gain de 30 px ; elle reste dans la pop-up de début) |
| CHOISIR | 84 px | 72 px |

Budget vertical à 648 : marges 24 + titre 46 + sous-titre 32 + cartes ≈ 440 + bouton 82 = 624. Cartes ≈ 390 px de large à 1 280 : le texte le plus long (dormir, 104 caractères) tient en 4 lignes de 22 px. Contrôle : aucun débordement aux deux formats (capture `objectif_choix`).

### 1.4 Interaction
| Geste | Effet |
|---|---|
| Toucher / clic sur une carte | La sélectionne : fond ambre (`BoutonPrincipal`), texte encre, cadre `Focus` ; les deux autres reviennent au style secondaire. CHOISIR s'active. |
| Retoucher la carte choisie | Rien (pas de double-toucher qui valide : choix définitif). |
| CHOISIR | Valide. |
| Clavier : `1` `2` `3`, `←` `→` | Sélectionne. `Entrée` / `Espace` : CHOISIR (si une carte est choisie). `Échap` : rien. |
| Manette / focus | Le focus démarre sur la carte 1 **sans la sélectionner** ; `Entrée` sur une carte focalisée la sélectionne, une 2e fois valide. |

Feedback de sélection : la carte « saute » d'1 texel vers le haut (0,08 s aller-retour), pas d'agrandissement (règle des cadres pixel).

### 1.5 Pictogrammes (`data/pixel/ui/icones.txt`, crème, `i` = creme)
Monochromes crème, comme les icônes existantes : **aucune couleur propre à un objectif** (les couleurs rouge / ambre / vert sont réservées aux zones du curseur, principe 20).

| Id | 16 × 16 (talon, panneau, notification, fin) | 32 × 32 (cartes du choix au PC, bloc de fin au PC) |
|---|---|---|
| `objectif_dormir` | lune en croissant + une étoile (grille ci-dessous) | redessinée, pas agrandie : croissant à 3 tons (crème, zinc clair, gris pierre), 2 étoiles, contour encre |
| `objectif_toit` | **`source_maison` existante** | maison 32 × 32 : toit, porte, une fenêtre, cheminée ; mêmes 3 tons |
| `objectif_fructifier` | pousse à deux feuilles sur une motte | pousse + 3 pièces empilées à son pied (rappel des pièces du mois) |

```
objectif_dormir 16x16     objectif_fructifier 16x16
................          ................
.....iiii.......          ................
...iiii.....i...          ..iii......iii..
..iii......iii..          .iiiii....iiiii.
.iii........i...          .iiiiii..iiiiii.
.iii............          ..iiiiiiiiiiii..
iii.............          ....iiiiiiii....
iii.............          ......iiii......
iii.............          .......ii.......
iiii............          .......ii.......
.iii..........i.          .......ii.......
.iiii........ii.          .......ii.......
..iiiii....iiii.          ...iiiiiiiiii...
...iiiiiiiiiii..          ..iiiiiiiiiiii..
.....iiiiiii....          ................
................          ................
```
(À retoucher sur la capture ×3 ; garder des traits de 2 texels minimum pour la lecture à ×1 sur téléphone.)

---

## 2. Le curseur permanent : le « talon »

### 2.1 Pourquoi pas dans la rangée de la barre (décompte des replis)
La rangée (`hud.gd`, `_creer_barre`) : date à volets | vitesses (4 boutons de 84 au PC, 2 au téléphone) | filet | COURRIER | badge EN PAUSE | compte | filet | patrimoine (+ variation) | pastille VS LIVRET A | MENU.
- **Téléphone 1 280** : déjà replis `libelle_courrier` puis `pause` ; marge restante **34 px** (recette 10b) ; de 1991 à 1993, en plus : `titre_livret_cache`, `titre_cc_cache`, `chiffres_reduits`. Les montants de 1994-2003 (euros dès 1999, mais 6 chiffres en francs jusque-là) ne feront pas mieux.
- **PC** : sous 1 900 px, « VS LIVRET A » et « COMPTE » sont déjà courts ; à 1 152 × 648, variation et libellé COURRIER sont repliés.
- Le curseur demande au moins 280 px. Le mettre dans la rangée déclencherait 3 replis de plus au PC et ne tiendrait pas au téléphone.
- Bonus : le séparer de la pastille Tata Livret évite de mélanger **record** (résultat, marché compris) et **objectif** (trajectoire des choix) — c'est justement la leçon « vert mais j'ai perdu ».

### 2.2 Forme et position
Le talon pend sous la barre, aligné à gauche sur la date (x = 15), comme une étiquette accrochée au bandeau.

```
PC 1920 × 1080
┌───────────────┬──────────────────────────────────────────────────────────────┐
│ MARS 1986     │ ⏸ ▶ ▶▶ ▶▶▶ │ ✉ COURRIER │ EN PAUSE   COMPTE … PATRIMOINE … VS LIVRET A … ☰ │
└┬──────────────┴──────────────────────────┬───────────────────────────────────┘
 │ (lune) ▼                                 │   ← talon : 18 texels = 54 px visibles
 │ [██████|████████|██████████]  ✓ BONNE DIRECTION │
 └──────────────────────────────────────────┘
   ┌ notification ────────────┐  ← les notifications descendent sous le talon
```

| Élément | Texels | px virtuels | Détail |
|---|---|---|---|
| Talon (cadre) | — | PC ≈ 468 × 54 ; tél. ≈ 276 × 54 visibles | `CadresPixel` « panneau », placé **sous** la barre dans l'ordre de dessin, haut à `HAUT − 9` : la barre masque son bord supérieur, il paraît en sortir. Pas de nouveau 9-patch. |
| Picto de l'objectif | 16 × 16 | 48 × 48 | crème, §1.5 |
| Barre | 56 × 4 | 168 × 12 | contour encre 1 texel ; 3 segments **19 / 18 / 19** texels : `perte`, `ambre`, `gain` ; 1 texel encre entre deux segments (graduations) |
| Aiguille | 7 × 4 au-dessus de la barre + trait 1 × 6 qui traverse la barre | 21 × 12 + 3 × 18 | triangle pointe en bas, crème à contour encre (grille §2.4) |
| Glyphe de zone | 8 × 8 | 24 × 24 | couleur de la zone (§2.3), au bout de la barre |
| Libellé (PC seulement) | — | Atkinson gras 20, petites capitales | couleur de la zone ; « BONNE DIRECTION », « À SURVEILLER », « VOUS VOUS PLANTEZ » |

- **Position de l'aiguille** = la position 0-100 de docs/48 §2.2 (0 à gauche, 100 à droite), arrondie au texel (56 crans).
- **Téléphone** : même talon sans libellé (le libellé est dans le panneau). La **zone tactile** fait 84 px de haut (54 visibles + 30 transparents dessous, `set_meta("cible", true)`) pour atteindre la cible de 80 px virtuels.
- **Notifications** : `notifs.position.y` passe de `HAUT + 16` à `HAUT + 90` quand le talon est visible. Sans objectif (`config.objectif == ""`, tests et anciennes sauvegardes) : talon caché, notifications à leur place d'origine (non-régression des captures).
- **Masqué** : pendant les modales (déjà couvertes par le voile), et au téléphone quand « Mon argent » est déplié (le panneau ouvert couvre la gauche en mode 3 colonnes). Jamais masqué pendant le saut COURRIER.
- **Toucher / clic / touche `O`** : ouvre le panneau (§2.6). Survol PC : curseur main, aucune info-bulle indispensable.

### 2.3 Zones, couleurs et alternative non chromatique
| Zone | Couleur (palette, déjà émissive) | Glyphe 8 × 8 | Libellé PC | Contraste sur `nuit` #2D2840 |
|---|---|---|---|---|
| Rouge (< 33) | `perte` #FF5C5C | `!` | VOUS VOUS PLANTEZ | ≈ 5 : 1 |
| Orange (33-67) | `ambre` #FFB547 | `~` (vague) | À SURVEILLER | ≈ 10 : 1 |
| Vert (≥ 67) | `gain` #46E08A | `✓` | BONNE DIRECTION | ≈ 9 : 1 |
| Coup dur encaissé (grâce, docs/48 §3.2) | `zinc_clair` | parapluie | COUP DUR ENCAISSÉ | ≈ 9 : 1 |
| Objectif écarté (`toit`, docs/48 §2.3) | segments `ardoise`, aiguille cachée | `—` | ÉCARTÉ CE CHAPITRE | — |

Lecture sans la couleur : **position** de l'aiguille (gauche = mauvais, droite = bon, graduations visibles), **forme** du glyphe, **mot** (PC ; panneau au téléphone). Les glyphes n'utilisent jamais ▲▼ (réservés à la pastille Tata Livret). Rouge et vert diffèrent aussi en luminance (perte ≈ 0,30, gain ≈ 0,57) : distincts en deutéranopie.

```
!  (rouge)   ~  (orange)   ✓  (vert)    parapluie   —  (écarté)  aiguille 7x4 (e encre, c creme)
...ii...     ........      ........     ...ii...    ........     eeeeeee
...ii...     ........      .......i     .iiiiii.    ........     .eccce.
...ii...     .iii...i      ......ii     iiiiiiii    ........     ..ece..
...ii...     ii.ii.ii      i....ii.     i..ii..i    .iiiiii.     ...e...
...ii...     i...iii.      ii..ii..     ...ii...    .iiiiii.
........     ........      .iiii...     ...ii...    ........
...ii...     ........      ..ii....     .i.ii...    ........
........     ........      ........     ..ii....    ........
```
Glyphes dessinés en crème, teintés par substitution (`creme` → nom de la couleur de zone), comme les pictos de source.

### 2.4 Animations (peu coûteuses, aucune mise à l'échelle)
| Moment | Animation | Durée |
|---|---|---|
| Recalcul après une décision (ordre, versement, carte, projet) | l'aiguille glisse texel par texel (position arrondie à 3 px à chaque image), `EASE_OUT` | 0,4 s |
| Fin de mois sans changement de zone | aiguille glissée, rien d'autre | 0,4 s |
| **Changement de zone** | le **segment d'arrivée clignote 2 fois** (couleur ↔ crème, 0,12 s chaque) ; le glyphe saute d'1 texel ; le libellé change à la fin du clignotement | ≈ 0,5 s |
| Entrée en grâce « Coup dur encaissé » | glyphe remplacé par le parapluie, un saut d'1 texel ; **pas** de clignotement (rien d'alarmant) | 0,1 s |
| Pendant le saut COURRIER (0,1 s / mois) | l'aiguille se place sans animation ; à l'arrêt du saut, **un** clignotement si la zone a changé depuis le départ | — |
| `Juice.animations_reduites` | aiguille placée d'un coup, pas de clignotement | — |
| Arrivée de la notification « Objectif : … » | rien de plus (la notification suffit ; pas deux vedettes) | — |

### 2.5 Apparition (après CHOISIR)
Le picto 16 × 16 quitte la carte choisie et vole en ligne droite jusqu'à l'emplacement du picto du talon (0,5 s, `TRANS_QUAD`) ; le talon se **déplie** vers le bas en 3 images (1/3, 2/3, plein, 0,05 s chacune) ; l'aiguille part de la gauche et glisse à sa position (0,4 s). Animations réduites : talon affiché directement.

### 2.6 Panneau d'explication
Petit panneau `Style.panneau` ancré sous le talon (x = 15, y = `HAUT + 60`), **ne met pas le temps en pause** (docs/48). Se ferme : toucher ailleurs, Échap, `O`, ou bouton × de 56 px. Largeur PC 680, téléphone 620 ; hauteur au contenu (≤ 400 au téléphone).

```
┌─────────────────────────────────────────────────────────────── × ┐
│ (lune) DORMIR TRANQUILLE                       ✓ BONNE DIRECTION │
│ [██████████|████████████|████████▼███████████]   (barre ×2 : 336 × 24) │
│ ✓ Réserve : 4,2 mois de salaire sur le compte et le Livret A.    │
│ ✗ Votre épargne devrait rapporter moins que la hausse des prix   │
│   (5,8 %) : elle fond doucement.                                 │
│ ✓ Moins d'un quart de votre épargne monte et descend.            │
│ ─────────────────────────────────────────────────────────────── │
│ Le curseur juge vos choix, pas les humeurs de la Bourse.         │
│ Le résultat, lui, se lit à la fin.                               │
│ Hypothèses du jeu : actions ≈ emprunt d'État + 3 pts par an,     │
│ frais déduits ; inflation de l'an dernier.                       │
└──────────────────────────────────────────────────────────────────┘
```
- En-tête : picto 16 × 16, nom (Pixelify 28), à droite glyphe + libellé de zone (Atkinson gras 20). C'est **le seul endroit du téléphone où le mot de la zone est écrit**.
- Barre agrandie ×2 (texel de 6 px) : même dessin, plus lisible ; autorisé car c'est une **autre image** (entier, pas d'animation d'échelle).
- `toit` : 1re ligne = cible chiffrée, Atkinson gras 24 : « 62 400 F mobilisables sur 58 000 F attendus à cette date ».
- Constats : 3 au plus, sprite `✓` (gain) ou `✗` (ambre, jamais rouge : un constat n'est pas un reproche) + phrase de docs/48 §4.2 (Atkinson 20-22). Pendant la grâce : 1re ligne « Coup dur : la réserve a servi, c'est son rôle. » avec le parapluie.
- Phrase permanente (Atkinson 20, crème) puis hypothèses (Atkinson 20, zinc clair) : `dormir` et `fructifier` seulement.
- 3 premiers mois : à la place des constats, « Le curseur se met en route : premiers constats en {mois}. »

### 2.7 Notification « Objectif : {zone} »
Notification ordinaire sans pause (source maison, liseré orange), **picto de l'objectif** à la place du picto de source, titre « Objectif : bonne direction » / « à surveiller » / « vous vous plantez » / « coup dur encaissé », texte de docs/48 §4.2. Toucher = ouvre le panneau §2.6. Au téléphone, version compacte habituelle (titre seul). Jamais de « Vous vous plantez » en grâce (règle de docs/48 §3.2, testée).

---

## 3. Canal de frais dans l'ordre d'achat

### 3.1 Quand il apparaît
Seulement si `EtatPartie.canaux_ouverts().size() > 1` (après la présentation de `courtage_en_ligne`, pas avant 1998-09) **et** si le produit paie un courtage : actions, tracker (`courtage: true`), titres du PEA. Pas pour SICAV, livret, PEL, emprunt, assurance-vie, SCPI (docs/49 §3.1 : une seule SICAV pour les deux canaux). Avant 1998 : l'ordre est **identique au pixel** à aujourd'hui.

### 3.2 PC (colonne droite de la fenêtre Banque, après les parts rapides)
```
‹ Fiche   SAINT-GOBAIN                              Cours : 52,30 €
[ ACHETER ] [ VENDRE ]
MONTANT                                                    3 000 €
[══════════════════●══════════════════════════════]
[ 10 % ] [ 25 % ] [ 50 % ] [ Tout ]
PASSER L'ORDRE
┌───────────────────────────────┐ ┌───────────────────────────────┐
│ EN AGENCE                     │ │ EN LIGNE                      │
│ Frais : 24 €                  │ │ Frais : 15 €                  │
│ avec un conseiller            │ │ sans conseiller               │
└───────────────────────────────┘ └───────────────────────────────┘
57 actions × 52,30 €                                       2 981 €
Reste sur le compte                                       11 412 €
[                 ACHETER POUR 3 005 €                 ]
```
- Deux `Button` bascule (`BoutonBascule`, même `ButtonGroup`), **même style, même largeur** (`EXPAND_FILL`), 88 px de haut. Titre en petites capitales Atkinson 20 ; « Frais : … » Atkinson gras 24 en **cuivre** dans les deux (les frais restent cuivre, jamais rouge ni vert) ; sous-ligne Atkinson 20 zinc clair.
- Montants = `EtatPartie.devis_frais(id, montant, canal)`, **recalculés à chaque mouvement du curseur de montant**, pour les deux boutons à la fois : le joueur voit l'écart sans calcul fléché, sans « économisez ».
- Le bouton choisi porte la ligne récapitulative : la ligne « Frais de courtage » du récap **disparaît** quand le sélecteur est là (le chiffre est déjà dans le bouton) ; le total du bouton ACHETER / VENDRE suit le canal choisi.
- Canal par défaut : celui du **dernier ordre de la partie** (variable d'interface), sinon `canal_defaut()` (« reseau »). Aucun canal n'est mis en avant.
- VENDRE : même sélecteur, mêmes règles.
- L'avertissement F03 (frais > 2 %) se calcule sur le canal choisi.

### 3.3 Téléphone (fenêtre de 648 px)
Une seule ligne de 60 px, sans sous-ligne : `[ EN AGENCE · 24 € ]  [ EN LIGNE · 15 € ]` (Atkinson gras 22 ; montant en cuivre). La ligne « Frais de courtage » du récap disparaît (−28 px) : la fenêtre gagne en tout ≈ 30 px de haut, à vérifier sur la capture `banque_canal` à 1 440 × 648 et 1 280 × 720.

### 3.4 La « carte » du canal dans le carnet
`courtage_en_ligne` (type `canal`) a sa tuile dans le carnet (silhouette « ? » avant 1998 ; picto 32 × 32 : écran beige et souris). Sa fiche : nom, phrase du banquier, **une** ligne « Frais » en cuivre (« environ 0,70 %, 25 F minimum »), puis « Proposé dans chaque ordre d'actions ou de tracker. » ; aucun bouton ACHETER / CHAQUE MOIS.
Texte de fiche (docs/49 §2.4, **accord de genre retiré** : « choisir seul » ne marche pas pour une joueuse) :
« Un courtier en ligne passe vos ordres par internet, sans conseiller. Ses frais sont souvent deux à trois fois plus bas qu'en agence. La décision vous revient. »

### 3.5 Relevé de décembre
Si des frais en ligne existent dans l'année (`e.frais_par_canal`) : la pile « courtage » garde son total et prend une sous-ligne « dont en agence 600 F · en ligne 260 F » (Atkinson 20, cuivre). Rien d'autre.

---

## 4. Fiche ETF (« tracker ») et mention pédagogique

- **Nom daté** (`Produits.nom`) : « TRACKER CAC 40 » de 2001-01 à 2004-12, puis « ETF CAC 40 » (en 2001 la presse française disait « tracker » ; à confirmer par le boursier). Nom de marque jamais affiché.
- **Carnet** : tuile de la famille SICAV (couleur `vert_clair`, même type moteur) ; picto 32 × 32 distinct : **deux courbes parallèles**, la grande en crème, la copie juste dessous en vert clair (« il copie l'indice »).
- **Fiche** : la fiche SICAV habituelle (4 critères en pastilles, ligne Frais) avec :
  - Frais (cuivre) : « 0,25 % par an · courtage à l'achat et à la vente » ;
  - ligne « Éligible au PEA » (Atkinson 20, zinc clair) si `pea: true` ;
  - **mention pédagogique**, une ligne sous les critères, Atkinson 20 crème, précédée du picto « ? » 8 × 8 : « Il copie le CAC 40 au lieu de choisir des actions : frais minimes, et le résultat de l'indice, ni mieux ni moins bien. » (22 mots) ;
  - la note « * espéré, jamais garanti ; le passé ne prédit rien. » reste.
- **Présentation par le banquier** (contenu du banquier, mise en page existante de la carte) : le comparatif chiffré de docs/49 §3.2 s'affiche dans un **cadre pointillé marqué « hypothèse »** (principe 19) : « Exemple : 10 000 € pendant 20 ans, même marché à 7 % par an. Fonds classique (3 % d'entrée, 2 % par an) : ≈ 25 700 €. Tracker (0,25 % par an) : ≈ 36 700 €. » Deux barres lisses (zinc clair pour le fonds, vert clair pour le tracker) avec le montant écrit au bout ; aucune barre n'est rouge.
- Avec deux canaux ouverts : l'ordre du tracker montre le sélecteur §3.

---

## 5. Bloc de fin « VOTRE OBJECTIF »

### 5.1 Contenu (docs/48 §4.3)
```
┌ VOTRE OBJECTIF ─────────────────────────────────────────────────┐
│ (pousse 32×32)  FAIRE FRUCTIFIER        [ ✓ ATTEINT ]            │
│                 84 mois sur 120 en bonne direction.              │
│ Vos choix visaient 1,8 % de plus par an que le Livret A.         │
│ Résultat réel face à Tata Livret : + 41 200 F. Le marché a fait  │
│ le reste, en bien ou en mal.                                     │
└─────────────────────────────────────────────────────────────────┘
```
- Verdict en **pastille** (cadre `pastille`, 12 × 12) : glyphe + mot en capitales : `✓ ATTEINT` (gain), `~ EN PARTIE` (ambre), `! MANQUÉ` (perte) : **mêmes glyphes que le curseur** (un symbole = un sens). Pastille à contour, fond α 0,16 (pas la pastille pleine ambre, réservée aux récompenses).
- `toit` : 2e ligne = une ligne par étape vécue : « Apport 1988 : atteint · Apport 1993 : écarté » (mots, jamais la couleur seule).
- Partie sans objectif (ancienne sauvegarde) : bloc absent.
- Option (coût faible, si la place le permet au PC) : **ruban de trajectoire** sous la 2e ligne, un rectangle de 3 × 12 px par mois compté, couleur de la zone du mois, grâce en zinc clair ; il montre d'un coup d'œil que le krach n'a pas fait bouger l'aiguille. Purement décoratif : l'information est dans la ligne « n mois sur total ».

### 5.2 Placement
- **PC** : sous la plaque du titre (ou des titres), dans la colonne gauche de 870 px, avant les barres de la rue. En mode « serré » (plusieurs titres, 1 152 × 648) : 2 lignes seulement (verdict + mois sur la même ligne ; phrase finale), picto 16 × 16 ; **aucun défilement au PC** (règle de `fin_demo`).
- **Téléphone** : la pastille du verdict + le nom de l'objectif entrent dans le **récap de tête** (une ligne, Atkinson ≥ 24) ; le reste du bloc va dans la zone qui défile, juste après le récap.
- **Carte de passage** (01/1989, 01/1994, 01/1999) : une ligne « Votre objectif : ✓ bonne direction » (ou `toit` : « Apport du T3 : atteint / manqué / écarté »), glyphe + mot, pas de pause en plus.

---

## 6. Brief dev-ville : le décor 1994-2003 (thème « 1990 »)

### 6.1 Règles
- **Un thème pour deux chapitres** (décision du joueur) : `data/themes/1990.json`, utilisé de 1994-01 à 2003-12 ; dans `data/chapitres/index.json > themes`, ajouter `{ "de": "1994-01", "theme": "1990" }`. La décennie se raconte par des **variantes datées** (mécanisme existant `variantes_datees.gd`).
- Principes de docs/36 §9 : mêmes emplacements, mêmes silhouettes, mêmes points d'ancrage (`FENETRE_BANQUIER`, `PORTE_BANQUE`, `HORLOGE`, `ECRAN`, `NEON`, `ROTATIVE`, `FENETRE_SYLVIE`, `PORTE`) ; ce qui ne change jamais : brique, arbres, plaque bleue, boîte aux lettres jaune, horloge de la banque, Gazette plus haute que tout, fenêtre du conjoint. Rien ne montre l'avenir.
- **Palette : 0 couleur ajoutée.** Correspondances : alu = `zinc_clair` / `gris_pierre` ; anthracite = `goudron_sombre` ; caisson lumineux = face `blanc_chaud`, lettres en émissives (`neon_rose`, `ambre`, `lumiere`) qui restent allumées la nuit ; écrans (Minitel, PC, portable) = `gel` (émissive) ; euro = `bleu_vif` + `or`. Contrôle : `couleurs_hors_palette=0`. (Les 6 couleurs de docs/36 §10.2 restent pour 2020.)
- Passage de 1993 à 1994 : le thème change **derrière la carte de passage** de 01/1994 (la rue est déjà sous le voile ; `regler_theme` diffère déjà le changement pendant une séquence). Départ direct en 1994 ou 1999 : thème « 1990 » dès le départ.
- **Signature de la décennie** : le **panneau publicitaire 4 × 3** sur le pignon aveugle (x 546, entre la maison et la banque, à vérifier dans le cadre de départ sur la capture) : la peinture « CHOCOLAT AU LAIT » reste dessous, plus délavée ; l'affiche du panneau change avec les années (§6.3). Visible à ×1, lisible sans lire : formes et 1 mot en lettres 5 × 7.

### 6.2 Ce qui change dès 01/1994 (table du thème)
| Lieu (x de `BATIMENTS`) | 1984-1993 | 1994-2003 | Coût |
|---|---|---|---|
| Café (−1 380) | auvent vert, lettres peintes | **caisson** « CAFÉ » (lettres `ambre`), auvent conservé | faible |
| Librairie (−375) | LIBRAIRIE | **VIDÉO CLUB** (affiches de films sans titre lisible, cassettes en vitrine), puis TÉLÉPHONIE en 2001 (§6.3) | faible |
| Épicerie (354), boulangerie (1 134) | — | inchangées (continuité) ; caisson sur l'épicerie | faible |
| Tabac (1 488) | carotte | carotte + petit caisson « LOTO » | faible |
| Pignon (546) | pub peinte | **panneau 4 × 3** (cadre `goudron_sombre`, pieds, 2 spots) | moyen |
| Gazette | journal lumineux ambre, néon rose, rotatives | mêmes ; sous l'enseigne, ligne néon « 3615 GAZETTE » (1994-1998) puis « GAZETTE.FR » (1999 →) ; une **parabole** sur le toit (1996 →) | faible |
| Banque | porte bois, distributeur à écran vert | **porte vitrée alu** dans `PORTE_BANQUE` ; distributeur gris à écran `gel` ; enseigne en caisson (lettres `or`), horloge inchangée ; l'appel du banquier : **combiné sans fil** à antenne (3 images, mêmes durées que le combiné) | moyen |
| Maison | inchangée | inchangée ; option : écran beige allumé (`gel`) à une fenêtre autre que celle du conjoint, dès 1998 | faible |
| Horizon | tours et grues | + 1 tour à La Défense, 1 grue de plus | faible |
| Trafic | R5, 205, 4L, fourgonnette, 944, citadines 1990 et 1993 | poids : citadine 1990 : 3, citadine ronde : 2, 205 : 2, R5 : 1, 4L : 0 (une fois par an : clin d'œil), + 4 modèles §6.4 | moyen |
| Passants | épaulettes, walkman | baladeur CD (1994-2001), banane (1994-1999), rollers (1995-2000), **portable à antenne** (part 0,05 en 1997 → 0,2 en 1999 → 0,4 en 2001), sac à dos | faible |

### 6.3 Variantes datées (dans `1990.json > variantes_datees`)
| Début → fin | Effet (`id`) | Ce qu'on voit | Cert. |
|---|---|---|---|
| chaque janvier | `bonne_annee` (existant) | « BONNE ANNÉE 1995 »… ; 01/2000 : « BONNE ANNÉE 2000 » | A |
| 1994-01 → 1996-12 | `pub_3615` | affiche : grand « 3615 » + silhouette de Minitel | B |
| 1997-01 → 1999-12 | `pub_portable` | affiche : téléphone portable géant + « FORFAIT » | B |
| 2000-01 → 2001-12 | `pub_point_com` | affiche : « .COM » + arobase | B |
| 2002-01 → 2002-06 | `pub_euro` | affiche : grand « € » dans un cercle de 12 étoiles `or` sur `bleu_vif` | A |
| 2002-07 → 2003-12 | `pub_internet` | affiche : écran + « INTERNET RAPIDE » (l'ADSL arrive dans les foyers) | B |
| 1995-04 → 1995-05 ; 1997-05 → 1997-06 ; 2002-04 → 2002-06 | `panneaux_vote` (existant) | panneaux électoraux devant l'école | A |
| 1998-07 | `coupe_du_monde` | petits drapeaux tricolores aux fenêtres (3 × 2 px), fanions entre deux lampadaires | A |
| 1998-10 → | `smart` | la petite biplace rejoint le trafic (poids 1) | B |
| 1999-01 → 2001-12 | `double_affichage` | étiquettes « F / € » en vitrine (petits « € » `or`, illisibles à ×1 : c'est voulu) | A |
| 2000-01 → | `cybercafe` | la maison de ville à x −1 155 devient une boutique « CYBER CAFÉ » (3 écrans `gel` en vitrine, lettres `sarcelle`) | B |
| 2000-01 → 2001-12 | `trottinette` | un passant en trottinette pliante (2000 : la mode) | B |
| 2001-06 → | `telephonie` | VIDÉO CLUB → « TÉLÉPHONIE » (portables en vitrine, caisson `bleu_vif`) | C |
| 2001-12 → 2002-02 | `euro_arrivee` | 12/2001 : affiche « € » au tabac (sachets de pièces) ; 01/2002 : **file de 3 passants au distributeur** de la banque | A |

### 6.4 Liste des assets (pixels d'art ; véhicules au format `Vehicules.MODELES`, coordonnées avant `ECHELLE` 1,95)
| # | Asset | Taille | Notes |
|---|---|---|---|
| V1 | `monospace` | 80 × 38 | silhouette générique type Espace / Scénic, sans logo ; caisse haute, pare-brise très long |
| V2 | `compacte_1996` | 70 × 29 | type 106 / Saxo ; 3 portes, feux étirés |
| V3 | `berline_1995` | 84 × 30 | type Laguna / 406 ; arrondie, couleur `vert_sombre` ou `bleu_ardoise` (teintes des années 90) |
| V4 | `smart` | 46 × 32 | biplace très courte, cellule de sécurité `goudron_sombre`, panneaux `or` ou `ciel` |
| V5 | scooter « 50 » (figurine) | 36 × 40 | carénage `rouge_auvent` (jamais `perte`, couleur d'interface) ; passager casqué ; pour les ados du quartier (2000 →) |
| B1 | caisson lumineux d'enseigne | l × 15 | mode `caisson` de `Facades` ; **partagé avec 2020** (docs/36 §10.1) |
| B2 | panneau 4 × 3 + 5 affiches | 96 × 72 (affiche 90 × 60) | cadre, 2 spots, pieds ; affiches = grilles de texte |
| B3 | devanture VIDÉO CLUB / TÉLÉPHONIE / CYBER CAFÉ | largeur du bâtiment × 60 | vitrines : jaquettes (rectangles 4 × 6 colorés), portables (3 × 6), écrans beiges 10 × 8 |
| B4 | porte vitrée alu de la banque | 50 × 84 | dans `PORTE_BANQUE`, 2 vantaux, reflets `vitre_reflet` |
| B5 | distributeur gris | taille de l'actuel | écran `gel` |
| B6 | parabole | 12 × 12 | toit de la Gazette ; une sur un balcon |
| O1 | combiné sans fil | 6 × 14, 3 images | remplace `objet/combine` dans le thème |
| O2 | drapeau tricolore, fanions | 3 × 2 ; guirlande 1 px | Coupe du monde |
| O3 | étiquette « € » | 3 × 3 | double affichage |
| P1 | portable à antenne (passant) | 2 × 5 | tenu à l'oreille, 1 px `gel` |
| P2 | baladeur CD, banane, rollers, trottinette | 3 × 3, 4 × 2, roues 1 px, plancher 18 × 2 + colonne 2 × 24 | accessoires de `personnages.gd` |
| L1 | tour de La Défense, grue | silhouettes `lointain` | horizon |

Coût indicatif : V1-V5 ≈ 1,5 j ; B1-B6 ≈ 2 j ; O, P, L ≈ 1 j ; variantes ≈ 1 j (dont tests `RUE theme=1990 couleurs_hors_palette=0 ancres_identiques=oui`). Captures de contrôle : `rue_theme_1990` (jour, nuit, orage, hiver), `rue_1990_euro` (01/2002), `rue_1990_pub` (une par affiche), `rue_theme_1980` identique à `main` au pixel.
Personnages du foyer (âge, coiffure) : selon les profils des chapitres 1994 et 1999 (équipes A et B), hors de ce brief.

### 6.5 Où une illustration apporterait le plus
Les **5 affiches du panneau 4 × 3** (petites, très visibles, elles racontent la décennie) et un **portrait 48 × 48 « 1995 »** du couple. Tout le reste se fait en code.

---

## 7. Accessibilité et tailles de cible

| Élément | Cible / taille | Règle |
|---|---|---|
| Cartes d'objectif | 460 × 520 PC ; ≈ 390 × 440 téléphone | ≥ 80 px virtuels |
| CHOISIR | 84 PC / 72 téléphone | comme `ChoixDepart` |
| Talon du curseur | 54 visibles, **zone de 84** au téléphone | `meta cible` ; ne dépend pas du survol |
| Bouton × du panneau | 56 × 56 (zone 84) | idem boutons de fermeture existants |
| Sélecteur de canal | 88 PC / 60 téléphone, pleine demi-largeur | 60 = hauteur des parts rapides déjà validée |
| Textes | Atkinson ≥ 20, Pixelify ≥ 28 | docs/16 §3.1 |
| Couleur | jamais seule : glyphe + position + mot (curseur), mot (verdict), cuivre + mot « Frais » (canaux) | principe 4 |
| Contraste | zones sur `nuit` ≥ 5 : 1 ; ✗ en ambre, jamais en rouge de perte | |
| Mouvement | toutes les animations ≤ 0,5 s, coupées par `animations_reduites` ; aucun clignotement > 2 fois | |
| Clavier PC | `1-3`, `← →`, `Entrée` (choix) ; `O` (panneau) ; aucun bouton du HUD ne prend le focus (règle A6 conservée) | |
| Sons | aucun (décision du joueur) | |

Captures de recette ciblée (3 formats) : `objectif_choix`, `objectif_talon` (3 zones + grâce + écarté), `objectif_panneau`, `banque_canal` (achat et vente), `fiche_tracker`, `fin_objectif` (atteint / en partie / manqué, PC serré et téléphone). Contrôle « UI barre » : mêmes replis qu'aujourd'hui (le talon n'entre pas dans la rangée).

---

## 8. Points à trancher

| # | Question | Pour qui | Défaut proposé |
|---|---|---|---|
| Q1 | Accepter le talon sous la date au lieu de « à côté de Tata Livret » (docs/48 §4.1) | Game designer, client | Oui (§2.1) |
| Q2 | Nom du produit : « TRACKER CAC 40 » (2001-2004) puis « ETF CAC 40 » | Boursier, banquier | Oui |
| Q3 | Texte de la fiche du courtage en ligne sans « seul » (§3.4) | Banquier | Oui |
| Q4 | Un même titre détenu acheté en agence et vendu en ligne : simplification acceptée (deux comptes-titres implicites) ? | Banquier, chef de projet | Oui, sans le dire |
| Q5 | Écran beige à la fenêtre de la maison dès 1998 : décor daté seul, ou seulement si le canal en ligne est ouvert ? | Game designer | Daté seul (pas d'information cachée dans le décor) |
| Q6 | Dates B / C des affiches et des boutiques (§6.3) | Boursier | Valeurs du tableau |
