# Base de connaissances de dev-ville

> À lire au début de chaque mission (après `CLAUDE.md` et `developpeur.md`), à mettre à jour à la fin. Concise.
> Dernière mise à jour : 2026-11-12 (lot 04, 03-V2 : Sylvie, traces, carte, §2 decies).
> Téléphone de référence (PX2) : 1440 × 648 → N = 2, R = 0,600, Gérard 76 px ; les mesures 1600 × 720 de §2 sont historiques.

## 1. Atelier pixel (`godot/scripts/pixel/`, conservé après PX0)

| Fichier | Rôle |
|---|---|
| `palette.gd` (`PalettePixel`) | 40 couleurs × 3 variantes (docs/16 §2.3, valeurs vérifiées par le test). **Seul** fichier avec des couleurs en dur. Clé de comparaison = RGB 8 bits (`to_rgba32() >> 8`). `convertir` et `compter_hors_palette` travaillent sur `get_data()` (rapide). Ajouts : `cle`, `existe`, `couleur_alpha`. |
| `grille.gd` (`GrillePixel`) | Catalogue statique : grilles `data/pixel/<dossier>/*.txt` (format : `data/pixel/LISEZMOI.md`) + images de code. `analyser` est pur (pas de `push_error`) ; `charger_dossier` est idempotent (même fichier rechargé = pas de doublon). Cache image et texture par « nom\|variante ». Ajout : `taille(nom)`. |
| `matieres.gd` (`MatieresPixel`) | Générateurs déterministes (RNG à graine). Ciel en bandes (horizon = dernière rangée, transitions Bayer 4 × 4 sur 8 px, motif de période 4 en x : image de 64 px répétée), trottoir 8, chaussée 16. `generer_tout()` enregistre `matiere/ciel`, `matiere/trottoir`, `matiere/chaussee`. |
| `vue_pixel.gd` (`VuePixel`) | SubViewport `ceil(physique / N)` + TextureRect Nearest. Ajouts : `vue_change`, `recalculer`, `echelle`, `marges_art`, `origine_vue`. |
| `rue_px0.gd` (`RuePx0`, jetable) | Monde PX0. Classe interne `Couche` : liste d'opérations (image du catalogue, répétée en x ; rectangle de couleur de palette), dessin jour puis nuit à alpha `melange` **opération par opération** (ordre de superposition respecté pendant le fondu). Repères : SOL 312, trottoir 312-320, chaussée 320-336, maison x 24-120, zone utile (0,188)-(256,336). |
| `px0.gd` + `scenes/px0.tscn` (jetables) | Options `--px0-*`, crochet d'interface, contrôles, captures, montage. `controler_blocs(img, n)` statique (voie rapide : réduction + agrandissement au plus proche voisin comparés à l'original). |

## 2. Faits vérifiés

- **Échelle par axe obligatoire** : en 1366 × 768 (zone virtuelle 1920,9 × 1080), une seule échelle (hauteur) donnait 3 450 blocs irréguliers (~18 colonnes). `get_viewport().get_final_transform().get_scale()` par axe pour la taille du TextureRect et les conversions : 0 irrégulier.
- Mesures (étape A) : 1920 × 1080 → ×3, vue 640 × 360, caméra (-192, 0) ; 1280 × 720 → ×2 ; 1366 × 768 → ×2, vue 683 × 384, caméra (-214, -22) ; téléphone 1600 × 720 (facteur 1,7) → ×2, vue 800 × 360, marges 54,4 / 40,8 px d'art ; ×4 forcé → vue 480 × 270.
- Figurine 28 px d'art = 84 px virtuels à 1080, 49 px virtuels sur téléphone.
- Ne pas écrire `size` d'un Control ancré plein écran dans `_ready` (avertissement « non-equal opposite anchors »).
- La scène passée en argument (`--path godot res://scenes/px0.tscn`) est bien lancée, `--fullscreen` donne 1920 × 1080 sur l'écran principal. Dans un `.bat`, cmd **attend** la fin de l'exe GUI (code de sortie transmis).
- `Input.parse_input_event` permet d'éprouver les touches (J, S, F10) depuis un script, sans clavier.
- Écran de la machine : deux 1920 × 1080 ; `--px0-taille=1920x1080` (sans bordure en 0,0) donne bien 1920 × 1080.
- `capture_px0.ps1` : `Start-Process -RedirectStandardOutput/-Error` (pas de `2>&1` en PS 5.1) ; fichier `.ps1` en UTF-8 **avec BOM** (sinon accents illisibles en PS 5.1). `-Serie` complète ≈ 55 s.
- Images par seconde mesurées en capture : > 2 000 (pas de vsync) ; à revoir avec la rue complète.

## 2 bis. Étape B (rue complète)

