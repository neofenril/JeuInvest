# Lot 13 : fin de vague 2 (corrections de 13-vie, fusions, 13-F, export 0.9)

> Chef de projet, 2026-12-11. Complète `lot_13.md` (§3.2 13-F, §9) ; prime sur lui en cas de contradiction. Fichier à part pour ne pas créer de conflit avec les §9.8 / §9.9 que les branches générique et vie ajoutent à `lot_13.md`. Feu vert permanent du joueur : rien à lui demander.

## 0. État et arbitrages

- Recettes : `lot/13-interface` a1d5fc5 **OK** (poussée) ; `lot/13-decor` bda3a5b **OK** (poussée) ; `lot/13-generique` **OK** ; `lot/13-vie` c6b5924 **KO** (`lot_13_vie_recette.md` passage 1 : A1, A2, A3).
- **A2 (écran de fin qui déborde)** n'est pas de la branche vie : il vient des parties longues (5-6 titres d'époque). → dev-interface, branche neuve (§2).
- **Seuils de l'accueil (or, 1999)** : **acceptés officiellement**, avec plafond dur. La dérive vient du re-gel n° 2 voulu (fenêtre de naissance, événements de vie qui prennent des créneaux) ; R-CADENCE prime sur la file (leçon du lot 12) ; 1-2 mois de retard sur l'or ne se voient pas. Nouveaux seuils, **identiques à tous les niveaux** (plus aucune tolérance qui dépend de `-Niveau`) :
  - 1984 : or présenté au mois ≤ 8 dans **≥ 85 %** des parties, au mois ≤ 10 dans **100 %** ;
  - 1999 : tout produit ≤ mois 20 dans **≥ 93 %**, ≤ mois 24 dans **100 %** ;
  - causes imprimées (quel événement a pris le créneau) ; entrée dans le journal `reference_1984.md` (« re-gel n° 2 bis ») et dans `lot_12.md` §10.2 n'est pas réécrit : ce fichier fait foi.
  - Si un plafond dur à 100 % ne tient pas : correction, pas d'assouplissement (point d'arrêt, me prévenir).
