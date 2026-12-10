# Recette du lot 12 : décor 1994-2003 (`lot/12-decor`)

## Passage 1 : 2026-12-10, branche `lot/12-decor`, commit testé `ba8c413` (base `main` bc59a16)

**Verdict : OK** (0 bloquante, 0 majeure, 6 mineures dont une à corriger au plus tard à 12-F ; 5 points « non fait » classés post-lot).

### 1. Méthode

Copies isolées (`git archive`, `user://` à part) : branche `ba8c413`, base `bc59a16`, fusion `ba8c413` + `main 6c2146b` (merge-tree propre, aucun fichier commun ; arbre 07ef854). Aucun fichier du dépôt ni du worktree du développeur modifié. Pour les passages hors scénario (changement de thème au passage 1993 → 1994, départs 1994 et 1999, Mme Morel à l'appel, mesures d'images), j'ai ajouté des variables d'environnement `TESTEUR_*` dans mes copies seulement (harnais `test_recette_finale.gd`, étape `rue_decor`). Les chapitres 1994 et 1999 étant des squelettes fermés (`ouvert: false`), je les ai ouverts dans ma copie `br2` pour jouer les parties.

### 2. Périmètre

`git diff main...ba8c413 --stat` (bc59a16..ba8c413) : 19 fichiers, tous attribués à dev-ville (rue, pixel, ville, thème, `index.json` ligne `themes`, `capture_ville.ps1`, scénario `ville.gd`, `test_rue.gd`, `docs/connaissances/dev-ville.md`, portrait `morel.txt`). Rien d'inattendu (pas de capture, pas de secret, pas d'`outils/`). Le worktree contient deux `.uid` non suivis (`test_recette_parties12`, `test_recette_socle12`) : fichiers générés pour mes tests du lot socle, à ne pas commiter.

### 3. Tests automatiques (CA-V2 : `test_rue` vert)

| Cible | Résultat |
|---|---|
| Branche seule, `tests.ps1 -Niveau complet -Delai 700` | **1 675 OK, 0 KO, 0 erreur de script, 46 étapes, 1 323 s** ; import propre |
| `test_rue` branche | **129 OK** (main sur la même base : 123), génération 1 483 ms (seuil 2 000), `image_max_ms=6,9 à 7,1` (main : 6,9) |
| Fusion `ba8c413` + `main 6c2146b` (même commande) | **1 773 OK, 0 KO, 0 erreur, 47 étapes, 1 355 s** ; `test_rue` 129 |
| `test_reference_1984` | 35 OK |

**Dépendance à l'objectif (main 6c2146b)** : aucun test du décor ne dépend de l'objectif ; la fusion ajoute seulement les tests de l'objectif (+98 vérifications, étape en plus) et reste verte. Aucun fichier modifié par les deux côtés (`git merge-tree` propre). Empreinte de la sauvegarde et des records du joueur inchangées.

### 4. CA-V1 / CA-V2, point par point

- **Palette inchangée** : `RUE theme=1990 couleurs_hors_palette=0` sur 22 à 30 images selon la date (3 variantes jour / nuit / orage) ; `RUE palette etape=rue_decor variante=jour … hors_palette=0` sur le rendu complet à 11 dates (1995-06, 1998-06/07, 1999-06, 2000-06, 2001-09/12, 2002-01/03, 2003-01/09). 0 pixel hors palette partout. `ancres_identiques=oui` partout (tailles de la banque, de la Gazette et de la maison inchangées).
- **Retour exact au thème 1980** : `RUE theme=1990->1980 retour_exact=oui noeuds_fuites=0` (test_rue) ; `RUE theme=1980 identique_main=oui`. Captures 1984-06, 1989-06 et 1993-06 (vues maison, pignon, banque, 1920×1080) comparées à la base `bc59a16` avec le même scénario : bande haute (décor) 0,00 à 0,04 % de pixels différents, le reste 0,2 à 1 % = passants, voitures et nuages animés. **Aucune régression de la rue 1984-1993.** La banque de 1984-1993 a gardé sa porte de bois, son distributeur vert et son combiné filaire.
- **Changement de thème au passage de janvier 1994** : voir A1 (mineure). Les ancres et la palette ne bougent pas ; le thème passe bien de 1980 à 1990 en 01/1994 (`THEMECHG 1980 -> 1990 a janvier 1994`), mais à l'entrée du mois, **avant** l'ouverture de la carte.
- **Départ direct 1994 et 1999** (chapitres ouverts dans ma copie) : `THEMECHG -> 1990 a janvier 1994 / janvier 1999` dès l'intro ; parties complètes 1994 → 2003 et 1999 → 2003 jouées (7 OK, 0 KO du harnais, aucun `SCRIPT ERROR` ni `ERROR:` ; seuls les deux avertissements de sortie « 1 RID of type CanvasItem was leaked / 2 ObjectDB instances leaked », identiques sur `main` : voir §8). Partie 1989 → 1998 aussi (le thème 1990 traverse 1994-1998 sans erreur).
- **Variantes datées** (journal `RUE theme=… variantes=…` + captures) : `pub_3615` 1994-96, `pub_portable` 1997-99, `pub_point_com` 2000-01, `pub_euro` 01-06/2002 (`RUE … 2002-03 pub_euro`), `pub_internet` dès 07/2002 (testé 09/2003) ; `ligne_3615` jusqu'à 12/1998 puis `ligne_fr` ; `parabole` dès 1996 ; `coupe_du_monde` 07/1998 ; `double_affichage` 1999-2001 ; `cybercafe` dès 01/2000 ; `telephonie` dès 06/2001 ; `euro_arrivee` 12/2001 et `file_distributeur` 01/2002 : toutes aux bonnes dates (docs/52 §6.3).

