# Lot 12 objectif : recette du testeur

## Passage 1 : 2026-12-10, branche `lot/12-objectif`, commit testé c13d897

Contenu : objectif-L (06015d9) + fusion de lot/12-interface (23e321a) + objectif-I (65e4457) + exception de cadence (c13d897). Recette faite sur copie isolée (`git archive`, dossier utilisateur Godot séparé). Aucune modification du code, des données ni des tests des développeurs.

### Verdict : **OK** (0 bloquante, 0 majeure, 5 mineures)

### 1. Tests automatiques
- `tests.ps1 -Niveau complet -Delai 700` : 1 767 vérifications, tout au vert ; import sans `SCRIPT ERROR` ni `Parse Error`.
- `test_reference_1984` : 35 OK, identique à main (bc59a16). Le jeu de référence 1984 n'a pas bougé.
- Mes tests (dans `godot/tests/recette/`) :
  - `test_recette_objectif12.gd` (headless, `--script`) : 31 OK / 0 KO. Repères de marché 1990-93, vitrine du Golfe, taux de l'or (inflation - 1) et des actions (une ligne), neutralité du curseur sur 3 parties complètes x 3 objectifs.
  - `test_recette_objectif_ui.tscn` (fenêtré, vrai flux) : 22 OK / 0 KO aux formats PC, 1440x648 et 1280x720.
  - Test intro existant (`-Filtre intro`) : 29 OK identique sur main et sur la branche (l'écran de choix ne casse pas les tests d'intro).

