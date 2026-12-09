# Lot 12, socle : recette du testeur

## Passage 1 : `lot/12-socle` commit d31cb2f, 2026-12-09

**Verdict : OK** (7 mineures, aucune bloquante ni majeure).

Méthode : copies isolées (`git archive` de `d31cb2f` et de `main`, `user://` à part), jamais le worktree du développeur ni le dépôt principal (un Godot du développeur tournait sur le worktree, PID 7252 : non touché). Des processus Godot d'autres agents tournaient en parallèle : les durées ci-dessous sont des bornes hautes.
Tests écrits par le testeur et commités sur la branche : `godot/tests/recette/test_recette_socle12.gd` (33 vérifications : or, krach, actions génériques, taxe), `godot/tests/recette/test_recette_parties12.gd` (26 parties, balayage de jetons, indemnité).

### 1. Périmètre
`git diff main...lot/12-socle --stat` : 26 fichiers, tous dans la carte de propriété du socle (logique, données, tests, `docs/connaissances/dev-logique.md`). Rien dans `godot/data/chapitres/1984/**`, ni dans `test_reference_1984.gd`, ni dans `outils/`, captures ou fichiers temporaires. Dépôt principal et worktree : `git status` propre (seul `PromptInitial.txt`, non suivi, préexistant).

### 2. Tests automatiques (lecture de stdout et stderr de chaque test)
| Commande | Résultat | Durée |
|---|---|---|
| `tests.ps1 -Niveau branche -Chapitre 1989` | 41 étapes, **1 553 OK, 0 KO**, 0 erreur de script | **306,4 s** (CA-S4 demande ≤ 300 s : voir M1) |
| `tests.ps1 -Niveau branche -Chapitre 1994` | 39 étapes, **1 508 OK, 0 KO** (test_traversee 17 OK) | 274,1 s |
| niveau complet | 45 étapes, **1 669 OK, 0 KO**, 0 erreur de script | 1 417 s (test_10a_bis 346 s, revenus_subis 283 s, chapitre_1989 272 s) |
Dans les trois : `test_socle12` 47 OK, `test_contrat_chapitres` 41 OK, `test_catalogue` 11 OK, `test_revenus_subis` 26 OK, sauvegarde du joueur inchangée. Seuls messages de stderr : WARNING de fuite mémoire à la sortie et deux WARNING « thème inconnu » volontaires de `test_rue` (préexistants). `test_chapitre_1994` / `test_chapitre_1999` figurent dans `niveaux.txt` mais n'ont pas encore de fichier de test (rien à lancer ; attendu : lots A et B).

### 3. Référence 1984 et prix inchangés
- `test_reference_1984` : 35 OK sur la branche **et** sur `main`, sortie identique ligne à ligne (hors durée).
- Empreintes MD5 recalculées par moi sur `main` et sur la branche (indice et 7 séries : bnp, elf, loreal, peugeot, saintgobain, sicav, sicav_monetaire), à chaque case : sur 1978-1993 **toutes identiques** ; chapitres 1994 et 1999 ouverts (jusqu'à 2003) : indice et titres identiques, seule `sicav_monetaire` diffère en 1994-2003 (taux nets ajoutés par le lot : nouveauté, pas une modification de l'existant). Aucun tirage aléatoire de plus (`actions` en flux privé, `or` sans tirage).
- Partie passive de Christine, graine 1, 1989-1993 : patrimoine final identique à `main` (22 572,7366688019) et **tout l'état sauvegardé identique, sauf `historique`** : la seule différence est la clé neuve `comparaison_succession: true` dans l'entrée D08 (héritage). C'est la cause du changement des 20 empreintes de `test_fragments` (patrimoines inchangés à 8 décimales) : légitime.