- `facades.gd` (sans class_name, `preload`) : maison de Gérard (meulière à joints caramel, chaînes et linteaux de brique, tuiles mécaniques en trapèze, lucarne, cheminée à poteries, volets persiennes vert sombre, marquise, boîte aux lettres, plaque de numéro), haussmannien (pierre de taille, refends, balcons filants 2e et dernier étage, corniche, comble zinc, lucarnes, souches ; rez-de-chaussée porte cochère / boulangerie à auvent rayé / pharmacie à croix gain / tabac à rideaux bistrot), immeuble de brique, arbres d'automne (grappes ombrées haut gauche, contour brique sombre, 2 images), massif, grille basse + portillon, carotte de tabac, chaises, potelets, plaque de rue. Chaque générateur renvoie `{"image", "fenetres"}` : les fenêtres s'allument la nuit (op « nuit seulement », lumiere).
- `RuePx0.generer_decor()` (statique) enregistre ~43 images `decor/…` + `miroir/gerard_*` (retournées par `flip_x`, origine recalculée) ; 0,6 s au lancement. Fond : haussmanniens pâlis (`palir` : ardoise / gris pierre / zinc clair), jamais derrière la maison (toit sur le ciel).
- Classes internes : `Couche` (fixe), `Mobile` (animé, parts [nom, décalage] + rects de nuit), `Halos` (3 disques additifs). Tout ce qui bouge est posé à des positions entières.
- Grilles écrites en « suites » puis développées par un script PowerShell (bloc-notes de session, non versionné) : les `.txt` de `data/pixel/ville` sont la source de vérité.
- Ciel réglé : crème 64, ciel clair 76, ciel 150, bleu ardoise 40 (horizon y 320).
- `capture_px0.ps1` passe `--log-file` hors de `user://` : sinon `user://logs` tourne à chaque lancement (CA-V11 faux positif). Le cache de shaders ne bouge plus après le premier lancement.
- Piège GDScript : `const M := MatieresPixel` refusé (« not a constant expression ») → `preload(...)` ; une variable locale ne peut pas porter le nom d'un paramètre ; `MatieresPixel.call(...)` interdit (passer par `load(...)`).
- Ne jamais tuer de processus Godot (dev-interface tourne en parallèle) : le garde-fou de `px0.gd` est posé en tout premier dans `_ready`.

## 2 ter. PX0 bis (rue de briques, docs/16 §8) — remplace la rue meulière de §2 bis

- Palette 59 couleurs : 19 ajoutées **en fin** de `_NOMS`/`_HEX_*` (les 40 premières intouchables, CA-B2).
- Repères : SOL 296, trottoir 296-308 + bordure 308-310, chaussée 310-332, maison x 0-152 (haut 124), ZONE (-130,124,462,212) → vue 640 : x -219..421. Pieds 304.
- `facades.gd` : `batiment(cfg)` générique (l, etages, brique vive/classique/sombre/claire, toit ardoise/tuiles/plat/pignon à redents, rdc porte/boutique/garage/aveugle, enseigne, pub) ; `fenetre()` 4 carreaux (croisée visible la nuit) ; `arbre_ete()` = petites grappes triées par y dans un gabarit + éclairage local et global (`ombre` < 0 = plus sombre). `vehicules.gd` (nouveau) : caisse par polygone (`Geometry2D.is_point_in_polygon`), roues 12 px à part.
- `matieres.gd` : `texte()` capitales 3 × 5 (enseignes), `lointain()` (plan 0,4), `cumulus()`, `skyline()`.
- Arbre de premier plan : posé chaque image sur `get_viewport().get_camera_2d()` + taille du SubViewport (bord droit), même figé.
- Grilles 24 × 42 / 18 × 21 / objets : générateurs PowerShell en suites dans le bloc-notes (non versionnés) ; le `.txt` fait foi. Scripts `.ps1` à écrire en UTF-8 **avec BOM** (sinon accents cassés en PS 5.1) ; tableau de lignes : `New-Object 'char[][]'` (sinon aplati).
- Pièges : `var cx := tableau[i] * f` → type non inférable (typer `: float`) ; `Set-Content -Encoding UTF8` met un BOM dans les `.gd` (écrire via .NET sans BOM) ; `JEUCLAUDE_GODOT` ne persiste pas entre deux commandes ; `tests.ps1` de cette branche cherche Godot dans le worktree : lancer les 3 tests à la main.
- Mesures : 2 467 im/s à 1080 ; figurine 72 × 126 à 1080, 96 × 168 à ×4.

## 2 quater. PX0 ter (cadrage serré, « approche-toi encore plus » de rue_pixel_v2)

