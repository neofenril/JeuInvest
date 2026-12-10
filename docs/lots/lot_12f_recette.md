# Recette 12-F (branche lot/12-f)

## Passage 1 (2026-12-10, commit teste b94ffa7) : verdict **KO**

Durees : tests 2 550 s ; 4 parties + variantes ~ 25 min ; parcours de chapitre 9 + 6 lancements ~ 6 min ; `capture_interface.ps1 -Serie` 255 lancements 4 066 s ; `capture_ville.ps1 -Serie` 1 221 s ; etapes lot 12 / objectif x 3 formats (99 lancements) 1 164 s. Exe et APK non exportes (consigne).

### Anomalies, par proprietaire de fichier

**Interface (dev-interface)**
- **A1 majeure** : ecran de fin de la partie complete (Gerard 1984 -> 2003, 4 titres d'epoque) **hors ecran a 1920x1080 plein ecran** : panneau de 2 200 px de large, bouton QUITTER et carte du foyer coupes. Reproduire : `capture_interface.ps1 -Etape fin_1993 -Taille 1920x1080` (aussi `fin_1993_long`) ou ma partie `TESTEUR_CH=1984` lancee avec `--fullscreen --resolution 1920x1080` (KO « panneau de fin dans l'ecran », S: (2200, 970)). Attendu : 4 cartes de titre + foyer dans l'ecran (comme a 3 titres : Christine 1989, 7 OK). Constate : le jeu complet des 20 ans, chemin principal du lot, est coupe a droite en 1080p ; a la fenetre 1600x900 et aux telephones il tient. Cause probable : `modale_releve_fin.gd`, rangee de 4 titres + foyer a largeur fixe. Series : 2 echecs (`l10_fin_1993_1080`, `l10_fin_1993_long_1080`), seuls echecs de la serie interface. Captures : `godot/captures/l10_fin_1993_1080.png` (non commitee).
- **A2 majeure** : carte du banquier (courtage en ligne, relecture « Mme Morel · mars 2002 ») **deborde a 1280x720** (`banquier_2002 -Format tel2` : `dans_ecran=non boutons_visibles=non`, croix de fermeture et colonne droite du comparatif « Livret A » coupees ; FERMER reste visible). Meme carte pour Christine 1999 (AB2). Peut etre aggrave par A3.
- Mineures : `fiche_tracker` tel1 depasse de 12 px en bas (boutons visibles) ; `depart_4` fabrique encore des cartes (« Un profil a ecrire… ») : scenario a reecrire sur `ChoixDepart.cartes()` (l'etape `choix_depart` reelle est bonne aux 3 formats) ; sous-titre de la carte 1984 « Gerard · janvier 1984 – decembre 1993 · 26 ans » : format different des 3 autres lignes et fin 1993 alors que la partie va a 2003.

**Logique / donnees (integrateur)**
- **A3 majeure** : identifiant technique visible a l'ecran : `produits.json` l. 347, `"frais": "0,70 % puis 0,50 % (frais_en_ligne)"` s'affiche (« Frais : 0,70 % puis 0,50 % (frais_en_ligne) », carte du banquier du courtage en ligne). Prexistant sur `main` (lot 11) mais atteignable seulement depuis l'ouverture de 1994/1999. Corriger le texte.
- **A4 majeure, a arbitrer par le chef de projet** : ecarts de calibrage 1999 imprimes par `test_chapitre_1999` (« ECART MOTEUR », sans KO) et non tranches en §10.3 : Christine 1999 on_pere 1 % et ecureuil 1 % (< 3 %, pas d'exclusion ni de raison imprimee, contrairement a marin) ; Gerard 1984 -> 2003 : 7 graines sur 200 avec deux pauses a moins de 2 mois (R-CADENCE).

**Ville (dev-ville)**
- **A5 majeure** : le theme « 1990 » change **a l'entree du mois de 01/1994, ~0,7 s avant la carte de passage, porte encore fermee**, et non derriere la carte (CA-V2 / A1 non tenu). Mesure par `_process` du harnais : `THEMEPROC 1990 a janvier 1994 t=65285 modale_moteur=passage ouverte=false porte=0` puis carte ouverte a t~=65960. Cause : `Ville._passage_en_attente()` est faux a l'instant de l'appel (`Partie.etat.modale` pas encore posee a ce moment de `_on_mois`), donc `regler_theme` applique tout de suite. Verifie sur le jeu 1984 et 1989 (identique).
- **A6 majeure (outil, prexistant sur main)** : `capture_ville.ps1 -Serie` rouge : SCRIPT ERROR `scenarios/ville.gd:1164` (`_planche` : cle « morel » absente du dictionnaire `noms` alors que `VILLE.PERSONNAGES` contient « morel »). Sans effet sur le jeu.

### Mineures (aucune ne bloque)
- Le portrait `morel_*` n'a pas pu etre photographie a la fenetre en jeu reel : aucun appel du banquier n'a lieu apres 03/2002 (tous les produits sont deja presentes) ; sonde : `Noms.banquier` = Mme Morel, `Portrait.prefixe` = morel, `ville.banque.banquier` = morel des 09/2002 ; message « M. Lefranc part a la retraite » recu en 03/2002.
- Exemple « 10 000 F places 20 ans a 7 % … 5 899 € » dans le bilan de 2003 (F puis euros). Noms de projets repetes dans la liste du foyer en fin de partie (salon neuf, Antilles x2).
- `-Serie` n'inclut pas les etapes lot 12 / objectif (lancees a la main, 99 lancements : aucun depassement hors A2 et fiche_tracker).
- Fuites de ressources a la sortie de Godot (`ERROR … leaked at exit`, test_interface, harnais) : meme nature qu'avant, non imputees.
- `test_recette_finale` : je l'ai adapte (choix d'objectif `TESTEUR_OBJ`, journaux `THEMEPROC`/`THEMECHG`/`MOREL`/`APPEL`, `TESTEUR_FMT=tel2`).

### Criteres de la mission
1. Perimetre : `git diff main...lot/12-f --stat` : donnees des chapitres 1994/1999, `produits.json` (+3 l.), `donnees.gd`, `produits.gd`, `titres.gd`, scenarios, decor 1990 (pixel/ville), tests, connaissances ; rien d'`outils/`, de capture ni de secret. [x]
2. Tests : `tests.ps1 -Recette -Delai 700` : 68 etapes, **2 332 verifications OK, 0 KO, 0 erreur de script**, 2 550 s ; import propre ; sauvegarde et records du joueur inchanges. [x]
3. Parties de bout en bout (Gerard 1984 -> 2003, departs 1989, 1994, 1999, fenetre PC) : 7 OK / 0 KO chacune, 0 jeton `{x}` a l'ecran (3 505, 2 555, 1 938, 1 263 textes), historique relu (79/79 en 1999), 0 SCRIPT ERROR ; textes sans « (squelette) ». [x]
4. Reference re-gelee `test_recette_rue` 172 139,25 -> 169 947,55 F (635,76 F, 12 interruptions) : `main` porte deja 169 947,55 dans `test_foyer` et `test_projets` ; seul `test_recette_rue` etait reste a l'ancienne valeur : coherent, cause (pause de l'or, D03 decale du mois 8 au 10) documentee. [x]
5. Reperes §10.3 (mesures des tests) : pauses Gerard 20,5 (1994) / 20,1 (1999) dans 19-24 ; Christine 25,5 (1994) / 25,6 (1999) dans 22-26 ; cartes 8,38 / 7,65 / 8,95 / 7,93 (>= 7) ; krach 1994-09 a pause, signe des {variation} conforme ; file 1994 : dernier produit mois 24 dans 195/200 et mois 25 au plus (ARBITRE, pas compte en KO) ; or mois 7 dans 196/200 ; marin exclu en 1999 avec raison imprimee ; titres 1994 : `golden_boy` et `marin` exclus avec raison, `apprenti` 26 % ; Jean-Mi derriere Tata d'au moins 10 % partout. Ecarts : A4. [~]
6. Theme 1990 derriere la carte de passage : **non** (A5). Mme Morel dans le jeu reel : oui (`banquier.relais` dans 1999, sondes ci-dessus), reserve : pas de photo a la fenetre.
7. Ecran de depart reel a 4 chapitres et parcours 1994 / 1999 aux 3 formats (1920x1080, 1440x648, 1280x720) : captures relues, rien hors ecran, cibles 72 a 195 >= cible_min, 0 debordement. [x]
8. Series : `capture_interface -Serie` 255 lancements, **2 echecs (A1)** ; `capture_ville -Serie` **1 echec (A6)**.