### 4. L'or et les actions génériques (vérifiés par `test_recette_socle12`, partie de Gérard graine 3 de 1984 à 1996)
- Or hors krach : l'instantané du Lundi noir ne contient que la SICAV ; « Tout vendre » vend la SICAV et conserve l'or ; `devis_vente_totale` n'a pas la ligne or. OK.
- Pas de titre « déserteur » : la vente d'or dans la fenêtre du krach laisse `stats_titre.ventes_krach` inchangé. OK.
- Pas de versements mensuels : `Versements.eligible("or")` faux. OK.
- Taxe : 7 % du **prix de vente** jusqu'en 01/1996, 7,5 % dès 02/1996, recu = brut - frais - taxe, **taxée même en moins-value**, vente réelle créditée du net ; valeur = `series.json` à 0,1 % aux fins d'année ; achat à 95 % (entrée 5 %). OK.
- Actions génériques : Elf acheté en 06/1993 reste vendable ; dividende de mai 1994 versé ; achat d'Elf, Peugeot, L'Oréal, Saint-Gobain, BNP refusé dès 01/1994 avec le message « Elf Aquitaine n'est plus proposé à l'achat : vous pouvez seulement le vendre. » ; `actions` achetable en 1994 ; « Renforcer » : barres du krach calculées et finies avec un titre nommé détenu, produit proposé achetable, aucune erreur. OK.