### 2. Exception de cadence (test_10a_bis, test_chapitre_1989, g56, SME 1992-08)
- Constat : la règle « projet suivi d'un marché » est assouplie pour la seule échéance P2A de juillet 1992 de la graine 56 de Gérard, devant le SME d'août 1992 ; le SME 1989 a été déplacé de 1992-08 vers le bon mois dans la vitrine et la notification passe en 1992-09. Les tests de cadence passent.
- Appréciation : justifiée (le marché de 1992 est un jalon historique qu'on ne veut pas décaler), mais écrite de façon assez générique : une autre graine ou un autre projet pourrait en profiter sans le dire. Voir anomalie M3. Non bloquant : mon balayage de parties complètes ne montre pas d'autre déclenchement.

### 3. Objectifs et curseur (contrat §4.3)
- 3 objectifs (« toit », « fructifier », « dormir ») présents ; zones rouge, orange, vert, grâce, écarté, rodage de 3 mois, hystérésis de 3, grâce de 6 mois conformes aux données.
- Neutralité prouvée : sur 3 parties complètes (1984 -> 1993) x 3 objectifs x (config / choisir), la trajectoire du patrimoine, les événements et l'écart à Tata Livret sont identiques à objectif nul. Le curseur ne lit que les versements et les soldes, jamais le marché ; aucun tirage aléatoire.
- Record et titres inchangés : mêmes titres, même rang, même écart (Gérard graine 7 : -1,77 % face à Tata Livret, titre « Le fidèle de Tata Livret » ; identique avec ou sans objectif).
- Taux : or = inflation - 1, actions sur une ligne : OK.

### 4. Marché 1990-93
Repères d'indice corrigés vérifiés par mon test (docs/50 §7.2) ; le Golfe (août 1990) et la gazette d'août 1992 (« Le franc sous pression, avant Maastricht », -4,0 % en août) s'affichent avec des chiffres cohérents entre écrans.

### 5. Écran de choix de l'objectif (3 formats, captures relues)
- S'ouvre juste après COMMENCER à chaque nouvelle partie et après REJOUER AUTREMENT (D1) ; jamais à la reprise d'une sauvegarde (B1, C1) ; temps figé, aucune sauvegarde écrite pendant le choix (A2, A3).
- Obligatoire : 3 cartes, aucune présélection, CHOISIR grisé ; Échap et clic extérieur sans effet (A4, A5) ; Entrée sans choix ne valide pas (A6) ; touches 1-3 et flèches, butée aux extrémités (A7) ; Entrée valide ; entrée d'historique « Votre objectif » (A9, A10) ; toucher une carte la sélectionne sans valider, CHOISIR valide au toucher (E1-E3).
- Talon visible sous la barre haute, panneau d'explication par la touche O (sans pause du temps, ignorée pendant une modale), Échap le ferme, le temps continue (A10b, A11-A13).
- Bloc d'objectif de l'écran de fin et ligne de la carte de passage : présents et cohérents (voir §7).
- Rendu : aucun débordement ni chevauchement notable à 1920x1080, 1440x648 et 1280x720 (cibles tactiles correctes). Voir M1 et M2.
- Comparaison de captures main / branche (banque, carnet, relevé, HUD, titre, fiche PEL, PC et tel1) : écart de pixels de 0 à 0,9 % (HUD tel1, dû au talon) ; aucune régression visuelle.

### 6. Interface, étape 1 (canal, ETF, actions, or, noms datés, prix du journal)
Vérifiée par les tests complets (1 767 au vert) et par les parties jouées ci-dessous : noms datés corrects, prix du journal cohérent avec la fiche.

### 7. Parties jouées (harnais `test_recette_finale`, rendu fenêtré)
| Partie | Départ | Objectif | Résultat | Observations |
|---|---|---|---|---|
| graine 7, reprise au passage | 1984 -> 1993 | fructifier | 12 OK / 0 KO | reprise de la carte de passage identique (date, patrimoine, historique 74 entrées), audit historique 146/146, bilan = moteur, écart Tata -1,77 %, 1 833 textes balayés sans jeton résiduel |
| graine 11, tel (1440x648) | 1989 -> 1993 (Christine) | toit | 7 OK / 0 KO | « Un toit à vous : ATTEINT », écart -7,84 %, 999 textes sans résidu |
| graine 31 | 1984 -> 1993 | dormir | 7 OK / 0 KO | bloc « Dormir tranquille : EN PARTIE », écart -14,2 %, 1 576 textes sans résidu |

- stderr relu : aucun `SCRIPT ERROR`, `Parse Error` ni erreur de jeu ; seulement les fuites de ressources à la fermeture, qui existent aussi sur main (comparées sur le test d'intro : 13 instances en fuite sur les deux, avec les mêmes `get_path` hors arbre).
- Même partie jouée sur main (graines 31 et 7) sans objectif : mêmes patrimoines, donc pas d'effet de bord de l'objectif.
- Les tests de recette existants ne sont pas bloqués par l'écran de choix (démarrage direct ou objectif configuré).

### Anomalies

| N° | Gravité | Description |
|---|---|---|
| M1 | mineure | Écran de fin : si l'objectif échoue (« MANQUÉ »), le texte « 0 mois sur 117 en bonne direction » est lu à côté de « Vos choix ne visaient pas mieux que le Livret A » ; les deux messages se répètent un peu. Pour fructifier, une partie passive donne donc toujours 0/117, ce qui est cohérent mais austère. |
| M2 | mineure | Au téléphone, le panneau d'objectif (1440x648) s'ouvre par-dessus l'info-bulle COURRIER si elle est encore visible au tout début de la partie : superposition passagère de deux bulles. |
| M3 | mineure | L'exception de cadence est trop générique (voir §2) : à resserrer sur la graine / l'échéance visée si d'autres cadences changent. |
| M4 | mineure | Passage 1988 -> 1989 : la ligne « Votre objectif : vous vous plantez » (zone rouge) est brutale pour un joueur qui vient de choisir ; ton à confirmer avec le client. |
| M5 | mineure | Les 2 jetons `{mise}` des données brutes de l'historique (texte de mention de projet) ne sont jamais affichés tels quels (aucun résidu à l'écran) : informatif, déjà connu de la recette socle. |

### Critères d'acceptation
- [x] Tests automatiques au vert, import propre, référence 1984 identique à main.
- [x] Exception de cadence justifiée et testée.
- [x] Contrat du curseur §4.3, 3 objectifs, neutralité, record / titres inchangés.
- [x] Taux de l'or et des actions, marché 1990-93.
- [x] Écran de choix : ouverture, obligation, clavier, toucher, talon, panneau O, bloc de fin, ligne de passage, jamais à la reprise.
- [x] Aucun débordement à 1920x1080, 1440x648 et 1280x720.
- [x] Deux parties jouées (plus une troisième) sans erreur.

### Non vérifié
- Vrai téléphone (toucher réel, défilement du panneau d'objectif) et ressenti en mouvement de l'animation de vol du picto vers le talon (vérifié seulement par captures et logique).
- Variante PC seulement `fin_objectif_serre` : inapplicable aux formats téléphone (code 1 attendu, pas une anomalie).
- Les Godot en cours (autres agents) n'ont pas pu être arrêtés ni utilisés ; aucun processus de ma part ne reste.