- Palette 67 : +8 en fin (brique_brune, ombre_froide, goudron_sombre, feuille_profonde, mousse, nuage_soleil, bleu_gris, vitre_reflet) ; à reporter dans docs/16 par le chef de projet.
- Repères : SOL 268, trottoir 14 + bordure 3, chaussée 60 (visible jusqu'à 336), maison 0-152 (haut 96), ZONE (-130,96,494,240), pieds 276. Voitures ×1,3 (≈ 94 × 39, roues 16), face avant de trois-quarts.
- Nuages : 5 tons tramés (`_ton_trame`). Briques : ton tiré par brique (5 tons), joints sombres ; `usure()` (salissures tramées, mousse, fissures) ; coulures sous les appuis ; vitres `_vitre()` à reflets.
- Arbre de premier plan = une seule image (tronc + branche de Bézier + masses `arbre_ete`), origine au tronc. Arbres `devant` posés entre la couche Batiments et la Maison. Feuilles qui volettent : 3 mobiles, placés aussi par `preparer_capture`.
- Pièges : `R` est un alias PowerShell (Invoke-History) : ne pas nommer une fonction ainsi ; `WriteAllLines` écrit en CRLF (les remplacements en LF échouent ensuite) ; un paramètre `[string]$Godot` masque le `$godot` de trouver_godot.ps1 (l'inclure dans un bloc `& { . … ; $godot }`) ; une boucle `for k` dans une fonction qui a déjà `var k` = erreur de parse.
- tests.ps1 + trouver_godot.ps1 recopiés à l'identique de main (fusion sans conflit) ; capture_px0.ps1 les utilise.

## 2 quinquies. PX0 quater (grille fine, relief « mini 3D »)

- `VuePixel.HAUTEUR_ART` = 540 : N = floor(h / 540) → 1080p ×2 (vue 960 × 540), 2160p ×4 ; **720p et téléphone 1600 × 720 : N = 1** (vue 1280 × 720 ou 1600 × 720 : plus de monde visible, personnages 2/3 de leur taille 1080p). L'interface ne lit que `monde_vers_ecran`, `marges_art` et les constantes SOL/TROTTOIR/BAS_CHAUSSEE (vérifié sur lot/px0-interface) : pas d'impact sur sa grille.
- Tout ×1,5 : SOL 402, trottoir 26, chaussée 90, maison 228 × 258, étage 75, rdc 90, fenêtre 36 × 48, porte 33 × 66, ZONE (-195,144,741,360) (bas = 504 = haut de la frise à 1080p). Motifs (brique 6 × 3, tuiles, dalles) gardés à leur taille → plus fins à l'écran.
- Personnages et mobilier **générés en code** (`personnages.gd` : Gérard 36 × 63, Sylvie 27 × 32 ; `facades.lampadaire/bouche_incendie/boite_poste/plaque`) ; grilles gerard/sylvie/objets.txt supprimées, lefranc.txt gardé. Contour « teinté » (`contour_teinte`).
- Relief : `ombre_portee()` tramée sous toute saillie ; `_retour()` pan latéral en fuite (cfg "retour" : bâtiments qui avancent, dessinés après les autres) ; toits avec bord, gouttière, sous-face ; cheminée à joue ; embrasures ; marquise ; marches ; auvent avec sous-face, joues et ombre au sol (renvoyé par `batiment()["auvent"]`).

## 2 sexies. PX1 (rue du jeu, branche lot/px1-ville)

- **Fichiers** : `scripts/ville/ville.gd` (API, caméra, défilement, CanvasLayer -5 + VuePixel `mode_reduction`), `rue.gd` (monde : couches, mobiles, météo, saisons, tâches de fond), `batiment.gd` + `maison/banque/media.gd`, `passant.gd`, `voiture.gd`, `accessoire.gd` (sprites des séquences), `sequences.gd` ; atelier : `pixel/edifices.gd` (banque 270 × 285, Gazette 225 × 318, objets des séquences), `pixel/voisins.gd` (figurines paramétrées, enfants, poussettes, vélo, panneau). `dessin.gd` (class_name Dessin) **gardé** : l'UI s'en sert.
- **Rendu D4** : `VuePixel.facteur_et_reduction(Vector2i)` (N = max(2, ceil(h/540)), R = h/(540 N)) ; SubViewport = vue × N, caméra zoom N, TextureRect réduit (linéaire si R < 1). `art_par_virtuel()`, `px_physiques_par_art()`, `teinter()` (gel). Vitrine PX0 inchangée (mode par défaut).
- **Repères** : rue GAUCHE -1560 → DROITE 1860 ; Gazette x -795 (centre -683), maison 0-228 (114), banque 678-948 (813) ; bornes caméra = décor ± 200 − demi-vue. Vertical : bas du libre = clamp(haut cible − 4 + h_libre, SOL + 4, 504).
- **Variantes** : `rue.variantes()` = [[variante, alpha]] (jour, puis orage ×krach, puis nuit ×mélange), quantifiées au 1/32 ; tout dessin passe par `rue.image/rect/emissif/lumiere_nuit`.
- **Pièges** : `Callable.bind(a).bind(b)` appelle f(b, a) → **un seul `bindv`** pour les tâches WorkerThreadPool ; une erreur dans une tâche de fond est **muette** (vérifier le résultat dans un test). Arbres (0,4 s chacun) et recoloration de saison en tâche de fond, sinon génération 9 s. `--script` : le script de test ne peut pas nommer un autoload (Partie), mais les scripts chargés ensuite le peuvent. Commit : `git commit -F fichier` (un here-string passé à `-F -` n'est pas lu).
- Recette PX1 passage 1 (KO) corrigée : arbre de premier plan retiré en mode titre (il cachait l'enseigne JEUCLAUDE ; contrôlé dans test_rue) ; `point_etiquette` bornée au-dessus du bas du libre (l'étiquette pend ≈ 40 px d'art sous le point) ; toutes les saisons + neige préparées dès que les arbres sont prêts ; fonds, skyline, cumulus en tâche de fond (génération ≈ 1,1-1,3 s) ; glyphe N ≠ M ; voiture de Gérard et potelet à gauche de la maison (capot loin de Gérard). Toujours regarder **toutes** les captures de format (720, téléphone) du titre : l'arbre de premier plan suit le bord droit de la vue.
- Captures : `outils/capture_ville.ps1` (1080 en `--fullscreen`, téléphone : la famille passe la fenêtre à 1600 × 720), options `--controle`, `--rue-sans-hud`, `--rue-facteur`, `--rue-passer`. Les scénarios attendent `rue.images_pretes()`.

## 2 septies. PX1-bis (sortie, A11, A3)

- **Tâches de fond** : lancées en tête de `generer()` (arbres + leurs 4 saisons dans la même tâche, premier plan, skyline, fonds avec leur neige, neige des façades **quelle que soit la saison**), puis variantes nuit / orage de tout par lots de 6 (`_tache_variantes`) ; chaque récolte relance les variantes des nouvelles images. `GrillePixel.poser_variantes` (contrôle d'identité de l'image source), `variante_prete`, `texture_prete`.
- **Préchauffage** : file [nom, variante] de **toutes** les images (jour, nuit, orage), budget 4 ms par image, attend la variante si une tâche tourne encore. `images_pretes()` = tâches **et** préchauffage finis (≈ 3 à 4 s après le lancement, headless). Mesuré : krach 8 ms, première nuit 6 ms (contre 300 à 660 ms) ; test_rue imprime `RUE image_max_ms`, le scénario `RUE image_max etape=…`.
- **Sortie** : `_exit_tree` → `attendre_taches()` (attend et récolte ; les lots de variantes s'arrêtent tôt via `_arret`). Cause probable du blocage : fils de GDScript encore actifs pendant la fermeture du moteur (carnet_pel saute en décembre → neige et saisons lancées juste avant la sortie). Une sortie dans les ~3 s du lancement attend la fin des arbres.
- **Pièges** : `wait_for_task_completion` invalide l'identifiant (`is_task_completed` ensuite = « Invalid Task ID ») ; `add_task(…, true)` (haute priorité, 16 fils de GDScript) ralentit le fil principal ×5 (génération 7 s) : rester en basse priorité. `recolorer` : octets précalculés (plus d'appel de palette par pixel).
- Arbres : plus de repli sur l'été (`_maj_arbres`) ; un arbre pas encore prêt n'est pas dessiné.

## 2 octies. Lot 02-V (pièces du mois, D7, M1, retrait de PX0)

- **Vitrine PX0 retirée** (px0.gd, rue_px0.gd, px0.tscn, capture_px0.ps1, Voir_PX0.bat) ; `VuePixel.controler_blocs` (statique). §1 (rue_px0, px0) et §2 ter-quinquies = historique. Reste : ligne de `ecran.gd` (dev-interface) et `$px0` de `capture_interface.ps1` (dev-interface).
- **Pièces** : `PiecesMois.plan(flux, vitesse, en_saut, ab)` pur (ab = mois **écoulé** = `ab_courant() - 1` : le flux de fin de mois est celui du mois passé ; `verse_en_decembre` est déjà faux en décembre côté logique). Seuils et nombre comptés en **francs** (`Format.en_devise(eur, "F")`, tolérance 1e-6 : 10 F en euros ×6,55957 ≠ 10 exactement). 1 + round(log10(F/10)) : 312 F → 2, 1 152 F → 3.
- `Sequences.pieces_du_mois(res)` : raisons pas_de_flux, saut_test, titre, saut, pause, vitesse3, sous_seuil, sequence (modale ou fin dans res, ou vedette en cours), hors_champ. Lieux : **porte visible** (`ville.porte_ecran`, partie visible ≥ 8 px d'art de la porte dans le libre) plutôt que bâtiment entier : à 1080p panneau ouvert, le libre fait 698 px d'art et les deux portes sont à 700 px l'une de l'autre (bords intérieurs : 658) → seul moyen d'avoir « maison et banque visibles ». Sinon bord intérieur de la flèche (`hud.etiquettes[id]`, méta `fleche`), sinon bord d'écran.
- `Juice.pieces_suivies` : Callables relus à chaque image, position arrondie à 3 px virtuels, `pieces_creees` (compteur), `derniere_arrivee`. `Juice.pieces` et `duree` tiennent compte de `Partie.saut_actif`.
- **D7** (`ville.gd`) : `RETOUR_AUTO_S` 10, `RETOUR_DUREE_S` 0,8 ; `_calme` n'avance que si `_temps_tourne()` (vitesse > 0, hors saut, non bloquée, sans modale) et `interactif` ; remis à 0 par tout appui, molette, flèche, `aller_vers` (flèche de bord). `a_la_maison()`, `centrer_sur(x, d)` (= défilement du joueur).
- **M1** (`rue.gd`) : arbre de premier plan en fondu 0,3 s par pas de 1/8 dès que son image existe (mesuré : prêt 1,4 s après un « Jouer » immédiat, plus grand saut d'alpha 0,125).
- Captures : les étapes à flux fabriqué figent le temps par `Partie.bloquee = true` (vitesse ×1, rue animée, aucun vrai mois). Image `<nom>_vol.png` enregistrée par la famille pendant le vol. `capture.gd` prend l'image juste après le retour de `jouer()` (frames=10 ≈ instantané sans vsync) : régler le moment par le dernier `delai` de l'étape. Le flottant vit 0,9 s.
- Avance rapide des captures par `StrategieTest` (plus `sc.strategie_active/aller_a/aller_a_modale`, que 02-I retire).
- Piège : `git rm` met les suppressions dans l'index ; un `commit` suivant de quelques fichiers les emporte aussi.
- Vu en capture, côté HUD (dev-interface) : au téléphone, flèches « ‹ LA GAZETTE » et « ‹ MA MAISON » qui se chevauchent quand la maison est à moitié visible.

## 2 nonies. Lot 03-V (reprises de 02-V, E6)

- **E6 (cause trouvée)** : `grille.gd` retirait le BOM avec un littéral invisible `"<U+FEFF>"`. Exporté en jetons binaires (`script_export_mode=2`), ce littéral devient `""` → `begins_with("")` toujours vrai → le « # » de la 1re ligne mangé → « ligne inattendue ». Correction : `char(0xFEFF)`. **Jamais de caractère invisible dans une chaîne littérale.** test_pixel le contrôle.
- **Vérifier le jeu exporté** : l'exe du worktree (`$env:JEUCLAUDE_GODOT` puis `cmd /c Exporter_Windows.bat x`) se lance (`--log-file`, `--capture` absolu) ; l'exe 0.4 du dépôt principal, lui, a été bloqué par la stratégie de contrôle d'applications (Start-Process refusé). Plus rapide et jamais bloqué : `--headless --path godot --export-pack Windows x.pck` puis `Godot_console --main-pack x.pck --resolution 1280x720 --log-file … -- --capture=<absolu> --etape=titre` (même chargement : scripts en jetons, filtres d'export).
- **m1** : `rue.enseignes()` (rectangles du monde des 5 enseignes de boutique + BANQUE) ; `Sequences.arc_pieces(d, a)` essaie `ARCS_PIECES` (120, 180… 480, 60, 0) et garde le premier dont 33 points de la courbe évitent les enseignes agrandies de `PIECE_COTE` (24) et restent sous le haut du libre. Mesuré : 240 à 1080 (maison ↔ banque), 180 au téléphone, 120 vers une flèche.
- **D7 cartouche** : `Juice.flottant` = PanelContainer + StyleBoxFlat (fond `Style.ENCRE`, contour 3 px de la couleur du texte). **Les content_margin d'un StyleBoxFlat se comptent depuis le bord extérieur** (contour compris) : 3 = texte collé au contour ; mis 6 / 9. `Juice.taille_flottant` mesure un vrai cartouche **dans l'arbre** (hors de l'arbre, la taille minimale du Label est fausse). `Sequences._flottants_pile` empile et borne la pile entière (+ 60 px de montée) dans `rect_libre().grow(-6)`.
- **D8** : `Juice.pieces_suivies(…, arc)` : départ lu au lancement de chaque pièce (dictionnaire `vol` lié aux rappels), arrivée relue ; `Juice.point_arc` statique.
- **Suivi du vol (scénario)** : relevé sur `RenderingServer.frame_pre_draw` (après les Tween) ; pas ramené à 1/60 s du **temps du jeu** (Σ `get_process_delta_time`). Une image enregistrée en plein vol (`get_image` + `save_png`) fausse quand même le pas quand la caméra glisse (saut de 95 px d'art de la caméra) : pas d'image pendant le vol dans `pieces_bascule`. Glissement de la caméra à vitesse régulière (Tween de `centrer_sur(x, 0)`) : un glissement CUBIC rapide donne pas_max ≈ 2,4 × pas_moyen sans aucun saut.
- **D9** : `test_rue` vérifie la durée de génération à la fin ; relance = vraie régénération (oublier `rue/maison`, `matiere/ciel`, `matiere/skyline` dans `GrillePixel._images`, seconde ville, puis la libérer) ; `-- --rue-relance` la force. Mesuré : 1 366 puis 1 274 ms.
- `ville.cx_pour` public, `ville.point_sylvie()` (`maison.fenetre_sylvie()`), `ciel_mat` et `shaders/ciel.gdshader` retirés ensemble.
- Captures : `camera_retour` → `_glissement.png` / `_retour.png` ; `pieces_or|fleche|dividende` → `_arrivee.png` ; `pieces_bascule` ; `pieces_dividende_jeu` (« RUE pieces dividende=absent » tant que 03-L n'est pas fusionné). `capture_ville.ps1` échoue aussi sur `pieces enseigne≠0`, `hors_libre≠0`, `regulier=non`.
- Pièges : `Object.get("CONST")` ne lit pas une constante (`get_script().get_script_constant_map()`) ; `--script` : ne pas nommer `Sequences` (sa compilation tire les autoloads) → `load(...).new()` ; `git add` avec un chemin inexistant annule **tout** l'ajout (le commit part sans les fichiers).
- Vu, non corrigé (hors périmètre ou à arbitrer) : au téléphone, en hors champ, le cartouche près de COMPTE recouvre encore une partie du panneau INDICE de la Gazette pendant 0,9 s (lisible, passager).

## 2 decies. Lot 04, partie 03-V2 (Sylvie, traces, sortie de la carte, reports)

- **Sylvie** (`personnages.sylvie(h, coucou)`, buste 27 × 32, fenêtre de Sylvie à gauche de la maison : x 21-60, y 99-147, appui y 147) : contente = yeux en ^, coudes écartés, coucou (`ville/sylvie_contente_coucou_1/2`), géraniums (`ville/geraniums`, appui gauche) ; fâchée = V doux d'1 px, paupière y 11, pupilles à gauche (= extérieur), bras croisés y 24-27, épaules − 1, rideau tiré 8 px (`ville/rideau_tire`, il s'arrête avant le visage). `maison.changer_humeur(h)` : clignement 0,15 s avec l'ancienne image puis la nouvelle ; `ville.regler_humeur_sylvie` passe dessus. `maison.image_sylvie()` pour les contrôles.
- **Foyer** : `ville.suivre_foyer(e)` (connecté à `Partie.partie_commencee`, `mois_passe`, `modale_fermee` par `get_node_or_null("/root/Partie")`), `traces_foyer(e)` → `scripts/ville/traces_foyer.gd` (sans class_name : `calculer(actives, jouees, ab, jumeaux, escargots)` pure, `de_partie(e)`), `traces_dessinees()`. Façade (maison.gd, couche Bâtiments) : télé = lueur bleue couleurs **de jour** (variante NUIT trop sombre), antenne contre la cheminée, diplôme appui droit, escargot sur le mur de l'étage (en bas, Gérard le cachait). Trottoir : **la couche Sol est dessinée après les bâtiments** → poussette, tricycle, niche, chien sont des accessoires dans `trafic` (y 409, derrière les passants à 414).
- **Carte** (`Sequences._sequence_carte`) : viser maison 0,35 s + porte 3 × 0,08 s (sortie mesurée 0,62 s) → `modales.carte` (has_method) sinon `courrier` ; boucle tant que `resoudre_modale` rend `{}` ; `conclure_carte` ; porte refermée.
- **Cartouches** : `PiecesMois` D13 (total = revenus − titres nommés ; texte vide possible, filtré par `_flottants_pile`) ; `_flottants_pile` évite `ville.panneau_indice_ecran()` et les piles vivantes (`_piles` : rectangle balayé + fin) : plus haut d'abord (le bas porte les étiquettes), puis de côté, puis plus bas. Contrôle image par image des `PanelContainer` de `Juice.calque_effets` (`RUE flottant indice= chevauchements=`).
- Captures : `-Telephone169` (`--telephone=169`). Une partie cartes allumées en capture : `sc.jeu.nouvelle_partie(cfg avec "cartes": true)`, `resolution_auto()`, `demarrer_direct(0)` ; `StrategieTest.politique_cartes`.
- Graine 7, 12/1988 : dépenser = télé, antenne, tricycle, chien, escargot ; épargner et alterner = tricycle, chien (C02 et C07 jamais tirées avec cette graine : non vues en partie réelle, seulement dans les tests).

## 2 undecies. Lot 09-V (thèmes de décor)

- `ThemeDecor.table(id)` (`scripts/ville/theme_decor.gd`) lit `data/themes/<id>.json` (clés `_…` = notes ignorées) ; absent = `{}` + `push_warning`. « 1980 » = table vide : `appliquer_theme({})` ne régénère rien, donc identité au pixel par construction.
- `ville.regler_theme(id)` / `theme_actuel()` ; différé tant que `rue.effets` a des enfants (séquence animée), réessayé à chaque `_process`. Pas besoin de toucher `sequences.gd`.
- `rue.appliquer_theme(table)` : clé lue `batiments` (par x gauche de `BATIMENTS`, champs de `Facades.batiment`, null = retire) ; régénère `rue/batiment_i` + `neige/…`, relance variantes et préchauffage, refait la couche « Batiments » (`_remplir_batiments`, extrait de `_construire`). Limite : ombres d'auvent du Sol non refaites.
- Test : `test_rue._tester_themes` (empreinte md5 des images et des ops de couches ; compare en headless, sans rendu). Captures `-Theme <id>` / `--theme=<id>` : `rue_libre` est déterministe, `rue` varie parfois d'une exécution à l'autre (téléphone aussi) : comparer deux captures sans option avant de conclure.
- Worktree neuf : lancer `--headless --import` avant le premier test (sinon « GrillePixel not declared », cache de classes absent).
## 2 duodecies. Lot 10b-ville (foyer paramétrable, variantes datées 1989-1993, télé, routage)

- **Foyer** : `foyer_visuel.gd` (pur, sans class_name) traduit `foyer_visuel()` en `{joueur, proche, enfants}` ; `ville.regler_foyer_visuel(d)` (idempotent par `str(plan)`), `foyer_decrit()`, `regler_date(ab)`. Joueur : homme < 33 ans = `gerard` (inchangé), 33-35 `gerard_gris` (tempes), 36+ `gerard_age` ; femme < 36 `joueuse_a`, sinon `joueuse_b` (PERSOS de `voisins.gd`). Proche à la fenêtre : `"sylvie"` (image d'origine, toute proche femme), `"h0".."h2"` (buste masculin `personnages.sylvie(h, c, true, k)`, k = hash du prénom % 3, pas de prénom en dur), `""` (fenêtre vide). Enfants : bébé = poussette, 2-6 = tricycle(s), 7-12 = enfant à cartable, 13+ = ado (`voisins.enfant(..., grand, cartable)`) ; **dessinés seulement à partir de 01/1989** (avant : les traces des cartes, identiques à main ; la trace tricycle des cartes s'arrête à 12/1988).
- `ville._ab` est posé par `suivre_foyer` (signaux de `Partie`) : un test qui a lancé une partie le laisse en 1984 → appeler `regler_date(-1)` (date inconnue = foyer étendu) avant de tester les enfants.
- **Variantes datées** : `data/themes/1980.json > variantes_datees` [{debut, fin ("" = ouverte), effet}] lu par `variantes_datees.gd` (jetons) → `rue.appliquer_variantes` (BONNE ANNEE AAAA dans `media.annonce`, colonne Morris tricolore 06-07/1989, citadine 1990, panneaux OUI/NON 09/1992, citadine ronde 1993). Voitures et objets enregistrés **à la demande** (`rue._enregistrer_voiture` statique) : rien de plus au lancement. Pas de cabine à carte (aucune cabine dans le décor) ; « 4L de 2 à 1 » non fait (le trafic est un jeu fixe de 4 voitures).
- **Télé** : `maison.montrer_tele("golfe", s)` dessine un ciel de désert et deux chars en silhouette dans la fenêtre du salon (couleurs de jour, **aucune couleur à alpha** : `couleur_alpha` compte comme hors palette dans le contrôle).
- **Routage** : `Sequences.route(c)` statique (testable) ; « passage » = comme une carte (`Modales.passage` si elle existe, sinon courrier) ; `petite_news` : `vitrine_etape == 1` → `montrer_tele("golfe")`.
- Pièges : une clause de `match` dans le scénario avec le mauvais nombre de tabulations n'est pas remplacée **sans erreur** (la capture montre alors le titre) ; `R` (alias PowerShell) encore piégé une fois ; `Cannot infer the type` sur `var ok := Array(x) == y`.

## 2 terdecies. Lot 12-décor (thème « 1990 », Mme Morel, sobre)

- **Thème** : `data/themes/1990.json` (index.json : seule ligne `themes` touchée ; 1994-01 -> 1990, valable 1994 et 1999). Bâtiments par x (caissons, VIDEO CLUB, panneau 4x3 sur le pignon x 546, loto), banque (porte vitrée, caisson), `distributeur: gris`, `combine: sans_fil`, `voitures` (4L -> berline_1995), `variantes_datees` (docs/52 §6.3 : pub_*, euro_arrivee, file_distributeur, cybercafe, telephonie, smart, coupe_du_monde, ligne_3615/ligne_fr, parabole...). Dessins dans `scripts/pixel/decor_1990.gd` (sans class_name, **0 couleur ajoutée**), appelé par `facades.gd` (cfg `caisson`, `lettres`, `loto`, `panneau`, `vitrine`) et `edifices.banque(graine, theme)`.
- **Retour exact à 1980** : `rue._sig_bat` / `_sig_banque` (statiques) ; on ne reconstruit que ce qui change, regénération déterministe (graines fixes), remis à zéro dans `generer()`. Config finale d'un bâtiment = `BATIMENTS` + table du thème + `_date_bat` (variantes datées telephonie/cybercafe). Affiches 90x60 posées en accessoires (`rue.ajouter([images], pos, 0, true)`), car elles changent avec les années ; cadre vide dans la façade (`Facades.affiche_dans_image`).
- **Mme Morel** : `data/pixel/ville/morel.txt` (`ville/morel_affable|grave|yeux_fermes`, 48x48, même gabarit que Lefranc) + `voisins.PERSOS["morel"]` (figurine) ; `banque.banquier` ("lefranc"/"morel", inconnu = repli lefranc) lu via `Banquier.identite(a)["portrait"]` dans `ville._regler_banquier()`. **Portrait.gd (dev-interface) doit choisir `morel_*`** (repli Lefranc tant que ce n'est pas fait). Dans un test headless, `GrillePixel.charger_dossier("ville")` d'abord.
- **sobre** : `ns["sobre"]` -> `sequences.petite_news` appelle `media.eteindre_sobre(6 s)` (écran, ticker, néon et ligne néon noirs, pas d'ondes), puis rallumage.
- **Outils** : étapes `rue_decor` (`-Mois AAAA-MM -Vue maison|banque|media|pignon|distributeur|<x> -Phase 0.72 -Orage 1 -Banquier morel`, sans partie : API de la ville seule, `Partie.bloquee = true` pour garder la date) et `sobre_media`. Le contrôle imprime la boîte englobante des pixels hors palette.
- **Pièges** : `Partie.changer_vitesse(0)` laisse la date se recaler -> 670 pixels « hors palette » (la bande de l'indice) ; une date posée à la main exige `vitesse 1` + `bloquee`. `var x := dict.get(...)` ne type pas : `var x: bool =`. Fichiers de scénario : écrire en UTF-8 sans BOM, LF ; `capture_ville.ps1` : BOM + CRLF.
- **12-F (mineures)** : le thème attend la carte de passage dans ille._passage_en_attente() (modale « passage » et maison.porte_ouverte < 3), sans toucher principal.gd ; 	exte_dx (cfg d'enseigne) décale un texte caché par un lampadaire (cyber -12, tabac -14) ; .COM : M dessiné à la main (la police 3x5 lit « H ») ; caisson BANQUE en mbre et euro de l'affiche en lumiere (émissives la nuit).
- **A5 (thème derrière la carte)** : le moteur change etat.chapitre AVANT de poser la modale « passage » : _passage_en_attente() compare donc etat.chapitre au chapitre du dernier décor appliqué (_chap_ref, amorcé à la 1re image par _process, nouvel objet etat = pas de report). Preuve en jeu réel : étape passage_theme (partie 1989 à x1, journal RUE passage_theme t=... : thème 1980 jusqu'à porte=3, 1990 à 0,03 s de l'ouverture de la carte). Les prints d'un scénario ne sortent de capture_*.ps1 que préfixés RUE . _planche : toute nouvelle figurine doit entrer dans le dict 
oms.
- **Non fait** : passants P1/P2 (portable à antenne, baladeur, rollers, trottinette), scooter, tour de La Défense + grue, écran beige 1998, parabole sur balcon, combiné sans fil en 3 images (1 faite), « 4L une fois par an ».
## 2 quaterdecies. Lot 13-décor (variantes 1977-1983, thème « 2000 », panneaux_election)

- **Thème « 2000 »** (data/themes/2000.json, index : {de: 2004-01, theme: 2000}) : recopie de 1990 + permanents (téléphonie en clapets, monospace, compacte 1996, smart, parabole, ligne .FR) ; supérette (affichettes), immeuble 1308 ravalé (acade: enduit dans Facades.batiment), distributeur à écran couleur (distributeur: couleur), écran plat de la Gazette (gazette: {ecran: plat} -> Edifices.gazette(93, opts) régénérée par ue._regenerer_gazette, signature statique _sig_gazette), oiture_garee, 5 affiches (decor_2000.gd, M dessiné à la main : la police 3x5 lit « H »), immobilier (caisson ace: bleu_vif), chevalet, potelets, citadine 2000 / ludospace / crossover. Dessins dans scripts/pixel/decor_2000.gd (0 couleur ajoutée).
- **Variantes 1977-1983** (1980.json) : vant_205 (modèle de voiture remplacé : VD_MODELES, ue._date_modeles, _regler_voitures_theme() sans argument, voiture garée comprise), pub_fraiche (cfg pub_vive), panneaux_election (4 panneaux, réutilisable : corrige aussi 1990.json 1995/1997/2002), onne_annee. Aucune variante entre 01/1984 et 12/1988.
- **Test** : 	est_rue._tester_theme_2000 (palette 3 variantes, ancres dont la Gazette, dates, retour exact).
- **Non fait** : porsche 924 (modèle ajouté, aucune voiture de Jean-Mi dans la rue), vant_walkman, mobylette, cabine_ptt (pas de cabine), chasse_au_gaspi, fumeurs, vitrine tactile, tour de verre, bac de tri, lueur bleutée de nuit, passants P1, « OUVERT 7J/7 », signes de vie (deuil, voiture cabossée, séparé : en attente de signes_rue).
- **Piège** : en hiver, la fenêtre de la rotative de la Gazette est crème sous la neige (déjà sur main).
## 3. Décisions (étape A)

- Ciel : bandes crème 12, ciel clair 46, ciel 110, bleu ardoise 112, puis bleu nuit ; horizon posé au bas du trottoir. **À régler à l'étape B** avec les bâtiments (la partie claire est surtout cachée ; le haut bleu nuit est sous la barre).
- Sous la chaussée : trottoir d'en face puis ardoise sombre (visible seulement sans interface).
- Planche : sprites `ville/*` ×2 en px d'art (×6 à l'écran en 1080) sur crème, rangés à partir de y + 40.
- Portrait `ville/lefranc_affable` **provisoire** (écrit en suites, développé par un petit script PowerShell) : lisible, mais à reprendre (grave, yeux fermés).

## 4. Erreurs à ne pas refaire

- Supposer l'échelle d'étirement identique sur les deux axes (voir §2).
- Commiter un bouchon d'interface ou un `.ttf.import` (propriété de dev-interface PX0).
- Nommer `R` une fonction PowerShell (alias Invoke-History) : refait en PX1, tout le remplacement est perdu.
- Le gel de la rue ne se décide jamais sur `Partie.vitesse` seul (saut lancé depuis la pause, lot 02) : passer par `anime` / `facteur_trafic`.
- Écrire un BOM (U+FEFF) en littéral dans un `.gd` : il disparaît à l'export (E6). Utiliser `char(0xFEFF)`. (L'espace insécable littéral de `Format.ESPACE` survit : vérifié sur le paquet exporté.)
- Remplacer un bloc de script par `IndexOf('} else {')` : la première occurrence peut être dans une sous-expression (ligne cassée).