### 5. Parties jouées en entier (`test_recette_parties12`)
Gérard 1984 → 1993 et Christine 1989 → 1993, graines 1 à 12 chacune + graine 37 de Christine (la seule des 40 premières qui subit un licenciement) : 26 parties sur 26 arrivent à la fin, 92 289 textes balayés (modales, notifications, historique, journal, bilan) : **aucun jeton** `{xxx}`, `null`, `NaN`, `inf` (le gabarit `{mise}` de la légende du krach est rempli à l'affichage : préexistant, identique sur `main`). stderr vide.
Indemnité (Christine g37, mai 1992) : « L'entreprise supprime votre poste et vous verse 9 734 F d'indemnité. Allocations comprises, votre revenu baisse ensuite de 30 % pendant 6 mois : 2 920 F de moins chaque mois. » 9 734 F = 1 mois de salaire (1 483,86 €), cohérent ; versée une fois ; R-MIROIR (Tonton Matelas au centime, Tata Livret à 0,25 point) vert.

### 6. Vérification par mutation des données (copie jetable, CA-S1 : demandes sans test dans `test_socle12`)
| Demande | Mutation | Constaté |
|---|---|---|
| D1 `jeanmi.plan.titre` | `"loreal"` en 1984 | la dette de Jean-Mi de 11/1987 passe de 24 484 à 97 905 : il suit bien L'Oréal |
| D4 `periode` | licenciement [1990-01, 1990-12], fréquence 0,3, 200 graines | 61 occurrences, **toutes en 1990** (sans période : 1989 à 1993) |
| D6 héritage absent | bloc `heritage` retiré de 1989/banque.json | 12 parties jouées jusqu'au bout, aucune erreur, aucun jeton |
| D8 `banquier.relais` | relais 1991-03 | `identite` : M. LEFRANC en 02/1991, MME MOREL dès 03/1991 |
| D10 `journal.prix_dates` | [1991-06, « 5 F »] | `prix_journal` : 4,50 F en 05/1991, 5 F dès 06/1991 |
| D11 `sobre` | étape 1992-09 | aucune bulle de la rue en 09 et 10/1992 (14 bulles de 10/1992 sur 20 graines disparaissent), `mois_sobre` vrai les deux mois |
| Contrat v2 (CA-S4) | `indemnite_mois [3, 1]` ; relais sans portrait | `test_contrat_chapitres` rouge avec message « C9 : … indemnite_mois doit être [min, max] … » / « … banquier.relais doit être {d, nom, portrait} » |
Non vérifié en situation : D5 (héritage sans comparaison : texte d'un ticket à une colonne à fournir par un chapitre ; seule l'acceptation par le contrat est testée), série `cache` réelle (aucune donnée n'en utilise encore ; le contrat l'accepte et le moteur la masque dans `Produits.achetable`).

### 7. Critères d'acceptation
- [x] **CA-S1** comportements : D1, D4, D6, D8, D10, D11, indemnité vérifiés (§6, §5). [ ] couverture de `test_socle12` « chaque demande » non tenue à la lettre : voir M2.
- [x] **CA-S2** achat refusé avec message, vente permise, dividende versé, `actions` achetable en 1994 ; aucun produit `cache` au carnet (aucun en données).
- [x] **CA-S3** or à 0,1 % de la série, 5 % d'entrée, taxe à la date, aucun cours existant modifié (MD5 §3).
- [x] **CA-S4** `test_reference_1984` identique ; contrat vert sur 4 chapitres et rouge sur clé neuve mal formée ; R-MIROIR 0,25 point ; `-Niveau branche -Chapitre 1989` vert. [ ] ≤ 300 s : 306 s sous charge (M1).

### 8. Anomalies (toutes mineures)
- **M1 (mineure) : durée de `-Niveau branche -Chapitre 1989`** : 306,4 s mesurés (cible CA-S4 : 300 s), avec d'autres Godot actifs et mes propres lancements en parallèle ; 1994 : 274 s. À ré-mesurer sur une machine calme ; sinon relever la cible.
- **M2 (mineure) : `test_socle12` ne couvre pas D1, D4, D5/D6, relais, `prix_journal`, `sobre`, indemnité** (le plan de lot §5.1 CA-S1 le demande). Les comportements sont corrects (§6) mais rien ne les protège d'une régression. À ajouter par le développeur (fixtures de données dans `tests/donnees/`), ou au plus tard dans les lots A/B.
- **M3 (mineure) : vendre son or compte comme vente de panique** (`etat_partie.gd` `_noter_vente_panique`, `valeur_risquee` inclut l'or). Reproduire : `test_recette_socle12` (`ANOMALIE CONNUE A1`) : Gérard achète 8 000 € d'or et 500 € de SICAV en 1986, « Ne rien faire » au Lundi noir, puis vend tout son or : `stats.paniques` contient le Lundi noir, la règle « Sang-froid » de l'écran de fin échoue. Attendu : G1 (« vendre son or n'est pas déserter la Bourse ») : pas de panique. Le titre « déserteur » (`stats_titre`) est, lui, bien épargné. Cas étroit (or > 50 % du risqué et vente dans les 3 mois d'un événement « - »).
- **M4 (mineure) : un joueur qui n'a que de l'or reçoit la modale du krach comme détenteur** (`detient` vaut true car `valeur_risquee` inclut l'or ; « Tout vendre » ne vend rien). Reproduire : `ANOMALIE CONNUE A2`. À régler avec M3 (une fonction `valeur_actions_krach` qui exclut l'or).
- **M5 (mineure) : tolérance R-MIROIR à 0,26** dans `test_revenus_subis` alors que J6 dit 0,25 (écart maximal mesuré 0,25, graine 3) : acceptable (arrondi), à noter pour les futures données.
- **M6 (mineure) : `modale_journal.gd` l. 43 lit `dj["prix"]` et non `Donnees.prix_journal(a)`** : le prix daté (D10) ne s'affichera pas tant que l'interface n'est pas branchée (lot interface, hors périmètre du socle).
- **M7 (mineure) : `{mise}` brut dans le contenu de la modale « Le krach, un an après » et dans l'historique** (préexistant, `main` compris) ; rempli à l'affichage, aucune capture faite ici.

### 9. Non vérifié
Aucune capture ni écran (le socle n'en touche pas). Pas de vrai téléphone. Pas d'exe/APK. Sauvegardes d'avant le lot (entrée D08 sans `comparaison_succession`) : non rejouées. Niveau complet mesuré sous charge d'autres agents.