### Non verifie
Vrai telephone ; ressenti en mouvement ; exe/APK (non exportes) ; Morel a la fenetre en jeu reel (aucun appel apres 03/2002).

### Pour la suite
Un passage 2 devra rejouer : `fin_1993` / `fin_1993_long` a 1080, `banquier_2002 -Format tel2`, `planche_personnages`, une partie `TESTEUR_CH=1984` en `--fullscreen --resolution 1920x1080` (A1), la photo/sonde du theme (A5), et `tests.ps1 -Recette -Delai 700`.
## Passage 2 (commit teste 600d9d7) : verdict **OK**

Durees : tests 2 490 s ; captures ciblees (fin, banquier, tracker, depart x 3 formats) 181 s ; partie 1984 plein ecran 1080p 232 s ; partie 1984 avec rechargement a la carte de passage 1994 ~ 4 min ; `passage_theme` 44 s ; `capture_ville.ps1 -Serie` 1 222 s. Aucun Godot ni tache de fond restant.

- `tests.ps1 -Recette -Delai 700` : 68 etapes, **2 333 verifications OK, 0 KO, 0 erreur de script**, propre.
- **A1 corrige** : `fin_1993` et `fin_1993_long` aux 3 formats sans FAUTE ; images relues : 4 titres + foyer tiennent a 1920x1080 (colonne droite et records defilent, REJOUER AUTREMENT / QUITTER visibles) ; telephone : une zone defilante, boutons visibles. Partie reelle Gerard 1984 -> 2003 en `--fullscreen --resolution 1920x1080` : 7 OK, 0 KO (« panneau de fin dans l'ecran »). Cas a 3 titres (Christine 1989) : deja tenait (non regresse, 1080p non rejoue).
- **A2 corrige** : `banquier_2002` tel2 (1280x720) : croix, colonne « Livret A » (pareil / moins / plus d'impot), FERMER et En savoir plus dans l'ecran. Pas d'etape dediee Christine 1999 : meme carte, memes donnees.
- **A3 corrige** : « Frais : 0,70 % par ordre, puis 0,50 % dès 2000 » (image relue) ; plus d'identifiant entre parentheses dans `data/` hors champs `_note` (test de balayage ajoute par l'integrateur, vert).
- **A4 corrige** : exclusions et tolerance 5 % dans `test_chapitre_1999` (vert, 45+ verifications).
- **A5 corrige** : `passage_theme -Controle` : theme 1980 jusqu'a porte 3, puis 1990 (t = 24,69 s) sous la carte (ouverte a 24,72 s) ; partie reelle 1984 -> 1994 : `THEMECHG 1980 -> 1990 ... kind=passage` quand `ouverte=true porte=3` (avant : 0,7 s plus tot, porte 0) ; partie sauvegardee puis rechargee sur la carte de 01/1994 : theme 1990 immediat, carte rouverte, rien de differe (patrimoine, compte, livret, historique identiques). 1989 -> 1994 verifie au passage 1.
- **A6 corrige** : `capture_ville.ps1 -Serie` : 90 lancements, « PX1 : tout est vert », code 0.
- Mineures corrigees : `fiche_tracker` aux 3 formats sans FAUTE ; carte 1984 « Les années fric · janvier 1984 – décembre 1988 » (image `choix_depart` relue aux 3 formats). Restent mineures : scenario `depart_4` perime (cartes fabriquees) ; les autres mineures du passage 1 inchangees.
- Harnais : variable `TESTEUR_REPRISE_A` (rechargement a une date de carte de passage) et sonde `REPRISE theme` ajoutees.
