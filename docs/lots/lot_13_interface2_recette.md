# Recette lot 13 - interface 2 (écran de fin à 5 ou 6 titres, décès, héritage)

## Passage 1 - 2026-12-11 - branche `lot/13-interface2`, commit testé c0af163 (après fusion de `main` f37add9)

**Verdict : OK** (recette courte). 0 bloquante, 0 majeure, 3 mineures.

### Périmètre
`git diff main..HEAD` : 6 fichiers, tous attendus (`modale_releve_fin.gd`, `courbe.gd`, `modale_courrier.gd`, scénarios `interface.gd` et `banque.gd`, `capture_interface.ps1`). Aucun fichier temporaire, capture ou secret. Les connaissances de dev-interface ne sont pas dans le diff (commit ultérieur, sans conséquence). Dépôt principal : seul `PromptInitial.txt` non suivi (préexistant) ; `partie_en_cours.sav` du joueur absent avant et après.

### Tests
- `test_interface` x3 : 198 OK, 0 KO, 0 erreur de script (identique aux trois lancements).
- `test_ecran` : 108 OK. `test_rue` : 28 + 36 + 1 étape = 198 vérifications OK.
- Aucun `SCRIPT ERROR` ni `Parse Error` dans les captures. Seul bruit : « RID allocations leaked at exit » sur les captures PC (fenêtre 1920 de haut), sans lien avec le lot (fin de processus).

### Captures relues (PC 1920x1080 et 1920x1009, téléphones 1440x648 et 1280x720)
Fichiers : `godot/captures/testeur_<étape>_<format>.png` du worktree (non suivis).
- **fin_6_titres** (départ 1977, 2 rangées de 3 plaques) et **fin_5_titres** (2 rangées 3 + 2) : PC 1080 et 1009, panneau 1500x990 dans l'écran, rien ne défile (`defile=non manque_px=0`), QUITTER et REJOUER AUTREMENT visibles, patrimoine, bande Tata Livret (rouge), foyer, rue, records et courbe visibles, aucun texte coupé. Téléphones : une zone défile (voulu, `defile_tel=oui`), patrimoine et bande Tata en tête, boutons REJOUER AUTREMENT / QUITTER fixes en bas, 0 débordement.
- **Titres ≤ 4** : rendu inchangé. `fin`, `fin_rue`, `fin_1993_long` comparés pixel à pixel avec une copie de `main` (f37add9) au PC et au téléphone : 0 % à 0,02 % de pixels différents (animation). Tout le code nouveau de `modale_releve_fin.gd` est sous `dense` (>= 5 titres) ; seul `courbe.gd` agit sur tous les cas (espacement >= 50 px entre deux années) et n'a pas changé ces images.
- **deces** (départ 1977, graine 9) : picto de deuil (nœud noir sur timbre bleu), « UN DEUIL », note de M. Lefranc dans un encadré, bouton PAYER 1 807 F, courrier de JUILLET 1983. Rien ne déborde aux trois formats (`UI deces reel=oui picto=deuil note=oui mots_note=41`).
- **heritage** (Gérard 1984, graine 1) : bouton « TANTE LUCIENNE », 60 000 F reçus par assurance-vie, comparaison 32 500 F nets barrés, rien ne déborde au PC et au téléphone 1280x720.

### Réponses aux questions du chef de projet
1. **Novembre 1986 contre 12/1986** : c'est l'échéance, pas un défaut. `Banquier.heritage_ab` donne 11/1986 pour Gérard 1984 graine 1 (mesuré). La capture force la carte à son mois prévu (`aller_a_modale`) ; en partie réelle la file des présentations (écart minimal entre interruptions) la repousse à 12/1986, ce que ma recette précédente avait observé. Le même événement est donc daté 11/1986 par la capture et 12/1986 en jeu : aucun chiffre faux, mais la capture n'est pas représentative du mois affiché en jeu (mineure M3).
2. **« Frais payés : 0 € · Tata Livret : 0 € »** à la fin d'un départ 1977 : voulu et correct. La partie finit en 2008 (euro) et la correction du lot passe `0 F` en `Format.entier(0.0, a)` ; le joueur passif de la capture ne paie aucun frais. Vérifié à l'image.
3. **Graduations de la courbe en F, patrimoine en €** : défaut (mineure M1). `courbe.gd` l. 89 écrit les graduations avec `Format.montant(v, ab_premier)` (unité du premier mois de la courbe), alors que l'étiquette d'écart à droite de la même courbe (« -18 735 € ») et tout l'écran sont en euros : « 1 000 000 F » côté gauche et « -18 735 € » dans le même graphique. La courbe de 1984 à 2008 est dans le même cas. Préexistant (ligne hors diff), mais devenu très visible avec 5 et 6 titres. Piste : unité de la date de FIN de la partie, ou graduations en euros dès que la partie traverse 2002.
4. **Liste des projets du foyer absente à >= 5 titres** : acceptable. L'écran garde « Projets : 12 sur 12 réalisés » ; la liste détaillée (une ligne par projet, date, montant) reste dans « Mon foyer » (`modale_foyer.gd`). Perte d'information sans effet sur l'apprentissage, et le rendu à 4 titres ou moins garde la liste. Pas de défaut.
5. Chiffres de l'écran de fin : les barres de la rue défilent (compteur animé) et paraissent fausses à 1,8 s (61 411 € contre 64 019 €, ratio constant) ; recapturées à +4 s : Vous 64 019 € = patrimoine, Tata Livret 79 693 € = 64 019 + 15 673 (écart affiché), cohérent partout. Artefact de capture, pas un défaut (déjà dans mes notes).

### Anomalies
- **M1 (mineure, dev-interface, `courbe.gd` l. 89)** : graduations de la courbe en francs alors que l'écran de fin est en euros (voir 3).
- **M2 (mineure, dev-interface, scénarios)** : à l'image `deces`, le HUD derrière le courrier montre « JANV 1984 », compte courant 12 629 F alors que le courrier est de juillet 1983 et indique 69 336 F : le scénario fabrique le courrier sur une partie de 1984 (départ 1977 annoncé). Sans effet pour le joueur ; la capture ne prouve pas la cohérence HUD / courrier.
- **M3 (mineure, dev-interface, scénarios)** : `heritage` s'affiche en 11/1986 (échéance) alors que la partie réelle le montre en 12/1986 ; à signaler dans le plan de capture pour ne pas être comparé à une recette en partie réelle.
- Remarque cosmétique : à 5 titres, la 3e colonne de la 2e rangée reste vide (acceptable).

### Critères d'acceptation (lot_13_fin.md I1 à I3, CA-I2-1)
- [x] I1 : écran de fin tient aux 4 formats pour 5 et 6 titres, QUITTER, patrimoine et bande Tata visibles sans défiler au PC ; contrôle « panneau de fin dans l'écran » vert ; scénarios `fin_5_titres` et `fin_6_titres` présents.
- [x] I2 : picto `deuil` et note de transmission affichés sous le courrier du décès.
- [x] I3 : étapes `heritage` et `deces` (PC et téléphone) sans débordement.
- [x] CA-I2-1 : `test_interface` et `test_ecran` verts.
- Non vérifié : note de transmission conservée dans l'historique (relecture non lancée) ; vrai téléphone ; ressenti en mouvement ; série complète (non demandée).

### Conclusion
OK pour pousser `lot/13-interface2`. Les trois mineures sont à transmettre à dev-interface (M1 conseillé avant la prochaine version à passage 2002).