### 5. Captures relues (image par image)

PC 1920×1080 (`-SansHud`) : `rue_decor` 1995-06 pignon, 1998-06 pignon, 2000-06 pignon, 2002-03 pignon, 2003-09 pignon (les 5 affiches : 3615 + Minitel, portable + FORFAIT, .COM + @, € dans 12 étoiles, INTERNET RAPIDE), 2001-12 tabac, 2002-01 distributeur et banque, Gazette 1995 (3615 GAZETTE) / 1999 (GAZETTE.FR) / 1998 nuit, Cyber café 2000, Téléphonie 2001-09, Vidéo club 1995, café 1995, coupe du monde 07/1998, nuit 1995 et 2002, orage 1995, hiver 2003, Mme Morel à l'appel (jour, nuit), M. Lefranc à l'appel 1993 et 1995. Téléphone 1440×648 : pub 1995, maison 1995, file au distributeur 2002, Morel 2002, Cyber café 2000, notification sobre. Bilan de lecture : pignon avec panneau 4×3 lisible aux 5 affiches ; caisson « BANQUE », porte vitrée alu, distributeur gris, parabole, VIDÉO CLUB / TÉLÉPHONIE / CYBER CAFÉ en vitrine, voitures nouvelles (monospace vert, compacte, berline) cohérentes ; file de 3 passants au distributeur bien placée ; hiver et orage corrects ; rien ne déborde ni ne chevauche ; au téléphone la rue reste lisible sous le HUD (flèches de bord et panneau « Mon argent » comme avant le lot).
- **Mme Morel** : portraits `morel_affable|grave|yeux_fermes` 48×48 de même gabarit que M. Lefranc, mêmes expressions (planche relue : tailleur anthracite, carré châtain, lunettes, croix dorée) ; à la fenêtre de la banque (appel, combiné sans fil) elle est bien dessinée, jour et nuit. **Fenêtre du banquier (modale) non vérifiable** : voir M5.
- **Effet sobre 09/2001** (`sobre_media`) : `RUE sobre media_eteinte=oui ondes=0` ; Gazette (écran, ticker, néon, ligne GAZETTE.FR) **noire à 0,4 s et à 5 s, rallumée à 7,5 s** avec le ticker « LES PLACES BOURSIERES FERMENT. » ; aucune onde ni animation de choc ; la notification s'affiche normalement (PC et téléphone).

### 6. Performance et fuites (CA-V1)

`image_max` sur 6 s d'animation jour, nuit, orage, retour (étape jetable de ma copie, `-SansHud`, PC et téléphone) : **1993-06 (thème 1980, base) 6,6 / 6,4 ms, 1 119 images/s ; 2002-01 (neige, file, cyber, téléphonie, panneau euro : le pire cas) 7,7 / 7,5 ms, 820 images/s ; 1999-06 3,5 ms, 1 086 ; 2000-06 3,5 ms, 1 085 ; 1989-06 (base) 1 147.** Seuil de test_rue (image_max) respecté partout. Génération de la rue 1 483 ms (< 2 000). Fuites de nœuds : `noeuds_fuites=0` (aller-retour 1990 → 1980, test_rue) (non mesuré sur les parties de 10 ans, qui ont tourné sans erreur).

### 7. Critères d'acceptation

