# Base de connaissances de dev-logique, instance A' (chapitre 1977-1983)

> Lire d'abord `CLAUDE.md`, `docs/connaissances/developpeur.md` (socle), `dev-logique.md` et `dev-logique_1994.md` (méthode du chapitre 1994, mêmes pièges). Ici : seulement ce qui est propre au chapitre 1977. Concise. Créée le 2026-12-10 (lot 13, branche `lot/13-1977`, worktree `JeuClaude_lots\lot13-1977`).

## Périmètre et contrats
- Fichiers à moi : `godot/data/chapitres/1977/**`, `godot/tests/test_chapitre_1977.gd`. Rien d'autre (surtout pas `index.json`, `niveaux.txt`, `series.json`, fichiers de 1984).
- Contenu : docs/58 §2 (calendrier §2.12, repères §6), valeurs docs/56 §1 et docs/57 §1, §4, §5 ; **`lot_13.md` §9.4 prime sur docs/58** (LEP et CODEVI = messages, PEL « droit au prêt », salaire 0,55 → 1,00, 84 fins de mois dans mon `marche.json`, vitrine or 1980 + mai 1981, pas de Porsche).
- Phase 1 = clés existantes seulement ; phase 2 (après `git merge main` avec `lot/13-moteur`) : vitrine de l'or (M1 `serie: "or"`), plan de Jean-Mi sur l'or (M2 `plan.titre: "or"`, liquidation au creux de l'or en francs 1981-06 → 1982-12), rampe de salaire (M-S1), `titre.qui`, accroche M13, calibrage.

## Faits vérifiés (phase 1)
- `test_contrat_chapitres` avec une entrée `1977` dans l'index (ajoutée EN LOCAL pour l'essai, jamais commitée : l'index est au socle) : tout passe sauf `types/service_militaire` (type de vie inconnu du contrat : demande au moteur) ; les ancrages de produits en 1976-12 précèdent le segment (C3) : supprimés de mon `marche.json`.
- Ce que le moteur de `main` fait **sans** socle : rien de jouable en 1977 (période P1 commence en 1978). Le squelette du socle (non commité à l'écriture) : période `P0`, `segment.avant: true`, `periode: "P0"` dans `chapitre.json` : j'ai écrit `periode: "P0"`.
- `evenements_vie.json` : le moteur lit `vie["naissance"]["cout_mensuel_par_enfant"]` en dur (`part_epargne`) : garder un bloc `naissance` (freq 0, donc aucune naissance) même sans naissance au chapitre ; pas de bloc `mariage` (lu avec `.get`).
- Événements de revenu : un tirage par an et par type (u < freq), mois uniforme dans l'année, puis écarté hors `periode` : « 50 %/an sur 1977-04 → 1979-02 » donne ≈ 71 % des parties, et deux services militaires sont possibles (années 1977 et 1978) : à mesurer en phase 2.
- Monde 1977 déjà là : `series.json` (annuel dès 1977, Livret A dès 1976 : 6,5 / 7,5 en 04/1980 / 8,5 en 11/1981 / 7,5 en 08/1983 ; plafonds dès 1977-11), `regles.json > metaux` (taxe de l'or 4 % puis 6 % en 1981), `regles.json > accueil` (or en 3e). Manque au monde : `or_mensuel` avant 1993-12, taux du PEL avant 1984 (4,0 / 5,3 / 6,3 %), taux AV avant 1983, `impots` et `frais` avant 1978, récessions 1981 et 1983, `annuel` 1976, fiche de marché de l'or avant 1994.
- Les titres nommés (Elf, L'Oréal, Peugeot) naissent en 1977-12 dans `produits.json` et `actions` en 1994-01 : la file d'accueil ne présente donc des actions en 1977 qu'après le lot générique (ancrage `actions` 12/1976, `fin` 1976-12).
- Valeur de M (mois de salaire de Gérard, rampe 0,55 → 1,00 × `valeur_table(technicien, année)`) : 1 951 F (01/1977), 2 536 (07/1978), 3 015 (04/1979), 3 720 (07/1980), 4 225 (01/1981), 4 974 (01/1982), 5 957 (05/1983). Prix des cartes et projets = M × multiples de docs/58, arrondis à 100 F.

## Choix et écarts signalés
- E07 sans effet de salaire (le +1 % permanent changerait le salaire de 1984 : contre R5).
- PEL (EB4) sans variable de taux : `taux_pel` du monde commence en 1984 (le texte dirait 8,25 % en 1977).
- Livret A : messages datés 1980-04 (7,5 %) et 1981-11 (8,5 %) ; la baisse de 1983-08 passe par `baisses_livret` ; plafond relevé de 1983-04 par le bloc `plafond`.
- Phase 1 : Jean-Mi a un plan inerte (2099-12), les passages ★ sont ceux de l'or (vrais seulement après la phase 2).
- `titres.json` : paramètres de départ de 1984 (ecart_min 0,075, part_risquee 0,30, cartes 5/3, cc_moyen_min 0,60, marin_ligne_max 0,60) à calibrer.

## Journal
- 2026-12-10, phase 1 : 12 fichiers + test (32 vérifications, 0 KO, 3 écarts « phase 2 »). Rien de mesuré par partie jouée (moteur absent). Commit sur `lot/13-1977`.

## Phase 2 (moteur fusionné) : faits et valeurs retenues, 2026-12-11
- **Le segment « avant » ne couvre que 1977** (12 mois, `jusqua` = 1977-12, `avant: true`) : 1978-1983 vient de `periode_p1.json` au bit près (règle C3). Mon projet de corriger mai 1981 (275,6) et septembre 1981 (365) est donc abandonné : mai 1981 = -17,1 % (P1 : 410 -> 340), pas -32,8 %. Juin 1982 vaut +1,1 % : l'étape « franc dévalué » de la vitrine est retirée (la dévaluation reste au kiosque EK09). Ancrages de titres 1976-12 = ceux du socle (Elf 60, L'Oréal 75, Peugeot 340).
- Fusion `git merge main` : conflits add/add sur mes 11 fichiers (squelettes du socle) : `git checkout --ours` puis `git add`. Le `foyer.json` du socle (copie des cartes C00-C15 de 1984) est remplacé par mes E00-E15.
- **Bug moteur trouvé et corrigé en local** (commit à part, `etat_partie.gd` `_relire_vie_chapitre`) : un départ 1977 plantait en 1984 (« Invalid access 'licenciement' ») car le calendrier gardait les événements aléatoires d'un type absent des `types` du nouveau chapitre (1984 n'a que voiture, medical, prime). Correctif : `futur_alea` ne conserve que `naissance` et `mariage`. À reporter dans main.
- `Donnees.config_chapitre(id, graine, fin)` : sans `fin`, la partie va jusqu'à la dernière année des chapitres chargés (1988 ici) ; mon test passe `FIN` pour le mode « depart ».
- Plan de Jean-Mi : `plan.titre "or"`, ouverture 1980-01, `couverture_part 0.9`, levier 1.0, liquidation 1982-03 (creux de l'or en francs entre 1981-06 et 1982-12 : 308 contre 426 en 01/1980 ; EP11 mois 1982-03). `rearmer: true` est déjà dans 1984/temoins.json. J2 tenue : écart minimal 15,5 % derrière Tata sur 200 graines.
- Le profil de référence (`StrategieTest.profil_reference`) commence à investir en 1984-1986 : mon `_profil` ramène `bourse.depuis` entre 1978-06 et 1980-12, sinon golden_boy / marin n'apparaissent jamais.
- Cadence : 29-34 pauses = banquier 6 + marché 4 (or 1980-01, 1980-03, 1983-01, mai 1981) + vie 2,2 + projets 4 + gazette 1 + cartes ≈ 12,9 (13 créneaux + E00). Deux pauses de marché collées à un projet (mars 1978 avec P1) sont refusées par R-CADENCE : étape 1978-03 reste sans pause.
- Toit (CA-A'4) : séparation P1A / P1C limitée par la dispersion (service militaire -40 % ≈ -10 000 F) ; P1C inabordable laisse l'argent : prix retenus P1A 2 400, P1B 6 100, P1C 11 000 (échéance 1979-11), P2A 7 600, P2B 22 800, P2C 60 000 F ; mesure à 60 graines : 60 % avec P1A, 30 % avec P1C (limites exactes).
- Titres retenus (200 graines, P-REF) : `ecart_min 0.03, part_risquee 0.25, cartes_min 4, cartes_ecart 1, cc_moyen_min 0.24, produits_surs ["livret"], marin_ligne_max 1.0` : fourmi 15, escargots 13, neveu 24, golden_boy 4, ecureuil 21, apprenti 8, bon_pere 5, marin 3, cigale 10 %. `cc_moyen_min` est très sensible (0,30 -> 11 % de neveu, 0,20 -> 37 %).
- Piège : en PowerShell `$l` et `$L` sont la même variable (insensible à la casse) : une boucle `for` sur `$L` avec `$l = $L[$i]` a écrasé le tableau et vidé mon fichier de test (restauré depuis git). Valider tout script d'édition de fichier sur une copie.