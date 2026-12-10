# Base de connaissances de dev-logique, instance « objectif » (lot 12)

> 2e instance de dev-logique, branche `lot/12-objectif` (O1 à O3). Lire d'abord `dev-logique.md` et `developpeur.md` (non modifiés ici). Concise.
> Créée le 2026-12-09.

## Ce qui a été fait
- **O1** : `scripts/logique/objectifs.gd` (`class_name Objectifs`) + `data/objectifs.json` (taux, bornes, textes, hypothèses, messages : tout éditable). État sauvegardé dans `EtatPartie.objectif_etat` (champ de `CHAMPS_ETAT`, migration douce) ; l'objectif lui-même est `config_depart["objectif"]` ("" = rien, aucun effet, aucune entrée d'historique : `test_reference_1984` inchangé).
- **O2** : `"objectif": "toit"` sur P2C de 1984 et 1989 ; bloc « VOTRE OBJECTIF » des deux `intro.json`.
- **O3** : fins de mois 1990-1993 de docs/50 §7 dans `periode_p1.json > ancragesIndice`, `moisCrise` 1992-08, SME en 1992-08 (modale) + notification 1992-09 sans pause (`gravite: "hausse"` = bulle de gain), `moments` de `1989/chapitre.json`.
- Tests : `tests/test_objectifs.gd` (79 vérifications, ≈ 3 s, `--script`, sans autoload).

## Conception retenue (à connaître avant de toucher)
- **Le curseur ne lit que des soldes et des sommes versées** (`Portefeuille.cout`, `valeur_pel/av/emprunts`, `scpi.cout`, `pea.lignes.cout`), jamais un cours. Test de neutralité : multiplier `e.mk.prix[id]` par 0,4 pour toutes les séries ne change aucune position.
- `Objectifs.etat(e)` est pur (lecture) ; `Objectifs.recalculer(e, cause)` commite zone, hystérésis, grâce, mois comptés, notification. Appels : `fin_de_mois` (fin de `_entrer_mois_brut`), `apres_decision`, `apres_resolution` (carte, projet, courrier de vie).
- **Décision** = ordre accepté du joueur (`acheter`, `vendre` non forcée, livret, PEL, emprunt, AV, SCPI, versements automatiques) via `EtatPartie._decision`. `_silence_objectif` > 0 pendant `_entrer_mois` (versements automatiques) et `_liberer_liquidites` (ventes forcées) : ce ne sont pas des décisions.
- **Rodage** : les 3 premiers mois (m_choix .. +2), zone « rodage », aucun message, mois non comptés ; la zone commitée est brute (sans hystérésis) pendant le rodage.
- **Hystérésis** : sans elle, « tout au Livret A » (E = 0, position 33,0 pile au bord rouge/orange) restait bloqué en rouge après un seul creux. Avec elle, un joueur à E = 0 ne peut pas REMONTER en orange (il faut 36) : d'où la franchise de compte courant de **2 mois de salaire** (`franchise_cc_mois`), pour qu'une prime tombée avant que le joueur ait agi ne fasse pas basculer la zone. Écart à docs/48 §2.1 (qui comptait tout le compte à 0 %).
- Taux d'une ligne : `taux_ligne(e, id, part_risque)` ; courtage = le moins cher des canaux ouverts. L'or = INF + 0 − entrée/5, compté dans la part risquée ; `actions` : une seule ligne, 3,5 au lieu de 5 si > 50 % du versé risqué.
- Étape `toit` : cible = option `objectif == "toit"` du chapitre (`Objectifs.cible`) ; `fin_de_chapitre` (appelé par `_bilan_de_chapitre`, avant le changement de données) range l'étape et repart de m0 = mois courant.

## Écarts au contrat §4.3 (signalés au chef de projet)
- **`bilan["objectif"]` existait déjà** (ancien « battre l'inflation ») : renommé `bilan["inflation"]` (toujours présent) ; `bilan["objectif"]` = nouveau bloc, absent sans objectif. `test_records.gd` adapté.
- La carte de passage porte `objectif_ligne` ; pour `toit` : « L'apport du T3 : atteint » (court de l'option, capitalisé), sinon « Votre objectif : {zone} ».

## Pièges rencontrés
- `Produits.params()` peut se reconstruire entre deux appels : pour injecter un taux dans un test, modifier le catalogue (`Donnees.charger("produits")["av"]["parametres"]["av"]["taux"]`), pas le dictionnaire rendu par `params()`.
- Une nouvelle `class_name` n'est visible des scripts qu'après `--headless --import` (cache des classes globales) ; sans cela, `Identifier "Objectifs" not declared`.
- `acheter` est refusé tant qu'une carte ou un projet est ouvert (`ordres_bloques`) : dans un test, résoudre la modale avant l'ordre, sinon les deux parties comparées sont identiques pour de mauvaises raisons (vérifier que l'achat a bien eu lieu).
- L'outil Edit ne trouve pas les chaînes à tabulations multiples quand l'indentation est mal comptée (le préfixe `N<tab>` de Read n'est pas dans le fichier) ; passer par un remplacement PowerShell à occurrence unique (`COUNT=1`) pour les fichiers de données.
- Dans une chaîne PowerShell simple-quote, `''` = une apostrophe.
- Toute clé neuve d'un fichier de chapitre est refusée par `test_contrat_chapitres` : `objectif` y est déjà autorisée.
