# Lot 11 : recette groupée (testeur)

## Passage 1 : 2026-12-09, branche `lot/11` (worktree `JeuClaude_lots\lot11`), commit testé 47c51da

**Verdict : KO** (2 anomalies majeures, 8 mineures). Recette courte : pas de série de captures complète, pas d'export.

Méthode : copie isolée de 47c51da (`git archive`, `user://` à part), tests, parties jouées par la vraie scène principale (saut « prochain courrier », stderr lu, balayage de tous les textes de l'écran et des modales), captures ciblées PC 1920×1080 et téléphone 1440×648 / 1280×720. Aucune modification du code du jeu, des données ni des tests des développeurs. Durée de ma recette : ≈ 75 min (13 h 05 → 14 h 20), dont 22 min de `tests.ps1` complet et 13 min de `-Niveau branche -Chapitre 1989`.

### Anomalies

**A1 (majeure, préexistante dans `main`, détectée ici) : jeton `{Proche}` visible dans « Mon foyer ».**
- Étapes : Gérard 1984 → 1993 (graine 7, joueur actif, partie réelle) ; en juillet 1993 ouvrir « Mon foyer » (bâtiment Ma maison).
- Attendu : « Sylvie fait la tête · Faire profil bas » dans la liste CARTES DU FOYER (les 4 dernières).
- Constaté : « **{Proche} fait la tête · Faire profil bas** ». Cause : titre de la carte H00 (`data/chapitres/1989/foyer.json` l. 45, `"titre": "{Proche} fait la tête"`) recopié non rendu dans `cartes_jouees`, puis affiché tel quel par `ModaleFoyer.texte_carte` (sans `e.rendre`). La carte elle-même (modale) est correcte. Même texte et même code sur `main` : le lot 11 n'y est pour rien, mais c'est le défaut de la recette 10 (A1, jeton dans la bulle d'humeur) à un autre endroit, et le joueur le voit. Touche aussi Christine (Patrick) dès que H00 est jouée, et probablement les chapitres 1994 et 1999 (même titre dans leurs `foyer.json`, l. 164).
- Détecté par le balayage d'écran de ma partie (`RESIDU ECRAN`) ; capture : `scratchpad\testeur_l11_img\g2\pc_foyer_juillet_1993.png`. Un seul passage sur deux parties de Gérard l'a vu (la première n'ouvrait pas « Mon foyer »).
- Propriétaire probable : jeu (rendre le titre à l'enregistrement) ou interface (`texte_carte`) : à arbitrer par le chef de projet. Vérifier ensuite que tous les titres de `cartes_jouees` des 4 chapitres passent par le rendu (même cause, autres cartes à jetons).

**A2 (majeure, outillage) : CA-S2 non tenu : `tests.ps1 -Niveau branche -Chapitre 1989` dure 773 s, pas ≤ 300 s ; et il échoue par défaut.**
- Étapes : `tests.ps1 -Niveau branche -Chapitre 1989` (sans autre option), machine libre.
- Attendu (CA-S2) : ≤ 5 min, vert.
- Constaté : 490 s, **2 échecs de délai** (`test_chapitre_1989` 120 s, `test_revenus_subis` 120 s : le délai par défaut est 120 s, ces deux tests durent 257 et 266 s) ; avec `-Delai 700` : vert (1 480 vérifications, 0 KO) mais **772,9 s** (test_chapitre_1989 256 s + test_revenus_subis 266 s + 250 s des tests légers). Le niveau « branche » n'apporte donc qu'un gain de 41 % sur « complet » (1 309 s) et les deux tests marqués 1989 dépassent à eux seuls le budget.
- Pistes pour le propriétaire (socle) : un délai propre à chaque test lourd dans `tests/niveaux.txt`, et un budget revu (ex. nombre de graines de `test_revenus_subis` et `test_chapitre_1989` réduit en niveau branche) ; ou réviser le critère. Sans effet sur le jeu livré.

### Mineures

- **M1** : `tests/niveaux.txt` cite encore `test_carriere` (supprimé) et son commentaire de durées parle de « carriere 936 s ». Sans effet.
- **M2** : centimes sous 1 000 F dans des textes joueur (demandé) : « votre salaire augmente de 4 %, soit **355,38 F** de plus chaque mois » (courrier d'augmentation), « vos dépenses augmentent de **677,09 F** par mois » (naissance, avril 1985), « Enfants (1) **704,82 F** / **893,53 F** » dans Mon foyer, « Il manque **6,33 F** » (courrier « La voiture rend l'âme », déc. 1991). Les francs sans centimes partout ailleurs.
- **M3** : incohérence d'arrondi du même courrier : facture 9 738 F, compte courant 9 731 F, « Il manque 6,33 F » (la différence affichée est 7 F).
- **M4** : R-MIROIR (CA-J2) : l'écart face à Tata Livret bouge de **0,1 à 0,25 point** (g3 −7,65 → −7,90 % ; g19 −7,27 → −7,49 %), pas ≤ 0,1 point ; le test accepte 0,5 point (écart noté par le développeur : Tata perçoit moins d'intérêts du Livret A sur une épargne plus petite). Face à Tonton Matelas l'écart est identique au centime. À valider par le chef de projet.
- **M5** : J6 : Christine joue **5,4 cartes** en moyenne (min 4, max 6) en 1989-1993, sous le repère « 7 à 9 » du plan (Gérard 7,8 ; pauses 22,3 et 23,5 pour un repère 21-26 ; Christine apprentie 24 % pour une borne à 25 %, neveu 3,5 % pour une borne à 3 %). Le plan prévoyait de valider les tolérances avant la recette : à confirmer.
- **M6** : chômage partiel à − 20 % (valeur docs/49) alors que le plan J2 disait − 25 % ; cohérent avec docs/49 (recommandation du banquier), à acter dans la liste des valeurs.
- **M7** : l'étape `courrier_augmentation` force `courrier = true` : dans le jeu l'augmentation est une notification (voulu) ; la capture montre donc un courrier qui n'existe pas en partie. Pas d'anomalie du jeu.
- **M8** : étape de capture `carnet_13` : les produits sont marqués « vus » sans être présentés ; la tuile BNP affiche « présentée » sans mois (artefact de scénario, la vraie partie est correcte, voir CA-I1).

### Tests automatiques

| Commande | Résultat |
|---|---|
| `tests.ps1 -Niveau complet -Delai 700` (copie isolée) | 43 étapes, **1 596 vérifications OK, 0 KO, 0 erreur de script, 0 échec**, 1 309 s ; import propre ; sauvegarde et records du joueur inchangés (SHA-256 E61B8BDE798B…) |
| `tests.ps1 -Niveau branche -Chapitre 1989` | 38 étapes, 1 450 OK, **2 échecs (délai 120 s)**, 490 s (voir A2) |
| idem `-Delai 700` | 38 étapes, 1 480 OK, 0 KO, 0 échec, **772,9 s** |
| `test_reference_1984` | **35 OK** (identique), en complet et en branche |
| `test_contrat_chapitres` 29, `test_traversee` 17, `test_revenus_subis` 26, `test_canaux` 18, `test_fonds` 10, `test_fragments` 15, `test_catalogue*` 24, `test_interface` 178 | tous verts |

Non comparé : le nombre « ≥ 1 797 − carrière + neuf » du plan §7 (le chiffre 1 797 comptait `-Recette` ; je n'ai pas relancé la suite avec mes tests de recette sur `main`).

### Critères d'acceptation et vérifications demandées

- [x] **CA-S1** : deux `tests.ps1` simultanés (worktrees `lot11` et un worktree jetable `recette-l11b`) : chacun imprime son `user://` (`JeuClaude_lot11` / `JeuClaude_recette-l11b`), tous deux propres ; `git status` propre ; sauvegarde et records du joueur inchangés ; `override.cfg` ignoré par Git et présent dans `exclude_filter` de `export_presets.cfg` (exe et APK non reconstruits : non vérifié sur l'artefact).
- [ ] **CA-S2** : échoué (A2).
- [x] **CA-S3** : `tests/donnees/chapitres/` : 163 474 → 136 708 octets ; tests concernés verts. (Le commentaire `_note` par fichier n'a pas été contrôlé.)
- [x] **CA-S4 / S5 / S6** : `test_fragments`, `test_contrat_chapitres` (C1-C8 vert sur 4 chapitres, rouge avec messages sur les 8 chapitres cassés), `test_traversee` : sans ouverture 1984 et 1989 seulement, fin 12/1993, 193 cases de marché ; avec ouverture 20 parties 1984 → 12/2003, 20 départs en 1994 et 20 en 1999, cartes de passage 01/1994 et 01/1999, euros dès 01/2002, sauvegarde relue à l'identique en 06/2000, cours 1978-1993 identiques au bit.
- [x] **CA-J1** : plus de K4/K5/H16/T2/T5/T11 ; recherche `carriere|revenu_mois|statut_carriere` dans `godot/` : seulement des commentaires et le test lui-même ; promotion en notification (test), sauvegarde 0.7 « K4 acceptée » rechargée (test).
- [x] **CA-J2** : fréquences sur 3 000 parties de Christine à 1 % de la donnée (219 licenciements pour 221 attendus) ; données conformes à docs/49 : licenciement 1,5 %/4 %, chômage partiel 1 %/3 %, baisse 1,5 %/3 %, augmentation 12 %/0 % ; aucun événement avant 1989 ; R-MIROIR : voir M4.
- [x] **CA-J3, J4** : `test_canaux` 18, `test_fonds` 10 verts (rapport des VL 1,208 %/an pour 1,21 % attendu).
- [x] **CA-J5, J6** : tests verts ; J6 : voir M5.
- [x] **CA-I1** : carnet de Christine (parties réelles) en 06/1991 et 08/1993 : mois de présentation identiques (PEL août 1989, SICAV monétaire juin 1989, emprunt d'État déc. 1989, assurance-vie oct. 1989, SICAV févr. 1990, SCPI juin 1990, Elf avr. 1990, PEA juil. 1992 apparu en 1993) ; même contrôle en Gérard (06/1991 et 07/1993 : mêmes mois, 8 produits) ; PC et téléphone.
- [x] **CA-I2** : « Mon foyer » de Christine (PC et téléphone) : visages d'humeur masculins avec Patrick, bulle « Patrick est ravi » ; Gérard/Sylvie : visages féminins.
- [x] **CA-I3** : écran de fin avec 0 F de frais : « Frais payés : 0 F · Tata Livret : 0 F » et phrase « Le krach est passé par là » sans la mention des frais (Gérard et Christine, PC).
- [x] **CA-I9** : écran de départ à 4 chapitres lisible en 1920×1080, 1440×648, 1280×720, aucune carte hors écran (cartes 3 et 4 fabriquées par le scénario).
- [x] **CA-I6** : 0 résultat dans `scripts/ui/` et `scripts/outils/`.
- Non vérifiés : CA-I4, I5 (étiquette d'écart au PC : fin 1993 PC relue, sans chevauchement), I7, I8, I10 (hors demande de recette courte), vrai téléphone.

### Parties jouées (stderr lu, balayage de tous les textes de l'écran)

| Partie | Résultat | stderr |
|---|---|---|
| Gérard 1984 → 1993, graine 7, actif (×2) | fin 12/1993, patrimoine 36 061,78 €, écart Tata −1,77 %, titres ÉCUREUIL (1984-88) et ÉCUREUIL (1989-93), 143 entrées d'historique toutes relues ; 1ʳᵉ partie : 0 jeton ; 2ᵉ partie : **1 jeton `{Proche}` (A1)** | seulement 2 avertissements Godot de fuite de mémoire à la sortie (RID, ObjectDB) ; 0 SCRIPT ERROR, 0 ERROR |
| Christine 1989 → 1993, graines 11, 14 (tél.), 37, 25, 7 (passif) | toutes à terme, 0 jeton, historique relu (78 entrées) ; graine 37 : licenciement en 05/1992 (− 30 % pendant 6 mois, retour en nov. 1992) ; graine 25 : chômage partiel en 10/1992 (− 20 % pendant 6 mois, retour en avril 1993) | idem, sans erreur |

Liste des projets de l'écran de fin : **4 projets distincts, pas de doublon**, ni en Gérard (La Super 5 neuve, L'apport pour un T3, Une 405 break, La maison avec jardin : l'apport ; la 2ᵉ partie : salon et hi-fi, Club Med, cuisine équipée, Corse en famille) ni en Christine (405 break, maison avec jardin), au PC et au téléphone. Le doublon vu par le développeur de l'interface est un artefact de capture : en revanche `bilan.projets.liste` répète les **ids** (P1C, P2C : mêmes ids dans deux chapitres), ce qui est sans effet visible tant que l'affichage ne cherche pas par id.

### Captures relues (PC et un téléphone)

Dans `scratchpad\testeur_l11a\godot\captures\l11_*.png` et `scratchpad\testeur_l11_img\<partie>\`. Courriers de revenu : licenciement (bandeau rouge, « 2 665 F de moins chaque mois », « revient en octobre 1989 ») et augmentation (bandeau vert, « Ce changement est définitif »), lisibles au PC et au téléphone, pas de débordement. Écran de fin 1984 → 1993 au PC lisible, au téléphone zone défilante comme au lot 10. Écran de départ à 4 chapitres lisible. Carnet : voir CA-I1.

### Recette adaptée (point 5)

`godot/tests/recette/test_recette_finale.gd` (non commité, modification dans le worktree `lot11`) : la photo des cartes « carriere* » est retirée (l. 232), remplacée par une photo des courriers de revenu (`revenu_<titre>`) ; ajout de `TESTEUR_INSTANTS="1991-06,1993-06"` (photo du carnet et de « Mon foyer » à ces dates, avec les textes, et mois de présentation lus par `PanneauBanque.mois_presentation`). Contrôlé : le fichier tourne sur 7 parties.

### Non vérifié

Vrai téléphone ; ressenti en mouvement ; fiche des canaux de frais et de l'ETF à l'écran (vague 1, rien à afficher) ; exe et APK ; I4, I7, I8, I10 ; sauvegarde 0.7 « K4 acceptée » hors du test du développeur.

### À corriger avant un nouveau passage

A1 (jeton `{Proche}` dans « Mon foyer », cartes H00 et équivalents) et A2 (CA-S2). Je relance alors : `tests.ps1 -Niveau branche -Chapitre 1989`, une partie de Gérard avec « Mon foyer » ouvert en 1993, balayage d'écran.

---

## Passage 2 : 2026-12-09, branche `lot/11`, commit testé 6b97952

**Verdict : OK.** Aucune anomalie bloquante ni majeure ; 3 mineures restantes. Recette courte (copie isolée de 6b97952, `user://` à part).

| Point demandé | Résultat |
|---|---|
| (1) A1 / A1 bis : « Mon foyer » sans jeton | **OK.** Gérard 1984 → 1993, graine 7 (même partie qu'au passage 1) : en juillet 1993 la liste affiche « Sylvie fait la tête · Faire profil bas » ; 0 jeton à l'écran sur 1 846 textes (balayage), historique relu en entier. Christine 1989 → 1993 (graines 11, 37, 14 au téléphone) : 0 jeton, 0 KO. `test_jetons_foyer` (6 OK, 33 s) vert. stderr de toutes les parties : aucun SCRIPT ERROR ni ERROR (seulement les 2 avertissements de fuite mémoire à la sortie, déjà vus). Pas de `{e_p}` sur la ligne Cause (aucune cause affichée dans mes parties : couvert par le test seulement). |
| (2) A2 : `-Niveau branche -Chapitre 1989` à vide | **OK : 280,0 s** (≤ 300 s), 40 étapes, **1 494 vérifications OK, 0 KO, 0 échec**, sans `-Delai`. Machine à vide : les deux Godot signalés (PID 17564 et 22684, `ref20.gd` du développeur, lancés à 11 h 31) tournaient toujours mais à ≈ 3 % de charge CPU ; je n'ai pas pu les arrêter (garde-fou). Contrepartie : en niveau branche, `test_revenus_subis` passe de 266 s à 22 s et `test_chapitre_1989` est réduit par `Donnees.echelle` ; la mesure complète (fréquences sur 3 000 parties…) reste au niveau complet. |
| (3) `-Niveau complet -Delai 700` | **OK : 45 étapes, 1 610 vérifications OK, 0 KO, 0 erreur de script, 0 échec, 1 275,9 s** (1 596 au passage 1 + `test_jetons_foyer` 6 + `test_montants_entiers` 8). Sauvegarde et records du joueur inchangés (SHA-256 E61B8BDE798B…). |
| (4) `test_reference_1984` | **OK : 35 OK.** Comparaison champ par champ du fichier de référence `main` ↔ 6b97952 (34 lignes) : `fin`, `patrimoine` (8 décimales), `frais`, `impots`, `interruptions`, `titre`, `rang`, nombre d'entrées d'historique **identiques sur les 34 lignes** ; seuls les md5 de l'historique changent (28 sur 34, les 6 autres parties n'ont aucun texte avec des centimes). `data/chapitres/1984/` : seule la ligne `ouvert` diffère. `test_fragments` vert (15 OK) ; sa modification (27 lignes) ne touche que des attentes. Non fait : comparaison texte à texte des historiques avant / après (je n'ai pas régénéré l'ancien historique) ; le lien « centimes retirés » est donc attesté par le code (`Format.entier` à la place de `Format.montant` dans `texte_vie` et `_vals_revenu`) et non par un diff de textes. |
| (5) M2 / M3 | **OK.** Courrier « La voiture rend l'âme » (Christine, déc. 1991) : « La facture s'élève à 9 738 F. Compte courant : 9 731 F. **Il manque 7 F.** » ; « Il manque 8 258 F » (carte de projet, 101 742 F de côté sur 110 000 F). Mon foyer : « Enfants (1) 894 F ». Augmentation : « soit **355 F** de plus chaque mois ». `test_montants_entiers` vert. |
| (6) Captures | `courrier_augmentation` PC et téléphone : **vraie notification** (carton « MA MAISON · janvier 1989 », pas de courrier modal), texte entier, 0 débordement, cibles ≥ 84 px. `carnet_13` PC et téléphone : plus de produits « vus » artificiellement (SCPI, PEA, SICAV monétaire, L'Oréal, Peugeot, Saint-Gobain affichés NOUVEAU), 12 cartes, 4 colonnes au PC et 3 + défilement au téléphone, 0 débordement. Fichiers : `scratchpad\testeur_l11b\godot\captures\b_courrier_augmentation_*.png`, `b_carnet_13_*.png`. |

### Anomalies

Aucune nouvelle. Statut des précédentes : **A1 corrigée** (reproduction rejouée, point (1)), **A2 corrigée** (point (2)), **M1 à M3 et M7 / M8 corrigées**. Restent ouvertes, sans effet sur le verdict : **M4** (R-MIROIR 0,1 à 0,25 point face à Tata Livret, test à 0,5 point), **M5** (Christine 5,4 cartes pour un repère de 7 à 9, à valider par le chef de projet), **M6** (chômage partiel à −20 %, valeur docs/49).

### Non vérifié

Vrai téléphone ; exe et APK (`override.cfg` absent du paquet) ; comparaison texte à texte des historiques de 1984 ; ligne « Cause » de Mon foyer en partie réelle (couverte par `test_jetons_foyer` seulement) ; I4, I7, I8, I10.

### Durée de ma recette (passage 2)

Environ 60 min (15 h 50 → 16 h 50), dont 5 min de `-Niveau branche`, 21 min de `-Niveau complet`, 8 min de parties jouées et de captures.