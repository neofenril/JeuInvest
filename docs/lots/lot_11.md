# Lot 11 : socle des équipes parallèles (carrière sans choix, contrat de chapitre, outils)

- Origine : `docs/10_retours_joueur.md` du 07/12 et du 08/12 ; `reprise.md` (« À prendre en compte en premier », « Pour le lot 11 ») ; `feuille_de_route_v4.md` §3.
- Objectif : (1) ce que le joueur verra : plus aucun choix de carrière (K4, K5 retirées), des événements de revenu subis en 1989-1993 (licenciement, chômage partiel, baisse, augmentation, prime), les défauts d'affichage de la recette 10d corrigés ; (2) ce que l'équipe gagne : un **contrat de chapitre figé** et vérifié par un test, des chapitres squelettes 1994 et 1999 jouables, le marché et le catalogue par chapitre, `user://` isolé par worktree, des tests par niveau et par chapitre, les mécanismes dont les chapitres 1994-2003 ont besoin (canaux de frais, fonds paramétrables pour l'ETF, noms datés) : les équipes de la vague 1 n'écriront que des données.
- Hors périmètre : objectif et curseur (vague 1, équipe C, après docs/48 et docs/52) ; tout affichage des canaux, de l'ETF et des noms datés (vague 1) ; contenu réel de 1994-1998 et 1999-2003 ; vie aléatoire complète de docs/45, décès d'un parent, SCPI dès 1984, re-gel de 1984 (vague 2) ; marché de 1977 rétropolé (vague 2) ; neutralisation des ≈ 50 lignes de données de 1984 (lot du re-gel) ; sauvegarde manuelle, tabac, profils, mort, étoiles ; export.
- Mode : **parallèle**, 3 branches à fichiers disjoints ; 2 développeurs actifs à la fois de préférence (socle ∥ jeu, puis interface ; ou les trois si la fenêtre de 5 h le permet).
- Version : inchangée (0.7, pas d'export). Sauvegarde : format inchangé, **migration douce** (champs de carrière ignorés).

## 0. Décisions du chef de projet (prises pour lancer ; le joueur peut revenir sur D3)

| # | Décision |
|---|---|
| D1 | K4, K5 et tout ce qui n'existe que pour elles disparaissent : créneaux T2 et T5 de 1989, `statut` « prenant », `annees_tendues`, `cause: "carriere"`, `revenu_mois` des cartes, `metier` changé par une carte, rang de cadence 0,9 et règle `carte`+`carriere` de `cadence.gd` (l. 82-91, 171-175 : le bug signalé en reprise disparaît avec elles). `metier()` reste (lu dans le profil). |
| D2 | Humeur « basique » : rien ne remplace le lien carrière → humeur → séparation. |
| D3 | **H16 « Une promotion »** devient un **événement subi** (notification, aucun choix) : celui que décrit déjà `1989/chapitre.json > continuite.promotion` (si C07 choix a, fenêtre 01-10/1990, + 6 %). Le créneau T11 disparaît. Les cartes de **formation** C07 (1984) et H17 (1989) **restent** (dépense de formation, pas de gestion de carrière ; C07 est dans la référence de 1984) : question Q-V2 au joueur, défaut appliqué. |
| D4 | Les événements de revenu subis sont des **types d'événements de vie** (`evenements_vie.json > types`, effet `revenu`), tirés comme les autres, avec R-MIROIR (Tata Livret et Tonton Bourse reçoivent le même revenu : l'écart ne bouge pas). Présents en 1989-1993 seulement ; 1984-1988 inchangé. Valeurs **C** ci-dessous (tâche J2), confirmées plus tard par docs/49 et docs/51 sans bloquer. |
| D5 | Canaux de frais : moteur seulement, canal par défaut « reseau » partout ; le canal « en_ligne » n'existe qu'après la présentation du produit `courtage_en_ligne` (aucun chapitre ne le présente encore). Rien ne change pour 1984 et 1989. |
| D6 | L'ETF n'est **pas** un nouveau type : c'est un produit de type `sicav` avec des paramètres propres (`entree`, `gestion`, `courtage`, `pea`). L'interface, qui teste `type == "sicav"` à ≈ 30 endroits, le montre donc déjà ; sa fiche et le canal viendront en vague 1. |
| D7 | Le chapitre 1989 est **l'exemple normatif** du contrat : tout champ qu'il porte est permis ; un champ inconnu de 1989 et du §4 est refusé par `test_contrat_chapitres` (clés commençant par `_` exceptées). |
| D8 | Les squelettes `data/chapitres/1994/` et `1999/` sont des **copies décalées de 1989** (dates + 60 et + 120 mois, textes préfixés « (squelette) », `ouvert: false`) : jouables de bout en bout, jamais visibles du joueur, remplacés en entier par les équipes A et B. |

## 1. Mise en place (coordinateur)

Après le commit de ce plan sur `main` :

```
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot11-socle -b lot/11-socle main
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot11-jeu -b lot/11-jeu main
outils\git\cmd\git.exe worktree add ..\JeuClaude_lots\lot11-interface -b lot/11-interface main
```

- Agents : `dev-logique` (socle, base `dev-logique.md`), **2e instance de `dev-logique`** (jeu, base temporaire `docs/connaissances/dev-logique_11jeu.md`, fusionnée dans `dev-logique.md` à la fin du lot par l'instance socle), `dev-interface`.
- Avant le premier `tests.ps1` dans un worktree neuf : `--headless --import` (fait par `tests.ps1`). Tant que S1 n'est pas fusionné, ne jamais lancer deux `tests.ps1 -Recette` en même temps.
- Facultatif (local, sans risque pour GitHub) : `git worktree remove` des worktrees de lots déjà fusionnés (lot01 à lot10d) pour libérer le disque ; ne supprimer aucune branche.

## 2. Fichiers attribués (tout fichier absent est interdit)

Chemins relatifs à `godot/` sauf mention.

| Fichier | Propriétaire | Nature du changement |
|---|---|---|
| `outils/trouver_godot.ps1`, `outils/tests.ps1`, `tests/niveaux.txt` (neuf) | socle | S1, S2 |
| `.gitignore` (racine), `export_presets.cfg` (filtre d'exclusion seulement) | socle | S1 |
| `scripts/logique/donnees.gd`, `scripts/logique/marche.gd` | socle | S4, S5, S6 |
| `tests/donnees/**` | socle | S3 (jeu d'essai minimal ; les sauvegardes existantes y restent) |
| `data/chapitres/index.json`, `data/chapitres/1984/chapitre.json` et `1989/chapitre.json` (**ligne `ouvert` seulement**), `data/chapitres/1994/**`, `data/chapitres/1999/**` (neufs) | socle | S5, S6 |
| `tests/test_contrat_chapitres.gd`, `tests/test_traversee.gd` (neufs), `tests/test_chapitres.gd`, `tests/test_marche.gd`, `tests/test_catalogue.gd`, `tests/test_catalogue_ids.gd` | socle | S3 à S6 |
| `scripts/logique/` **sauf** `donnees.gd` et `marche.gd` (dont `etat_partie.gd`, `foyer.gd`, `cadence.gd`, `titres.gd`, `projets.gd`, `banquier.gd`, `produits.gd`, `bilan.gd`, `sauvegarde.gd`, `strategie_test.gd`), `scripts/logique/frais.gd` (neuf, `class_name Frais`), `scripts/partie.gd` | jeu | J1 à J5 |
| `data/produits.json`, `data/regles.json`, `data/series.json`, `data/salaires.json` | jeu | J2 (récessions), J3, J4 |
| `data/chapitres/1989/foyer.json`, `1989/evenements_vie.json`, `1989/chapitre.json` (**sauf** la ligne `ouvert`), `1989/projets.json`, `1989/titres.json` | jeu | J1, J2, J6 |
| `tests/test_carriere.gd` (supprimé), `tests/test_revenus_subis.gd`, `tests/test_canaux.gd`, `tests/test_fonds.gd` (neufs), `tests/test_chapitre_1989.gd`, `tests/test_10a_bis.gd`, `tests/test_correctifs_10d.gd`, `tests/test_foyer.gd`, `tests/test_cadence.gd`, `tests/test_vie.gd`, `tests/test_titres.gd`, `tests/test_titres_mesures.gd`, `tests/test_projets.gd`, `tests/test_sauvegarde.gd`, `tests/test_logique.gd`, `tests/test_demo.gd`, `tests/test_rue_mesures.gd` (attentes seulement) | jeu | J1 à J6 |
| `scripts/ui/**`, `scripts/principal.gd`, `scripts/outils/**` (scénarios `interface`, `ecrans`, `banque`, `titre`, `outils`), `outils/capture.ps1`, `outils/capture_interface.ps1`, `tests/test_interface.gd`, `tests/test_partie.gd`, `tests/test_ecran.gd` | interface | I1 à I10 |
| `tests/recette/**`, `docs/lots/lot_11_recette.md` | testeur | adapte `test_recette_finale` (l. 232, carrière) |
| Comptes rendus, bases de connaissances (`dev-logique.md`, `dev-logique_11jeu.md`, `dev-interface.md`), socle `developpeur.md` (socle seulement) | chacun la sienne | |

**Interdits à tous** : `tests/test_reference_1984.gd` (et ses valeurs), `data/chapitres/1984/**` hors ligne `ouvert`, `project.godot`, `scripts/ville/**`, `sequences.gd`, `juice.gd`, `scripts/pixel/**`, `data/themes/**`, `data/pixel/**`, scénarios et tests de la ville.
**Point d'arrêt** : si le socle a besoin de modifier un fichier du jeu (ou l'inverse), il s'arrête et le signale dans son compte rendu, avec la signature voulue ; j'arbitre (en général : le propriétaire l'ajoute, ou un petit commit après la fusion groupée).

## 3. Interfaces (fixées avant le lancement)

### 3.1 Socle → tous

- `trouver_godot.ps1` expose `$dossierUser` (chemin absolu du `user://` utilisé par ce dépôt ou ce worktree). Les scripts qui le lisent gardent un repli sur l'ancien chemin s'il est absent.
- `tests.ps1` : `-Niveau branche|complet` (défaut **complet** = comportement actuel), `-Chapitre <id>` (passe `-- --chapitre=<id>` aux tests). `tests/niveaux.txt` : une ligne par test lourd, `nom_du_test lourd [chapitres]` (ex. `test_chapitre_1989 lourd 1989`). En `-Niveau branche`, un test lourd ne tourne que si l'un de ses chapitres est demandé ; `test_reference_1984` et `test_contrat_chapitres` tournent **toujours**.
- `Donnees.chapitres_de_test() -> Array` : `[id]` si `--chapitre=<id>` est passé, sinon tous les chapitres ouverts. Les tests lourds qui bouclent sur les chapitres l'utilisent (adoption au fil de l'eau, pas obligatoire dans ce lot pour les tests du jeu).
- `Donnees.ouvrir_pour_test(ids: Array) -> void` et `Donnees.fermer_pour_test() -> void` : ouvre des chapitres fermés **pour les tests seulement** (refusé si `Reglages.raccourcis_test()` est faux ; jamais appelé par le jeu).
- `Donnees.chapitres(tous := false)` lit désormais `ouvert` dans `data/chapitres/<id>/chapitre.json` (l'index garde id, nom, début, fin, marché) ; **résultat identique** pour l'interface.
- Fragments (fusionnés par `Donnees`, transparents pour les appelants) :
  - `Donnees.charger("produits")` = `data/produits.json` + les `catalogue.json` de **tous** les chapitres de l'index (ouverts ou non) ; un id en double = erreur explicite (`push_error` + test rouge).
  - `Donnees.charger("salaires")["profils"]` = profils du monde + les `profils.json` des chapitres (même règle des doublons).
  - Marché : la période (`periode_p1.json`) reçoit les `marche.json` des chapitres sous forme de **segments** (`segments: [{depuis, jusqua, graine, ...}]`) ; `Marche` tire chaque segment dans son propre flux. Un titre sans ancrage dans un segment suit l'indice (bêta 1, bruit de la période). Les cours de 1978 à 1993 ne changent pas au bit près.
  - Fonds : `Marche` lit `gestion` sur le produit (repli : `regles.json > sicav > gestion`).

### 3.2 Jeu → interface (utilisé en vague 1, rien à brancher dans ce lot)

```
# Partie / EtatPartie (dernier paramètre optionnel ; "" = canal par défaut)
Partie.acheter(id: String, budget: float, enveloppe := "", canal := "") -> Dictionary
Partie.vendre(id: String, montant: float, tout := false, enveloppe := "", canal := "") -> Dictionary
EtatPartie.canaux_ouverts() -> Array            # ["reseau"] ou ["reseau", "en_ligne"]
EtatPartie.canal_defaut() -> String             # "reseau"
EtatPartie.devis_frais(id: String, montant: float, canal := "") -> float
e.frais_par_canal : Dictionary                  # {"reseau": F, "en_ligne": F}, sauvegardé (migration : tout en "reseau")
Frais.courtage(a: int, brut: float, canal: String) -> float   # class_name Frais (neuf)
Produits.nom(id: String, a: int) -> String      # nom daté (« nom » chaîne, ou liste [[AAAA-MM, nom], …])
# Événement de revenu subi : notification ou modale courrier existante, champs en plus
n["revenu"] = {"pct": float, "jusqua": int (mois, -1 si permanent)}   # lecture facultative par l'UI
```

- `Foyer.statut_carriere`, `EtatPartie.statut_carriere`, `Foyer.revenu_mois`, champ `carriere` des contenus de carte : **supprimés** (l'interface retire ses appels en I6 ; d'ici là ses appels sont protégés par `has_method` ou `has`).

### 3.3 Données (clés ajoutées)

- `evenements_vie.json > types.<id>` avec `"effet": "revenu"` : `revenu: [{ "pct": nombre ou [min, max], "duree": [min, max] (mois) | "permanent": true }]`, `freq` (par an), `freq_recession` (par an, années de `series.json > recessions`), `conditions: ["salarie"]`, `courrier`, `picto`, `source`, `titre`, `texte` (gabarits `{montant}`, `{pct}`, `{duree}`), `texte_fin` (notification sans pause au retour du salaire, facultatif).
- `series.json > recessions` : liste d'années (C : 1993 ; 2001-2003 et 2008-2009 en attendant docs/50).
- `regles.json > frais_en_ligne` : `[{ "de": "AAAA-MM", "taux": %, "min": € }]` (valeurs C, docs/34 et docs/49) ; `frais` reste le canal réseau.
- `produits.json > courtage_en_ligne` : `{ "type": "canal", "naissance": "1998-01" (C, docs/49) , "nom", "fiche", "_certitude": "C" }`.
- Produit de type `sicav` : champs facultatifs `entree`, `gestion` (%), `courtage` (booléen : frais de courtage au lieu de droits d'entrée), `pea` (booléen), `nom` daté.
- `chapitre.json > ouvert` (booléen, obligatoire dans le contrat).

## 4. Contrat de chapitre v1 (figé à la fusion de ce lot ; recopié ensuite par moi dans `docs/lots/contrat_chapitre.md`)

Un chapitre `<id>` (= année de début) est le dossier `data/chapitres/<id>/`. Ses fichiers **remplacent** ceux de `data/` du même nom (fichier entier) ; les **fragments** (`catalogue.json`, `marche.json`, `profils.json`) s'**ajoutent** au monde.

| Fichier | Obligatoire | Rôle |
|---|---|---|
| `chapitre.json` | oui | `id`, `ouvert`, `version_contenu`, `config` (profil de départ), `graine_test`, `depart_F`, `vitesse_depart`, `moments`, `cadence.budgets`, `banquier`, `journal`, `passage`, `continuite`, `titre` |
| `banque.json` | oui | présentations (`id` propre au chapitre, `produit` du catalogue, `quand` relatif au début du chapitre), messages datés, héritage, versements, `frais_pedagogie`, ordre du carnet |
| `foyer.json`, `evenements_vie.json`, `projets.json`, `rue.json`, `temoins.json`, `titres.json`, `intro.json`, `vitrine.json` | oui | comme 1989 (`krach.json` : 1984 et 1989 seulement) |
| `marche.json` | oui hors de 1978-1993 | segment de marché : `segment {depuis, jusqua, graine}`, `produits.<id>.ancrages`, `produits.<id>` neufs (type, dispo, moisDiv), `evenements`, `contexte` |
| `catalogue.json` | non | produits **nés** dans le chapitre (même schéma que `data/produits.json`) |
| `profils.json` | non | profils de départ propres au chapitre (même schéma que `salaires.json > profils`) |

Règles vérifiées par `test_contrat_chapitres` (pour chaque chapitre de l'index, ouvert ou non) :
- C1 fichiers obligatoires présents, JSON valide, aucun champ inconnu (D7).
- C2 toutes les dates (créneaux, présentations, moments, vitrine, échéances de projets, segment) dans `[debut, fin]` du chapitre ; `segment.depuis` = début du chapitre ; graine de segment unique dans le monde.
- C3 raccord du marché : le premier mois d'un segment part de la valeur de décembre précédente (indice et titres continus, écart < 0,5 %).
- C4 ids uniques dans le chapitre ; produits référencés existants (monde ou fragment) ; présentation ≥ naissance ; un type de produit inconnu du moteur est refusé.
- C5 textes : seulement les jetons connus de `Gabarits` ; aucun prénom du joueur, du proche ou des enfants en dur (prénoms des profils et listes de prénoms) ; titres de carte ≤ 5 mots, textes de carte ≤ 30 mots, textes du banquier ≤ 60 mots ; aucun montant chiffré en dur dans un texte de décision (`{prix_a}`).
- C6 chaque carte, projet, événement et présentation porte `_certitude`.
- C7 objectif (réservé, sans effet dans ce lot) : au plus une option de projet porte `"objectif": "toit"` ; la clé est acceptée.
- C8 `ouvert` présent ; un chapitre fermé ne figure ni dans `Donnees.chapitres()` ni dans `derniere_annee`.

## 5. Tâches

### 5.1 Socle (dev-logique), `lot/11-socle`, ≈ 5,5 dev-j

1. **S1 `user://` isolé par worktree.** Piste : quand le projet n'est pas celui du dépôt principal, `trouver_godot.ps1` écrit `godot/override.cfg` (non suivi, ajouté à `.gitignore`, exclu des exports) avec `application/config/use_custom_user_dir=true` et `custom_user_dir_name="JeuClaude_<nom du worktree>"`, et expose `$dossierUser`. Le dépôt principal garde le `user://` du joueur.
   - **CA-S1** : deux `tests.ps1 -Niveau branche` lancés **en même temps** depuis deux worktrees : tous deux propres, chacun imprime son `user://` (différents) ; `partie_en_cours.sav` et `records.sav` du joueur inchangés (empreintes) ; `git status` propre après coup ; `override.cfg` absent de l'exe et de l'APK (filtre d'exclusion lu dans `export_presets.cfg`).
2. **S2 niveaux et chapitre dans `tests.ps1`** (§3.1).
   - **CA-S2** : `tests.ps1 -Niveau branche -Chapitre 1989` ≤ 5 min sur ce PC (durée imprimée), contient `test_reference_1984`, `test_contrat_chapitres` et les tests marqués 1989 ; `tests.ps1` sans option = même liste qu'avant (+ tests neufs) ; `-Autocontrole` toujours réussi ; durée de chaque test imprimée dans le résumé.
3. **S3 jeu d'essai minimal** (M8) : `tests/donnees/chapitres/` réduit au strict nécessaire des tests qui l'utilisent (plus de copies complètes à resynchroniser) ; les sauvegardes de `tests/donnees/sauvegardes/` restent.
   - **CA-S3** : les tests qui lisent le jeu d'essai sont verts ; la taille de `tests/donnees/chapitres/` baisse ; un fichier du jeu d'essai = un commentaire `_note` qui dit quel test s'en sert.
4. **S4 fragments du monde** (§3.1) : catalogue, profils, segments de marché, gestion par produit.
   - **CA-S4** : cours de tous les titres et de l'indice de 1978-01 à 1993-12 identiques au bit (test existant de M2) ; `test_reference_1984` inchangé ; 20 parties de Christine (graines 1 à 20) : patrimoine final identique avant / après ; un `catalogue.json` d'essai ajoute un produit visible par `Produits`, un id en double est signalé.
5. **S5 contrat** : `ouvert` déplacé dans `chapitre.json` (lignes ajoutées dans 1984 et 1989), entrées 1994 et 1999 ajoutées à l'index, `test_contrat_chapitres` (§4, C1-C8).
   - **CA-S5** : `test_contrat_chapitres` vert sur 1984, 1989, 1994, 1999 ; **rouge avec un message clair** sur 8 chapitres d'essai cassés exprès (un par règle C1-C8, dans `tests/donnees/contrat/`) ; `Donnees.chapitres()` renvoie les mêmes chapitres qu'avant (1984, 1989).
6. **S6 squelettes et traversée** (D8) : `data/chapitres/1994/` et `1999/` (avec `marche.json` sans ancrage de titres : l'indice suit `series.json`), `ouvert: false` ; `tests/test_traversee.gd`.
   - **CA-S6** : avec `Donnees.ouvrir_pour_test(["1994", "1999"])`, 20 parties de Gérard 1984 → 2003 et 20 départs en 1994 et en 1999 vont au bout sans erreur de script, avec une carte de passage en 01/1994 et en 01/1999, des cours continus (C3), l'affichage en euros dès 01/2002 (`Format.devise`) et une sauvegarde relue à l'identique en 06/2000 ; sans ouverture, le jeu finit toujours en 12/1993.
   - Si la traversée casse dans un fichier du jeu (`etat_partie.gd`…) : **point d'arrêt**, le socle décrit le défaut, le jeu le corrige ; CA-S6 est alors vérifié sur la fusion groupée.

### 5.2 Jeu (dev-logique, 2e instance), `lot/11-jeu`, ≈ 7 dev-j

Première étape : depuis `main` avant tout changement, produire une sauvegarde 0.7 de Gérard en 06/1990 **avec K4 acceptée** dans `tests/donnees/sauvegardes/` (exception : ce seul fichier est au jeu ; le socle n'y touche pas).

1. **J1 retrait de la carrière à choix** (D1, D3).
   - **CA-J1** : aucune carte d'aucun chapitre n'a de choix portant `revenu`, `statut` ou `metier` (balayage dans `test_revenus_subis`) ; les cartes K4 et K5, les créneaux T2, T5, T11, H16 n'existent plus ; la promotion de 1990 arrive en notification sans choix si C07 = a (100 % des 200 parties concernées), jamais sinon ; la sauvegarde 0.7 « K4 acceptée » se recharge et finit en 12/1993 sans erreur, avec son revenu acquis ; `test_carriere` supprimé ; `test_reference_1984` inchangé.
2. **J2 événements de revenu subis** (D4, §3.3). Contenu **C** de 1989-1993 (textes ≤ 30 mots, vouvoiement, aucun prénom en dur, aucun conseil) :

   | Type | Fréquence par an (récession) | Effet | Pause |
   |---|---|---|---|
   | `licenciement` | 1,5 % (4 %) | revenu − 30 % pendant 6 à 12 mois (allocations comprises), puis retour au salaire | toujours |
   | `chomage_partiel` | 3 % (8 %) | − 25 % pendant 3 à 6 mois (docs/45 n° 13) | toujours |
   | `baisse_salaires` | 3 % (8 %) | − 3 à − 5 %, permanent | si ≥ 1 M ou compte insuffisant |
   | `augmentation` | 12 % (0 %) | + 2 à + 5 %, permanent | notification |
   | `prime` | existant | inchangé | inchangé |

   Règles : salarié seulement ; au plus un effet de revenu négatif actif ; `ecartRepetitionMois` s'applique ; R-MIROIR ; tirage dans un flux propre ; **aucun** de ces types dans 1984-1988.
   - **CA-J2** : sur 1 000 graines, fréquences mesurées à ± 20 % de la donnée ; deux parties identiques sauf un licenciement forcé : écart final face à Tata Livret égal à 0,1 point près (R-MIROIR) ; à la fin de la durée, le revenu revient exactement au salaire de la table ; jamais deux effets négatifs actifs ; `test_reference_1984` inchangé.
3. **J3 canaux de frais (moteur)** (D5, §3.2, §3.3).
   - **CA-J3** : sans `courtage_en_ligne` présenté, `canaux_ouverts() == ["reseau"]` et tous les résultats de 1984 et 1989 sont inchangés (référence ; 20 parties de Christine identiques à leur valeur après J1-J2) ; avec le produit présenté dans un test, un achat de 20 000 F en 06/1999 coûte la valeur de `frais` en réseau et celle de `frais_en_ligne` en ligne (cas chiffré écrit dans le test) ; `frais_par_canal` sauvegardé et relu ; un ordre « en_ligne » avant la présentation est refusé (message).
4. **J4 fonds paramétrables et noms datés** (D6, §3.3).
   - **CA-J4** : un produit d'essai de type `sicav` avec `entree` 0, `courtage` vrai, `gestion` 0,3 : l'achat paie le courtage du canal et aucun droit d'entrée ; sa valeur suit l'indice moins 0,3 %/an (± 0,05 point sur 5 ans) ; logeable en PEA si `pea` ; les SICAV existantes sont inchangées (référence) ; `Produits.nom("elf", a)` renvoie le nom de la date pour un nom daté d'essai, et le nom simple sinon.
5. **J5 tickets logiques de la recette 10d.**
   - `Projets.option_choisie` ne lit plus les projets archivés d'un autre chapitre (sauf référence explicite) — **CA-J5a** : une partie où un choix de 1984 remplissait la condition d'un projet de 1989 ne la remplit plus (test nommé).
   - Titre `bon_pere` : `projets_realises` compté **par chapitre** traversé (plus d'impossibilité à 3 ou 4 projets sur dix ans) — **CA-J5b** : sur P-REF, le titre est possible pour une partie 1984 → 1993 à 3 projets ; titres de 1984 seuls inchangés (référence).
6. **J6 recalibrage de 1989-1993** (Gérard venu de 1984 et Christine) après J1-J2.
   - **CA-J6** : sur 200 graines P-REF, les mesures sont imprimées (pauses, cartes, événements de revenu, titres) et dans les tolérances que le compte rendu propose ; je les valide avant la recette (point d'arrêt). Repères : cartes 7 à 9, pauses 21 à 26, chaque titre ≥ 3 % et ≤ 25 %, mariage 70 % ± 7.

### 5.3 Interface (dev-interface), `lot/11-interface`, ≈ 4 dev-j

1. **I1 (en premier)** carnet de la banque en 1989-1993 : « présentée en <mois> » affiche le mois **de la présentation**, plus le mois courant (`panneau_banque.gd` l. 247, `e.m` par défaut) — **CA-I1** : capture du carnet en 06/1991 : chaque produit montre son mois de présentation, identique en 06/1993.
2. **I2** icônes d'humeur 16 × 16 : un visage **masculin** quand le proche est un homme (Patrick, Gérard conjoint d'une joueuse) — **CA-I2** : capture « Mon foyer » de Christine et de Gérard.
3. **I3** écran de fin : « Les frais et le krach sont passés par là » seulement si des frais ont été payés et qu'un krach a été traversé ; phrases de repli sinon — **CA-I3** : `test_interface` couvre 0 F de frais.
4. **I4** relecture d'un choix de projet : un versement au projet ne s'écrit plus comme un gain (« + 30 000 F ») — **CA-I4** : texte de la relecture dans `test_interface`.
5. **I5** guillemets imbriqués de « Mon foyer » après un projet réalisé ; étiquette d'écart des courbes de fin au PC (chevauchement) — **CA-I5** : captures PC.
6. **I6** retrait de l'affichage carrière : branche `carriere` de `modale_carte.gd` (montant par mois, « Épargne possible »), statut « prenant » de `modale_foyer.gd` (la ligne Métier reste), scénarios `carriere_k4`, `carriere_k5`, `mon_foyer_metier`, `_test_carriere` de `test_interface` — **CA-I6** : recherche de `carriere`, `revenu_mois`, `statut_carriere` dans `scripts/ui/` et `scripts/outils/` : 0 résultat ; `test_interface` vert.
7. **I7** `capture_interface.ps1` (l. 29) et `capture.ps1` lisent `$dossierUser` (repli sur l'ancien chemin) — **CA-I7** : depuis un worktree, après fusion du socle, la ligne « sauvegarde du joueur inchangée » porte sur le bon dossier.
8. **I8 étape de capture « parcours de chapitre »** : `capture_interface.ps1 -Etape chapitre -Chapitre <id> [-Format pc|tel1|tel2]` : nouvelle partie au début du chapitre (graine `graine_test`), captures de l'intro, du carnet après les présentations, des premières cartes du foyer rencontrées, de la vitrine, des projets, de la carte de passage (partie venue du chapitre précédent) et du bilan de fin ; une ligne imprimée par capture (nom, date de jeu). Elle sert aux recettes de toutes les équipes de chapitre — **CA-I8** : exécutée pour 1984 et 1989 au PC, ≥ 8 captures chacune, aucune erreur.
9. **I9** écran de départ (`choix_depart.gd`) avec **4 chapitres** : disposition PC et 2 téléphones (scénario `depart_4` qui passe 4 cartes fabriquées à `Modales.choix_depart`) — **CA-I9** : captures 1920 × 1080, 1440 × 648, 1280 × 720 : 4 cartes lisibles, cibles ≥ `cible_min`, rien hors écran.
10. **I10** étape `hud` de `capture_interface.ps1` en échec sur 7 formats (M1 du lot 09, préexistant) — **CA-I10** : étape `hud` propre sur les 7 formats.

## 6. Recettes (2 passages, pas de série de captures)

- **R11-L (groupée)** : le coordinateur crée `lot/11-logique` depuis `main` (avec `lot/11-interface` si elle est déjà fusionnée), y fusionne `lot/11-socle` puis `lot/11-jeu` (`--no-ff`, aucun conflit attendu) ; le testeur vérifie CA-S1 à S6 et CA-J1 à J6 sur cette branche : `tests.ps1 -Recette -Delai 700` (seul Godot actif), `test_reference_1984` identique, traversée 1984 → 2003 (CA-S6), deux parties jouées à la main par `capture.ps1` (Gérard 1984 → 1993, Christine) avec lecture des erreurs, `capture_interface.ps1 -Etape chapitre -Chapitre 1989` au PC si I8 est déjà dans `main`. Corrections : par le propriétaire du fichier, sur `lot/11-logique`.
- **R11-I (courte)** : `lot/11-interface` seule : CA-I1 à I10, `tests.ps1 -Niveau branche`, captures ciblées au PC + les 2 téléphones pour I2, I5, I9 seulement.
- Si `lot/11-interface` n'est pas fusionnée avant R11-L : le KO de `_test_carriere` dans `test_interface` est **attendu** et noté, pas bloquant.
- Ordre des fusions dans `main` : la première branche qui a son OK, puis l'autre ; après la seconde, le coordinateur relance `tests.ps1 -Recette -Delai 700` sur `main` et `test_traversee` ; échec → `lot/11-correctif`.

## 7. Vérifications attendues

- `tests.ps1` vert ; nombre de vérifications ≥ 1 797 − celles de `test_carriere` et `_test_carriere` (le compte rendu donne le chiffre exact) + les nouvelles ; aucune erreur de script.
- `test_reference_1984` identique (bloquant pour les trois branches).
- Comptes rendus : fichiers modifiés comparés au §2, valeurs de tests modifiées (avant → après, pourquoi), non vérifié, écarts d'interface ; **mesure de consommation** du lancement (notée par le coordinateur dans `reprise.md`).
- Bases de connaissances à jour ; `dev-logique_11jeu.md` fusionnée dans `dev-logique.md` par l'instance socle en fin de lot (ou par le coordinateur s'il n'y a plus d'instance active).

## 8. Points d'arrêt

1. Un fichier hors de sa colonne est nécessaire (§2).
2. `test_reference_1984` bouge.
3. J6 : tolérances proposées, à valider par moi avant la recette.
4. S6 : la traversée casse dans le moteur du jeu.

## 9. Suite

À la fusion : je recopie le §4 dans `docs/lots/contrat_chapitre.md` (v1 figée), j'écris `lot_12.md` (vague 1) avec docs/48 à docs/52, et les équipes A et B partent des squelettes.

## 10. Validation (rempli par le chef de projet)

- [ ] CA cochés avec preuve · [ ] tests · [ ] captures relues · [ ] bases de connaissances à jour
- Décision :