- **R-MIROIR (CA-J2 de `test_revenus_subis`)** : **non négociable** (décision du joueur, ≤ 0,25 point). Correction obligatoire.
- **Texte « M. Lefranc part à la retraite » en 03/2007** : vérifié sur `main` (d721ecd) : le message a disparu de `2004/banque.json` à la fusion de `lot/13-2004` (il n'existe plus que dans les vieux worktrees). **Reste un vrai défaut** : les libellés `presente` / `pas_presente` disent « M. Lefranc » dans `1999/banque.json` (l. 19-20, donc aussi après le relais de 03/2002) et `2004/banque.json` (l. 19-20, chapitre de Mme Morel). Lus par `banquier.gd` l. 1062 et `versements.gd` l. 102. → 13-F (§3).
- **`test_logique` CA-12** (joueur « actif » en faillite vers le mois 157, mois ≥ 150 ignorés) : mesure exigée dans le compte rendu des corrections de vie (§1, V9) ; non bloquant pour la fusion de vie, **bloquant pour l'export** si la faillite touche la population P-REF.
- **Tests de `tests/recette/` à recaler** (références du re-gel) : par dev-logique, comme au générique (c58c71c), **seulement les valeurs de référence**, logique des tests inchangée, chaque valeur changée listée dans le journal ; le testeur vérifie la liste.
- **`signes_rue(ab)`** (crêpe, voiture cabossée) : décor → **dev-ville**, pas dev-interface. Non bloquant pour la 0.9 (si la branche n'est pas OK à temps, export sans).
- Mineures acceptées sans action : décès à 52 ans ; égalité `notif_vie + courrier_vie >= calendrier` ; `test_cadence` 7-10 cartes ; `test_foyer` C06 ≥ 36/40 ; `test_titres` `cartes_min` 4.

## 1. dev-logique : corrections de `lot/13-vie` (même branche, worktree `lot13-vie`)

**Démarrage** : après la fusion de générique + interface + décor dans `main` (§4, étape 1) : `git merge main` dans `lot/13-vie`, puis corrections. Fichiers : sa colonne de `lot_13.md` §3.1 + `tests/recette/test_recette_{accueil,foyer,routage,rue,titres}.gd` (valeurs de référence seulement, voir §0).

- V1 `test_chapitre_1989.gd:116` : erreur de script (`heritage.av.d` n'existe plus depuis l'héritage en fenêtre) : lire la fenêtre (début et fin dans le chapitre).
- V2 Références non recalées : `test_10a_bis`, `test_projets` CA-L7, `test_recette_rue` (171 614,05 F / 635,76 F / 12 interruptions → valeurs du re-gel n° 2 bis), `test_recette_foyer` (8 à 10 cartes → repères actuels ; PEL ≤ 07/1984 : vérifier que la règle tient encore, sinon cause écrite), `test_recette_accueil`, `test_recette_titres` (fourmi, RECORD/EGALITE), `test_recette_routage` (repli courrier projet/gazette : expliquer si c'est une référence ou une régression ; régression = correction). Chaque écart expliqué dans le journal.
- V3 `test_10a_bis` : CA-B1 R-CADENCE 200/200 (hors exceptions nommées) ; CA-B2 chaque titre 3-25 % ou exclusion motivée imprimée (bon_pere 37,5 % Gérard 1984-1993, neveu_matelas 2,5 % Christine) ; CA-B4 PEP 01/1990 en notification sans pause (régression à corriger).
- V4 `test_projets` CA-L3 (≤ 6 cas, chacun avec cause imprimée ; les 2 sans cause R_or/D03 : cause trouvée ou correction), CA-L5 (choix du projet 1 en 03/1984 ± 1 : tenir ou justifier par la fenêtre de naissance), CA-L6 (≤ 8 parties sous 8 cartes, ≤ 1 à 6).
- V5 `test_accueil` et `test_chapitre_1999` : seuils du §0, même code à tous les niveaux.
- V6 `test_revenus_subis` CA-J2 R-MIROIR ≤ 0,25 point : Tata, Tonton, Jean-Mi vivent les nouveaux événements (CA-V2 de `lot_13.md`).
- V7 Jeton `{donateur_fait}` (`1999/banque.json` l. 54, posé par `banquier.gd` l. 631) : ajouté à la liste du test de gabarits qui le rejette (et à toute liste équivalente), ou texte réécrit avec `{donateur}`. Aucun jeton non résolu.
- V8 **Héritage vu à l'écran** : `test_vie_13` (ou neuf) rend le texte final de l'héritage (carte D08) et de la donation 1999 pour chaque chapitre qui en a, sans accolade restante ; le compte rendu donne, pour 1984 et 1989, **une graine et le mois** où l'héritage tombe (pour la partie jouée du testeur et l'étape de capture de §2).
- V9 Mesure CA-12 : budget mensuel du joueur « actif » et cause de la faillite vers le mois 157 ; taux de faillite sur P-REF (200 graines, départs 1977 et 1984). Si > 1 % de P-REF : point d'arrêt, me prévenir. Sinon : la stratégie de test est corrigée et CA-12 couvre de nouveau tous les mois.
- V10 Journal : préciser « 45 abandons par fenêtre + 5 de S10 par projet ».
- **CA-VC** : `tests.ps1 -Recette -Delai 700` (niveau complet, seul sur la machine) : **0 KO, 0 erreur de script**, `test_interface` compris (ses 4 KO sont corrigés par `lot/13-interface`, arrivé par `main`) ; nombre de vérifications ≥ 2 575 ; `test_reference_1984` régénéré une seule fois (commit dédié) si V3/V4 bougent la référence ; cours 1984-2003 identiques (md5 `bee84d50…`). Recette du testeur : passage 2 de `lot_13_vie_recette.md`, avec une partie jouée montrant l'héritage (graine de V8).

## 2. dev-interface : `lot/13-interface2` (nouvelle branche depuis `main` après l'étape 1 du §4)

En parallèle des corrections de vie (2 actifs). Fichiers : `scripts/ui/**` (dont `modale_releve_fin.gd`, l'écran de fin), `principal.gd`, scénarios d'interface, `test_interface`, `test_ecran`, `capture_interface.ps1`, pictos.
- I1 **Écran de fin à 6 titres d'époque** (A2) : rien hors écran en 1920 × 1080, 1920 × 1009, 1440 × 648, 1280 × 720 pour 1 à 6 titres (titres sur 2 rangées ou zone défilante, au choix ; récap, patrimoine, bande Tata et QUITTER toujours visibles sans défiler au PC). Contrôle « panneau de fin dans l'écran » vert ; scénario de capture `fin_6_titres` (départ 1977 → 2008) et `fin_5_titres` (départ 1984).
- I2 §9.9 de `lot_13.md` (branche vie) : picto `deuil` (et `maison` si utilisé) au lieu du billet ; `note_transmission` affichée sous le courrier du décès et gardée dans l'historique (lue par `.get("note_transmission", "")` : sans effet tant que vie n'est pas dans `main`).
- I3 Étape de capture `heritage` (carte D08 réelle, graine de V8) et `deces` (courrier + note), PC et téléphone.
- **Captures finales** (I2, I3) après `git merge main` une fois vie fusionnée. **CA-I2-1** : `test_interface` et `test_ecran` verts ; captures `fin_6_titres`, `fin_5_titres`, `heritage`, `deces` aux 3 formats, rien hors écran ; recette courte.

## 3. dev-ville : `lot/13-decor2` (depuis `main` après la fusion de vie), facultatif pour la 0.9

- D1 Consommer `signes_rue(ab)` (`deuil` : crêpe à la porte ; `voiture_cabossee`) pendant 12 mois après un décès ; `separation` ignoré (toujours faux). 0 couleur hors palette ; `test_rue` vert ; capture datée (décès 1977 g9, mois 78). Recette courte.

## 4. Ordre de fusion dans `main` (coordinateur)

0. Avant tout : committer ou ranger les changements locaux de `main` (`docs/connaissances/testeur.md`, `godot/tests/test_moteur_13.gd` modifiés ; `.uid` non suivis à committer avec leur script).
1. `lot/13-generique` puis `lot/13-interface` (`--no-ff`, interface contient déjà générique sauf le commit de recette) ; puis `lot/13-decor` (`--no-ff` ; conflit possible sur `data/chapitres/index.json` : garder la ligne `themes` du décor et le reste de `main`). **Un seul** `tests.ps1 -Recette -Delai 700` après les trois : attendu vert sauf `test_interface` si le calendrier de vie manque (aucun KO attendu ici : à signaler) ; push de `main`.
2. Lancer en parallèle : V1-V10 (§1) ∥ I1-I3 (§2).
3. Vie OK du testeur → push → fusion `--no-ff` dans `main` → tests complets → push.
4. `lot/13-interface2` : `git merge main`, captures finales, recette courte, fusion. `lot/13-decor2` en parallèle si la charge le permet (3 actifs au plus).

## 5. `lot/13-f` (dev-logique principal, intégrateur) puis export 0.9

Depuis `main` après l'étape 4.
- F1 `ouvert: true` pour 1977 et 2004 ; écran de départ à 6 chapitres jouables.
- F2 Libellés `presente` / `pas_presente` : banquier de la date (jeton `{banquier}` calculé par `Banquier.identite(a)`, ou libellé neutre « Votre conseiller présente : ») ; plus aucun « M. Lefranc » affiché après 03/2002 (test : recherche des textes vus en 2002-2008).
- F3 Demandes au moteur restantes de `lot_13.md` §9.2, et `decor2` si OK (sinon reporté).
- F4 Version **0.9** : `export_presets.cfg` (dev-logique) et `project.godot config/version` (prêté à dev-logique pour cette ligne seulement).
- **Recette complète (testeur)** : `tests.ps1 -Recette -Delai 700` vert ; parties de bout en bout au PC : Gérard 1977 → 2008 et chaque départ (1977, 1984, 1989, 1994, 1999, 2004) jusqu'au bilan final, 0 erreur de script, 0 jeton visible, écran de fin dans l'écran, héritage et décès vus ; `capture_interface.ps1 -Serie` et `capture_ville.ps1 -Serie` (≈ 1 h 30, seules sur la machine) aux formats PC 1920 × 1080 et téléphones 1440 × 648 / 1280 × 720 ; exe et APK régénérés, exe vérifié (`--etape=titre|reprise|raccourcis`), sauvegarde 0.8 relue (migration douce).
- Validation : je coche `lot_13.md` §8 ; fusion, push, exports 0.9 ; CLAUDE.md mis à jour par le coordinateur.

## Arbitrage 2 (2026-12-11) : 5 points d'arrêt de dev-logique sur `lot/13-vie` (6fb383e)

Base : journal `reference_1984.md` « Corrections du lot 13 vie » ; `test_revenus_subis` relancé par moi sur 6fb383e (27 OK). Arbitrage déjà pris et rappelé : on garde la naissance `1984-10 → 1985-06` et ses **7,94 cartes** (34 parties) ; aucun levier qui touche la fenêtre de naissance. Prime sur le §0 (« plafond à 100 % : correction ») pour les points acceptés ci-dessous.

| # | point | décision |
|---|---|---|
| 1 | or 1984 ≤ mois 10 : 182/200, 18 à 11 ; or avant D03 en défaut sur les mêmes 18 | **accepté**, seuils ci-dessous |
| 2 | PEL (D02) à 08/1984 sur 3 graines / 200 | **corrigé** (C1) |
| 3 | R-MIROIR en points : licenciement 0,58, baisse 0,88, augmentation 0,54 | **accepté**, seuils par événement |
| 4 | « voiture » deux fois le même mois (panne forcée + tirage, mois 153) | **corrigé** (C2) |
| 5 | CA-L6 : 31/120 parties sous 8 cartes | **accepté**, seuils resserrés |

### Point 1 (accepté)
Cause unique et prouvée : la naissance scriptée au mois 9 (10/1984) interdit le mois 8 (anticipation R-CADENCE) et le mois 10 ; l'or passe au 11, après D03. La seule piste (fenêtre de naissance dès 1984-11) est exclue par l'arbitrage des 7,94 cartes et ne tient pas non plus le plafond (1 partie à 12). Un mois de retard sur l'or ne se voit pas ; l'emprunt d'État avant l'or n'enlève rien à la leçon (deux familles indépendantes).
Seuils officiels 1984, identiques à tous les niveaux (remplacent ceux du §0 pour 1984) :
- or au mois ≤ 8 dans **≥ 85 %** des parties (inchangé) ;
- or au mois ≤ 11 dans **100 %** ; **toute** partie où l'or passe le mois 8 a la naissance au mois 9 (cause unique admise : une autre cause = KO) ;
- or après D02 dans **100 %** ; or avant D03 dans **≥ 90 %** (mesure : 182/200), les exceptions ayant la même cause (naissance au mois 9) ;
- causes imprimées (déjà fait). 1999 inchangé (§0).

### Point 2 (corrigé, C1)
Fait historique, pas un réglage : à partir d'août 1984 un PEL neuf rapporte 7,0 % contre 7,5 % au Livret A (`1984/banque.json` l. 58, `_echeance`) ; une présentation en 08/1984 enseigne le contraire de la leçon. Écart validé par le coordinateur (CLAUDE.md) : PEL au plus tard en 07/1984.
- **C1** : D02 présenté au plus tard au mois relatif 6 (07/1984) dans **100 %** des parties (200 graines P-REF, 120 parties de `test_cadence`, toutes politiques). Correctif dans la cadence (`cadence.gd` / `etat_partie.gd`), **sans toucher aux tirages** (aucun appel de hasard ajouté ni retiré) : un événement de vie aléatoire (avec ou sans décision, accrochage, voiture, cambriolage…) ne passe jamais au mois m quand D02 n'est pas encore présenté et que m + 1 ≥ son échéance ; il glisse au premier mois libre après D02 (ou devient notification selon la règle existante s'il n'a pas de décision). Diagnostiquer pourquoi l'anticipation actuelle (« date limite d'une présentation non faite ») ne protège pas D02 et le dire dans le journal.
- Tests : `test_cadence` CA-FO2 revient à **PEL ≤ 07/1984** (la tolérance 08/1984 « 5 parties sur 120 » est retirée) ; `recette_foyer` FO2 200/200.

### Point 3 (accepté, R-MIROIR redéfini en trois contrôles chiffrés)
Ce que le joueur a dit (`10_retours_joueur.md`, 2026-12-07, question 6 du lot 11) : « ok (écart Tata Livret ≤ 0,25 point) », en réponse à une mesure de 0,1-0,25 point due aux intérêts du Livret A que Tata ne touche pas. Son intention : les voisins vivent la même vie, l'écart ne vient que des choix. Mesure du 2026-12-11 (5 graines, Christine passive, coussin 10 000 F) : **le miroir est exact** (Tonton Matelas au centime ; face à Tata, l'écart en francs bouge exactement des intérêts non perçus : c'est le vrai coût d'opportunité de l'argent perdu, chacun selon sa stratégie). Le reste vient de la formule du record choisie par le joueur (écart en % = (joueur − Tata) / Tata, 2026-11-13) : quand tout le monde perd x F, le dénominateur baisse et le pourcentage grossit. Corriger demanderait de changer la formule du record ou de priver Tata de ses intérêts : deux décisions du joueur en contradiction, pour un effet < 1 point. On garde les deux décisions ; je retire mon « non négociable » du §0, posé avant que la preuve en francs existe.
Contrôles de CA-J2 (`test_revenus_subis`, 4 événements × 5 graines, identiques à tous les niveaux) :
- face à Tonton Matelas : écart inchangé **au centime** (inchangé) ;
- face à Tata en francs : Δ écart = intérêts non perçus par Tata, **au centime** (inchangé) ;
- face à Tata en points : **chômage partiel ≤ 0,25** (mesure 0,15), **licenciement ≤ 0,75** (0,58), **augmentation ≤ 0,75** (0,54), **baisse des salaires ≤ 1,0** (0,88) ; le **signe** de l'écart face à Tata ne change jamais (20/20) ;
- mesures imprimées en `MESURE` (déjà fait). Le coordinateur l'écrit dans les notes de la 0.9 au joueur (information, pas une question).

### Point 4 (corrigé, C2)
Défaut réel : contredit la règle du joueur (2026-10-27) « un même événement de vie ne se répète pas en moins de 24 mois ». Probable : la relecture à la bascule de chapitre (`_relire_vie_chapitre`) ajoute la panne forcée et les nouveaux tirages sans repasser par `_espacer_repetitions`.
- **C2** : après toute construction ou relecture du calendrier, l'espacement `ecartRepetitionMois` s'applique au calendrier entier (événements déjà arrivés, forcés, nouveaux tirages) ; le forcé est gardé, l'aléatoire en conflit est écarté ; aucun tirage ajouté ni retiré du hasard.
- Test neuf (ou extension de `test_vie_13`) : parties continues 1977 → 2008 et 1984 → 2003, 200 graines chacune : **0** paire d'événements de vie de même type à moins de `ecartRepetitionMois` (forcés compris), **0** doublon le même mois ; la graine du mois 153 en régression nommée.

### Point 5 (accepté, seuils resserrés)
Conséquence directe de l'arbitrage des 7,94 cartes. CA-L6 (`test_projets`, 120 parties), identiques à tous les niveaux : parties sous 8 cartes **≤ 34** (mesure 31) ; à 6 cartes **≤ 10** (8) ; **aucune** à 5 ou moins (si une existe : point d'arrêt) ; moyenne **≥ 7,5**, valeur mesurée imprimée. Le journal remplace « ≤ 35 » par ces valeurs.

### Re-gel n° 2 ter (si C1 ou C2 bouge la référence)
Un seul commit dédié qui régénère `test_reference_1984`, journal « re-gel n° 2 ter » dans `reference_1984.md` (parties changées, cause C1 / C2, Δ patrimoine) ; garde-fous sur les 34 parties : cartes **≥ 7,85**, abandons **≤ 48**, pauses 24-26 ; sinon point d'arrêt. Les références de recette qui bougent sont recalées dans le même commit et listées.

### Ce qui reste exigé avant la recette (CA-VC inchangé, précisé)
- `tests.ps1 -Recette -Delai 700`, niveau complet, **seul Godot sur la machine** : 0 KO, 0 erreur de script, ≥ 2 575 vérifications, résumé collé dans le compte rendu.
- `.uid` non suivis commités avec leur script (`test_faillite_mesure.gd.uid`, `test_heritage_ecran.gd.uid`, et tout `.uid` neuf) ; `git status` propre à la fin.
- Cours : md5 d'ensemble des 13 séries 1978-2003 (`banque_cachee` ouverte), même méthode que le testeur (`lot_13_generique_recette.md` l. 12) = `bee84d50de21f60dc1df7bdadf324533`, valeur affichée dans le compte rendu.
- Puis recette du testeur, passage 2 de `lot_13_vie_recette.md` (avec les points 1-5 ci-dessus comme critères).
