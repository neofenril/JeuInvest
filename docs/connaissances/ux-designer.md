# Base de connaissances : UX designer

> À lire au début de chaque mission (après `CLAUDE.md`), à mettre à jour à la fin. Garder entre 100 et 200 lignes : remplacer ce qui est obsolète au lieu d'empiler.
> Documents de référence : `docs/04_ux_design.md` (logique des écrans, V1 web), `docs/09_direction_artistique_godot.md` (ville, game feel, mise en page Godot), **`docs/16_bible_graphique_pixel.md` (nouvelle direction pixel art, en attente de validation du joueur ; une fois validée, elle remplace 09 pour tout le visuel)**, `docs/13_ux_progression_banquier.md` (banquier, frais, Tata Livret), `docs/15_spec_game_design_v3.md` (V3 : voisins, Sylvie, cartes, projets, Lundi noir, fin). Arbitrages du client : `docs/connaissances/client.md`.

---

## 1. Principes retenus (valables quel que soit le moteur)

1. **Le temps est le héros** : date, contrôles du temps et frise toujours visibles.
2. **Un lieu par type de message** : maison = vie, banque = banquier, Gazette = news, la rue = voisins. Le joueur sait d'où vient un événement avant de lire.
3. **Une notion = un moment** : une notion n'apparaît que quand elle sert.
4. **Tout chiffre qui bouge se voit** : il roule, il clignote, il porte ▲/▼ et +/−. Jamais la couleur seule.
5. **Le spectacle ne casse pas le rythme** : animation de bâtiment ≤ 2 s, passable d'un toucher ; lecture jeu en pause, jamais chronométrée.
6. **On ne révèle jamais l'avenir** (pas de marqueur futur, A5).
7. **Le banquier informe, ne conseille jamais** (A33).
8. **Une seule vedette à la fois** : file des effets majeurs.
9. **Tactile d'abord** : rien d'indispensable au survol ; cibles de 80 px virtuels (≈ 49 dp) au minimum.
10. **Lisible avant d'être joli** : couleurs sémantiques (gain, perte, or, cuivre, gel) et disposition ne changent jamais.
11. **Ne pas pousser au clic** : « Ouvrir » et « Pas maintenant » ont le même style.
12. **Les frais sans culpabiliser** : cuivre `#C77B4A`, jamais le rouge des pertes.
13. **Comparer au choix du débutant** : référence permanente « tout au Livret A » (Tata Livret).
14. **Le monde en pixels, les chiffres en net** (16) : aucune information nécessaire n'est seulement dans la ville ; montants et textes longs en police nette.
15. **La caméra ne bouge que pour une pause** (17 §3) : pièces, petites news, bulles ne la déplacent pas ; ce qui vient d'un bâtiment hors champ entre ou sort par sa **flèche de bord**.
16. **Trois indices pour un état dessiné petit** (17 §4.2) : à ×1 sur téléphone un buste fait 3 mm ; visage + posture + décor, et un picto dans l'interface (étiquette de la maison).
18. **Pas de champ de saisie en paysage mobile** : puces, segments, listes ; la frappe directe au clavier n'est qu'un raccourci PC.
19. **Sujets graves traités sobrement** (mort, succession) : hors écran, papier à liseré noir, droits en cuivre, jamais de rouge ni de reproche ; l'hypothèse « et si… » en cadre pointillé + mot « hypothèse ».
20. **Un symbole = un sens** : quand une forme devient une récompense (étoile), elle quitte ses autres usages (marqueur de frise).
21. (Rappel, ancien 17) **Pas de mise à l'échelle des cadres pixel** dans les animations d'interface : on déplie (découpe en 3 images), on saute d'1 texel, on fait voler un petit sprite.
22. **Parties longues** : la durée de jeu s'annonce avant de commencer ; une seule pause de passage par chapitre ; aucune information de chapitre sur la frise hors la coupure.
23. **Choix à plusieurs dimensions = colonnes alignées, pas de jauge** (docs/43) : mêmes lignes dans le même ordre d'une option à l'autre, deltas ▲▼ signés, niveaux qualitatifs en 3 crans + un mot ; une option « rester comme ça » au même style ; pas de total ni de score.
24. **Pas de nouveau bâtiment pour un événement rare** : ce qui arrive tous les 2-5 ans passe par un lieu existant (maison, boîte aux lettres) ; l'ailleurs se suggère par le bord de la rue (personnage qui part, panneau).
25. **La barre haute est pleine** (docs/52 §2.1) : téléphone 1 280 = marge de 34 px après 2 replis (5 replis en 1991-1993). Tout nouvel indicateur permanent va **hors de la rangée** (talon accroché sous la barre, à gauche, notifications décalées dessous), jamais en plus dans la rangée.
26. **Comparer sans pousser** : deux options côte à côte, même style, chacune avec son propre chiffre (ex. frais en agence / en ligne) ; pas de « vous économisez », pas d'option présélectionnée autre que la dernière utilisée.
27. **Jauge de trajectoire** : position + glyphe (`!` `~` `✓`) + mot + couleur ; ✗ des constats en ambre, jamais en rouge ; glyphes distincts de ▲▼ (réservés à l'écart face à Tata Livret).
28. **Un taux haut n'est pas un gain** (docs/59 §4) : taux en encre ; quand l'inflation ≥ 5 %, on montre la hausse des prix et l'écart en points (▲ au-dessus / ▼ en dessous + mot). Sur papier crème : texte encre gras, seul le glyphe est coloré (ambre et vert vif illisibles sur crème).
29. **Événements de vie graves = subis, un bouton, pas de fanfare** : faire-part liseré noir, séparation liseré ardoise ; montants reçus en encre (jamais vert), frais en cuivre ; le patrimoine roule sans pièces ; l'hypothèse ne fabrique jamais un écart qui n'existe pas (si les montants sont égaux, montrer le délai).
30. **Grille plutôt que liste** pour un choix qui grandit (départ : 3 colonnes jusqu'à 9) ; ordre chronologique ; focus sur le dernier choix, aucune carte « principale ».

---

## 2. Ce qui reste valable de la V1 web (04)

| Section de 04 | Statut |
|---|---|
| §1, §2 parcours | Valables (sauf 3 colonnes) |
| §3.1 Écran titre | Remplacé : la rue au crépuscule, logo néon sur le toit de la Gazette |
| §3.2 Création de partie | Valable (hors démo) |
| §3.3 Écran principal | Contenu et états valables ; disposition : 09 §4 |
| §3.4 Marché | Contenu valable ; devenu le guichet de la fenêtre Banque (13 §2) |
| §3.5 Journal, §3.6 Courrier | Grammaire valable ; précédés de l'animation du bâtiment |
| §3.7 à §3.11, §4 Frise, §5 Onboarding | Valables |
| §6 Animations, §7 Direction artistique | Remplacés par 09 puis 16 |
| §7.5 Accessibilité, §7.6 Graphiques | Valables (axe depuis 0, 4 graduations, pas de chandeliers) |

---

## 3. Retours du joueur réel

| Date | Retour | Conséquence |
|---|---|---|
| 2026-10 | « Graphisme insuffisant… je veux beaucoup plus poussé. » ; « Je veux une version mobile. » | Rendu jugé dès la 1re livraison ; Godot ; tout au toucher. |
| 2026-10-26 | Ville en fond : maison, banque (appel animé), média (animation par news). Paysage seul (A35). | Rue en diorama + HUD ; 3 bâtiments-sources. |
| 2026-10-26 | Après la démo 1 : temps trop rapide ; banquier didactique apprécié ; clic extérieur pour fermer. | 8 s par mois ; banquier seul canal des produits (A37). |
| 2026-10-27 | Patrimoine vs « tout au Livret A » ; frais parlants ; naissance, crash ; démo 1984-1988 validée. | Tata Livret permanent ; pédagogie des frais ; doc 13. |
| 2026-10-27 | Historique des pop-ups ; héritage confus ; versements mensuels. | Historique (filtres par source) ; un seul pot ; versements auto. |
| 2026-10-28 | « On s'ennuie un peu. » | Game designer, docs 14 et 15. |
| 2026-10-29 | P1-P6, P9, P10 retenues ; classement de la rue **affiché en permanence** ; titres conservés d'une partie à l'autre. | Bloc « La rue » permanent (16 §5.2). |
| 2026-11-18 | Extension des années : chapitres de 5 ans autour de 1984-1988 (1989-1993 d'abord, plage 1977 → dernière année implémentée) ; une partie **traverse les chapitres** ; **un seul bilan final** (étape facultative) ; un titre par chapitre traversé ; double record (chapitre / partie) ; décor par 2 chapitres (1984-1993 = un décor) ; création : chapitre **et** année précise ; profil célibataire ; mort liée à l'âge, sobre, avec note de transmission (assurance-vie, conjoint, enfants) ; étoiles = trophées de bonnes pratiques. | docs/40 (prime sur docs/36 U1). |
| 2026-11-18 | Idée « carrière simplifiée » (changer de travail, moins payé mais plus de temps, ou l'inverse). Exploration, rien de décidé. | docs/43. |
| 2026-12-07/08 | Choisir un objectif parmi 2-3 au début ; un curseur dit tout au long si l'on va dans la bonne direction ; curseur = **objectif seulement** ; humeur « basique de chez basique ». Plus de choix de carrière (événements subis). | docs/48 (game designer), docs/52 (talon, choix, fin). |
| 2026-10-29 | « La vue de face est pas mal mais le style est trop **générique** » ; références : rue en pixel art (Dreamstime, référence seulement) et personnage chibi pixel. **Modifier les graphismes avant d'aller plus loin.** | docs/16 : pixel art 640 × 360, palette de 40 couleurs, interface en cadres pixel, preuve de concept avant migration. |

---

## 4. Direction artistique (16, validée ; §9 prime pour la rue, chiffres ci-dessous de 16 §2 en partie remplacés)

- **Grille** : ville rendue dans un `SubViewport` de ≈ 360 px d'art de haut (640 de large en 16:9, jusqu'à 800 en 20:9), agrandie d'un **facteur entier N** en pixels physiques (×2 sur 720p, ×3 sur 1080p, ×4 sur 1440p) ; affichée par un `TextureRect` Nearest de taille `physique / facteur_interface` pour annuler le 1,7 du téléphone. Zone utile 448 × 232 px d'art. Caméra et objets arrondis au pixel ; zoom entier au repos.
- **Échelle** : figurine 16 × 28 (2,5 têtes) ; portraits 32 × 32 (bulles, classement) et 48 × 48 (cartes) ; maison 96 × 124, Gazette 112 × 216, banque 128 × 150 ; R5 48 × 20 (véhicules raccourcis).
- **Palette « Rue 84 »** : 34 couleurs de monde + 6 d'interface, chacune avec variante nuit et orage (substitution précalculée, fondu de 3 s) ; émissives inchangées la nuit. Panneaux du HUD `#2D2840` (remplace `#161E2E`), texte crème `#F3E9D2`, secondaire `#9C98A6` ; gain, perte, or, cuivre, gel, ambre inchangés ; papier : gain `#1B6E3E`, perte `#B3261E`.
- **Règles** : lumière en haut à gauche ; contour teinté pour les bâtiments, encre `#1C1626` pour personnages et objets ; 3 tons + 1 reflet par matière ; pas de dégradé lisse dans le monde (ciel en bandes tramées Bayer) ; tramage réservé au ciel et à la vignette du journal.
- **Animations** : marche 4 images à 8 im/s, repos 2, parler 2, réaction 2 ; portraits clignement 2 et bouche 2 ; pièces 4 ; combiné 3 ; horloge 8.
- **Rue française 1984** : maison de Gérard en **meulière** ; la Gazette devient un **immeuble de presse en pierre** (rotatives en vitrine, journal lumineux sur le toit) ; banque à colonnes et horloge ; haussmanniens à toits de zinc ; café-tabac (carotte), pharmacie (croix verte), kiosque 3615, cabine, plaque de rue bleue, colonne Morris ; R5, 4L, 205, 2CV, Porsche 944 de Jean-Mi.
- **Interface** : « cadres pixel, contenu net » : 9-patch (`StyleBoxTexture`, Nearest, texel ×3 virtuels) ; cartes du banquier, dilemmes, courrier sur **papier** crème ; historique en classeur à onglets ; graphiques restent lisses.
- **Polices proposées (OFL, Google Fonts, non téléchargées)** : Pixelify Sans (titres ≥ 28 px virtuels), Atkinson Hyperlegible Next (chiffres, textes longs ; `tnum` à vérifier), Doto ou VT323 (LED, Minitel) ; option Jersey 10 pour la date et le patrimoine. Embarquées dans `godot/polices/`.
- **Classement permanent** : PC, bloc « LA RUE » en haut à gauche (4 lignes, portrait, nom, patrimoine, Tata soulignée) ; téléphone, ruban de 4 portraits classés ; jamais devant un bâtiment jouable ; notifications en dessous.
- **Provenance recommandée** : tout en code (grilles de texte en données + générateurs de façades + contrôle de palette) ; packs seulement comme références (aucun pack « rue française 80 », les mélanger referait du générique) ; portraits, vignettes du journal et écran titre fournis plus tard par le joueur (IA ou graphiste) selon le cahier des charges de 16 §4.3.
- **Migration** : PX0 preuve de concept (scène à part, fichiers neufs : maison + Gérard + Sylvie + bout de rue + HUD + carte du banquier), puis PX1 la rue (dev-ville) et PX2 l'interface (dev-interface) en parallèle ; logique non retardée ; plus aucun nouveau dessin vectoriel.

**État validé (16 §9, 2026-10-30)** : rue en grille 960 × 540 (N = 2 à 1080p, ×1 en 720p et sur téléphone), Gérard 36 × 63, Sylvie à la fenêtre 27 × 32 (`personnages.gd` de PX0 : cheveux bois, pull moutarde), palette 67 couleurs (les 40 premières réservées à l'interface), relief « mini 3D », rue **plus large que l'écran** (Gazette | maison | banque, 600-900 px d'écart, caméra qui glisse, défilement manuel). Interface en grille 640 × 360 (texel ×3 à 1080p), barre haute et frise sombres, Atkinson pour date et patrimoine (Jersey abandonnée), étiquettes sur la chaussée, flèches de bord pour les bâtiments hors champ (PX2). Téléphone simulé : 1 600 × 720 à 267 dpi.

**Vague 2-3 (17)** : bouton **COURRIER** (icône » + enveloppe) dans le groupe du temps, la baguette quitte la barre PC ; badge ambre chiffré sur HISTORIQUE (non-lus = franchis pendant le saut ou débordés, remis à zéro à l'ouverture) ; dilemme = pense-bête aimanté qui sort de la porte ; pictos d'humeur = tête de Sylvie 16 × 16 ; jauge de projet sous l'étiquette « MA MAISON » ; « Mon foyer » = porte du frigo en 2 colonnes.

**Thèmes d'époque (état au 2026-12-10)** : « 1980 » (1977-1993, variantes 1977-1983 de docs/59 §2.1 toutes finies en 12/1983 : R5 avant la 205, 924 avant la 944, pas de walkman avant 1980, `panneaux_election` réutilisable) ; « 1990 » (1994-2003, docs/52 §6, signature panneau 4 × 3) ; « 2000 » (2004-2013, docs/59 §2.2 : écran plat de la Gazette, 5 affiches 2004-2009, immeuble 1 308 ravalé en `pierre_claire`, supérette, immobilier 2007, fumeurs devant le café 2008, citadine 2000 / ludospace / crossover) ; tous à **0 couleur ajoutée** (les 6 de docs/36 §10.2 restent pour 2020). Les tables ne s'héritent pas : un thème recopie l'état final du précédent. Signes du foyer (`signes_rue`) : voiture cabossée, enveloppes de deuil, valise + rideau tiré après séparation.
**Formats réels** (`ecran.gd`) : PC 1920 × 1080 cible 48 ; téléphone 1440 × 648 à 240 dpi cible **72** ; 1280 × 720 à 320 dpi cible **84** (un bouton « compact » à 72 y est sous la cible).

Ce qui reste valable de 09 : intention (un lieu par message), ville qui vit (cycle de 60 s réel, saisons, trafic, pause gelée), époque par tables, les 10 effets, mise en page adaptative (base 1 920 × 1 080, facteur 1,7 téléphone, zone 1 410 × 635, F10).

---

## 5. Décisions techniques de présentation (Godot)

- Base **1 920 × 1 080**, `canvas_items`, `expand`, paysage verrouillé. Facteur `content_scale_factor` : PC 1,0 ; téléphone 1,7 ; tablette 1,25. Tenir de 1 410 × 635 à 1 920 × 1 200. Test : `F10`.
- HUD, effets, modales, transitions en `CanvasLayer` 1, 2, 5, 10. Compatibility, `CPUParticles2D`, lueurs dessinées.
- **Ville pixel** : `SubViewport` (snap 2D activé, filtre Nearest) ; ne **pas** utiliser `SubViewportContainer.stretch_shrink` dans l'espace virtuel (multiplié par 1,7 → pixels irréguliers). API de `ville.gd` et `batiment.gd` à conserver (`cadrer`, `viser`, `position_ecran`, `ecran_batiment`, `contient`…).
- Thème centralisé dans `godot/scripts/ui/style.gd` (couleurs, polices `SystemFont`, `StyleBoxFlat`) : la migration de l'interface passe par lui en gardant les noms de fonctions.
- Code de la ville : `godot/scripts/ville/` (ville, rue, plan_fond, batiment, maison, banque, media, passant, voiture, reverbere, accessoire, dessin) ; ciel : `godot/shaders/ciel.gdshader`.

---

## 6. Démos

- **Démo 1** (2026-10-26) : sept. 1986 → déc. 1988.
- **Démo V2** (livrée 2026-10-27) : janv. 1984 → déc. 1988, Gérard et Sylvie (non mariés), naissance 1985 (jumeaux 1 fois sur 4), héritage 1988, 9 produits présentés par M. Lefranc, historique, versements automatiques.
- **V3 en préparation** (docs/15) : P4 (bouton « Jusqu'au prochain courrier », pièces du mois), P2 (dilemmes, humeur de Sylvie), P1 (projets), P3 + P9 (voisins, classement, bulles, kiosque), P6 (Lundi noir, un an après), P5 allégée (rang, titre), P10 (maison qui évolue). Visuels à faire directement en pixel.

---

## 7. Erreurs à ne pas refaire

- **Avoir conçu un tableau de bord d'application** : toujours partir d'une scène et d'un lieu.
- **Avoir traité le mobile en bonus** : concevoir pour 1 410 × 635 dès le départ.
- **Supposer les polices Windows partout** : embarquer des polices OFL (prévu en 16).
- **Lier un cycle visuel rapide à la vitesse du jeu** : cycles d'ambiance en temps réel.
- **Écrire un document avant d'avoir la vision du joueur** : demander tôt une image mentale ou des références.
- **Un style « propre » sans matière ni caractère paraît générique** (ville vectorielle en aplats, 2026-10-29) : le joueur veut de la texture (briques, ardoises), des visages et des objets d'époque reconnaissables. Toujours ajouter des éléments **spécifiques** (français, datés) et un élément signature par bâtiment.
- **Proposer une grille plus fine sans vérifier les téléphones 720p** : toute grille pixel doit tomber sur un facteur entier ≥ 2 en 720p, 1080p et 1440p.
- **Relire les textes des experts pour l'accord de genre** (« choisir seul », docs/49) : le joueur peut être une joueuse ; tournures neutres.
- **Placer un indicateur sans compter les replis de la barre** : lire `hud.gd > _replier_barre` et la dernière recette (`marge=`) avant de promettre une place.
- Les pages itch.io refusent la lecture automatique (403) : licences des packs vérifiées seulement par recherche ; le noter.
- **Réutiliser un effet sans relire son dessin** : `panneaux_vote` (OUI / NON du référendum) a servi pour des élections en 1995-2002 (docs/52). Vérifier ce que dessine un effet existant avant de le dater ailleurs.
- **Supposer une cible unique au téléphone** : elle vaut 72 ou 84 selon le dpi ; toujours écrire `max(72, cible_min)`.

---

## 8. Points ouverts

| # | Question | Pour qui |
|---|---|---|
| G1 | Provenance des images : tout en code + portraits et vignettes fournis plus tard (IA ou graphiste) ? outil ou budget ? (16 §7 q1) | Joueur |
(G2, G3, G4 clos : interface en pixel, personnages plus grands 36 × 63, Atkinson pour la date. Reste à juger : lisibilité de Sylvie à ×1 sur téléphone.)
| U1 | Sons à 60 % par défaut avec bouton muet | Client |
| U3 | Bruitages CC0 (une quinzaine) | Joueur |
| U4 | Tutoriel rejoué à travers les bâtiments | UX, plus tard |
| U5 | Employeur et Bourse comme bâtiments jouables | UX, client |
| U6 | 3e pile de F01 pour l'action et l'assurance-vie | Banquier |
| U8 | Retour auto de la caméra à la maison après 10 s sans toucher (écart à lot_px1 §3) | Chef de projet (17 Q1) |
| U9 | Couleur de la source `rue` (sarcelle si le seul vert est `gain`) | dev-interface (17 Q2) |
| U11 | docs/43 C1-C7 : temps libre (3 crans ou rien), fréquence, 2 ou 3 options, trajet de Gérard dans le lot ou plus tard, réalisme du 4 jours, habillage de la promotion CNAM, couleurs | Game designer, client, chef de projet, banquier |
| U10 | docs/40 Q1-Q10 : carte de passage A ou B, départ en cours de chapitre hors record, contrat Records v2, titre d'un chapitre interrompu, homonymie des 5 « étoiles » de `Bilan`, marqueur « ? », tuiles par chapitre, textes de succession datés | Chef de projet, game designer, banquier |

| U13 | docs/59 Q1-Q10 : focus du départ, clé `titre.qui`, ligne R-MIROIR de la séparation, hypothèse honnête (délai), `panneaux_election` en 1990, gaspi (C), lettres de l'écran plat, seuil d'inflation 5 %, 924, sortie en habits sombres | Chef de projet, banquier, boursier, game designer, client |
| U12 | docs/52 Q1-Q6 : talon sous la date (écart à docs/48), nom « TRACKER CAC 40 », fiche du courtage sans « seul », titres achetés en agence et vendus en ligne, écran beige de la maison, dates des affiches | Game designer, client, boursier, banquier |

(O9 « style A, B ou C » est clos : le joueur garde la vue de face, en pixel art. U2 clos : M. Lefranc. U7 appliqué : frais en 5e ligne.)

---

## 9. Journal des missions

| Date | Mission | Résultat |
|---|---|---|
| (avant 2026-10) | Design UX de la V1 web | `docs/04_ux_design.md` |
| 2026-10-26 | Direction artistique Godot | `docs/09`, réécrit le jour même (ville, paysage, tranche 1986-1988) |
| 2026-10-27 | Progression par le banquier, frais, Livret A | `docs/13` |
| 2026-10-30 | UX vague 2 (P4 dans la rue large) et préparation vague 3 | `docs/17_ux_vague2.md` : bouton COURRIER, badge des non-lus, caméra et flèches de bord, trajet des pièces, carte de dilemme, Sylvie 3 humeurs, jauge de projet, « Mon foyer » |
| 2026-11-18 | Extension des années (U1 création, U2 thèmes par décennie) | `docs/36` : création en 2 écrans, thème « 2020 » détaillé ; U1 en partie remplacé par docs/40 |
| 2026-11-18 | Partie longue 1984-1993 (U4 + décisions du joueur) | `docs/40_ux_1989_1993.md` : frise de toute la partie avec coupure de chapitre (le marqueur nouveauté devient « ? »), carte de passage de janvier 1989 (A sans titre recommandée, B bilan d'étape), bilan final à plaques par chapitre, double record (chapitre de départ = record v1 ; partie « 1984 → 1993 »), départ en cours de chapitre hors record (Q2), 10 tuiles-chapitres + puces d'année + frappe directe PC + ligne de durée, fiche du célibataire (proche nommé), mort (séquence nuit, faire-part, note de transmission à 2 colonnes, droits en cuivre), 6 étoiles (notification + vol vers la maison, aimants du frigo) |
| 2026-11-18 | Carrière simplifiée (exploration) | `docs/43_ux_carriere.md` : travail hors champ par le bord gauche (Gérard part/rentre, transport = métier, panneau de l'employeur ; pas de 4e bâtiment), carte « lettre à en-tête » sortie de la boîte aux lettres (trombone, liseré bleu de travail, picto mallette), 2-3 colonnes à 4 lignes (salaire, mis de côté / mois, temps libre 3 crans, humeur de Sylvie), tampon « SIGNÉ », bulle « Nouveau salaire », pas de marqueur de frise, « Mon foyer » (Métier, Temps libre, rubrique CARRIÈRE), bilan (ligne + mini-frise des métiers), coûts (2 M + 5 S), variante minimale XS-S sur la carte de dilemme |
| 2026-12-09 | Objectif, curseur, canaux de frais, ETF, décor 1994-2003 | `docs/52_ux_objectif_canaux_decor.md` : écran de choix à 3 cartes (aucune présélection, CHOISIR), pictos lune / maison / pousse (16 et 32), curseur en **talon** sous la date (picto + barre 56 × 4 texels + aiguille + glyphe, libellé au PC, zone tactile 84 au téléphone), grâce « parapluie », panneau sans pause (touche O), sélecteur EN AGENCE / EN LIGNE avec frais côte à côte (actions et tracker seulement, après 1998-09), fiche tracker + phrase « il copie le CAC 40 », bloc de fin à pastille, thème « 1990 » pour 1994-2003 sans couleur ajoutée, signature = panneau 4 × 3 du pignon (3615 → portable → .com → € → internet), 14 variantes datées, 16 assets |
| 2026-12-10 | Vague 2 (lot 13) | `docs/59_ux_vague2.md` : départ en grille 3 × 2 aux 3 formats (493 × 196 / 442 × 176 / 389 × 190, ligne de durée, focus sur le dernier départ), 9 variantes 1977-1983, brief du thème « 2000 », signes du foyer dans la rue, faire-part + note de transmission d'un parent (délai obligatoire), carte de séparation AVANT / APRÈS, bloc « hausse des prix » ≥ 5 % |
| 2026-10-29 | Bible graphique pixel art (style jugé « générique ») | `docs/16_bible_graphique_pixel.md` : lecture des références, grille 640 × 360 à facteur entier, palette de 40 couleurs (jour, nuit, orage), échelle, animations, interface en cadres pixel et polices OFL, comparaison des 3 provenances (recommandation : code d'abord, packs en référence, portraits fournis plus tard), maquettes (rue, classement permanent, carte du banquier, journal du krach), migration PX0 / PX1 / PX2, 3 questions au joueur |
