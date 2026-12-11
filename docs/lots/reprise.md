# Reprise (mise à jour le 2026-11-27)

## État
- Lot 10 terminé, fusionné dans `main` et poussé. 1 797 vérifications OK. Version **0.7 exportée** (exe et APK, 27/11).
- En attente du verdict du joueur sur la 0.7. Aucun agent en cours.

## À prendre en compte en premier à la reprise (joueur, 2026-12-07, verbatim dans `docs/10`)
Rien à développer tant que le joueur n'a pas dit de reprendre. Ces points priment sur `feuille_de_route_v3.md` (à refaire par le chef de projet).

1. **Carrière : plus aucun choix du joueur** (cartes K4 et K5 retirées). Conserver des **événements subis** : licenciement avec période sans emploi, baisse des salaires dans l'entreprise, augmentation, prime, etc.
2. **Objectif choisi en début de partie** (2, idéalement 3) et **curseur permanent** disant si le joueur va dans la bonne direction. Pistes à travailler avec game designer, UX et banquier (non validées par le joueur) :
   - « Dormir tranquille » : garder une réserve disponible et ne pas perdre face à l'inflation ;
   - « Un grand projet » : réunir un apport à une date ;
   - « Faire fructifier » : faire mieux que Tata Livret sur la durée.
3. **Aller plus vite sur les autres périodes** : équipes parallèles autorisées (développeurs, testeurs, chefs de projet), fusion à la fin. Allègement des tests intermédiaires laissé au jugement du coordinateur.

### Avis du coordinateur sur la parallélisation (donné au joueur le 2026-12-07)
- Pertinent. Une équipe par chapitre (données, textes, décor) : les dossiers `data/chapitres/<id>/` sont séparés. Le moteur et l'interface commune restent à **une seule équipe**, et passent **avant** les chapitres.
- Pas besoin de nouveaux types d'agents : plusieurs instances des mêmes, un worktree chacune.
- Préalables : `user://` isolé par worktree (les Godot en parallèle se gênent), option `-Chapitre` dans `tests.ps1`, jeu d'essai minimal, contrat de données d'un chapitre figé.
- Sur les branches : tests ciblés seulement. À la fusion : suite complète, parties jouées avec lecture des erreurs ; série de captures avant export.
- Coût : la limite d'usage de 5 h sera atteinte plus vite ; 2 chapitres en parallèle au début.

### Réponses du joueur (2026-12-08)
- Humeur du couple : **le plus basique possible** pour le moment (pas de nouveau mécanisme pour remplacer le lien avec la carrière).
- Curseur : **uniquement l'objectif** choisi. Le record face à Tata Livret et les titres ne changent pas.

Point de conception pour le game designer : un krach ne doit pas faire virer le curseur au rouge comme une mauvaise décision.

## Réponses et demandes du joueur du 2026-12-09 (verbatim dans `docs/10`) → intégrées à `lot_12.md` §0
1. Vitrine de 1999 = **éclatement de la bulle internet 2000-2002** (le 11 septembre : notification sobre seulement).
2. Mme Morel reprend le dossier de M. Lefranc en **mars 2002** : oui.
3. Indemnité de licenciement (1 à 3 mois) et gel des salaires 35 h (1999-2002) : **oui, à jouer**.
4. Curseur d'objectif en talon sous la barre haute : oui.
5. Titre acheté en agence et vendu en ligne : accepté.
6. R-MIROIR : écart face à Tata Livret ≤ 0,25 point : ok.
7. **Plus de liste d'actions individuelles** : une famille « actions individuelles » avec des exemples ; **l'or** comme famille de produits. Décision du chef de projet : à partir du chapitre 1994 seulement (avant : incompatible avec le gel de `test_reference_1984`, reporté au re-gel de la vague 2). Experts commandés : docs/53 boursier, docs/54 banquier, docs/55 game designer. Impact : ≈ +8,5 dev-j, ≈ +1 fenêtre de 5 h avant la 0.8.

8. **Accueil des produits (09/12 au soir)** : l'or tôt dans chaque partie ; aucun produit à date fixe ; chaque produit disponible au départ a sa pop-up, quelle que soit la date de départ. Décision du chef de projet (`lot_12.md` §0.6) : file d'accueil du monde (ordre pédagogique, un produit par mois, 12 mois au plus, au départ et à chaque passage de chapitre), or dès 1984, **re-gel conscient de `test_reference_1984` dans le lot 12** (branche `lot/12-accueil`, après le socle, journal `reference_1984.md`). Actions génériques avant 1994 : toujours en vague 2. Impact : ≈ +4,5 dev-j, total ≈ 44 dev-j, ≈ 6-7 fenêtres avant la 0.8.

