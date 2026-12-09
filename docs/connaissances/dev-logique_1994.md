# Base de connaissances de dev-logique, instance A (chapitre 1994-1998)

> Lire d'abord `CLAUDE.md`, `developpeur.md` et `dev-logique.md` (sans les modifier). Ici : seulement ce qui concerne le chapitre 1994. Créée le 2026-12-09 (lot 12, branche `lot/12-a`).

## Périmètre
`godot/data/chapitres/1994/**` et `godot/tests/test_chapitre_1994.gd`. Rien d'autre. Un besoin hors de ces fichiers = « demande au moteur » dans le compte rendu.

## Sources de contenu (ordre de priorité)
docs/55 (game designer, prime sur docs/51 pour ses points) > lot_12.md §5.2 et consignes du coordinateur > docs/51 §1-2 > docs/50 (marché) > docs/49 (banquier) ; docs/53 (boursier), docs/54 (banquier : textes actions et or).

## Phase 1 (faite le 2026-12-09)
- Réécrits : chapitre, intro, foyer (N00-N14, NT1-NT9, NT4 en 1995-11 -> 12), projets (P2C « toit » 130 000 F), rue (NP01-NP14, NK01-NK09, NP11 avec texte long), temoins (plan Jean-Mi inerte sauf BNP 1998-06 -> 09, SANS `titre`), titres, vitrine (4 étapes), krach, marche (60 ancrages d'indice + BNP trimestriels × 2 × 6,55957 + L'Oréal 2 700 et Saint-Gobain 800 en 12/1998), evenements_vie (sans `indemnite_mois`), banque (partielle).
- `banque.json` en attente de la phase 2 : NB1 reste « actions nommées » (le moteur n'a pas encore `actions`), pas de NB6 (or), `heritage` PROVISOIRE (le moteur plante sans lui avant D6 ; date 1996-04) à retirer, `plafond.d` = 2099-12 (bloc exigé par `Banquier.messages_du_mois`, aucun changement de plafond en 1994-1998). NB4 et le message France Télécom sont retirés (kiosque NK09).
- `test_chapitre_1994.gd` : drapeau `PHASE2 := false` : les vérifications qui dépendent du socle sont imprimées « ECART PHASE 2 » ; mettre `true` en phase 2.

## Pièges rencontrés
- Contrat C2 : toute date « AAAA-MM » d'un fichier de chapitre (hors marche) doit être dans [début, fin] (sauf 2099-12) ; les ancrages d'un segment ne peuvent pas précéder son début (pas de 12/1993).
- `{variation}` de la vitrine = valeur ABSOLUE en % (texte « recule de {variation} % »).
- Compter les mots avec les espaces : « : » et « ; » comptent pour un mot (un texte de 15 mots « ; » inclus échoue).
- Insécables (U+00A0) : après écriture, post-traiter par regex `(\d) (%|F|\d{3})` ; écrire en UTF-8 sans BOM.
- En GDScript, `var x := dict["k"] / dict["j"]` ne s'infère pas : typer `var x: float`. Comparer `[8.0, 14.0] == [8, 14]` est risqué : passer par `int()`.
- Jean-Mi : `Quartier.pas_mensuel` ne s'ouvre que depuis l'étape « attend » ; après la SCPI de 1989-1993 (étape « liquide ») le plan BNP de 1998 ne s'ouvre pas pour un Gérard venu de loin (vérifier en phase 2).
- SICAV monétaire : `periode_p1.json > taux_nets` s'arrête à 1993 (le moteur prolonge 7,8 %) : valeurs 1994-1998 à ajouter par le socle (docs/50 §5 : 5,1 / 5,9 / 3,2 / 2,8 / 2,8).
- Règle d'assurance-vie : le moteur applique 6 ans (contrats 1983-1989) ; après 1990, 8 ans (35 % avant 4 ans, 15 % de 4 à 8 ans) : texte `penalites.av` laissé à « 6 ans » pour rester cohérent avec le moteur.
