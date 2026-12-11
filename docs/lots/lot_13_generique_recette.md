# Lot 13, générique : recette du testeur

## Passage 1 (2026-12-11) : branche `lot/13-generique`, commit testé 890bc87 (base main d721ecd)

**Verdict : OK** (aucun KO hors les 3 admis de `test_interface`, propriété dev-interface).

### 1. Tests automatiques
`tests.ps1 -Recette -Delai 700` : 73 étapes, **2 537 OK, 3 KO, 0 erreur de script**, 3 551 s. Les 3 KO sont exactement ceux admis, dans `test_interface` (carnet à 9 et à 13 produits : 8 cartes au lieu de 9 ; fiche d'une action : texte du dividende). Verts : `test_generique_13` (24), `test_moteur_13` (47), `test_traversee_13` (20), `test_reference_1984` (35), `test_projets` (44). Sauvegarde et records du joueur inchangés (absents).

### 2. Journal de re-gel et cours
- Journal `docs/lots/reference_1984.md` relu et confronté à la réalité (référence de main contre référence de la branche, 34 parties, lues dans `test_reference_1984.gd`) : patrimoine identique au centime pour 24 parties sur 34 (les 10 autres sont celles que le journal liste) ; seul titre changé : `tout_allume_g7_actif_alterner` apprenti vers bon_pere ; écarts > 500 EUR : `pref_g19` -586, `pref_g03` -733, `pref_g02` -629, `tout_peugeot_g7` -7 041 (= -5 285 du re-gel n° 1 et -1 756 du n° 1 bis, comme écrit) ; interruptions : -1 pour 32 parties, 0 pour 2 (R_scpi n'est plus une pause) ; historique +1 à +4 entrées. Le journal correspond à la réalité. `test_reference_1984` rejoué : 35 OK.
- Cours, ce que je mesure (md5 par série, copie isolée de main contre branche, P1 et P0, chapitres 1977/2004 fermés puis ouverts) : **les 11 séries existantes sont identiques au bit de 1978 à 2003** ; la série `actions` est identique de 1994 à 2003 (hors-série : prolongée en arrière jusqu'à 1977, donc différente de 1978 à 1993, voulu). Le md5 d'ensemble de 1978 à 2003 passe de `fc3cd934...` à `bee84d50de21f60dc1df7bdadf324533` (13 séries avec `banque_cachee` ouverte) uniquement à cause de `actions` ; 1994-2003 : aucune différence.

### 3. CA-L6 (`test_projets`)
Les assertions de `test_projets.gd` sont celles de main (seule la référence CA-L7 change : 171 614,05 F, 11 interruptions). Mesure : branche 6 parties sous 8 cartes dont 0 à 6 cartes ; main 7 dont 1 à 6 : l'état est égal ou meilleur que main.

### 4. Parties jouées et titre nommé
- Départs 1984, 1989, 1994, 1999 et 1977 (`recette_moteur13.gd`, graines 1 à 3) : toutes en 12/2008, 0 erreur de script, aucun jeton non résolu.
- Titre nommé (`recette_generique13.gd`) : Elf détenu (ancienne sauvegarde) : achat refusé (« retire »), 40 mois jouées, ligne toujours cotée, sauvegarde relue à l'identique, VENDRE possible après relecture (+366,43 EUR), rachat refusé ensuite. Conforme.

### 5. Périmètre
48 fichiers : données (`1984/banque|rue|temoins`, `1989`, `1994`, `periode_p1`, `produits`), logique (`banquier`, `etat_partie`, `marche`, `produits`, `versements`), tests, docs. Rien dans `outils/`, aucun secret.

### Mineures
- M1 : le développeur a modifié 5 fichiers de `godot/tests/recette/` (mon dossier) : levée du verrou des titres nommés et nouvelles références (171 614,05 F ; dividendes d'Elf juin 1987 120 F au lieu de 192 F). Modifications relues : aucune assertion affaiblie. Le libellé de `test_recette_rue` annonce toujours « 12 interruptions » alors que l'assertion vaut 11.
- M2 : le journal note lui-même que le plafond CA-R3 « actif alterner plus_cher » (70 %) est hors arbitrage.

### Non vérifié
Rendu et captures (non demandés), les 3 KO de `test_interface` (hors périmètre), comparaison carte par carte du re-gel n° 1 bis (le journal dit qu'elle n'a pas été refaite).