# Lot 13-F : recette complète avant export 0.9

## Passage 1 : 2026-12-12, branche `lot/13-f`, commit testé d87b1c5 (base `main` 761c064)

**Verdict : KO.** 3 anomalies majeures (A1 à A3), 1 majeure plus légère sur un critère explicite (A4), mineures listées plus bas. La partie « moteur » du lot (F1, F2 côté données, F4, tests, cours, sauvegarde 0.8) est bonne ; ce sont l'interface (6 chapitres ouverts) et un titre de présentation du départ 2004 qui cassent.

Méthode : copie isolée (`git archive d87b1c5`, `user://` à part), seul Godot sur la machine (aucun autre Godot vivant avant et pendant la recette). `partie_en_cours.sav` du joueur absent avant et après ; `records.sav` identique (SHA-256 E61B8BDE…B29B88). Dépôt principal : seul `PromptInitial.txt` non suivi (pas de moi). Worktree `lot13-f` propre à l'arrivée.

### 1. Périmètre (`git diff main..HEAD --stat`) : conforme
33 fichiers : 6 `banque.json` (libellés `{banquier}`), `chapitre.json` 1977 et 2004 (`ouvert: true`), `banquier.gd` (`libelle(cle, defaut, ab)`, `nom_banquier`), `versements.gd` (date passée), `projets.gd` (`e.rendre(nom)` : correctif du nom de projet P2B), `courbe.gd` (M1 : graduations dans la devise de la date de fin), `export_presets.cfg` (0.9.0.0, code 12), `project.godot` (0.9), tests adaptés + `test_banquier_date` et `test_parties_13f`, bases de connaissances. Rien d'inattendu (ni capture, ni secret, ni `outils/`).
Reste obsolète : les `_note` de `1977/chapitre.json` et `2004/chapitre.json` disent encore « ouvert reste false/faux jusqu'à l'intégration 13-F » (mineure M3).

### 2. Tests automatiques : verts
`tests.ps1 -Recette -Delai 700` (niveau complet) : **79 étapes, 2 656 vérifications OK, 0 KO, 0 erreur de script, 0 échec**, 4 426 s (73 min), import propre, records du joueur inchangés. Conforme à l'annonce (79 / 2 656).
- md5 des cours (`recette_empreinte_cours.gd`, P1 et P0, 13 séries, 312 cases) : **bee84d50de21f60dc1df7bdadf324533** (identique à `main`).
- `test_chapitre_1999` : 245,9 s sur un délai de 700 s : aucune marge mince (3 écarts moteur / calibrage signalés par le test lui-même, déjà connus). `test_parties_13f` 19 OK (21 s), `test_banquier_date` 16 OK.

### 3. Séries de captures
- `capture_ville.ps1 -Serie` : 90 lancements, « PX1 : tout est vert ».
- `capture_interface.ps1 -Serie` : 371 lancements, 5 298 s, **12 échecs** (tous des « fautes » de contrôle UI, aucun SCRIPT ERROR). Comparés un par un à `main` 761c064 (copie isolée) :
  - **4 nouveaux** (régressions du lot, F1 : six chapitres ouverts) : `l10_collection_chapitres_tel` / `_tel169` (A1), `l10_titre_palmares_v2_tel` / `_tel169` (A2).
  - **8 préexistants sur `main`** (identiques) : `l3_fiche_dividendes` ×4, `l2_courrier_saut_tel169`, `l12_fin_objectif_serre_tel` / `_tel169`, `px2_cibles_1009` (voir M2).