- [x] CA-V1 `RUE theme=1990 couleurs_hors_palette=0 ancres_identiques=oui`
- [x] CA-V1 `rue_theme_1980` identique à `main` (test_rue `identique_main=oui` + comparaison pixel 1984, 1989, 1993)
- [x] CA-V1 captures jour, nuit, orage, hiver ; `rue_1990_euro` (01/2002) ; `rue_1990_pub` (5 affiches) ; `rue_morel` (03/2002, à la fenêtre) ; `rue_sobre` (09/2001)
- [ ] CA-V2 changement de thème **derrière** la carte de passage de 01/1994 : **partiel** (A1 : le thème change à l'entrée du mois, rue visible ≈ 2,4 s avant l'ouverture de la carte)
- [x] CA-V2 départs directs 1994 et 1999 en thème 1990 ; aucune erreur de script ; `test_rue` vert (129)
- Non vérifié : vrai téléphone ; fenêtre du banquier avec Mme Morel (M5) ; mouvement et ressenti (vitesse des voitures neuves, animation de l'appel, jugées sur images fixes seulement) ; exe et APK (12-F).

### 8. Anomalies

**Aucune bloquante ni majeure.**

- **A1 (mineure, à corriger à 12-F au plus tard ; CA-V2 partiellement tenu).** Reproduction : partie 1989 → 1993 avec chapitre 1994 ouvert (harnais `test_recette_finale`), à ×1, passage décembre 1993 → janvier 1994. Attendu (docs/52 §6.1, lot_12 §5.6) : le thème change derrière la carte de passage, rue déjà sous le voile. Constaté : `THEMECHG 1980 -> 1990` à l'entrée du mois (`seq.occupe=true`, carte pas encore ouverte) ; sur 7 images prises toutes les 0,15 s, la rue est en thème 1990 (VIDÉO CLUB, caissons) **sans voile, 2,4 s avant l'ouverture de la carte** (Gérard sort de sa maison). Cause : `Principal._on_mois` appelle `_regler_theme()` ; `ville.regler_theme` ne diffère que si des effets d'animation sont posés dans la rue, ce qui n'est pas le cas au moment du tick. Pas de capture dans le dépôt (mes images : `testeur_d12_img2/pc_snap_01.png` à `07`, scratchpad). Impact : décor qui « saute » 2 s avant la carte ; sans gravité, et le chapitre 1994 est fermé au joueur tant que le lot 12-F n'est pas fait. Correction suggérée : différer `_regler_theme` à l'ouverture de la carte de passage (ou tant que `Sequences.occupe`).
- **M2 (mineure).** « .COM » de l'affiche 2000-01 se lit « .COH » : le M de la police 3×5 (`matieres.gd` l. 483, mise à l'échelle 5) est un H à 3 colonnes. Le brief demandait des lettres 5×7 ; un M 5×7 ou « .FR » règle le problème.
- **M3 (mineure).** La nuit, les lettres du caisson « BANQUE » (or) ne sont pas émissives (docs/52 §6.1 : « lettres en émissives qui restent allumées la nuit ») ; l'affiche euro 2002 est sombre la nuit alors que le 3615 est lumineux. Les caissons VIDÉO CLUB, CAFÉ, TÉLÉPHONIE sont corrects.
- **M4 (mineure).** Lisibilité : le lampadaire cache la dernière lettre de « CYBER CAFÉ » (x −1 155) et de « TABAC » (x 1 488) selon la vue ; le caisson « LOTO » est coupé par le bord de la vue dans la capture du tabac. Décor fixe, aucun débordement du jeu.
- **M5 (mineure, intégration).** Mme Morel n'est pas visible dans le jeu réel : (a) `chapitre.json > banquier.relais` n'existe pas encore dans les données (équipe 12-B) ; (b) `Portrait.gd` / la fenêtre du banquier (dev-interface) ne choisit pas `morel_*` (noté par le développeur lui-même dans `dev-ville.md`) ; (c) la figurine `morel` n'est jamais lancée « devant la banque ». À traiter à 12-F ; test de la fenêtre du banquier à refaire alors.
- **M6 (mineure, déjà signalée en lot 11).** `(squelette)` visible dans la carte de passage de janvier 1994 (« (squelette) Cinq ans de plus avec Patrick… ») : données des chapitres 1994/1999 non encore livrées ; hors périmètre du décor.

### 9. Ce qui n'a pas été fait (classé mineur / post-lot, non bloquant)

Annoncé « non fait » par le développeur et confirmé : passants P1/P2 (portable à antenne, baladeur CD, banane, rollers, trottinette), scooter V5, tour de La Défense (une grue est présente à l'horizon, non la tour), écran beige à une fenêtre dès 1998, parabole sur un balcon, combiné sans fil en 3 images (1 seule image), clin d'œil « 4L une fois par an ». Smart (V4) : active dans la table des variantes dès 10/1998, non repérée explicitement sur mes captures (trafic aléatoire) ; à regarder à 12-F.

### 10. Autres constats

- Deux avertissements de sortie (`1 RID of type "CanvasItem" was leaked`, `2 ObjectDB instances were leaked at exit`) présents sur toutes les captures `capture_ville` y compris sur la base `bc59a16` (48 lancements sur 48) et en fin de harnais : **préexistants**, non imputables au lot.
- Le panneau d'indice de la Gazette tronque « INDICE DE LA BOURSE » (« … BOUR ») : présent dans les deux thèmes (mesure sur la base non refaite), préexistant.
- Sauvegarde et records du joueur : inchangés avant et après (absents / SHA-256 E61B8BDE798B…). Aucun processus Godot lancé par moi ne reste ouvert.

### 11. Références pour les passages suivants

Branche seule 1 675 OK (46 étapes, `-Niveau complet -Delai 700`, 1 323 s) ; fusion avec main 6c2146b : 1 773 OK (47 étapes). `test_rue` 129 (11,5 à 13 s). Lignes à lire : `RUE theme=1990 mois=… couleurs_hors_palette=0 images=… ancres_identiques=oui variantes=… banquier=…`, `RUE palette … hors_palette=0`, `RUE sobre media_eteinte=oui ondes=0`, `RUE theme=1990->1980 retour_exact=oui noeuds_fuites=0`, `THEMECHG`.
