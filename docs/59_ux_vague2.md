# 59. UX de la vague 2 : départ à 6 chapitres, décor 1977-1983 et thème « 2000 », modales de vie, taux élevés (ux-designer, 2026-12-10)

> Commande : `docs/lots/lot_13.md` §1.4 et §2 (ligne docs/59). Lecteurs : chef de projet, dev-interface (13-interface), dev-ville (13-decor), dev-logique (13-vie, pour les données des modales).
> Sources qui priment : `docs/10` (retours du joueur), `docs/16` §9 (rue en grille 960 × 540, palette 67 couleurs), `docs/52` §6 (thème « 1990 », modèle de ce brief), `docs/40` §5 (mort du personnage, note de transmission), `docs/45` (catalogue des événements de vie). Contenus et chiffres définitifs : docs/56 (banquier), docs/57 (boursier), docs/58 (game designer), écrits en parallèle : **tous les textes, montants et noms ci-dessous sont des exemples de mise en page**.
> Contraintes tenues partout : paysage uniquement ; rue en pixel art sur grille 960 × 540, **0 couleur ajoutée** ; interface « cadres pixel, contenu net » ; cibles tactiles ≥ `Ecran.cible_min()` (72 px virtuels en 1440 × 648 à 240 dpi, **84** en 1280 × 720 à 320 dpi, 48 au PC) ; jamais la couleur seule ; rien n'annonce un événement de marché (A5).

---

## 0. En bref

| # | Sujet | Décision proposée | Pour |
|---|---|---|---|
| 1 | Écran de départ | La liste verticale de `ChoixDepart` devient une **grille 3 × 2** de cartes (ordre chronologique), même modale, mêmes touches (1 à 6). Chaque carte : date de départ, nom du chapitre, qui l'on joue, **durée de la partie** (32 ans pour 1977), record. Aucune carte en style principal : le **focus** (cadre ambre) est posé sur le dernier départ choisi, sinon sur 1984. | dev-interface, étape 1 |
| 2 | Décor 1977-1983 | Pas de thème neuf : **9 variantes datées** (8 effets nouveaux, dont 1 facultatif) + 2 vérifications dans `1980.json`, toutes terminées au plus tard en 12/1983 (la rue de 1984 reste identique au pixel). Coût ≈ 2,5 dev-j. | dev-ville |
| 3 | Thème « 2000 » (2004-2013) | Suite directe de « 1990 » : signature = **écran plat de la Gazette** + nouvelles affiches du panneau 4 × 3 (5 affiches datées, 2004-2009) ; supérette, agence immobilière, ravalement d'un immeuble, 3 véhicules neufs, fumeurs devant le café en 2008. 0 couleur ajoutée. Coût ≈ 6 dev-j. | dev-ville |
| 4 | Modales de vie | **Décès d'un parent** : faire-part à liseré noir (page 1) puis **note de transmission** à deux colonnes (page 2 : « ce qui se passe » / « s'il s'y était pris de son vivant », hypothèse en pointillé), droits en cuivre, délai visible. **Séparation / divorce** : une carte sobre à liseré ardoise, tableau « ce qui change » (avant → après), un seul bouton. Signes dans la rue : enveloppes de condoléances, voiture cabossée, valise du conjoint qui part. | dev-interface étape 2, dev-ville, dev-logique (données) |
| 5 | Taux de 1977-1983 | Le taux reste écrit en encre (jamais vert parce qu'il est haut) ; dès que les prix montent de **5 % ou plus sur un an**, la carte du banquier, la fiche du carnet et le relevé de décembre ajoutent **la hausse des prix** et l'écart « au-dessus / en dessous des prix » (▲▼ + mot). Rien dans la barre haute. | dev-interface, dev-logique |

---

## 1. Écran de départ à 6 chapitres

### 1.1 Constat et principe

- Aujourd'hui (`scripts/ui/choix_depart.gd`) : modale « CHOISISSEZ VOTRE DÉPART », une carte par chapitre ouvert **empilée verticalement** (120 px au PC, 84 au téléphone), la 1re en style principal. À 6 cartes : 6 × 84 + 5 × 10 + titre + RETOUR + marges ≈ 720 px : **ne tient plus en 648**.
- L'écran de création complet (frise de 10 tuiles, puces d'année, profils : docs/40 §4) reste **hors vague 2** (lot 13 §1.1). Ici : la même modale, en **grille**, qui servira jusqu'à 9 chapitres (3 × 3) ; au-delà, on passe à l'écran de docs/40.
- Règle de grille (calculée, pas écrite en dur) : n ≤ 3 → 1 rangée de n ; n = 4 → 2 × 2 ; 5 ≤ n ≤ 9 → **3 colonnes**, ⌈n / 3⌉ rangées. Ordre : **chronologique** (tri de `ChoixDepart.cartes()` par `debut`, pas par l'ordre d'`index.json`), lecture gauche → droite, haut → bas : 1977 1984 1989 / 1994 1999 2004.
- **Pas de carte « principale »** (principes 11 et 26 : ne pas pousser) : toutes les cartes ont le style secondaire (cadre + fond panneau). Le **focus** clavier (cadre ambre 2 texels + « › » à droite de la date) est posé à l'ouverture sur le **dernier départ choisi** (préférence locale `dernier_depart`, comme « Ne plus afficher » du saut), sinon sur `chapitre_defaut` (1984). Au toucher, il n'y a pas de présélection : on touche la carte voulue.

### 1.2 Contenu d'une carte (5 lignes, toutes lues dans les données)

| Ligne | Texte (exemple) | Source | PC | Téléphone |
|---|---|---|---|---|
| 1 | `1` (petit, en haut à gauche) + **JANVIER 1977** | rang ; `config.debut` (`Dates.texte(…, true)`, déjà fait) | rang Atkinson 20 secondaire ; date **Atkinson gras 34** | rang 20 ; date gras 30 |
| 2 | Les années de l'or | `index.json > chapitres[].nom` (nom définitif : docs/58) | Atkinson 26, `TEXTE` | 22 |
| 3 | Gérard, 19 ans, et Sylvie | **nouvelle clé** `chapitre.json > titre > qui` : gabarit rendu par `Gabarits.rendre` (« {prenom}, {age} ans, et {proche} ») ; absente : ligne masquée | Atkinson 22, `TEXTE_2` | 20 |
| 4 | **32 ans de jeu, jusqu'en décembre 2008** | calculée : `Donnees.derniere_annee()` − année de départ + 1 | Atkinson 22, `TEXTE` | forme courte « 32 ans · jusqu'à fin 2008 » (20) |
| 5 | Record ▲ + 12 % · ou · Pas encore joué | même chiffre que la rangée « Meilleur résultat » de l'écran titre pour ce départ (record de partie) ; flèche et signe toujours présents | Atkinson gras 22 (« Pas encore joué » : 20, secondaire) | 20 |

- La ligne 4 est **la seule annonce de la longueur** avant de commencer (principe 22) : indispensable maintenant qu'une partie va de 5 à 32 ans. Pas d'estimation en heures (inconnue).
- Débordement : aucune ligne ne passe à la ligne ; si une ligne dépasse la largeur utile, forme courte (ligne 4), puis « … » (lignes 2 et 3). Contrôle de capture : `debordements=0`.

### 1.3 PC 1920 × 1080 (et 1920 × 1009 fenêtré)