- Captures relues : écran de départ à 6 chapitres (`l10_choix_depart_1080 / _tel / _tel169`) : grille 3 × 2 propre aux trois formats, rien coupé, textes cohérents (32 / 25 / 20 / 15 / 10 / 5 ans « jusqu'en décembre 2008 »). Écran de fin à 5 et 6 titres (`l13_fin_5_titres_*`, `l13_fin_6_titres_*`, 1920×1080, 1920×1009, 1440×648, 1280×720) : panneau, patrimoine, bande Tata et boutons dans l'écran ; téléphone : zone défilante, récap en tête, boutons fixes. Courbe en € à la fin (graduations « 100 000 € / 200 000 € »), en F pour une date antérieure à 2002 (1990 : « 400 000 F ») : conforme à M1. Cartes de passage (`l10_passage_1989_*`, `l12_passage_objectif_*`), décès (`l13_deces_*`) : propres.
- Thèmes de décor (`capture_ville.ps1 -Etape rue_decor -Mois … -Vue maison -Controle -SansHud`) : 1980-06 → `theme=1980` (épicerie, enseigne « CHOCOLAT AU LAIT »), 1995-06 → `theme=1990` (panneau 3615 GAZETTE, citadines), 2006-06 → `theme=2000` (affiche MP3, « SUPERETTE », Mme Morel à la fenêtre `banquier=morel`) ; 0 couleur hors palette. Rue du jeu réel relue en 1979, 1990, 2008 : cohérente.

### 4. Parties de bout en bout (harnais `test_recette_finale`, fenêtré, sauts « prochain courrier », stderr lu)
| Départ | graine | résultat | erreurs de script | écran de fin dans l'écran | jetons à l'écran |
|---|---|---|---|---|---|
| **1977 → 12/2008** (32 ans, 6 titres) | 9 actif | fin 12/2008, patrimoine 117 241 € = bilan, écart Tata −4,54 % recalculé identique ; audit de l'historique 433/433 ; décès 07/1983, héritages 01/1987, 07/1991, 10/2000, 6 passages, 3 changements de thème (1980, 1990, 2000) | 0 (seulement les fuites de RID à la sortie, préexistantes) | oui | 0 |
| **2004 → 12/2008** (Christine, Mme Morel) | 11 actif | fin 12/2008, patrimoine 30 222 €, bilan cohérent ; audit historique 71/71 | 0 | oui | **1 (A3)** |
| 1999 → 12/2008 (décès 03/2003, supplément) | 18 actif | fin 12/2008, patrimoine 28 587 € | 0 | oui | 0 |
Aucun « Lefranc » dans les textes vus en 2002-2008 des départs 1977 et 2004 (hors la notification de départ à la retraite de 03/2002, légitime). Exception : **A4**.

### 5. Sauvegarde 0.8
Les 4 sauvegardes écrites avec 552c6ff (`s08_1984/1989/1994/1999.sav`) relues par le **vrai bouton CONTINUER** de l'écran titre (test `godot/tests/recette/test_recette_continuer13f.gd`, 11 vérifications chacune, 44 au total, 0 KO) : ligne de reprise lisible (« Partie en cours : Christine · juillet 2001 · patrimoine 173 212 F »), date et patrimoine rétablis, aucun jeton à l'écran / carnet / historique, partie jouée jusqu'au bilan, aucun « Lefranc » après 03/2002. Constat : une sauvegarde 0.8 garde sa fin d'origine (12/2003) : une partie 0.8 reprise ne va pas jusqu'à 2008 (acceptable, la migration est « douce »).

### 6. Export Windows
Non lancé (consigne). Non vérifié : `--etape=titre|reprise|raccourcis` sur l'exe, APK.

## Anomalies

### A1 : MAJEURE (interface) : la collection de titres déborde de l'écran au téléphone (6 onglets)
- Étapes : écran titre → TITRES (étape `collection_chapitres`), 1440×648 `-Telephone` ou 1280×720 `-Telephone169`.
- Attendu : le panneau tient dans l'écran (FERMER visible), comme sur `main` (5 onglets, `dans_ecran=oui`).
- Constaté : `UI fenetre collection_chapitres dans_ecran=non boutons_visibles=non (« FERMER », « 2004-2008 »)` ; panneau de 1 490 px de large pour un écran de 1 440 : le bouton FERMER est coupé, l'onglet « 2004-2008 » aussi. Cause : six onglets en rangée de largeur fixe.
- Capture : `scratchpad\testeur_13f\c\godot\captures\t_coll_tel.png` (et `l10_collection_chapitres_tel.png`). Reproduction : `lance_un.ps1 -Etape collection_chapitres -Taille 1440x648 -Tel 1`.

### A2 : MAJEURE (interface) : le palmarès de l'écran titre déborde en haut au téléphone (7 lignes de records)
- Étapes : étape `titre_palmares_v2`, 1440×648 / 1280×720 (records des 6 départs + « 1977 partie jusqu'en 1993 »).
- Constaté : `hors_ecran=4`, bloc à y = −85 px, le titre du jeu est coupé en haut et le bloc recouvre le bas de l'écran ; sur `main` (5 lignes) : `dans_ecran=oui`.
- Capture : `t_pal_tel.png`.

### A3 : MAJEURE (logique / données) : titre de la carte « ETF CAC 40 » = tableau brut, départ 2004
- Étapes : nouvelle partie « Janvier 2004 » (Christine, graine 11), jouer jusqu'en octobre 2005 : appel de Mme Morel pour le produit `R_etf_cac40` (« Nouveau produit · 12 sur 17 »).
- Attendu : titre lisible (« ETF CAC 40 »), bloc « AVEC VOTRE ARGENT » renseigné.
- Constaté : le bandeau de la carte affiche `[["2001-01", "TRACKER CAC 40"], ["2005-01", "ETF CAC 40"]]` (le nom daté du produit, jamais résolu à la date), le bloc « AVEC VOTRE ARGENT » ne contient que « › » ; même texte dans l'historique (relecture d'entrée 24). Le balayage de l'écran du harnais l'a trouvé (`RESIDU … « [[ »`).
- Propre au départ 2004 (nouvellement ouvert par F1) : absent des parties 1977 et 1999 jouées. Les tests du lot (`test_parties_13f`) ne cherchent que les jetons `{…}`, pas les tableaux bruts.
- Capture : `img_p2004g11\pc_residu_1.png`. Sortie : `p_p2004g11.out` (lignes `RESIDU`).

### A4 : MAJEURE LÉGÈRE (interface) : « NOTE DE M. LEFRANC » après 03/2002 (critère F2 non tenu)
- Étapes : partie du chapitre 1999 (ou départ 1977 / 1984 / 1989 / 1994 en transit), décès d'un parent entre 03/2002 et 12/2003 (reproduit : 1999 graine 18, courrier « UN DEUIL » de mars 2003 ; 2 graines sur 40 testées).
- Attendu : « NOTE DE MME MOREL » (le banquier de la date).
- Constaté : `COURRIER · MARS 2003 || UN DEUIL || … || NOTE DE M. LEFRANC`. Cause : `scripts/ui/modale_courrier.gd` l. 115 appelle `Noms.banquier()` sans date, donc le banquier du chapitre actif (1999 : « M. LEFRANC », relais 03/2002 ignoré). Les libellés `{banquier}` corrigés par F2 sont bons (vérifié par script : `Banquier.libelle("presente", …, ab)` donne « Mme Morel présente : » dès 03/2002) ; il reste cet appel sans date (le critère F2 ne cherchait que les textes des données).
- Sortie : `p_p1999g18.out`, ligne `RECETTE textes mars 2003`.

## Mineures (n'empêchent pas un OK)
- **M1 (interface, préexistant)** : fiche du Livret A dans le carnet : « Présenté par <banquier> en <mois courant> » au lieu du mois de la présentation (départ 1977 : « Présenté par M. Lefranc en juin 1979 », en 2008 « Présenté par Mme Morel en août 2008 » alors que le Livret A est présenté en 02/1977 par M. Lefranc ; `PanelBanque` ~l. 445, `mois_presentation` à défaut `e.m`). Le nom du banquier change désormais avec la date, donc l'erreur devient visible. Signalé aux lots 10d et 12.
- **M2 (préexistantes sur `main`, 8 échecs de série)** : `l3_fiche_dividendes` ×4 (`UI fiche dividendes=(absente) … incoherences=1` : scénario périmé depuis le calendrier du lot 13 vie, la partie de capture ne verse plus de dividende) ; `l2_courrier_saut_tel169` (barre haute de 1 295 px sur 1 280, `hors_ecran=1`) ; `l12_fin_objectif_serre_tel` / `_tel169` (`dans_ecran=non` de la ligne d'objectif, zone défilante) ; `px2_cibles_1009` (panneau de fin 3 px trop haut à 1920×1009).
- **M3 (logique)** : `_note` périmées de `1977/chapitre.json` et `2004/chapitre.json` (« ouvert reste false… »).
- **M4 (données)** : guillemets doublés dans des titres d'époque : « « Petits rachetés », promettait-on : … » (écran de fin 1977-1983 et 1999-2003).
- **M5 (informatif)** : `{mise}` reste dans les données brutes de l'historique (« legende_renforce »), rempli par l'interface à l'affichage : sans effet visible.
- **M6** : durée du niveau complet : 73 min (2 490 s au lot 12-F pour 68 étapes) ; à surveiller.

## Critères
- [x] F1 : chapitres 1977 et 2004 ouverts, écran de départ à 6 chapitres (grille, 3 formats) : **mais A1 / A2 au téléphone**.
- [ ] F2 : plus aucun « Lefranc » affiché après 03/2002 : libellés `{banquier}` faits ; **A4** (note du courrier de décès).
- [x] F4 : version 0.9 (`project.godot`, `export_presets.cfg` 0.9.0.0 / code 12).
- [x] Correctif du nom de projet P2B (`e.rendre`) : « Une voiture neuve à petit prix », « La maison au bord de la mer » sans jeton.
- [x] M1 (courbe en €) : vu à l'écran de fin.
- [x] Tests : 79 / 2 656 OK, md5 des cours inchangé.
- [x] Séries de captures lancées et relues ; 4 nouveaux échecs (A1, A2), 8 préexistants.
- [x] Parties jouées : 1977 → 2008, 2004 → 2008, 1999 → 2008 ; 0 erreur de script.
- [x] Sauvegarde 0.8 relue par CONTINUER (4 sur 4).
- [ ] Parties complètes des départs 1984, 1989, 1994 à la main : non rejouées à l'écran (couvertes par `test_parties_13f` et les sauvegardes 0.8).

## Non vérifié
Vrai téléphone (toucher, ressenti) ; exe et APK exportés (`--etape=titre|reprise|raccourcis`) ; départs 1984, 1989, 1994 joués en fenêtre jusqu'au bilan ; écran de fin à 6 titres avec de vraies valeurs au téléphone après 4 s d'animation (les captures du scénario sont prises à 1,8 s ; la partie réelle 1977 a été relue au PC à 1600×900).

## Défauts par propriétaire
- **interface** : A1, A2, A4, M1, M2 (barre haute 1280×720, objectif en zone défilante, fin 1920×1009).
- **logique / données** : A3 (titre de présentation daté de `R_etf_cac40` en départ 2004), M3, M4, M2 (scénario `fiche_dividendes` périmé).
- **ville** : aucun.

---

## Passage 2 : 2026-12-12, branche `lot/13-f`, commit testé 4e05c6b (= c965d0f + correctifs logique 35f55a1 + fusion de `lot/13-f-i`)

**Verdict : OK.** Les 4 anomalies du passage 1 (A1 à A4) sont corrigées et vérifiées à l'écran par leur reproduction ; aucune régression ; aucun nouvel échec de série. Seules des mineures restent (listées plus bas).

Méthode : copie isolée de 4e05c6b (`git archive`, `user://` à part) pour captures, séries et parties ; tests lancés dans le worktree `lot13-f`. Seul Godot sur la machine. `partie_en_cours.sav` du joueur absent avant et après ; `records.sav` identique (SHA-256 E61B8BDE…B29B88). Worktree `lot13-f` propre ; dépôt principal : rien de moi (seul `testeur.md` modifié avant ma mission, et `PromptInitial.txt` non suivi).

### 1. Diff `c965d0f..HEAD` : cohérent (17 fichiers, +97 / −49)
- Logique/données : `banquier.gd` (titre des cartes fabriquées via `Produits.nom` daté, `_ticket_auto` : indice + frais du catalogue, à défaut la définition), `1999/catalogue.json` (présentation écrite de `etf_cac40`), `titres.json` ×3 (guillemets ‹ › : M4), `_note` de `chapitre.json` 1977 / 2004 (M3).
- Interface : `modale_titres.gd` (largeur des onglets calculée, police 24 sous 220 px), `ecran_titre.gd` (palmarès ≤ 3 lignes au téléphone), `modale_courrier.gd` (note datée), `panneau_banque.gd` (mois de présentation du carnet), `hud.gd` (replis de la barre haute applicables avant 1989 si elle déborde encore), scénarios `banque.gd` (`elf` → `actions`) et `objectif.gd` (`dans_ecran=defile`).
- Aucun fichier de la ville, de la rue, des shaders ni d'assets : `capture_ville -Serie` non relancée (inchangée par construction). Pas d'`outils/`, ni capture, ni secret.
- **Tests assouplis ? Non.** `test_fragments` : les 20 lignes ne changent que par le md5 ; **les 20 patrimoines (`20272.55304422` … `20767.90730614`) sont identiques**, le md5 de `vers_dict` change parce que l'historique stocke maintenant le titre daté et le ticket des cartes `R_*` (explication cohérente avec le correctif) ; la valeur est recalculée par le test lui-même et vérifiée verte. `test_parties_13f` est au contraire **durci** (cherche `[[`, `{"`, `Array`, `Dictionary`, `<null>` dans les textes et exige un ticket non vide). Les modifs de scénarios de capture (`elf` → `actions`, `dans_ecran=defile`) corrigent des scénarios périmés / mesurent mieux ; elles ne masquent aucun débordement (le cas `fin_objectif_serre` est confirmé à l'image, voir 3).

### 2. Tests automatiques
`tests.ps1 -Recette -Delai 700` (niveau complet) : **80 étapes, 2 656 vérifications OK, 0 KO, 0 erreur de script, 0 échec**, 4 426 s, import propre, `stderr` vide, records et sauvegarde du joueur inchangés. md5 des cours (`recette_empreinte_cours.gd`, P1 et P0, 13 séries, 312 cases) : **bee84d50de21f60dc1df7bdadf324533** (identique au passage 1 et à `main`). `test_fragments` 15 OK, `test_parties_13f`, `test_banquier_date` 16 OK.

### 3. Anomalies du passage 1 : vérifiées
- **A1 (collection de titres, 6 onglets au téléphone) : corrigée.** `collection_chapitres` : `dans_ecran=oui boutons_visibles=oui`, 0 débordement aux trois formats (1920×1080, 1440×648, 1280×720). Image relue : les 6 onglets (« 1977-1983 » … « 2004-2008 ») et FERMER visibles et lisibles ; PC inchangé (onglets de 240 px).
- **A2 (palmarès de l'écran titre, 7 records) : corrigée.** `titre_palmares_v2` : `dans_ecran=oui`, 0 `hors_ecran` aux trois formats. Image relue (1440×648 et 1280×720) : titre du jeu entier, 2 lignes de résultats (dont le meilleur) puis « … et 5 autres résultats », bouton TITRES 7 / 54 visible. **Le résumé est acceptable** (écran lisible, le plus important est dit) ; limite : les records des autres départs ne sont plus consultables nulle part au téléphone (voir M7).
- **A3 (carte ETF CAC 40, départ 2004) : corrigée.** Partie 2004, graine 11, octobre 2005 : bandeau « ETF CAC 40 » (nom daté), citation du banquier, bloc « AVEC VOTRE ARGENT » = « Copie le CAC 40 › 0,25 % par an, courtage à l'achat », comparaison avec la SICAV complète (image relue). Audit de l'historique 71 / 71 relues. Toutes les cartes `R_*` des départs **1994, 1999 et 2004** ont un ticket non vide (livret, PEL, or, emprunt, AV, SICAV, actions, PEA, SCPI, ETF) ; 0 tableau brut (test durci + balayage du harnais : « aucun jeton / gabarit résiduel à l'écran », 1 128 / 2 078 / 2 732 textes vus).
- **A4 (note de décès datée) : corrigée.** 1999, graine 18, courrier « UN DEUIL » de mars 2003 : « NOTE DE MME MOREL » ; aucune occurrence de « Lefranc » après 03/2002 dans les textes vus des parties 1999, 1994 et 2004 (avant 03/2002 elle est légitime).
- **M1 corrigée** : carnet du Livret A en août 2008 (départ 2004) : « Présenté par Mme Morel en février 2004 » (et non plus le mois courant). **M3 corrigée** (notes de chapitre à jour). **M4 corrigée** : « ‹ Petits rachetés ›, promettait-on », « ‹Sans risque›, promettait le site : il a fermé. » (écran de fin 2004 relu).
- **M2** : sur les 8 échecs hérités de `main`, il n'en reste **qu'un**, `px2_cibles_1009` (écran de fin à 1920×1009 : panneau de 935 px posé à y = 77, soit 3 px sous le bord). **Acceptable** : 3 px, boutons visibles, préexistant sur `main`, signalé comme non corrigé par le développeur. Les 7 autres (fiche dividendes ×4, `l2_courrier_saut_tel169`, `l12_fin_objectif_serre_tel` / `_tel169`) sont verts.

### 4. Série `capture_interface.ps1 -Serie` (PC 1920×1080 / 1920×1009, téléphones 1440×648 et 1280×720)
**371 lancements, 5 301 s, 1 échec** (passage 1 : 12 échecs dont 4 propres au lot et 8 hérités de `main`). Le seul échec est `px2_cibles_1009` (ci-dessus). Les 4 régressions A1 / A2 sont vertes ; aucun `SCRIPT ERROR`. `capture_ville -Serie` : non relancée, aucun fichier de ville / rue / shader modifié depuis c965d0f (déjà verte au passage 1).

### 5. Partie jouée, départ 2004 → 12/2008 (graine 11, actif, harnais `test_recette_finale`, stderr lu)
Fin 12/2008, patrimoine 30 222 €, bilan = patrimoine moteur, écart Tata recalculé identique (−6,35 %), 12 produits découverts ; 7 vérifications OK ; **0 erreur de script, 0 jeton, 0 tableau brut** ; panneau de fin dans l'écran. Parties complémentaires 1999 (graine 18) et 1994 (graine 19) : 0 erreur de script, 0 jeton, 7 / 7 OK.

## Mineures (n'empêchent pas un OK)
- **M7 (interface)** : au téléphone, « … et n autres résultats » : les records des autres départs ne sont plus lisibles (la collection ne montre que les titres). À proposer en backlog (page des records par chapitre).
- **M8 (données)** : les cartes `R_*` fabriquées pour le livret affichent seulement « aucun › » sous « AVEC VOTRE ARGENT » (ticket automatique = les frais du catalogue) : non vide mais peu parlant (livret 1994, 1999, 2004 ; PEL, emprunt : « … › aucun »).
- **M9 (données)** : comparatif de la carte ETF : « PAR RAPPORT AU SICAV » (devrait être « À LA SICAV »).
- **M10 (mineure héritée)** : `px2_cibles_1009` 3 px ; `{mise}` brut dans les données de l'historique (M5 du passage 1, sans effet visible).
- M6 du passage 1 (durée 73 min du niveau complet) inchangé.

## Critères (mise à jour)
- [x] F1 : chapitres 1977 et 2004 ouverts, six chapitres aux trois formats (A1, A2 corrigés).
- [x] F2 : plus aucun « Lefranc » affiché après 03/2002 (A4 corrigé).
- [x] F4, nom de projet P2B, M1 courbe en €, sauvegarde 0.8 (inchangés depuis le passage 1).
- [x] Tests 80 / 2 656 OK, md5 des cours inchangé, séries : 1 échec hérité de `main` (3 px).
- [x] Parties jouées 2004 → 2008, 1999, 1994 : 0 erreur de script.

## Non vérifié (inchangé)
Vrai téléphone (toucher, ressenti) ; exe et APK exportés ; écran de fin à 6 titres avec valeurs réelles après animation au téléphone ; parties 1984 et 1989 rejouées en fenêtre (couvertes par `test_parties_13f`).