## Suivi du lot 11 (2026-12-09)
- Lot 11 lancé : `lot/11-socle`, `lot/11-jeu`, `lot/11-interface` (worktrees `JeuClaude_lots\lot11-*`, depuis main b83bfb0). Experts livrés : docs/48 (game designer), docs/49 (banquier), docs/50 (boursier). Chapitres 1994 et 1999 : après la fusion du lot 11 (voir `feuille_de_route_v4.md`).
- **Consommation par lancement : à noter ici** (le chef de projet recale ses estimations dessus).
- À faire passer à la fusion du lot 11 ou au lot 12 (pas pendant les branches en cours) :
  - **Marché 1990-1993 à corriger** d'après docs/50 §6 (fins de mois recoupées sur deux sources, passées de C à B) : `periode_p1.json`, tableau docs/37 §3. Vitrine du Golfe : 1 965 → 1 690 → 1 472 (−25,1 %), 09/1991 = 1 880,6. Événement SME : déplacer de 1992-09 à 1992-08 (en fin de mois, septembre est en hausse de 3 %). Octobre-novembre 1990 : 1 645 et 1 605 ; juillet 1991 : 1 754,7. Effets sur les résultats de 1989 et 1984→1993, pas sur `test_reference_1984` (figé en 1988-12) ; à vérifier.
  - **Docs/48 à corriger par le game designer** : assurance-vie (taux déjà net de frais), prime « OAT + 3 points » trop généreuse en 1989-93 (prime réalisée des actions : +9 pts en 1984-93, +1,8 pt en 1994-2003 ; utiliser le taux du mois, inclure les dividendes).
  - **docs/49 (banquier)** : chômage partiel 1 % (3 % en récession) à −20 %, baisse de salaire 1,5 % (3 %), récessions [1993, 2002, 2003], courtage en ligne dès 1998-03 (présenté à partir de 1998-09), ETF Lyxor CAC 40 en 2001-01, `pea5` à 10 % de 1998 à 2004.
  - Questions au joueur : indemnité de licenciement (1 à 3 mois) ? gel de salaire lié aux 35 h ?

## Pour le lot 11
Défauts relevés à la dernière recette (`lot_10d_recette.md`, passage 2) :
- **En premier** : carnet de la banque en 1989-93, « présentée en <mois courant> », la date avance avec le temps (`panneau_banque.gd` l. 247, `e.m` par défaut).
- Icônes d'humeur 16×16 dessinées d'après Sylvie : visage féminin aussi pour Patrick.
- Écran de fin : « Les frais et le krach sont passés par là » avec 0 F de frais.
- Relecture d'un choix de projet : « +30 000 F » ressemble à un gain.
- Guillemets imbriqués dans « Mon foyer » après un projet réalisé ; étiquette d'écart sur les courbes de fin au PC.

À arbitrer ou corriger :
- Titre `bon_pere` impossible sur dix ans avec 3 ou 4 projets réalisés (`Titres.projets_realises` exige `== 2`).
- `Projets.option_choisie` lit les projets archivés : un choix de 1984 peut déclencher une condition de 1989.
- Bug `cadence.gd` (l. 171-175), textes 1984 à neutraliser, re-gel de `test_reference_1984`.
- Contrat 10c à mettre à jour (flèche « › », « Épargne possible » toujours visible).
- Variante de la carte K4 pour un foyer sans enfant (docs/46 §9).
- À confirmer : légende « avant la baisse : 2 000 F » (Golfe), « 10,2 % » contre −10,4 % ; valeurs CAC 1990-91 en C (relevé officiel à déposer dans `docs/sources/` si disponible).

Contenu prévu du lot 11 (vie complète : événements aléatoires, plafond de malchance, décès d'un parent) : `feuille_de_route_v3.md`.

## Divers
- Retours des testeurs externes de la 0.6.x : à classer dans `docs/10`.
- Décisions du joueur : `decisions_extension_annees.md` et `docs/10_retours_joueur.md`.

## Reporté au backlog par le lot 13 « vie » (2026-12-11)

- **Séparation 1 %/an** (repli de `lot_13.md` §9.2) : `signes_rue.separation` toujours faux ; manquent aussi `passage.texte_attente_seul`, l'instantané du patrimoine au mariage et le filtre de cartes par jetons `{proche}`.
- **`coup_dur_tempete`** : non implémenté (la « coïncidence » forcée de la voiture après le krach reste).