```
┌▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┐  panneau 1 600 × ≈ 640
▓                          CHOISISSEZ VOTRE DÉPART     (Pixelify 44, néon)                         ▓  marges 40 / 28
▓ ┌────────────────────────────┐  ╔════════════════════════════╗  ┌────────────────────────────┐ ▓
▓ │1                           │  ║1                           ║  │3                           │ ▓
▓ │ JANVIER 1977   (gras 34)   │  ║ JANVIER 1984 ›   (focus)   ║  │ JANVIER 1989               │ ▓  cartes 493 × 196
▓ │ Les années de l'or   (26)  │  ║ Les années fric            ║  │ Le franc fort              │ ▓  écart 20
▓ │ Gérard, 19 ans, et Sylvie  │  ║ Gérard, 26 ans, et Sylvie  │  │ Christine, 34 ans, et …    │ ▓
▓ │ 32 ans de jeu, jusqu'en    │  ║ 25 ans de jeu, jusqu'en    ║  │ 20 ans de jeu, jusqu'en    │ ▓
▓ │ décembre 2008… (voir §1.2) │  ║ décembre 2008              ║  │ décembre 2008              │ ▓
▓ │ Pas encore joué      (20)  │  ║ Record ▲ + 12 %  (gras 22) ║  │ Record ▼ − 3 %             │ ▓
▓ └────────────────────────────┘  ╚════════════════════════════╝  └────────────────────────────┘ ▓
▓ ┌────────────────────────────┐  ┌────────────────────────────┐  ┌────────────────────────────┐ ▓
▓ │4  JANVIER 1994             │  │5  JANVIER 1999             │  │6  JANVIER 2004             │ ▓
▓ │ La Bourse pour tous        │  │ L'euro et la bulle         │  │ (nom : docs/58)            │ ▓
▓ │ …                          │  │ …                          │  │ …   5 ans de jeu, jusqu'en │ ▓
▓ │                            │  │                            │  │ décembre 2008              │ ▓
▓ └────────────────────────────┘  └────────────────────────────┘  └────────────────────────────┘ ▓
▓                               ┌▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┐                                          ▓
▓                               ▓        RETOUR          ▓   360 × 84, secondaire                   ▓
▓                               └▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┘                                          ▓
└▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┘
```
(Au PC la ligne 4 tient sur **une** ligne : « 32 ans de jeu, jusqu'en décembre 2008 » en Atkinson 22 ≈ 380 px pour 457 utiles ; la maquette la coupe faute de place.)

| Mesure | Valeur |
|---|---|
| Panneau | largeur `min(1 600, vue.x − 60)` ; marges 40 (côtés), 28 (haut, bas) ; largeur utile 1 520 |
| Cartes | (1 520 − 2 × 20) / 3 = **493 × 196** ; marge intérieure 18 × 14 ; contenu 42 + 32 + 28 + 28 + 28 = 158 + 28 = 186 ≤ 196 |
| Budget vertical | 28 + titre 56 + 16 + (2 × 196 + 16) + 16 + RETOUR 84 + 28 = **636** (tient en 1 009) |

### 1.4 Téléphone 1440 × 648 (cible 72)

```
┌▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┐  panneau 1 400 × ≈ 560
▓                     CHOISISSEZ VOTRE DÉPART  (Pixelify 36)                  ▓  marges 24 / 12
▓ ┌─────────────────────────┐ ╔═════════════════════════╗ ┌─────────────────────────┐ ▓
▓ │1 JANVIER 1977 (gras 30) │ ║2 JANVIER 1984 ›         ║ │3 JANVIER 1989           │ ▓  cartes 442 × 176
▓ │Les années de l'or  (22) │ ║Les années fric          ║ │Le franc fort            │ ▓  écart 12
▓ │Gérard, 19 ans, et Sylvie│ ║Gérard, 26 ans, et Sylvie║ │Christine, 34 ans, et …  │ ▓
▓ │32 ans · jusqu'à fin 2008│ ║25 ans · jusqu'à fin 2008║ │20 ans · jusqu'à fin 2008│ ▓
▓ │Pas encore joué     (20) │ ║Record ▲ + 12 %          ║ │Record ▼ − 3 %           │ ▓
▓ └─────────────────────────┘ ╚═════════════════════════╝ └─────────────────────────┘ ▓
▓ ┌─────────────────────────┐ ┌─────────────────────────┐ ┌─────────────────────────┐ ▓
▓ │4 JANVIER 1994           │ │5 JANVIER 1999           │ │6 JANVIER 2004           │ ▓
▓ │ …                       │ │ …                       │ │ … 5 ans · jusqu'à fin…  │ ▓
▓ └─────────────────────────┘ └─────────────────────────┘ └─────────────────────────┘ ▓
▓                         ┌▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┐                                         ▓
▓                         ▓      RETOUR      ▓  320 × max(72, cible_min)               ▓
▓                         └▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┘                                         ▓
└▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓┘
```

| Mesure | Valeur |
|---|---|
| Panneau | largeur `vue.x − 40` = 1 400 ; marges 24 / 12 ; utile 1 352 |
| Cartes | (1 352 − 2 × 12) / 3 = **442 × 176** ; marge intérieure 14 × 12 ; contenu 38 + 28 + 26 + 26 + 26 = 144 + 24 = 168 ≤ 176 |
| Budget vertical | 12 + 45 + 10 + (2 × 176 + 10) + 10 + 72 + 12 = **523** dans 648 (marge de 125 : aucun défilement) |

### 1.5 Téléphone 1280 × 720 (cible **84**)

| Mesure | Valeur |
|---|---|
| Panneau | largeur 1 240 ; utile 1 192 |
| Cartes | (1 192 − 24) / 3 = **389 × 190** ; largeur de texte 361 : ligne 4 en forme courte obligatoire (« 32 ans · jusqu'à fin 2008 » ≈ 240 px en 20) ; ligne 3 « Christine, 34 ans, et Patrick » ≈ 290 px : tient |
| RETOUR | hauteur `max(72, cible_min)` = **84** (aujourd'hui 72 en compact : à corriger, c'est sous la cible de ce format) |
| Budget vertical | 12 + 45 + 10 + (2 × 190 + 10) + 10 + 84 + 12 = **563** dans 720 |

### 1.6 Interaction

| Action | PC | Téléphone |
|---|---|---|
| Choisir | clic sur une carte ; touches **1 à 6** ; flèches (voisins de focus de la grille) puis Entrée | toucher une carte (pas de double toucher, pas de survol) |
| Revenir | RETOUR, Échap, clic extérieur → « retour » (inchangé) | RETOUR, toucher extérieur |
| Retour visuel | à la pression : la carte descend d'1 texel (règle 21 : pas de mise à l'échelle), 0,08 s | idem |

Contrôle de capture (scénario `depart_n`, remplace `depart_4`, sur `ChoixDepart.cartes()` réelles, 6 chapitres ouverts par `Donnees.ouvrir_pour_test`) :
`UI depart_n cartes=6 colonnes=3 rangees=2 ordre=1977,1984,1989,1994,1999,2004 focus=<id> cible_min=<c> plus_petite=<h> retour=<h> debordements=0 dans_ecran=oui` aux 3 formats.

---

## 2. Décor

### 2.1 Variantes 1977-1983 du thème « 1980 »

**Règles**
- Pas de thème neuf (décision D-J3, confirmée) : `data/themes/1980.json > variantes_datees` reçoit des lignes **toutes terminées au plus tard en 1983-12**. Aucune ne touche 1984 : `rue_theme_1980` en 1984 reste identique au pixel à `main` (CA-D1). Mettre à jour la `_note` de `1980.json` et le commentaire de `variantes_datees.gd` (« aucune variante avant 01/1989 » devient « aucune variante entre 01/1984 et 12/1988 »).
- Effets nouveaux à ajouter à `VariantesDatees.EFFETS` ; ceux qui **retirent** un élément de 1984 (205, 944, walkman) sont des effets « avant » : actifs de 1977-01 jusqu'au mois qui précède l'apparition réelle.
- Passage 1983 → 1984 : la carte de passage de 01/1984 couvre la rue, mais aucune variante ne bascule à ce moment-là (les dernières « avant » finissent en 12/1981 et 02/1983) ; seules `bonne_annee` et les variantes « jusqu'à 1983-12 » s'éteignent, derrière la carte.

| Début → fin | Effet (`id`) | Ce qu'on voit | Coût | Cert. |
|---|---|---|---|---|
| chaque janvier 1977 → 1983 | `bonne_annee` (existant) | « BONNE ANNÉE 1977 »… sur le journal lumineux | 0 | A |
| 1977-01 → 1983-02 | `avant_205` (nouveau) | la 205 n'existe pas encore (sortie le 24/02/1983) : la voiture garée devant la maison et la 205 du trafic deviennent une **R5** (modèle existant, carrosserie `orange`, teinte des années 70) | faible : remplacement de modèle daté | A |
| 1977-01 → 1981-12 | `porsche_924` (nouveau) | la Porsche de Jean-Mi, si elle est dans le chapitre (docs/58), est une **924** : silhouette de la 944 **sans élargisseurs d'ailes** (passages de roue redessinés, −2 px de bosse) ; même place, même couleur | faible | B |
| 1977-01 → 1979-12 | `avant_walkman` (nouveau) | l'ado au walkman n'a pas de walkman (vendu en France à partir de 1980) ; il porte un **pantalon à pattes d'éléphant** (2 px plus large en bas, `bleu_ardoise`) | faible : 2 options de `voisins.gd` | B |
| 1978-02 → 1978-03 ; 1979-05 → 1979-06 ; 1981-04 → 1981-06 ; 1983-02 → 1983-03 | `panneaux_election` (nouveau, **réutilisable**) | législatives 1978, européennes 1979, présidentielle et législatives 1981, municipales 1983 : **4 panneaux métalliques numérotés** devant l'école (cadre `goudron_sombre`, numéros 1 à 4 en `blanc_chaud` 3 × 5, affiches = aplats de couleur **sans visage ni nom**, 2 déchirées) | faible : 1 objet 72 × 40 | A |
| 1979-10 → 1981-05 | `chasse_au_gaspi` (nouveau, **facultatif**) | campagne d'économies d'énergie : la nuit, **les vitrines des boutiques sont éteintes** (café, librairie, épicerie, boulangerie, tabac) ; enseigne de la Gazette, lampadaires et fenêtres inchangés (ancres et séquences intactes) | faible : calque de lumière | C (dates à confirmer par docs/57) |
| 1977-01 → 1981-12 | `mobylette` (nouveau) | une **Mobylette bleue** (figurine sur cyclomoteur 36 × 40, réservoir `bleu_vif`, fumée 2 images `zinc_clair`) passe de temps en temps (poids 1 dans le trafic des deux-roues) | moyen : 1 sprite | B |
| 1977-01 → 1983-12 | `cabine_ptt` (nouveau) | la cabine téléphonique (si elle existe déjà dans la rue : sinon rien) porte le bandeau **« PTT »** ; vitres à petits carreaux | faible | B |
| 1977-01 → 1980-12 | `pub_fraiche` (nouveau) | la peinture murale « CHOCOLAT AU LAIT » du pignon (x 546) est **plus vive** (lettres `blanc_chaud` au lieu de `creme`, 0 pixel usé) : elle se délave au fil des décennies (1984 : état actuel ; 1994 : délavée sous le panneau) | faible : 1 table de substitution | C |
| 1977-01 → 1983-12 | `sans_distributeur` | **rien à faire** : le distributeur n'apparaît qu'en 1986 (`banque.gd`) ; à vérifier en capture 1978 | 0 | A |
| 1977-01 → 1983-12 | `sans_minitel` | **rien à faire** : la rue de 1984 n'a ni kiosque 3615 ni Minitel (vérifié dans `scripts/pixel`) ; ne pas en ajouter avant 1984 | 0 | A |

Ce qu'il **ne faut pas** mettre : aucun symbole politique de mai 1981 (rose, poing) ; rien qui évoque les nationalisations, le contrôle des changes ou l'or (ce sont des notifications et la Gazette, docs/58) ; pas de queue devant la banque en 1981 (ce serait annoncer un événement de marché ou le commenter par le décor).

Captures de contrôle : `rue_1978` (jour, avec panneaux électoraux 03/1978), `rue_1979_nuit` (gaspi), `rue_1981` (924, R5 garée), `rue_1982` (944, R5 garée), `rue_1983_04` (205 garée), `rue_theme_1980` en 1984 identique à `main`. Ligne : `RUE theme=1980 date=<aaaa-mm> variantes=<liste> couleurs_hors_palette=0 ancres_identiques=oui`.

**Correction à signaler (hors CA, au chef de projet)** : `1990.json` utilise `panneaux_vote` (panneaux « OUI / NON » du référendum de 1992) pour les élections de 1995, 1997 et 2002 ; ce sont des élections, pas des référendums. `panneaux_election` les remplace (captures de 1995, 1997, 2002 changées, aucune référence de logique touchée).

### 2.2 Thème « 2000 » (2004-01 → 2013-12) : brief pour dev-ville

#### 2.2.1 Règles
- `data/themes/2000.json`, ligne `{ "de": "2004-01", "theme": "2000" }` dans `index.json > themes` (colonne dev-ville). Un thème pour deux chapitres (2004-2008 puis 2009-2013) ; ce brief détaille 2004-2008 et réserve la suite.
- **Point de départ = la rue de 12/2003** (état final du thème « 1990 ») : les tables de thème ne s'héritent pas (fichier entier) ; `2000.json` **recopie** les clés de `1990.json` qui restent vraies (caissons, porte vitrée, distributeur, combiné sans fil, panneau 4 × 3, loto, parabole, ligne « GAZETTE.FR ») et **replie en permanent** ce qui était une variante datée en 1990 (`telephonie`, `cybercafe`, `smart`, `monospace`, `compacte_1996`, `parabole`, `ligne_fr`).
- Mêmes emplacements, mêmes silhouettes, **mêmes ancres** (`FENETRE_BANQUIER`, `PORTE_BANQUE`, `HORLOGE`, `ECRAN`, `NEON`, `ROTATIVE`, `FENETRE_SYLVIE`, `PORTE`). Constantes : brique, arbres, plaque bleue, boîte aux lettres jaune, bouche d'incendie, horloge, Gazette plus haute que tout, lampadaires à cloche (ils changent en 2020 seulement).
- Changement **derrière la carte de passage** de 01/2004 (comme 01/1994) ; départ direct en 2004 : thème « 2000 » dès le départ.
- **Palette : 0 couleur ajoutée** (les 6 de docs/36 §10.2 restent pour 2020). Correspondances :

| Matière d'époque | Couleurs existantes |
|---|---|
| PVC blanc (fenêtres neuves) | `blanc_chaud` (cadre 2 px), appui `zinc_clair` |
| Enduit clair d'un ravalement | `pierre_claire` (éclairé) / `pierre` / `pierre_ombre` (ombre) |
| Alu, inox | `zinc_clair` / `gris_pierre` |
| Anthracite (potelets, cadre d'écran) | `goudron_sombre` |
| Écran plat, écran de téléphone | fond `nuit`, lueur `gel` (émissive) |
| Lettres de caisson | `ambre`, `neon_rose`, `lumiere` (émissives, allumées la nuit) |
| Fumée | `zinc_clair` (1 px, 2 images) |

- Contrôle : `RUE theme=2000 couleurs_hors_palette=0 ancres_identiques=oui`.

#### 2.2.2 Signature : l'écran plat de la Gazette
Le journal lumineux à points (ambre, sur pieds) devient un **écran plat** dans le même rectangle `ECRAN` : cadre fin de 2 px `goudron_sombre`, fond `nuit` **uni** (plus de grille de points visible), 2 fixations courtes au lieu des pieds ; le texte garde la police à points de la Gazette (même API d'écriture, mêmes largeurs) mais en **pas plus serré d'1 px** si la largeur le permet, sinon inchangé ; lettres `lumiere`, ▲ `gain`, ▼ `perte` **avec la flèche** comme aujourd'hui. Sous l'enseigne, la ligne néon « GAZETTE.FR » reste. C'est ce que le joueur voit changer en passant 2003 → 2004 ; le panneau 4 × 3, déjà connu, porte les années.

#### 2.2.3 Ce qui change dès 01/2004 (table du thème)

| Lieu (x de `BATIMENTS`) | 12/2003 (« 1990 ») | 2004-2008 (« 2000 ») | Coût |
|---|---|---|---|
| Café (−1 380) | caisson « CAFÉ » ambre, auvent | inchangé + **chevalet d'ardoise** sur le trottoir (12 × 20, `ardoise_sombre`, 3 lignes de craie `blanc_chaud` illisibles) ; 2008 : fumeurs dehors (§2.2.5) | faible |
| Maison de ville (−1 155) | CYBER CAFÉ | CYBER CAFÉ jusqu'en 12/2006 ; puis **« IMMOBILIER »** (§2.2.5) | faible |
| Boutique (−375) | TÉLÉPHONIE, portables à antenne en vitrine | TÉLÉPHONIE, vitrine de **téléphones à clapet** (3 × 6, charnière 1 px `gris_pierre`) ; 2008 : téléphones à écran (§2.2.5) | faible |
| Épicerie (354) | caisson ambre | caisson **« SUPÉRETTE »** + petite ligne « OUVERT 7J/7 » (lettres `ambre`, non clignotantes) ; vitrine à affichettes promo (rectangles `or`) | faible |
| Pignon (546) | panneau 4 × 3, affiche « INTERNET RAPIDE » | même panneau, **5 affiches datées** (§2.2.4) | faible (5 grilles) |
| Immeuble (1 308) | brique | **ravalé** : enduit clair (`pierre_claire` / `pierre` / `pierre_ombre`), fenêtres **PVC blanc** sans petits bois, appuis alu ; prépare le ravalement de 2020 (docs/36 §10.1, même bâtiment) | moyen : mode `facade: "enduit"` de `Facades` |
| Boulangerie (1 134), tabac (1 488) | — | inchangés (carotte et loto) | 0 |
| Gazette | journal lumineux ambre, « GAZETTE.FR », parabole | **écran plat** (§2.2.2) ; reste inchangé | moyen |
| Banque | porte vitrée alu, caisson or, distributeur gris, combiné sans fil | même porte ; **distributeur à écran couleur** (boîtier `zinc_clair`, bandeau `bleu_vif`, écran `gel` avec une bande `ambre`), même taille ; combiné sans fil conservé (l'appel du banquier ne change pas) | faible |
| Maison du joueur | écran beige à une fenêtre (option 1998) | **écran plat** à cette fenêtre (lueur `gel` plus large, cadre `goudron_sombre`) ; **un bac de tri** à couvercle jaune (`or`, corps `goudron_sombre`, 15 × 21) près du muret ; fenêtre du conjoint **inchangée** | faible |
| Trottoir | — | **potelets** anti-stationnement (3 × 16, `goudron_sombre`, tête `zinc_clair`) par 3 devant le café et la supérette | faible |
| Horizon | 1 tour de plus, 1 grue | + 1 grue ; 2008 : une tour de verre plus haute (§2.2.5) | faible |
| Trafic | citadines 1990 et 1993, 205, monospace, compacte 1996, berline 1995, smart | poids : **citadine 2000 : 3**, monospace : 2, **ludospace : 2**, compacte 1996 : 1, citadine ronde : 1, smart : 1, 205 : 1, berline 1995 : 1 ; R5 et 4L : 0 (clin d'œil une fois par an) ; 2007 → : **crossover** (poids 1) | moyen |
| Voiture garée devant la maison | 205 | selon le profil du chapitre 2004 (docs/58) ; par défaut **citadine 2000** ; Gérard en continuité garde la voiture de 2003 | faible |
| Passants | baladeur CD, portable à antenne (0,4), banane, sac à dos | **portable à clapet** à l'oreille (0,4 ; asset P1 existant redessiné 2 × 5 avec charnière) ; **écouteurs blancs** (fil 1 px `blanc_chaud`, 0,2) ; sac à dos ; casquette ; baladeur CD, banane et rollers retirés | faible |
| Nuit | — | 2 ou 3 fenêtres de la rue à **lueur bleutée** `gel` (écrans plats) en plus des fenêtres jaunes | faible |

#### 2.2.4 Les 5 affiches du panneau 4 × 3 (90 × 60, `decor_1990.affiche()` étendu)

Une forme reconnaissable + **un seul mot** en lettres 5 × 7, lisibles sans lire. Aucune marque, aucun logo, **aucune publicité financière** (crédit, placement, immobilier : ce serait commenter le marché, A5).

| Début → fin | `id` | Dessin | Mot | Cert. |
|---|---|---|---|---|
| 2004-01 → 2005-03 | `pub_ecran_plat` | grand téléviseur extra-plat (rectangle `nuit` 54 × 30, cadre `goudron_sombre`, reflet diagonal `vitre_reflet`, pied fin) sur fond `bleu_vif` | « PLAT » (`ambre`) | B |
| 2005-04 → 2006-03 | `pub_tnt` | petit téléviseur + boîtier adaptateur posé dessus, 4 traits d'ondes | « TNT » (taille 3) | A (lancement le 31/03/2005) |
| 2006-04 → 2006-12 | `pub_mp3` | silhouette `encre` qui danse, fil d'écouteurs `blanc_chaud`, fond uni `neon_rose` | « MP3 » | B |
| 2007-01 → 2007-10 | `pub_gps` | carte routière stylisée (routes `blanc_chaud` sur `vert`), flèche `ambre` | « GPS » | B |
| 2007-11 → 2009-12 | `pub_tactile` | main qui tient un téléphone **sans clavier**, écran `gel` plein | « TACTILE » | B (1er smartphone tactile vendu en France : 11/2007) |

Suite (chapitre 2009-2013, à écrire avec lui) : tablette (2010), « 4G » (2012-2013), vélo en libre-service ; à caler par le boursier.

#### 2.2.5 Variantes datées (`2000.json > variantes_datees`)

| Début → fin | Effet (`id`) | Ce qu'on voit | Cert. |
|---|---|---|---|
| chaque janvier | `bonne_annee` | « BONNE ANNÉE 2004 »… sur l'écran plat | A |
| voir §2.2.4 | `pub_*` (5) | affiches du panneau | A / B |
| 2004-03 ; 2004-06 ; 2007-04 → 2007-06 ; 2008-03 | `panneaux_election` (§2.1) | régionales, européennes, présidentielle et législatives, municipales | A |
| 2005-05 | `panneaux_vote` (existant, OUI / NON) | référendum du 29/05/2005 : cette fois c'est un référendum | A |
| 2006-07 | `coupe_du_monde` (existant) | drapeaux aux fenêtres, fanions (finale de la Coupe du monde, 09/07/2006) | A |
| 2007-01 → | `immobilier` | CYBER CAFÉ → **« IMMOBILIER »** : caisson à face `bleu_vif`, lettres `lumiere` ; vitrine d'annonces (rectangles 8 × 10 `blanc_chaud`, vignette 3 × 3 `ciel` ou `brique` : pas de prix lisible) | C |
| 2007-01 → | `crossover` | le crossover rejoint le trafic | B |
| 2008-01 → | `fumeurs_dehors` | interdiction de fumer dans les cafés (01/01/2008) : **2 figurines immobiles devant le café**, cigarette 2 × 1 `blanc_chaud`, fumée 2 images `zinc_clair` | A |
| 2008-01 → | `vitrine_tactile` | dans la vitrine TÉLÉPHONIE, la moitié des clapets devient des téléphones à écran (4 × 7, `gel`) | B |
| 2008-01 → | `tour_verre` | à l'horizon, une tour de verre plus haute que les autres (silhouette en biseau, `lointain_sombre`) | B |

Ce qu'il ne faut pas mettre : rien sur la crise de 2007-2008 (pas de panneaux « À VENDRE » en plus, pas de vitrine vide en 2008, pas de file devant la banque) ; la Gazette et le journal racontent la crise, la rue vit sa vie.

#### 2.2.6 Liste des assets (pixels d'art ; véhicules au format `Vehicules.MODELES`, coordonnées avant `ECHELLE` 1,95)

| # | Asset | Taille | Notes |
|---|---|---|---|
| V1 | `citadine_2000` | 74 × 30 | type Clio II / 206, sans logo : capot plongeant, phares étirés en amande, 5 portes, toit arrondi ; corps `gris_pierre` (gris métallisé de l'époque) ou `bleu_ardoise` |
| V2 | `ludospace` | 78 × 38 | type Kangoo / Berlingo : caisse haute et carrée, porte latérale coulissante (rail 1 px), capot court ; `blanc_chaud` ou `vert` |
| V3 | `crossover` | 78 × 34 | type Qashqai (2007) : caisse surélevée, passages de roue soulignés de plastique `goudron_sombre` (2 px), vitres hautes et fines |
| B1 | écran plat de la Gazette | rectangle `ECRAN` | §2.2.2 ; même API de texte |
| B2 | 5 affiches | 90 × 60 | §2.2.4 ; grilles de texte |
| B3 | devanture « IMMOBILIER » | largeur du bâtiment × 60 | caisson + vitrine d'annonces |
| B4 | vitrine clapets / tactiles | vitrine de −375 | 2 états |
| B5 | caisson « SUPÉRETTE » + « OUVERT 7J/7 » | mode `caisson` existant | |
| B6 | façade enduite + fenêtres PVC (1 308) | largeur du bâtiment | mode `facade: "enduit"` (sans couleur neuve), **réutilisé en 2020** |
| B7 | distributeur couleur | taille de l'actuel | |
| O1 | chevalet d'ardoise | 12 × 20 | |
| O2 | bac de tri | 15 × 21 | réutilisé en 2020 |
| O3 | potelets | 3 × 16 | |
| O4 | écran plat à une fenêtre | dans la fenêtre | lueur `gel` |
| P1 | portable à clapet, écouteurs blancs, casquette | 2 × 5, fil 1 px, 6 × 3 | accessoires de `personnages.gd` |
| P2 | fumeur | figurine existante + 2 images de fumée | |
| L1 | grue, tour de verre | silhouettes `lointain` | |

Coût indicatif : V1-V3 ≈ 1,2 j ; B1-B7 ≈ 2,8 j ; O, P, L ≈ 0,8 j ; variantes et tests ≈ 0,8 j ; captures ≈ 0,4 j ; total ≈ **6 dev-j** (conforme au plan). Captures : `rue_theme_2000` (jour, nuit, orage, hiver), `rue_2000_pub` (une par affiche), `rue_2008_01` (fumeurs, tactiles, tour), `rue_2005_05` (référendum), `rue_theme_1990` en 2003 et `rue_theme_1980` en 1984 identiques à `main`.

#### 2.2.7 Où une illustration apporterait le plus
Les **5 affiches** (petites, très vues) et un **portrait 48 × 48** du profil de 2004 ; tout le reste en code.

### 2.3 Signes de la vie du foyer dans la rue (dev-ville, si 13-vie les déclenche)

Principe 16 (« trois indices ») et principe 19 (sujets graves, sobrement) : la rue **montre** sans expliquer ; l'information est dans la modale et dans « Mon foyer », jamais seulement dans le décor. Demande au moteur (dev-logique, 13-vie) : une fonction pure `signes_rue(ab) -> PackedStringArray` (jetons `voiture_cabossee`, `deuil`, `separe`), lue par la rue comme les variantes datées.

| Jeton | Quand (proposition) | Ce qu'on voit | Coût |
|---|---|---|---|
| `voiture_cabossee` | mois de « L'accrochage » (docs/45 n° 6) et le suivant | sur la **voiture garée devant la maison** (quel que soit le modèle) : coin avant froissé (dents de scie de 3 px `encre`), phare avant éteint (`goudron_sombre`), pare-chocs descendu d'1 px ; **calque générique** posé sur le quart avant de la boîte du modèle | faible |
| `deuil` | mois du décès d'un parent | **3 enveloppes blanches bordées de noir** (6 × 4, `blanc_chaud` + liseré `encre` 1 px) dépassent de la boîte aux lettres jaune ; rien d'autre (pas de crêpe, pas de couleur sombre plaquée sur la maison) | faible |
| `separe` | du mois de la séparation à la fin de partie | à la fermeture de la carte : le conjoint **sort par la porte avec une valise** (8 × 6, `bois`) et marche jusqu'au **bord droit** (≤ 2 s, passable d'un toucher, principe 24 : l'ailleurs par le bord) ; ensuite la **fenêtre du conjoint** garde sa place (ancre `FENETRE_SYLVIE`) mais montre un **rideau tiré** (`creme`, plis 1 px) et une plante sur l'appui | moyen (1 séquence courte) |

- `separe` est la seule exception assumée à « la fenêtre du conjoint ne change jamais » (docs/36 §9.4) : c'est l'état du foyer qui change, pas l'époque.
- Côté interface (dev-interface) : avec `separe`, la tête d'humeur du conjoint sous « MA MAISON » disparaît ; « Mon foyer » affiche « Séparé depuis juin 1991 » (ou « Divorcée depuis… », accord selon le profil).
- Option P2, non demandée ici : le jour des obsèques, le personnage et le conjoint sortent en vêtements sombres vers le bord gauche. À ne faire que si le joueur trouve la note trop « hors de la rue ».

---

## 3. Modales de vie (dev-interface, étape 2 ; données : dev-logique 13-vie, textes : banquier et game designer)

### 3.1 Principes communs
1. **Sobre** : pas de rouge, pas de son, pas de tremblement, pas de particules ; le patrimoine qui bouge **roule** dans la barre sans pluie de pièces (le décès d'un parent n'est pas une bonne nouvelle, même s'il fait monter le patrimoine).
2. **Un lieu** : tout part de la **maison** (enveloppe qui vole de la porte : mécanique du courrier existante), source « maison » dans l'historique.
3. **Pas de choix** : ces événements sont subis ; un seul bouton par page, Entrée. Ni Échap ni clic extérieur (comme la mort, docs/40 §5.3) : ils sont rares (≤ 1 par chapitre pour un parent, ≤ 1 par partie pour la séparation) et portent une leçon.
4. **Jamais de reproche, jamais de conseil** : ni « vous auriez dû », ni « pensez à ». L'hypothèse dit ce qui se serait passé autrement, en cadre **pointillé** + mot « hypothèse » (`CadreHypothese` existant pour le style).
5. **Frais et droits en cuivre** avec le losange ◆ (principe 12) ; montants reçus en **encre**, jamais en vert ; baisses de budget en encre avec ▼.
6. Monnaie de la date (F avant 2002, € après) ; certitude affichée si B ou C (petite mention sous la légende).

### 3.2 Décès d'un parent : page 1, le faire-part

**PC** (papier crème 1 040 × ≈ 470 ; **liseré `encre` de 1 texel** à 2 t du bord, comme le faire-part de docs/40)

```
┌▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒┐
│ ┌──────────────────────────────────────────────────────────────────────────┐ │ ← liseré encre 1 t
│ │ [env] FAIRE-PART · MARS 1996   (petites cap. 20, pierre_ombre)  ┌──────┐ │ │
│ │                                                                 │ fleur│ │ │ timbre ardoise,
│ │ LE PÈRE DE GÉRARD S'EST ÉTEINT          (Atkinson gras 34, encre)│ 16×16│ │ │ sans valeur
│ │                                                                 └──────┘ │ │
│ │ Robert avait 79 ans.                                (Atkinson 26)        │ │
│ │ Jeanne, sa femme, reste dans la maison de famille. Gérard et sa sœur     │ │
│ │ Annie sont ses héritiers.                    (Atkinson 24, TEXTE_PAPIER_2)│ │
│ │                                                                          │ │
│ │ ◆ Frais d'obsèques, part de Gérard : 2 400 F            (cuivre, gras 24) │ │
│ │                                                                          │ │
│ │                                     ╔═══════════════════════════════╗    │ │
│ │                                     ║ CE QUE ROBERT TRANSMET ›      ║    │ │ 84 px
│ │                                     ╚═══════════════════════════════╝    │ │
│ └──────────────────────────────────────────────────────────────────────────┘ │
└▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒┘
```
- Gabarits : `{lien_titre}` (« LE PÈRE DE {PRENOM} », « LA MÈRE DE… »), `{verbe}` (« s'est éteint / éteinte »), `{prenom_parent}`, `{age_parent}`, phrase du foyer survivant (conjoint survivant ou non), liste des héritiers.
- Timbre : picto **fleur** 16 × 16 (pétales `blanc_chaud`, tige `vert_sombre`) sur fond `ardoise`, sans valeur faciale (le timbre du courrier sert ici de « sceau » ; il garde la même place pour que la mise en page ne bouge pas).
- Frais d'obsèques : une ligne, ◆ + cuivre (docs/45 n° 18 : partagés).

### 3.3 Décès d'un parent : page 2, la note de transmission

Même papier, hauteur ≈ 700 au PC. Grammaire de docs/40 §5.3 page 2 (deux colonnes), adaptée à la leçon voulue par le joueur : **« gérer le patrimoine de ses parents de leur vivant »** (docs/10, 18/11).

```
┌▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒┐
│ CE QUE ROBERT TRANSMET                                   (Pixelify 36, encre)      │
│ À Jeanne, sa femme · à Gérard · à Annie        (Atkinson 22, TEXTE_PAPIER_2)       │
│ ┌──────────────────────────────────────┐  ┌┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┐  │
│ │ CE QUI SE PASSE                      │  ┊ S'IL S'Y ÉTAIT PRIS DE SON VIVANT   ┊  │
│ │ Robert n'avait pas d'assurance-vie.  │  ┊ (hypothèse : une donation en 1990)  ┊  │
│ │                                      │  ┊                                     ┊  │
│ │ Jeanne  [U] garde l'usage de tout    │  ┊ Jeanne  [U] garde l'usage de tout   ┊  │
│ │ Gérard  [F]           61 000 F       │  ┊ Gérard  [D]           61 000 F      ┊  │
│ │ Annie   [F]           61 000 F       │  ┊ Annie   [D]           61 000 F      ┊  │
│ │ ◆ Droits            0 F · aucun droit│  ┊ ◆ Droits           0 F · aucun droit┊  │
│ │ [⧗] Délai     ≈ 8 mois (notaire)     │  ┊ [⧗] Délai     déjà reçu en 1990     ┊  │
│ └──────────────────────────────────────┘  └┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┘  │
│ Les montants sont les mêmes : en ligne directe, l'abattement couvre tout. La      │
│ différence est le temps : la succession bloque les comptes pendant des mois.      │
│                                          (Atkinson 22, ≤ 3 lignes, texte banquier) │
│ [F] succession  [D] donation  [AV] assurance-vie  [U] usage (usufruit)            │
│ [⧗] délai  ◆ droits payés à l'État                              (Atkinson 20)      │
│ ─────────────────────────────────────────────────────────────────────────────────  │
│ Gérard recevra 61 000 F en novembre 1996.                    (Atkinson gras 26)    │
│                                              ╔═════════════════╗                   │
│                                              ║    COMPRIS      ║  84 px            │
│                                              ╚═════════════════╝                   │
└▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒┘
```
(Exemple de mise en page : règles, montants, délais et hypothèse retenue viennent de docs/56 et du calcul de 13-vie, **selon les règles en vigueur à la date du décès** ; le droit du conjoint survivant change en 2001 et 2007, celui des successions en ligne directe plusieurs fois : la mise en page ne change pas, les lignes oui.)

| Élément | Règle |
|---|---|
| Colonne gauche | « CE QUI SE PASSE », cadre plein 1 t ; 1re ligne : le fait qui fonde le cas (AV ou non, donation ou non) |
| Colonne droite | **l'autre cas**, choisi par les données parmi : `donation` (de son vivant), `assurance_vie` (au profit des enfants), `sans_assurance_vie` (si le parent en avait une) ; cadre pointillé + « (hypothèse : … ) » ; absente si docs/56 ne fournit aucune alternative honnête pour ce cas (phrase seule) |
| Honnêteté (docs/45 n° 18, docs/38) | quand les montants sont **identiques** (sous l'abattement), la différence montrée est le **délai** et les démarches : ligne [⧗] obligatoire dans les deux colonnes. On ne fabrique jamais un écart de droits qui n'existe pas |
| Lignes de bénéficiaires | 4 au plus (conjoint survivant, enfants) ; au-delà : « et 2 autres héritiers : 40 000 F chacun » ; sprite de la source (16 × 16) + montant gras 24 aligné à droite, **ou** un texte court à la place du montant (usufruit, « garde la maison ») |
| Droits | ◆ + cuivre ; « 0 F · aucun droit » en clair quand c'est le cas |
| Délai | picto sablier [⧗] + « ≈ n mois (notaire) » / « ≈ 1 mois » (AV) / « déjà reçu en {annee} » (donation) |
| Phrase | 1 à 3 lignes du banquier, par cas (§3.4) |
| Légende | toujours présente (n'affiche que les sprites utilisés) |
| Pied | « {Prenom} recevra {montant} en {mois annee}. » (date = mois du décès + délai, calculée par 13-vie) ; si le montant arrive ce mois-ci : « {Prenom} reçoit {montant} ce mois-ci. » ; si l'argent arrive plus tard, une notification « maison » le jour venu (« L'héritage de Robert est arrivé : 61 000 F ») sans pause, puis, si docs/58 le prévoit, l'appel du banquier (comme Odette) |
| Bouton | COMPRIS (principal ambre), Entrée |
| Historique | 2 entrées, source maison : « Mars 1996 · Décès de Robert » (page 1) et « Ce que Robert transmet » (page 2, relisible telle quelle) ; badge des non-lus habituel |

### 3.4 Les cas de la note (le texte change, la mise en page non)

| Parent décédé | Assurance-vie du parent | Gauche | Droite (hypothèse) | Idée de phrase (texte définitif : banquier) |
|---|---|---|---|---|
| 1er des deux parents | non | conjoint survivant [U] ; enfants [F] (souvent en nue-propriété : texte « recevront leur part plus tard ») | donation de son vivant | « Jeanne garde l'usage de tout. Une donation aurait permis aux enfants de recevoir leur part plus tôt. » |
| 1er des deux | oui | [AV] aux bénéficiaires, ≈ 1 mois ; reste [U] / [F] | sans AV : tout par la succession | « Le contrat a été versé en quelques semaines, hors succession. » |
| Dernier parent | non | enfants [F] à parts égales ; **maison en indivision** (ligne texte : « la maison appartient à Gérard et Annie ensemble ») | donation ou vente de leur vivant | « Rien n'ayant été préparé, les enfants héritent ensemble de la maison et doivent décider à deux. » |
| Dernier parent | oui | [AV] + [F] | sans AV | « Le contrat a transmis une partie plus vite et sans démarches. » |
| Enfant unique | — | une seule ligne d'héritier | — | — |
| Montant au-dessus de l'abattement (rare) | — | ◆ droits en cuivre, montant | hypothèse avec les droits recalculés | chiffres du banquier |

### 3.5 Séparation (non mariés) ou divorce (mariés)

Une seule carte, papier crème, **liseré `ardoise`** (ni noir du deuil, ni rouge des dépenses), picto « deux silhouettes dos à dos » 16 × 16 en en-tête.

**PC** (papier 1 040 × ≈ 600)

```
┌▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒┐
│ [⇆] MAISON · JUIN 1991                         (petites cap. 20, pierre_ombre)│
│ SYLVIE ET GÉRARD SE SÉPARENT                         (Atkinson gras 34, encre)│
│ Après quatorze ans ensemble, chacun reprend sa route.       (Atkinson 26)     │
│ (ligne de cause facultative, docs/58 : « Les derniers mois avaient pesé. »)   │
│                                                                              │
│ CE QUI CHANGE                         AVANT                 APRÈS            │
│ ─────────────────────────────────────────────────────────────────────────    │
│ Le foyer                     Gérard, Sylvie, Julien   Gérard seul ; Julien   │
│                                                       chez Sylvie, un week-  │
│                                                       end sur deux chez lui  │
│ Il reste chaque mois                    3 400 F        2 100 F  ▼            │
│ Le compte joint                        12 000 F        coupé en deux : ▼     │
│                                                        6 000 F chacun        │
│ Les placements                  chacun garde ce qui est à son nom            │
│ ◆ Déménagement                                         8 000 F   (cuivre)    │
│                                                                              │
│ Le classement n'en tient pas compte : l'écart face à Tata Livret ne bouge    │
│ pas.                                         (Atkinson 20, secondaire)       │
│                                              ╔═════════════════╗             │
│                                              ║   CONTINUER     ║  84 px      │
│                                              ╚═════════════════╝             │
└▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒┘
```

| Élément | Règle |
|---|---|
| Mot | « se séparent » (non mariés) ; « divorcent » (mariés) ; jamais « échec », « rupture » |
| Tableau | colonnes alignées AVANT / APRÈS (principe 23), mêmes lignes dans le même ordre pour tous les cas ; une ligne « couvre » les deux colonnes quand rien ne bouge (« chacun garde ce qui est à son nom ») |
| Placements | non mariés : « chacun garde ce qui est à son nom » ; mariés : « partagés par moitié : 38 000 F reviennent à {conjoint} » avec ▼ en encre (texte du banquier, docs/56) |
| Frais | déménagement (docs/45 n° 19) et, pour un divorce, frais d'avocat : ◆ + cuivre |
| Baisses | encre + ▼ (jamais rouge, jamais vert) |
| Ligne R-MIROIR | « Le classement n'en tient pas compte… » : seulement si 13-vie applique R-MIROIR à la séparation (docs/45 §2 bis : oui) ; elle évite que le joueur croie avoir « perdu la partie » |
| Après CONTINUER | séquence de la valise (§2.3), puis la partie reprend ; « Mon foyer » et la tête d'humeur suivent |
| Historique | 1 entrée, source maison : « Juin 1991 · Séparation » |

### 3.6 Téléphones

| | 1440 × 648 (cible 72) | 1280 × 720 (cible 84) |
|---|---|---|
| Faire-part (page 1) | papier 1 300 × ≈ 430 ; titre gras 30, phrases 24 / 22, bouton 72 ; sans défilement | papier 1 200 × ≈ 470 ; bouton **84** |
| Note (page 2) | **les deux colonnes restent côte à côte** (620 px chacune : libellé 20, montant gras 22, lignes de 33) ; titre Pixelify 28 + proches sur une ligne ; phrase + légende dans une zone qui défile si besoin ; pied et bouton toujours visibles. Budget : 12 + 40 + 28 + 8 + colonnes (34 + 28 + 4 × 33 + 33 + 33 ≈ 260) + 8 + phrase 3 × 28 + légende 2 × 26 + 8 + pied 32 + 72 + 12 ≈ **616 / 648** ; au-delà, la phrase passe dans la zone qui défile | colonnes de 570 ; budget identique + 72 px de hauteur : rien ne défile |
| Séparation | tableau à 3 colonnes conservé (libellé 340, avant 380, après 380) ; textes 22 / gras 22 ; la cellule « foyer » sur 2 lignes ; bouton 72 ; ≈ 560 / 648 | idem, bouton 84 |

Contrôles de capture (CA-I3) :
`UI deces_parent page=<1|2> cas=<premier|dernier>_<av|sans_av> colonnes=<1|2> delai=oui droits_couleur=cuivre rouge=0 vert=0 debordements=0 cible_min=<c> plus_petite=<h>` ;
`UI separation mot=<separent|divorcent> lignes=<n> rouge=0 debordements=0 cible_min=<c> plus_petite=<h>` ; aux 3 formats.

### 3.7 Données attendues de 13-vie (demande au moteur)

```
note_transmission = {
  "parent": {"prenom", "lien": "pere|mere", "age", "sexe"},
  "conjoint_survivant": {"prenom"} | null,
  "frais_obseques_part": montant,
  "gauche": {"fait": texte, "lignes": [{"qui", "source": "F|AV|D|U", "montant"? , "texte"?}],
             "droits": montant, "delai_mois": n},
  "droite": {"type": "donation|assurance_vie|sans_assurance_vie", "libelle": texte,
             "lignes": [...], "droits": montant, "delai": texte} | null,
  "phrase_id": id du texte du banquier, "certitude": "A|B|C",
  "recu": {"montant", "ab"}
}
separation = {"marie": bool, "annees": n, "cause_id": id | null,
  "lignes": [{"id": "foyer|reste_mois|compte_joint|placements|frais", "avant", "apres", "sens": "baisse|egal"}],
  "miroir": bool}
```
Tous les textes passent par `Gabarits.rendre` (aucun prénom ni genre en dur).

---

## 4. Taux élevés et grands nombres de 1977-1983

### 4.1 Le problème
En 1981, un emprunt d'État rapporte **16 %** et le Livret A **8,5 %**, mais les prix montent de **13 %** par an. Un débutant voit « 16 % » et croit faire fortune ; il voit le Livret A « à 8,5 % » et croit gagner de l'argent alors que son pouvoir d'achat baisse. La leçon de l'époque est **l'écart entre le taux et la hausse des prix**, pas le taux.

### 4.2 Règles d'affichage
1. **Le taux s'écrit comme la source** (banquier) : « 16,75 % », « 8,5 % » ; virgule, espace insécable avant « % » ; chiffres tabulaires ; largeur réservée pour « 00,00 % » dans les colonnes de taux (aucun saut de mise en page quand un taux passe à deux chiffres).
2. **Le taux reste en encre** (ou en texte clair sur panneau sombre) : jamais vert parce qu'il est haut. Le vert et ▲ sont pour ce qui a été gagné, pas pour une promesse.
3. **La hausse des prix apparaît quand elle compte** (une notion = un moment) : dès que l'inflation sur 12 mois (`series.json`) est **≥ 5 %**, trois endroits ajoutent un bloc de 2 ou 3 lignes :
   - la **carte du banquier** (présentation d'un produit à taux) ;
   - la **fiche du carnet** de ce produit ;
   - le **relevé de décembre** (une ligne : « Cette année, les prix ont monté de 13,6 %. »).

```
 TAUX DU LIVRET A                     8,50 %     (Atkinson gras 26, encre)
 HAUSSE DES PRIX SUR UN AN            13,4 %     (Atkinson 24, encre)
 ──────────────────────────────────────────────
 ▼ 4,9 points en dessous des prix                (Atkinson gras 22, ▼ + mot ; couleur ci-dessous)
 Votre argent placé achète un peu moins chaque année.   (Atkinson 20, 1 ligne, 1re fois seulement)

 TAUX DE L'EMPRUNT D'ÉTAT            16,75 %
 HAUSSE DES PRIX SUR UN AN            13,4 %
 ──────────────────────────────────────────────
 ▲ 3,4 points au-dessus des prix                 (gain + ▲ + mot)
```
   - Différence simple « taux − prix » en **points** (honnête, lisible ; pas de formule de Fisher). Sur panneau sombre (fiche du carnet) : au-dessus `gain` + ▲ + « au-dessus » ; en dessous **`ambre`** + ▼ + « en dessous » (pas le rouge des pertes : rien n'est perdu en francs) ; à moins de 0,5 point : `TEXTE_2` + « ≈ » + « comme les prix ». **Sur papier crème** (carte du banquier, relevé) : texte en **encre gras**, seul le glyphe ▲ / ▼ prend la couleur papier (`gain_papier` ; ▼ en `cuivre`) : l'ambre et le vert vif ne se lisent pas sur crème.
   - La phrase d'explication n'apparaît que **la première fois** dans la partie (préférence de partie) ; ensuite, le bloc seul.
   - Sous 5 % d'inflation, le bloc disparaît (à partir de 1986 environ) : la notion a servi au moment où elle comptait. Seuil à confirmer (Q8).
4. **Rien dans la barre haute** (principe 25 : la rangée est pleine). Si le game designer veut un repère permanent : une ligne « Prix : + 13,6 % sur un an » dans la fenêtre « Mon argent », sous la courbe, avec la même règle de seuil.
5. **Carte à 5 critères** : le critère « rendement » d'un produit de 1977-1983 se lit **avec** le bloc ci-dessus (même carte) ; aucune case ne doit montrer un rendement « fort » sans le bloc des prix à côté quand l'inflation dépasse le seuil.
6. **Grands nombres** :
   - Les montants de 1977-1983 sont plus petits qu'en 1984 (salaires ≈ 3 000 F) : les replis de la barre restent ceux de 1984 (`nouveaux_montants` faux avant 1989 : rien à changer).
   - Une partie 1977 → 2008 dure 32 ans : l'écart face à Tata peut dépasser 100 %. Scénario de contrôle à ajouter : barre avec « ▲ + 999 % » et « ▼ − 99 % » et un patrimoine de « 1 234 567 € », aux 3 formats ; attendu `debordements=0` et le même nombre de replis qu'aujourd'hui (à 1 280, marge mesurée de 34 px : un chiffre de plus en Atkinson 26 ≈ 15 px doit tenir ; à **vérifier par la mesure**, pas par ce calcul).
   - Prix de l'or de 1980 (lingot > 100 000 F) : 6 chiffres, déjà couverts.

Contrôle : `UI taux_eleves date=1981-06 taux="16,75 %" prix="13,4 %" ecart="▲ 3,4" couleur=gain phrase=<0|1> barre_inchangee=oui` et la même ligne pour le Livret A (`couleur=ambre`).

---

## 5. Accessibilité et cibles

| Élément | Cible / taille | Règle |
|---|---|---|
| Cartes de départ | 493 × 196 PC ; 442 × 176 (1440) ; 389 × 190 (1280) | toutes ≥ 84 de haut |
| RETOUR | 84 PC ; `max(72, cible_min)` téléphone (84 en 1280 × 720) | correction du 72 actuel en 1280 × 720 |
| Boutons des modales de vie | 84 PC ; `max(72, cible_min)` | Entrée ; ni Échap ni clic extérieur |
| Textes | Atkinson ≥ 20 ; Pixelify ≥ 28 | docs/16 §3.1 |
| Couleur jamais seule | ▲▼ + mot (taux), ◆ + cuivre + mot (frais, droits), pointillé + « hypothèse », liseré + en-tête écrit (faire-part, séparation) | principe 4 |
| Contraste | encre sur crème ≥ 12 : 1 ; ambre sur panneau `nuit` ≥ 5 : 1 ; **pas d'ambre ni de `gain` en texte sur papier crème** (contraste insuffisant) : voir §4.2 | |
| Mouvement | valise ≤ 2 s, passable ; aucun clignotement ; `animations_reduites` coupe la séquence (le conjoint disparaît directement) | |
| Sons | aucun (décision du joueur) | |

---

## 6. Récapitulatif par propriétaire

| Qui | Quoi | Section |
|---|---|---|
| dev-interface (étape 1) | grille de `ChoixDepart` (3 formats), tri chronologique, focus sur le dernier départ, ligne de durée, ligne « qui », scénario `depart_n`, RETOUR à la cible | §1 |
| dev-interface (étape 2) | faire-part, note de transmission, carte de séparation, historique, « Mon foyer », tête d'humeur masquée, bloc des prix, scénario de largeur « ▲ + 999 % » | §3, §4 |
| dev-ville | variantes 1977-1983, `panneaux_election`, thème « 2000 », signes du foyer | §2 |
| dev-logique (13-socle / A' / B' / 13-vie) | clé `titre.qui` dans chaque `chapitre.json` (1977 à 2004), noms de chapitres, `note_transmission`, `separation`, `signes_rue(ab)`, inflation sur 12 mois accessible à l'interface | §1.2, §2.3, §3.7, §4.2 |
| banquier (docs/56) | phrases par cas, hypothèses honnêtes, délais de succession par époque, mots du divorce | §3.3-3.5 |

---

## 7. Points à trancher

| # | Question | Pour qui | Défaut proposé |
|---|---|---|---|
| Q1 | Focus de l'écran de départ : dernier départ choisi (sinon 1984), aucune carte en style principal | Chef de projet | Oui |
| Q2 | Clé `titre.qui` dans `chapitre.json` (gabarit), ligne masquée si absente | Chef de projet, dev-logique | Oui |
| Q3 | Ligne « Le classement n'en tient pas compte » sur la carte de séparation (R-MIROIR) | Game designer | Oui si R-MIROIR s'applique |
| Q4 | Hypothèse « donation de son vivant » quand l'AV ne change rien (règle d'honnêteté) ; délai de succession par époque | Banquier | Oui, délai fourni par docs/56 |
| Q5 | `panneaux_election` remplace `panneaux_vote` pour les élections de 1995, 1997, 2002 | Chef de projet | Oui (captures seulement) |
| Q6 | Variante `chasse_au_gaspi` (dates, certitude C) | Boursier | Facultative ; supprimée si non confirmée |
| Q7 | Écran plat de la Gazette : lettres `lumiere` (défaut) ou ambre conservé | Client | `lumiere` |
| Q8 | Seuil d'apparition du bloc des prix : 5 % sur 12 mois | Banquier, game designer | 5 % |
| Q9 | Porsche 924 avant 1982 : seulement si Jean-Mi a sa voiture dans le chapitre 1977 | Game designer (docs/58) | Selon docs/58 |
| Q10 | Option P2 « sortie en vêtements sombres » le jour des obsèques | Joueur, après essai | Non |

## 8. Où des illustrations apporteraient le plus
1. Une **vignette par chapitre** pour les cartes de départ (192 × 108, docs/36 §13), quand l'écran de création complet viendra (vague 3).
2. **Portraits 48 × 48** : Gérard à 19 ans et Sylvie en 1977 ; le profil de 2004.
3. Les **5 affiches** du thème « 2000 ».
4. Le **picto fleur** du faire-part (16 × 16) : la seule image où un graphiste ferait une vraie différence de ton ; le reste se fait en code.
