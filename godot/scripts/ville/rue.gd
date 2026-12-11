extends Node2D
## Monde de la rue du jeu (lot PX1, docs/16 §9) en px d'art de la grille 960 × 540 (×2 à 1080p), rendu dans le
## SubViewport de la VuePixel de ville.gd. Repères : sol des façades SOL (402), trottoir 402-428, chaussée
## 428-518 ; décor habillé de GAUCHE à DROITE (3 420 px). De gauche à droite : immeubles, la Gazette (x -795),
## immeubles, la maison de Gérard (x 0-228), muret et jardin, épicerie à auvent rouge, pignon, la banque
## (x 678-948), immeubles. La ville ne calcule rien : elle montre l'état que ville.gd lui transmet.
##
## Jour / nuit / orage : chaque image est dessinée dans la variante de palette du moment ; pendant un fondu,
## la variante d'arrivée est posée par-dessus avec un alpha (variantes()), opération par opération. Fondu
## terminé : une seule variante (contrôle de palette exact). Lumières (fenêtres, globes) : opérations « nuit
## seulement » ; halos : calque additif (3 disques). Saisons : feuillages recolorés (printemps, automne, hiver
## givré), neige sur les toits et au sol en hiver. Images lourdes et variantes nuit / orage faites en tâche de
## fond, textures préchauffées (A11) ; les tâches sont attendues à la sortie (blocage de Godot en quittant).

const Facades := preload("res://scripts/pixel/facades.gd")
const Vehicules := preload("res://scripts/pixel/vehicules.gd")
const Personnages := preload("res://scripts/pixel/personnages.gd")
const Voisins := preload("res://scripts/pixel/voisins.gd")
const Edifices := preload("res://scripts/pixel/edifices.gd")
const Decor := preload("res://scripts/pixel/decor_1990.gd")
const Decor2 := preload("res://scripts/pixel/decor_2000.gd")

const SOL := 402
const TROTTOIR := 26
const CHAUSSEE := 90
const BAS_CHAUSSEE := SOL + TROTTOIR + CHAUSSEE          # 518
const GAUCHE := -1560
const DROITE := 1860
const HAUTEUR_CIEL := 720
const PIEDS := 414
const Y_VOIE_LOIN := 472
const Y_VOIE_PROCHE := 503
const Y_GAREE := 455
const MAISON_X := 0
const GAZETTE_X := -795
const BANQUE_X := 678
const PASSAGES := [Rect2i(255, 436, 105, 68), Rect2i(1150, 436, 105, 68)]
const HALOS := [[45, 0.08], [28, 0.16], [15, 0.28]]
const HALOS_PHARE := [[15, 0.12], [7, 0.3]]
const PREMIER_PLAN_MARGE := 36
const PREMIER_PLAN_FONDU_S := 0.3                         # M1 (lot 02) : l'arbre de premier plan arrive en fondu
const PREMIER_PLAN_PAS := 8.0                             # alpha du fondu par pas de 1/8 (images entières, pas de dégradé continu)
const GLOBE := Rect2i(3, 12, 9, 6)
const QUANTUM := 32.0                                     # pas des fondus (redessins limités)
const VARIANTES := "#variantes"                           # clé des résultats de tâche : variantes nuit / orage
const BUDGET_PRECHAUFFE_US := 4000                        # temps de préchauffage des textures par image

## Immeubles : [x gauche de l'image, réglages de Facades.batiment()].
const BATIMENTS := [
	[-1560, {"l": 180, "brique": "claire", "etages": 2, "toit": "ardoise", "rdc": "porte", "porte": "vert", "graine": 31, "retour": "droite"}],
	[-1380, {"l": 225, "brique": "classique", "etages": 3, "toit": "plat", "rdc": "boutique", "enseigne": "CAFE", "auvent": "vert", "devanture": "bois", "graine": 32}],
	[-1155, {"l": 165, "brique": "vive", "etages": 1, "toit": "tuiles", "rdc": "porte", "porte": "rouge", "graine": 21}],
	[-990, {"l": 195, "brique": "sombre", "etages": 2, "toit": "ardoise", "rdc": "porte", "porte": "bleu", "graine": 33}],
	[-570, {"l": 179, "brique": "vive", "etages": 2, "toit": "tuiles", "rdc": "porte", "porte": "sarcelle", "graine": 41, "retour": "gauche"}],
	[-375, {"l": 180, "brique": "claire", "etages": 1, "toit": "plat", "rdc": "boutique", "enseigne": "LIBRAIRIE", "auvent": "sarcelle", "devanture": "bois", "graine": 42}],
	[-195, {"l": 195, "brique": "sombre", "etages": 2, "toit": "ardoise", "h_toit": 60, "rdc": "porte", "porte": "bleu", "graine": 22}],
	[354, {"l": 192, "brique": "claire", "etages": 1, "toit": "plat", "rdc": "boutique", "enseigne": "EPICERIE", "auvent": "rouge_auvent", "devanture": "sarcelle", "graine": 23}],
	[546, {"l": 116, "brique": "classique", "etages": 2, "toit": "pignon", "h_toit": 45, "aveugle": true, "pub": "CHOCOLAT|AU LAIT", "rdc": "garage", "graine": 24, "retour": "gauche"}],
	[948, {"l": 186, "brique": "sombre", "etages": 3, "toit": "plat", "rdc": "porte", "porte": "rouge", "graine": 26}],
	[1134, {"l": 174, "brique": "claire", "etages": 1, "toit": "tuiles", "rdc": "boutique", "enseigne": "BOULANGERIE", "auvent": "sarcelle", "devanture": "bois", "graine": 27}],
	[1308, {"l": 164, "brique": "classique", "etages": 2, "toit": "ardoise", "rdc": "porte", "porte": "vert", "graine": 28, "retour": "gauche"}],
	[1488, {"l": 180, "brique": "vive", "etages": 2, "toit": "plat", "rdc": "boutique", "enseigne": "TABAC", "auvent": "rouge_auvent", "devanture": "rouge_auvent", "graine": 29}],
	[1668, {"l": 192, "brique": "claire", "etages": 2, "toit": "ardoise", "rdc": "porte", "porte": "sarcelle", "graine": 30}],
]
## Immeubles de fond (bleutés) : [x gauche, largeur, étages, toit, graine] ; jamais derrière la maison.
const FONDS := [[-1490, 150, 2, "plat", 51], [-1240, 165, 3, "ardoise", 52], [-1020, 150, 3, "plat", 53],
	[-470, 165, 2, "ardoise", 54], [-300, 150, 3, "plat", 55], [380, 126, 3, "ardoise", 56],
	[1000, 150, 3, "plat", 57], [1350, 165, 3, "ardoise", 58], [1600, 135, 3, "plat", 59]]
## Modèles d'arbres (générés en tâche de fond) : [largeur, hauteur, graine] ; arbres : [x du milieu, modèle, devant].
const ARBRE_MODELES := [[225, 324, 3], [210, 315, 41], [180, 300, 37], [165, 255, 47]]
const ARBRES := [[300, 0, true], [-225, 1, false], [640, 2, false], [1080, 1, false], [-1100, 3, false], [1590, 2, false], [-1300, 3, false]]
const LAMPADAIRES := [348, -560, -1080, 1060, 1600, -1480]
const MURET := Rect2i(228, 357, 126, 45)
const ARMOIRE := Rect2i(309, 360, 27, 42)
const PORTAIL := Rect2i(255, 354, 42, 48)
const SAISONS_FEUILLES := {
	"printemps": {"feuille_eclat": "vert_clair", "feuille_vive": "vert_clair", "feuille": "vert", "feuille_sombre": "vert_sombre", "feuille_profonde": "vert_sombre"},
	"automne": {"feuille_eclat": "or", "feuille_vive": "or", "feuille": "orange", "feuille_sombre": "tuile", "feuille_profonde": "brique"},
}

var anime := true
var facteur := 1.0          # facteur de trafic (posé par ville.gd)
var melange := 0.0           # 0 jour → 1 nuit (quantifié)
var orage := 0.0             # 0 → 1 ciel de krach (variante orage)
var saison := "ete"
var annee := 1986
var vue := Rect2(0, 0, 960, 540)      # rectangle visible (px d'art du monde), posé par ville.gd
var lumieres_visibles := true

var maison: Node2D
var banque: Node2D
var media: Node2D
var voiture_maison: Node2D
var potelet: Node2D
var gerard: Node2D
var passants: Array = []
var voitures: Array = []
var effets: Node2D           # accessoires des séquences (au-dessus de la rue)
var trafic: Node2D           # passants, voitures (triés en y)

var _variantes: Array = [[PalettePixel.JOUR, 1.0]]
var _dessinables: Array = []
var _couches: Array = []
var _nuages: Array = []
var _nuages_x: Array = []
var _skyline: Node2D
var _arbres: Array = []      # [Mobile, nom de base]
var _premier_plan: Node2D
var _feuilles: Array = []
var _halos: Node2D
var _halos_phares: Node2D
var _lumieres: Node2D
var _meteo: Node2D
var _rng := RandomNumberGenerator.new()
var _nuage_t := 0.0
var _arbre_t := 0.0
var _arbre_image := 0
var _premier_plan_alpha := 0.0
var _prechauffe: Array = []          # [nom, variante] des textures à créer
var _prechauffe_vu := {}
static var _fenetres := {}
static var _auvents := {}
static var _voitures := {}
static var _taches: Array = []      # [identifiant WorkerThreadPool, résultats {nom: [Image, origine]}]
static var _arret := false          # vrai pendant attendre_taches (sortie)
var _fond: Couche
var _couche_batiments: Couche
var _fond_pret := false
var mode_titre := false            # écran titre : l'arbre de premier plan est retiré (il cachait l'enseigne)


## Élément fixe : liste d'opérations (image, répétée en x ; rectangle de couleur), dessinées dans les variantes
## du moment. quand : "" toujours, "nuit" lumières (variante nuit, alpha = melange), "hiver" neige.
class Couche extends Node2D:
	var rue: Node2D
	var ops: Array = []

	func image(nom: String, pos: Vector2i, repeter_x := 0, quand := "") -> void:
		ops.append({"image": nom, "pos": pos, "repeter_x": repeter_x, "quand": quand})

	func rect(r: Rect2i, couleur: String, quand := "") -> void:
		ops.append({"rect": r, "couleur": couleur, "quand": quand})

	func _draw() -> void:
		var m: float = rue.melange
		var hiver: bool = rue.saison == "hiver"
		for op in ops:
			var q: String = op["quand"]
			if q == "nuit":
				if m > 0.0:
					_op(op, PalettePixel.NUIT, m)
				continue
			if q == "hiver" and not hiver:
				continue
			for v in rue.variantes():
				_op(op, v[0], v[1])

	func _op(op: Dictionary, variante: int, alpha: float) -> void:
		if op.has("rect"):
			draw_rect(Rect2(op["rect"]), PalettePixel.couleur_alpha(op["couleur"], alpha, variante))
			return
		var nom: String = op["image"]
		if not GrillePixel.existe(nom):
			return
		var tex := GrillePixel.texture(nom, variante)
		var pos: Vector2i = op["pos"] - GrillePixel.origine(nom)
		var l := tex.get_width()
		var fin: int = pos.x + maxi(int(op["repeter_x"]), l)
		var x := pos.x
		var teinte := Color(Color.WHITE, alpha)
		while x < fin:
			if x + l <= fin:
				draw_texture(tex, Vector2(x, pos.y), teinte)
			else:
				var reste := fin - x
				draw_texture_rect_region(tex, Rect2(x, pos.y, reste, tex.get_height()), Rect2(0, 0, reste, tex.get_height()), teinte)
			x += l


## Élément animé simple : parties [nom, décalage], ombres [Rect2i, couleur].
class Mobile extends Node2D:
	var rue: Node2D
	var parts: Array = []
	var ombres: Array = []

	func poser(liste: Array) -> void:
		if liste != parts:
			parts = liste
			queue_redraw()

	func _draw() -> void:
		for o in ombres:
			rue.rect(self, o[0], o[1])
		for p in parts:
			rue.image(self, p[0], p[1])


## Halos de lumière (calque additif) : disques pixellisés couleur lumiere.
class Halos extends Node2D:
	var centres: Array = []
	var rayons: Array = []

	func _draw() -> void:
		for c in centres:
			for h in rayons:
				var nom := "decor/halo_%d" % h[0]
				draw_texture(GrillePixel.texture(nom), Vector2(Vector2i(c) - GrillePixel.origine(nom)), Color(Color.WHITE, h[1]))


## Pluie (traits de 1 × 3 à 1 × 5) et neige (flocons 2 × 2), à positions entières, dans la vue.
class Meteo extends Node2D:
	var rue: Node2D
	var pluie := false
	var neige := false
	var gouttes: Array = []      # [x, y, longueur] relatifs à la vue
	var flocons: Array = []      # [x, y, phase]
	var _rng := RandomNumberGenerator.new()

	func _init() -> void:
		_rng.seed = 7
		for i in 170:
			gouttes.append([_rng.randf_range(0, 1400), _rng.randf_range(0, 560), _rng.randi_range(3, 5)])
		for i in 90:
			flocons.append([_rng.randf_range(0, 1400), _rng.randf_range(0, 560), _rng.randf_range(0, TAU)])

	func avancer(delta: float) -> void:
		var l: float = maxf(rue.vue.size.x, 960.0) + 40.0
		var h: float = rue.vue.size.y + 20.0
		if pluie:
			for g in gouttes:
				g[1] += 330.0 * delta
				g[0] -= 80.0 * delta
				if g[1] > h:
					g[1] -= h + 10.0
					g[0] = _rng.randf_range(0, l)
				if g[0] < -10.0:
					g[0] += l
		if neige:
			for f in flocons:
				f[2] += delta
				f[1] += 22.0 * delta
				f[0] += sin(f[2] * 1.3) * 8.0 * delta
				if f[1] > h:
					f[1] -= h + 10.0
					f[0] = _rng.randf_range(0, l)
		queue_redraw()

	func _draw() -> void:
		var o := Vector2i(rue.vue.position)
		if pluie:
			for g in gouttes:
				var p := o + Vector2i(int(g[0]), int(g[1]))
				rue.rect(self, Rect2i(p.x, p.y, 1, g[2]), "zinc_clair" if int(g[2]) > 3 else "gris_pierre")
		if neige:
			for f in flocons:
				var q := o + Vector2i(int(f[0]), int(f[1]))
				rue.rect(self, Rect2i(q.x, q.y, 2, 2), "blanc_chaud")


func _init() -> void:
	name = "Rue"


func _ready() -> void:
	_rng.seed = 84
	generer()
	_construire()


# --- Génération des images (catalogue « rue/… ») -------------------------------------------------------------

## Génère toutes les images de la rue (une seule fois par lancement). Renvoie la durée en ms.
static func generer() -> int:
	var t0 := Time.get_ticks_msec()
	if GrillePixel.existe("rue/maison"):
		return 0
	_sig_bat.clear()           # lot 12 : tout le catalogue est régénéré d'origine
	_sig_banque = ""
	_sig_gazette = ""
	PalettePixel.couleur("encre")      # palette préparée sur le fil principal avant toute tâche de fond
	# Tâches de fond lancées d'abord (elles tournent pendant la génération ci-dessous) : arbres avec leurs
	# 4 saisons (≈ 0,3 à 1 s chacun), arbre de premier plan, skyline et cumulus, façades de fond
	for k in ARBRE_MODELES.size():
		for im in 2:
			_tache(_tache_arbre, [k, im])
	_tache(_tache_premier_plan)
	if not GrillePixel.existe("matiere/skyline"):
		_tache(_tache_lointain)
	for i in FONDS.size():
		_tache(_tache_fond, [i])
	if not GrillePixel.existe("matiere/ciel"):
		GrillePixel.enregistrer("matiere/ciel", MatieresPixel.ciel(64, 720, 1), Vector2i(0, 719))
		GrillePixel.enregistrer("matiere/trottoir", MatieresPixel.trottoir(1932, 26, 1), Vector2i.ZERO)
		GrillePixel.enregistrer("matiere/chaussee", MatieresPixel.chaussee(1938, 90, 1), Vector2i.ZERO)
	Personnages.enregistrer()
	Voisins.enregistrer("gerard")
	for n in ["passant_1", "passant_2", "passant_3"]:
		Voisins.enregistrer(n)
	Edifices.enregistrer_objets()
	Voisins.enregistrer_traces()           # traces des cartes du foyer (lot 04, 03-V2)
	GrillePixel.enregistrer("ville/lampadaire", Facades.lampadaire(), Vector2i(7, 125))
	GrillePixel.enregistrer("ville/bouche_incendie", Facades.bouche_incendie(), Vector2i(6, 20))
	GrillePixel.enregistrer("ville/boite_poste", Facades.boite_poste(), Vector2i(6, 35))
	var m: Dictionary = Facades.maison_gerard(7)
	_poser("rue/maison", m, Vector2i(Facades.MAISON_L / 2, Facades.MAISON_H - 1))
	var b: Dictionary = Edifices.banque()
	_poser("rue/banque", b, Vector2i(Edifices.BANQUE.x / 2, Edifices.BANQUE.y - 1))
	var g: Dictionary = Edifices.gazette()
	_poser("rue/gazette", g, Vector2i(Edifices.GAZETTE.x / 2, Edifices.GAZETTE.y - 1))
	for i in BATIMENTS.size():
		var r: Dictionary = Facades.batiment(BATIMENTS[i][1])
		var img: Image = r["image"]
		_poser("rue/batiment_%d" % i, r, Vector2i(0, img.get_height() - 1))
		_auvents["rue/batiment_%d" % i] = r["auvent"]
	GrillePixel.enregistrer("rue/muret", Facades.muret(MURET.size.x, MURET.size.y - 6, 9), Vector2i(0, MURET.size.y - 1))
	GrillePixel.enregistrer("rue/haie", Facades.haie(120, 27, 5), Vector2i(0, 26))
	GrillePixel.enregistrer("rue/portail", Facades.portail(PORTAIL.size.x, PORTAIL.size.y), Vector2i(0, PORTAIL.size.y - 1))
	GrillePixel.enregistrer("rue/armoire", Facades.armoire(ARMOIRE.size.x, ARMOIRE.size.y), Vector2i(0, ARMOIRE.size.y - 1))
	GrillePixel.enregistrer("rue/plaque", Facades.plaque(), Vector2i(0, 0))
	for im in 2:
		var fe := MatieresPixel.vide(3, 3)
		MatieresPixel.rect(fe, 0, 1, 2, 1, "feuille_vive" if im == 0 else "feuille")
		MatieresPixel.px(fe, 1 + im, 0, "feuille_eclat" if im == 0 else "feuille_vive")
		MatieresPixel.px(fe, 2 - im, 2, "feuille_profonde")
		GrillePixel.enregistrer("rue/feuille_%d" % im, fe, Vector2i(1, 1))
	for h in HALOS + HALOS_PHARE:
		if not GrillePixel.existe("decor/halo_%d" % h[0]):
			GrillePixel.enregistrer("decor/halo_%d" % h[0], MatieresPixel.disque(h[0], "lumiere"), Vector2i(h[0], h[0]))
	for modele in ["r5", "205", "4l", "fourgonnette", "944"]:
		_enregistrer_voiture(modele)
	for i in 2:
		GrillePixel.enregistrer("rue/roue_%d" % (i + 1), Vehicules.roue(i), Vector2i(Vehicules.ROUE / 2, Vehicules.ROUE - 1))
	# Neige des toits, quelle que soit la saison de départ (A3 : pas de toit nu puis enneigé au chargement d'un hiver)
	for n in GrillePixel.noms():
		if n.begins_with("rue/batiment_") or n in ["rue/maison", "rue/banque", "rue/gazette"]:
			_tache(_tache_neige, [n, GrillePixel.image(n), GrillePixel.origine(n)])
	# Variantes nuit et orage de tout ce qui existe déjà, en tâche de fond (A11 : pas de conversion à la 1re nuit)
	var liste: Array = []
	for n in GrillePixel.noms():
		if not GrillePixel.variante_prete(n, PalettePixel.ORAGE):
			liste.append([n, GrillePixel.image(n)])
	_taches_variantes(liste)
	return Time.get_ticks_msec() - t0


## Lance f(args…, res) en tâche de fond (un seul bind : l'ordre des arguments de binds successifs est inversé).
## Les variantes nuit et orage des images produites sont calculées ensuite par d'autres tâches (_recolter).
static func _tache(f: Callable, args := []) -> void:
	var res := {}
	# Basse priorité (par défaut) : en haute priorité, 16 fils de GDScript ralentissent le fil principal ×5
	_taches.append([WorkerThreadPool.add_task(f.bindv(args + [res])), res])


## Variantes nuit et orage des images données ([nom, Image]), par lots, en tâche de fond.
static func _taches_variantes(liste: Array) -> void:
	var lot: Array = []
	for e in liste:
		lot.append(e)
		if lot.size() >= 6:
			_tache(_tache_variantes, [lot])
			lot = []
	if not lot.is_empty():
		_tache(_tache_variantes, [lot])


## [image de référence, nuit, orage].
static func _variantes_de(img: Image) -> Array:
	return [img, PalettePixel.convertir(img, PalettePixel.JOUR, PalettePixel.NUIT), PalettePixel.convertir(img, PalettePixel.JOUR, PalettePixel.ORAGE)]


static func _tache_variantes(lot: Array, res: Dictionary) -> void:
	var v := {}
	for e in lot:
		if _arret:
			break               # sortie : les variantes manquantes seraient calculées à la demande
		v[e[0]] = _variantes_de(e[1])
	res[VARIANTES] = v


## Feuillages des trois autres saisons (printemps, automne, hiver givré) à partir de l'image d'été.
static func _saisons(nom_ete: String, img: Image, origine: Vector2i, res: Dictionary) -> void:
	for s in ["printemps", "automne", "hiver"]:
		var table: Dictionary = SAISONS_FEUILLES.get(s, {})
		if s == "hiver":
			# Feuillage givré et enneigé (des branches nues tramées donnaient un nuage de points illisible)
			table = {"feuille_eclat": "blanc_chaud", "feuille_vive": "zinc_clair", "feuille": "vert_sombre", "feuille_sombre": "feuille_profonde", "feuille_profonde": "feuille_profonde"}
		res[nom_ete.trim_suffix("ete") + s] = [recolorer(img, table), origine]


static func _tache_arbre(k: int, im: int, res: Dictionary) -> void:
	var a: Array = ARBRE_MODELES[k]
	var img := Facades.arbre_ete(a[0], a[1], a[2], im)
	var nom := "rue/arbre_m%d_%d_ete" % [k, im]
	var o := Vector2i(img.get_width() / 2, img.get_height() - 1)
	res[nom] = [img, o]
	_saisons(nom, img, o, res)


static func _tache_lointain(res: Dictionary) -> void:
	res["matiere/skyline"] = [MatieresPixel.skyline(2400, 300, 84), Vector2i(0, 299)]
	for i in 3:
		var t: Array = [[450, 126], [330, 99], [195, 69]][i]
		res["matiere/cumulus_%d" % (i + 1)] = [MatieresPixel.cumulus(t[0], t[1], 10 + i), Vector2i.ZERO]


static func _tache_fond(i: int, res: Dictionary) -> void:
	var f: Array = FONDS[i]
	var r2: Dictionary = Facades.batiment({"l": f[1], "etages": f[2], "toit": f[3], "rdc": "porte", "brique": "classique", "graine": f[4]})
	var pale := MatieresPixel.lointain(r2["image"])
	var o := Vector2i(0, pale.get_height() - 1)
	res["rue/fond_%d" % i] = [pale, o, r2["fenetres"]]
	res["neige/rue/fond_%d" % i] = [neige_sur(pale), o]


static func _tache_premier_plan(res: Dictionary) -> void:
	var pp: Dictionary = Facades.arbre_premier_plan(61)
	for im in 2:
		var nom := "rue/premier_plan_%d_ete" % im
		res[nom] = [pp["image%d" % im], Vector2i(Facades.PP_TRONC, 0)]
		_saisons(nom, pp["image%d" % im], Vector2i(Facades.PP_TRONC, 0), res)


## Enregistre les images des tâches terminées (et leurs variantes) ; vrai si quelque chose a changé.
static func _recolter() -> bool:
	var change := false
	var nouvelles: Array = []
	for t in _taches.duplicate():
		if WorkerThreadPool.is_task_completed(t[0]):
			WorkerThreadPool.wait_for_task_completion(t[0])
			_enregistrer_resultats(t[1])
			for nom in t[1]:
				if nom != VARIANTES:
					nouvelles.append([nom, GrillePixel.image(nom)])
			_taches.erase(t)
			change = true
	_taches_variantes(nouvelles)
	return change


static func _enregistrer_resultats(res: Dictionary) -> void:
	for nom in res:
		if nom == VARIANTES:
			continue
		GrillePixel.enregistrer(nom, res[nom][0], res[nom][1])
		if res[nom].size() > 2:
			_fenetres[nom] = res[nom][2]
	var v: Dictionary = res.get(VARIANTES, {})
	for nom in v:
		GrillePixel.poser_variantes(nom, v[nom][0], v[nom][1], v[nom][2])


## Attend la fin de toutes les tâches de fond (sortie du jeu : un fil de travail qui exécute encore du
## GDScript pendant la fermeture du moteur peut bloquer Godot à la sortie).
static func attendre_taches() -> void:
	_arret = true                 # les tâches de variantes (simple cache) s'arrêtent tôt
	for t in _taches:
		WorkerThreadPool.wait_for_task_completion(t[0])   # l'identifiant n'est plus valable ensuite
		_enregistrer_resultats(t[1])
	_taches.clear()
	_arret = false


func _exit_tree() -> void:
	attendre_taches()


func premier_plan_visible() -> bool:
	return _premier_plan != null and _premier_plan.visible


## Vrai quand aucune image n'est en cours de génération et que toutes les textures sont préchauffées (captures, tests).
func images_pretes() -> bool:
	return _taches.is_empty() and _prechauffe.is_empty()


static func _poser(nom: String, r: Dictionary, origine: Vector2i) -> void:
	GrillePixel.enregistrer(nom, r["image"], origine)
	_fenetres[nom] = r["fenetres"]


static func fenetres(nom: String) -> Array:
	return _fenetres.get(nom, [])


## Enseignes dorées de la rue (boutiques et « BANQUE »), rectangles du monde en px d'art : les pièces du mois
## volent au-dessus sans les toucher (lot 03, m1 : on les confondait avec les lettres d'ÉPICERIE).
## Repères : Facades._boutique (enseigne à y + 4 du rez-de-chaussée de 90, 17 de haut, 7 px des bords),
## Edifices.banque (cartouche bleu nuit à y 154, 19 de haut).
static func enseignes() -> Array:
	var r: Array = []
	for b in BATIMENTS:
		var cfg: Dictionary = b[1]
		if String(cfg.get("rdc", "")) == "boutique" and String(cfg.get("enseigne", "")) != "":
			r.append(Rect2(int(b[0]) + 7, SOL - Facades.H_RDC + 4, int(cfg.get("l", 180)) - 14, 18))
	var tw := MatieresPixel.largeur_texte("BANQUE", 3)
	r.append(Rect2(BANQUE_X + (Edifices.BANQUE.x - tw) / 2 - 8, SOL - (Edifices.BANQUE.y - 1) + 154, tw + 16, 19))
	return r


static func voiture_info(modele: String) -> Dictionary:
	return _voitures.get(modele, {})


## Recolore une image (table nom -> nom ; "" = transparent ; densité de trame par cible optionnelle).
static func recolorer(img: Image, table: Dictionary, trames := {}) -> Image:
	var src := Image.new()
	src.copy_from(img)
	src.convert(Image.FORMAT_RGBA8)
	var cles := {}
	var octets := {}             # nom de départ -> octets RGB d'arrivée (vide = transparent)
	for de in table:
		cles[PalettePixel.cle(PalettePixel.couleur(de))] = de
		var vers: String = table[de]
		var c := PalettePixel.couleur(vers) if vers != "" else Color.TRANSPARENT
		octets[de] = PackedByteArray([c.r8, c.g8, c.b8]) if vers != "" else PackedByteArray()
	var d := src.get_data()
	var l := src.get_width()
	var i := 0
	var n := d.size()
	while i < n:
		if d[i + 3] != 0:
			var k := (d[i] << 16) | (d[i + 1] << 8) | d[i + 2]
			var de = cles.get(k)
			if de != null:
				var o: PackedByteArray = octets[de]
				if trames.has(de) and not MatieresPixel.trame((i / 4) % l, (i / 4) / l, float(trames[de])):
					o = PackedByteArray()
				if o.is_empty():
					d[i + 3] = 0
				else:
					d[i] = o[0]
					d[i + 1] = o[1]
					d[i + 2] = o[2]
		i += 4
	return Image.create_from_data(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8, d)


## Neige sur une image : le dessus de chaque colonne (toits, cheminées, corniches) reçoit 2 à 3 px de neige.
## Neige sur une image : pans de toit (tuiles, ardoises) poudrés de blanc, dessus de chaque colonne (faîtages,
## cheminées, corniches) couvert de 2 à 3 px.
static func neige_sur(img: Image) -> Image:
	var src := Image.new()
	src.copy_from(img)
	src.convert(Image.FORMAT_RGBA8)
	var l := src.get_width()
	var h := src.get_height()
	var d := src.get_data()
	var sortie := PackedByteArray()
	sortie.resize(d.size())
	var blanc := PalettePixel.couleur("blanc_chaud")
	var zinc := PalettePixel.couleur("zinc_clair")
	var levres := {}
	var corps := {}
	for nom in ["terre_cuite_claire", "ardoise"]:
		levres[PalettePixel.cle(PalettePixel.couleur(nom))] = true
	for nom in ["tuile", "ardoise_sombre"]:
		corps[PalettePixel.cle(PalettePixel.couleur(nom))] = true
	for i in range(0, d.size(), 4):
		if d[i + 3] == 0:
			continue
		var k := (d[i] << 16) | (d[i + 1] << 8) | d[i + 2]
		var px := (i / 4) % l
		var py := (i / 4) / l
		var c := Color.TRANSPARENT
		if levres.has(k):
			c = blanc
		elif corps.has(k) and MatieresPixel.trame(px, py, 0.55):
			c = blanc if MatieresPixel.trame(px + 1, py, 0.5) else zinc
		if c.a > 0.0:
			sortie[i] = c.r8
			sortie[i + 1] = c.g8
			sortie[i + 2] = c.b8
			sortie[i + 3] = 255
	var n := Image.create_from_data(l, h, false, Image.FORMAT_RGBA8, sortie)
	for x in l:
		for y in h:
			if d[(y * l + x) * 4 + 3] != 0:
				var e := 2 + int((x * 7) % 5 == 0)
				MatieresPixel.rect(n, x, maxi(0, y - 1), 1, e, "blanc_chaud")
				MatieresPixel.px(n, x, y - 1 + e, "zinc_clair" if (x % 3) != 0 else "blanc_chaud")
				break
	return n


static func _tache_neige(nom: String, img: Image, origine: Vector2i, res: Dictionary) -> void:
	res["neige/" + nom] = [neige_sur(img), origine]


# --- Construction de la scène ------------------------------------------------------------------------------

func _construire() -> void:
	var largeur := DROITE - GAUCHE
	var marge := 1400
	# Ciel (plan 0) et étoiles (nuit seulement)
	var ciel := _couche("Ciel")
	ciel.rect(Rect2i(GAUCHE - marge, SOL - HAUTEUR_CIEL - 400, largeur + 2 * marge, 401), "ciel_haut")
	ciel.image("matiere/ciel", Vector2i(GAUCHE - marge, SOL - 1), largeur + 2 * marge)
	for i in 120:
		ciel.rect(Rect2i(_rng.randi_range(GAUCHE - marge, DROITE + marge), _rng.randi_range(-200, 200), 1, 1), "blanc_chaud", "nuit")
	# Cumulus (plan 0,1, dérive lente)
	for i in 9:
		var n := _mobile("Nuage%d" % i)
		n.poser([["matiere/cumulus_%d" % ([1, 2, 3, 2, 1, 3, 2, 1, 3][i]), Vector2i.ZERO]])
		_nuages.append(n)
		_nuages_x.append(float(GAUCHE + i * 420 + _rng.randi_range(-60, 60)))
		n.position.y = [36, 69, 45, 105, 45, 20, 90, 60, 30][i]
	# Skyline (plan 0,15)
	_skyline = _couche("Skyline")
	(_skyline as Couche).image("matiere/skyline", Vector2i(GAUCHE - marge, SOL - 1), largeur + 2 * marge)
	# Immeubles de fond
	_fond = _couche("Fond")
	_construire_fond()
	# Arbres derrière les bâtiments
	for i in ARBRES.size():
		if not ARBRES[i][2]:
			_arbre(i)
	# Immeubles de la rue (ceux qui avancent, « retour », en dernier)
	_couche_batiments = _couche("Batiments")
	_remplir_batiments()
	for i in ARBRES.size():
		if ARBRES[i][2]:
			_arbre(i)
	# Bâtiments jouables
	media = _batiment("res://scripts/ville/media.gd", "rue/gazette", GAZETTE_X + Edifices.GAZETTE.x / 2)
	banque = _batiment("res://scripts/ville/banque.gd", "rue/banque", BANQUE_X + Edifices.BANQUE.x / 2)
	maison = _batiment("res://scripts/ville/maison.gd", "rue/maison", MAISON_X + Facades.MAISON_L / 2)
	# Haie et muret
	var jardin := _couche("Muret")
	jardin.image("rue/haie", Vector2i(MURET.position.x + 3, SOL - 24))
	jardin.image("rue/muret", Vector2i(MURET.position.x, SOL - 1))
	jardin.image("rue/portail", Vector2i(PORTAIL.position.x, SOL - 1))
	jardin.rect(Rect2i(MURET.position.x, MURET.position.y + 9, MURET.size.x, 2), "blanc_chaud", "hiver")
	# Sol
	var sol := _couche("Sol")
	sol.image("matiere/trottoir", Vector2i(GAUCHE - 200, SOL), largeur + 400)
	sol.image("matiere/chaussee", Vector2i(GAUCHE - 200, SOL + TROTTOIR), largeur + 400)
	for pp: Rect2i in PASSAGES:
		sol.rect(Rect2i(pp.position.x - 6, SOL + TROTTOIR + 41, pp.size.x + 12, 2), "goudron")
		for y in range(pp.position.y, pp.end.y, 10):
			var r := (y - pp.position.y) / 5
			sol.rect(Rect2i(pp.position.x - r, y, pp.size.x, 6), "blanc_chaud")
			sol.rect(Rect2i(pp.position.x - r, y, pp.size.x, 1), "zinc_clair")
			sol.rect(Rect2i(pp.position.x - r, y + 5, pp.size.x, 1), "dalle")
	for i in BATIMENTS.size():
		var au: Vector2i = _auvents.get("rue/batiment_%d" % i, Vector2i(-1, -1))
		if au.x >= 0:
			for j in 12:
				sol.rect(Rect2i(BATIMENTS[i][0] + au.x + 6 + j, SOL + j, au.y - au.x - 8, 1), "dalle_ombre")
	sol.rect(Rect2i(GAUCHE - 200, BAS_CHAUSSEE, largeur + 400, 400), "goudron_sombre")
	sol.rect(Rect2i(GAUCHE - 200, SOL, largeur + 400, 2), "dalle_ombre")
	# Neige au sol (hiver) : trottoir couvert, bord bosselé, congères le long des bordures
	for x in range(GAUCHE - 200, DROITE + 200, 6):
		var hb := 18 + (x * 13 % 7)
		sol.rect(Rect2i(x, SOL, 6, hb), "blanc_chaud", "hiver")
		sol.rect(Rect2i(x, SOL + hb, 6, 1), "zinc_clair", "hiver")
		sol.rect(Rect2i(x, SOL + TROTTOIR + 1, 6, 3 + (x * 7 % 3)), "zinc_clair", "hiver")
		sol.rect(Rect2i(x, BAS_CHAUSSEE - 6 - (x * 5 % 3), 6, 6), "zinc_clair", "hiver")
	# Mobilier : lampadaires (globes allumés la nuit), poteau d'incendie, boîte aux lettres
	var mob := _couche("Mobilier")
	var centres: Array = []
	mob.image("rue/armoire", Vector2i(ARMOIRE.position.x, SOL + 1))
	var yl := SOL + 18
	for lx in LAMPADAIRES:
		for k in 40:
			mob.rect(Rect2i(lx + 4 + k, yl - k / 8, 1, 2), "dalle_ombre")
		mob.image("ville/lampadaire", Vector2i(lx, yl))
		if lx == LAMPADAIRES[0]:
			mob.image("rue/plaque", Vector2i(lx - 16, yl - 92))
		var coin := Vector2i(lx, yl) - GrillePixel.origine("ville/lampadaire")
		mob.rect(Rect2i(coin + GLOBE.position + Vector2i(0, -2), Vector2i(GLOBE.size.x, 2)), "blanc_chaud", "hiver")
		mob.rect(Rect2i(coin + GLOBE.position, GLOBE.size), "lumiere", "nuit")
		centres.append(coin + GLOBE.get_center())
	mob.rect(Rect2i(-36, yl - 1, 16, 3), "dalle_ombre")
	mob.image("ville/bouche_incendie", Vector2i(-33, yl))
	mob.rect(Rect2i(566, yl - 1, 16, 3), "dalle_ombre")
	mob.image("ville/boite_poste", Vector2i(570, yl))
	# Trafic (trié en y) : voiture de Gérard, potelet, voitures, passants, Gérard
	trafic = Node2D.new()
	trafic.name = "Trafic"
	trafic.y_sort_enabled = true
	add_child(trafic)
	voiture_maison = _voiture("205", -170.0, Y_GAREE, 0.0, 1)
	potelet = Node2D.new()
	potelet.set_script(load("res://scripts/ville/accessoire.gd"))
	potelet.set("rue", self)
	potelet.set("images", ["objet/potelet_0"])
	potelet.position = Vector2(-30, Y_GAREE - 6)
	trafic.add_child(potelet)
	_dessinables.append(potelet)
	voitures.append(_voiture("r5", -300.0, Y_VOIE_PROCHE, 72.0, 1))
	voitures.append(_voiture("4l", 1200.0, Y_VOIE_PROCHE, 64.0, 1))
	voitures.append(_voiture("205", 700.0, Y_VOIE_LOIN, 60.0, -1))
	voitures.append(_voiture("fourgonnette", -900.0, Y_VOIE_LOIN, 56.0, -1))
	var places := [[-420.0, 22.0, 1, "passant_1", 0], [520.0, 26.0, -1, "passant_2", 6], [-1100.0, 30.0, 1, "passant_3", 10]]
	for p in places:
		passants.append(ajouter_passant(String(p[3]), float(p[0]), int(p[2]), float(p[1]), PIEDS + int(p[4])))
	gerard = ajouter_passant("gerard", 66.0, 1, 8.0, PIEDS)
	gerard.set("va_et_vient", Vector2(30, 204))
	gerard.set("porte_x", 113)
	# Effets des séquences (cigogne, paquets, ondes, fumée…), météo, feuilles, premier plan
	effets = Node2D.new()
	effets.name = "Effets"
	effets.z_index = 20
	add_child(effets)
	_meteo = Meteo.new()
	_meteo.name = "Meteo"
	_meteo.rue = self
	_meteo.z_index = 30
	add_child(_meteo)
	for i in 3:
		var fe := _mobile("Feuille%d" % i)
		fe.z_index = 35
		_feuilles.append([fe, 0.0, 0.0, i * 2.1])
	_premier_plan = _mobile("PremierPlan")
	_premier_plan.z_index = 40
	# Lumières (additif), visibles la nuit
	_lumieres = Node2D.new()
	_lumieres.name = "Lumieres"
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lumieres.material = mat
	_lumieres.z_index = 50
	add_child(_lumieres)
	_halos = Halos.new()
	_halos.rayons = HALOS
	_halos.centres = centres
	_halos.use_parent_material = true
	_lumieres.add_child(_halos)
	_halos_phares = Halos.new()
	_halos_phares.rayons = HALOS_PHARE
	_halos_phares.use_parent_material = true
	_lumieres.add_child(_halos_phares)
	_maj_arbres()
	_maj_lumieres()
	preparer_capture()
	_mettre_en_prechauffe()


## Images d'un modèle de voiture (et son miroir) et ses mesures ; idempotent (les variantes datées de 1990 et 1993
## sont enregistrées à la demande, pas au lancement).
static func _enregistrer_voiture(modele: String) -> void:
	if _voitures.has(modele) and GrillePixel.existe("miroir/voiture_" + modele):
		return
	var v: Dictionary = Vehicules.caisse(modele)
	var img2: Image = v["image"]
	GrillePixel.enregistrer("rue/voiture_" + modele, img2, v["origine"])
	var mir := Image.new()
	mir.copy_from(img2)
	mir.flip_x()
	var o: Vector2i = v["origine"]
	GrillePixel.enregistrer("miroir/voiture_" + modele, mir, Vector2i(img2.get_width() - 1 - o.x, o.y))
	_voitures[modele] = {"roues": v["roues"], "phare": v["phare"], "feu": v["feu"], "taille": img2.get_size(), "origine": o}


## Lot 10b-ville (V1) : le joueur du foyer (figurine qui marche devant la maison) : clé d'une figurine de
## voisins.gd (gerard, gerard_gris, gerard_age, joueuse_a, joueuse_b). Même clé : rien.
func regler_joueur(cle: String) -> void:
	if gerard == null or str(gerard.get("qui")) == cle:
		return
	Voisins.enregistrer(cle)
	gerard.call("regler_qui", cle)


# --- Variantes datées (lot 10b-ville, V2 ; docs/40 §1.3 ; lot 12 : thème « 1990 », docs/52 §6.3) ----------------------

const Y_DECOR_DATE := 409
var _vd_actives := PackedStringArray()
var _vd_noeuds := {}                  # jeton -> [nœuds] (accessoires, voitures ou passants ajoutés par la variante)
const VD_ACCESSOIRES := {
	"bicentenaire": [["objet/colonne_bicentenaire", 410]],
	"panneaux_vote": [["objet/panneau_oui", 452], ["objet/panneau_non", 492]],
}
const VD_VOITURES := {
	"citadine_1990": ["citadine", 300.0, 0, 58.0, -1],              # voie du fond, vers la gauche
	"citadine_1993": ["citadine_ronde", -700.0, 1, 66.0, 1],        # voie proche, vers la droite
	"monospace": ["monospace", -500.0, 0, 54.0, -1],                # lot 12 (V1)
	"compacte_1996": ["compacte_1996", 500.0, 1, 70.0, 1],          # lot 12 (V2)
	"smart": ["smart", 1500.0, 0, 62.0, -1],                        # lot 12 (V4) : octobre 1998
	"citadine_2000": ["citadine_2000", 700.0, 1, 62.0, 1],          # lot 13 (thème « 2000 ») : 2004
	"ludospace": ["ludospace", -900.0, 0, 52.0, 1],
	"crossover": ["crossover", 1100.0, 1, 74.0, -1],                # 2007
}
## Variantes qui remplacent le modèle d'une voiture de base (voitures du trafic et voiture garée) : modèle d'origine -> modèle daté.
const VD_MODELES := {
	"avant_205": {"205": "r5_orange"},                              # lot 13 : la 205 sort le 24/02/1983
}
## Variantes qui changent la façade d'un bâtiment (x gauche de BATIMENTS -> champs de Facades.batiment) : appliquées
## par-dessus la table du thème.
const VD_BATIMENTS := {
	"telephonie": {"-375": {"enseigne": "TELEPHONIE", "lettres": "bleu_vif", "vitrine": "telephonie"}},
	"pub_fraiche": {"546": {"pub_vive": true}},                    # lot 13 : peinture murale fraîche (1977-1980)
	"immobilier": {"-1155": {"rdc": "boutique", "enseigne": "IMMOBILIER", "caisson": true, "lettres": "lumiere", "face": "bleu_vif", "vitrine": "immobilier",
		"devanture": "bleu_nuit", "auvent": "sarcelle"}},         # lot 13 (thème « 2000 ») : 2007
	"cybercafe": {"-1155": {"rdc": "boutique", "enseigne": "CYBER CAFE", "caisson": true, "lettres": "sarcelle", "vitrine": "cyber", "texte_dx": -12,
		"devanture": "bleu_nuit", "auvent": "sarcelle"}},
}
const VD_AFFICHES := ["pub_3615", "pub_portable", "pub_point_com", "pub_euro", "pub_internet", "pub_ecran_plat", "pub_tnt", "pub_mp3", "pub_gps", "pub_tactile"]
const X_PANNEAUX_ELECTION := 472                                    # centre des quatre panneaux d'élection (devant le pignon)
const X_CHEVALET := -1150                                           # devant le café du thème « 2000 »
const X_POTELETS := [-1330, -1310, -1290, 300, 320, 340]            # devant le café et la supérette
const FILE_DISTRIBUTEUR := [767.0, 740.0, 713.0]                    # x des trois passants devant le distributeur (01/2002)
const FANIONS := [[-1080, -560], [1060, 1600]]                      # paires de lampadaires reliées par une guirlande (07/1998)
const VOITURES_BASE := ["r5", "4l", "205", "fourgonnette"]          # les quatre premières voitures de `voitures`
static var _sig_bat := {}             # statique comme le catalogue d'images : index -> signature de la façade construite ("" = d'origine)
static var _sig_banque := ""
var _theme_table := {}
var _date_bat := {}                   # x gauche (texte) -> champs imposés par les variantes datées
var _date_modeles := {}               # modèle d'origine -> modèle imposé par les variantes datées
var _objets_theme := {}               # « distributeur », « combine » -> nom d'image du thème (absent : image d'origine)


## Applique les variantes datées actives (jetons de VariantesDatees.actives : « bonne_annee:1990 », « bicentenaire »,
## « citadine_1990 », « panneaux_vote », « citadine_1993 », puis, thème « 1990 » : « pub_* », « coupe_du_monde »,
## « smart », « double_affichage », « cybercafe », « telephonie », « euro_arrivee », « file_distributeur »,
## « ligne_3615 », « ligne_fr », « parabole »…). Idempotent ; aucune variante : la rue d'origine (aucun nœud ajouté,
## aucune image enregistrée).
func appliquer_variantes(actives: PackedStringArray) -> void:
	if actives == _vd_actives:
		return
	_vd_actives = actives
	var voulus := {}
	var annonce := ""
	for j in actives:
		if j.begins_with("bonne_annee:"):
			annonce = "BONNE ANNEE %s · " % j.substr(12)
		else:
			voulus[j] = true
	if media != null and str(media.get("annonce")) != annonce:
		media.set("annonce", annonce)
	# Façades qui changent selon la date (téléphonie, cybercafé) : avant les accessoires, qui lisent leurs fenêtres
	var bat := {}
	for j in VD_BATIMENTS:
		if voulus.has(j):
			for cle in VD_BATIMENTS[j]:
				bat[cle] = (bat.get(cle, {}) as Dictionary).merged(VD_BATIMENTS[j][cle])
	if bat != _date_bat:
		_date_bat = bat
		_reconstruire_batiments()
	var modeles := {}
	for j in VD_MODELES:
		if voulus.has(j):
			modeles.merge(VD_MODELES[j])
	if modeles != _date_modeles:
		_date_modeles = modeles
		_regler_voitures_theme()
	for j in _vd_noeuds.keys():
		if not voulus.has(j):
			for n in _vd_noeuds[j]:
				if is_instance_valid(n):
					oublier(n)
					voitures.erase(n)
					n.queue_free()
			_vd_noeuds.erase(j)
	for j in voulus:
		if _vd_noeuds.has(j):
			continue
		var l: Array = []
		if VD_ACCESSOIRES.has(j):
			Voisins.enregistrer_decor_date()
			for a in VD_ACCESSOIRES[j]:
				l.append(ajouter([a[0]], Vector2(a[1], Y_DECOR_DATE), 0.0, true))
		elif VD_VOITURES.has(j):
			var c: Array = VD_VOITURES[j]
			_enregistrer_voiture(c[0])
			var v := _voiture(c[0], c[1], Y_VOIE_PROCHE if c[2] == 1 else Y_VOIE_LOIN, c[3], c[4])
			voitures.append(v)
			l.append(v)
		elif j in VD_AFFICHES:
			l = _poser_affiche(j)
		elif j == "panneaux_election":
			_enregistrer_decor("objet/panneaux_election", Decor2.panneaux_election(), Vector2i(36, 39))
			l = [ajouter(["objet/panneaux_election"], Vector2(X_PANNEAUX_ELECTION, Y_DECOR_DATE), 0.0, true)]
		elif j == "chevalet":
			_enregistrer_decor("objet/chevalet", Decor2.chevalet(), Vector2i(6, 19))
			l = [ajouter(["objet/chevalet"], Vector2(X_CHEVALET, Y_DECOR_DATE + 4), 0.0, true)]
		elif j == "potelets":
			_enregistrer_decor("objet/potelet", Decor2.potelet(), Vector2i(1, 15))
			for px in X_POTELETS:
				l.append(ajouter(["objet/potelet"], Vector2(px, Y_DECOR_DATE + 6), 0.0, true))
		elif j == "coupe_du_monde":
			l = _poser_drapeaux()
		elif j == "double_affichage":
			l = _poser_etiquettes_euro()
		elif j == "euro_arrivee":
			l = _poser_affiche_tabac()
		elif j == "file_distributeur":
			l = _poser_file_distributeur()
		_vd_noeuds[j] = l
	# Gazette : ligne néon et parabole
	if media != null:
		var ligne := ""
		if voulus.has("ligne_fr"):
			ligne = "GAZETTE.FR"
		elif voulus.has("ligne_3615"):
			ligne = "3615 GAZETTE"
		if ligne != "":
			_enregistrer_decor("decor/ligne_" + ligne.to_lower().replace(" ", "_").replace(".", "_"), Decor.ligne_neon(ligne), Vector2i.ZERO)
		if voulus.has("parabole"):
			_enregistrer_decor("objet/parabole", Decor.parabole(), Vector2i(6, 11))
		media.set("ligne_neon", "" if ligne == "" else "decor/ligne_" + ligne.to_lower().replace(" ", "_").replace(".", "_"))
		media.set("parabole", voulus.has("parabole"))


func variantes_actives() -> PackedStringArray:
	return _vd_actives


## Enregistre une image du thème (idempotent) et lance ses variantes nuit / orage en tâche de fond (A11 : pas de
## conversion à la première nuit) ; le préchauffage des textures la prend en charge.
func _enregistrer_decor(nom: String, img: Image, origine: Vector2i) -> void:
	if GrillePixel.existe(nom):
		return
	GrillePixel.enregistrer(nom, img, origine)
	_taches_variantes([[nom, GrillePixel.image(nom)]])
	_mettre_en_prechauffe()


## Dimensions de la façade du bâtiment i (rectangle du monde) ; (bx, haut) = coin haut gauche de l'image.
func _coin_batiment(i: int) -> Vector2i:
	return Vector2i(int(BATIMENTS[i][0]), SOL - GrillePixel.taille("rue/batiment_%d" % i).y)


## Affiche du panneau 4 × 3 du pignon (thème « 1990 ») : un accessoire posé sur le cadre vide.
func _poser_affiche(id: String) -> Array:
	var ib := -1
	for i in BATIMENTS.size():
		if bool(BATIMENTS[i][1].get("aveugle", false)) and bool(_cfg_batiment(i).get("panneau", false)):
			ib = i
	if ib < 0:
		return []
	_enregistrer_decor("decor/" + id, Decor2.affiche(id) if id in Decor2.AFFICHES else Decor.affiche(id), Vector2i.ZERO)
	var cfg := _cfg_batiment(ib)
	var h_toit: int = int(cfg.get("h_toit", 54 if str(cfg.get("toit", "ardoise")) in ["ardoise", "tuiles"] else (24 if str(cfg.get("toit", "")) == "plat" else 66)))
	var p: Vector2i = _coin_batiment(ib) + Facades.affiche_dans_image(cfg, h_toit)
	return [ajouter(["decor/" + id], Vector2(p), 0.0, true)]


## Coupe du monde (07/1998) : petits drapeaux tricolores sur le rebord d'une fenêtre par immeuble, guirlandes de
## fanions entre deux paires de lampadaires.
func _poser_drapeaux() -> Array:
	_enregistrer_decor("objet/drapeau", Decor.drapeau(), Vector2i(0, 11))
	var l: Array = []
	for i in [1, 3, 5, 7, 9, 11, 12]:
		var nom := "rue/batiment_%d" % i
		for r: Rect2i in fenetres(nom):
			if r.size == Facades.FEN:
				var c := _coin_batiment(i)
				l.append(ajouter(["objet/drapeau"], Vector2(c.x + r.position.x + r.size.x - 9, c.y + r.position.y + r.size.y - 6), 0.0, true))
				break
	for paire in FANIONS:
		var largeur: int = int(paire[1]) - int(paire[0])
		var nom_f := "decor/fanions_%d" % largeur
		_enregistrer_decor(nom_f, Decor.fanions(largeur), Vector2i.ZERO)
		l.append(ajouter([nom_f], Vector2(int(paire[0]), SOL - 86), 0.0, true))
	return l


## Double affichage F / € (1999-2001) : une étiquette dans la vitrine de chaque boutique.
func _poser_etiquettes_euro() -> Array:
	_enregistrer_decor("objet/etiquette_euro", Decor.etiquette_euro(), Vector2i.ZERO)
	var l: Array = []
	for i in BATIMENTS.size():
		if str(_cfg_batiment(i).get("rdc", "")) != "boutique":
			continue
		for r: Rect2i in fenetres("rue/batiment_%d" % i):
			if r.size.y == 38:
				var c := _coin_batiment(i)
				l.append(ajouter(["objet/etiquette_euro"], Vector2(c.x + r.position.x + r.size.x - 9, c.y + r.position.y + 5), 0.0, true))
				break
	return l


## 12/2001 : l'affiche « € » (sachets de pièces) dans la vitrine du tabac.
func _poser_affiche_tabac() -> Array:
	_enregistrer_decor("objet/affiche_tabac_euro", Decor.affiche_tabac_euro(), Vector2i.ZERO)
	for i in BATIMENTS.size():
		if str(BATIMENTS[i][1].get("enseigne", "")) != "TABAC":
			continue
		for r: Rect2i in fenetres("rue/batiment_%d" % i):
			if r.size.y == 38:
				var c := _coin_batiment(i)
				return [ajouter(["objet/affiche_tabac_euro"], Vector2(c.x + r.position.x + 6, c.y + r.position.y + 8), 0.0, true)]
	return []


## 01/2002 : une file de trois passants immobiles devant le distributeur de la banque.
func _poser_file_distributeur() -> Array:
	var l: Array = []
	var qui := ["passant_2", "passant_1", "passant_3"]
	for k in FILE_DISTRIBUTEUR.size():
		var p := ajouter_passant(qui[k], FILE_DISTRIBUTEUR[k], 1, 0.0, PIEDS + k)
		p.set("arrete", true)
		l.append(p)
	return l


## Configuration finale du bâtiment i : celle de BATIMENTS, puis les champs du thème, puis ceux des variantes datées.
func _cfg_batiment(i: int) -> Dictionary:
	var cfg: Dictionary = (BATIMENTS[i][1] as Dictionary).duplicate()
	var cle := str(BATIMENTS[i][0])
	for src: Dictionary in [_theme_table.get("batiments", {}), _date_bat]:
		if src.has(cle):
			for k in src[cle]:
				if src[cle][k] == null:
					cfg.erase(k)
				else:
					cfg[k] = src[cle][k]
	return cfg


## Opérations de la couche « Batiments » (façades, neige, fenêtres allumées la nuit) : refaites à neuf par
## _reconstruire_batiments quand une façade change. Mêmes opérations, même ordre qu'avant le lot 09 (thème « 1980 »).
func _remplir_batiments() -> void:
	_couche_batiments.ops.clear()
	var ordre: Array = []
	for i in BATIMENTS.size():
		if not BATIMENTS[i][1].has("retour"):
			ordre.append(i)
	for i in BATIMENTS.size():
		if BATIMENTS[i][1].has("retour"):
			ordre.append(i)
	for i in ordre:
		var nom2 := "rue/batiment_%d" % i
		var bx: int = BATIMENTS[i][0]
		_couche_batiments.image(nom2, Vector2i(bx, SOL - 1))
		_couche_batiments.image("neige/" + nom2, Vector2i(bx, SOL - 1), 0, "hiver")
		_allumer(_couche_batiments, fenetres(nom2), Vector2i(bx, SOL - GrillePixel.taille(nom2).y), 0.35, 700 + i)


## Lot 09-V : habille la rue selon une table de thème (ThemeDecor.table). Clés lues : « batiments » (par x gauche de
## BATIMENTS, remplacements de champs de la configuration de Facades.batiment ; null = champ retiré), et, lot 12,
## « banque » ({"porte": "vitree", "caisson": true}), « distributeur » (« gris »), « combine » (« sans_fil »),
## « voitures » ({modèle d'origine: modèle du thème}). Table vide (thème « 1980 ») : la rue d'origine, régénérée à
## l'identique (graines fixes). Les ombres d'auvent du sol, posées à la construction, ne suivent pas un changement
## d'auvent (non utilisé à ce jour).
func appliquer_theme(table: Dictionary) -> void:
	_theme_table = table
	_reconstruire_batiments()
	_regenerer_banque(table.get("banque", {}))
	_regenerer_gazette(table.get("gazette", {}))
	_regler_objets_theme(table)
	_regler_voitures_theme()


## Refait les façades dont la configuration finale (thème + variantes datées) a changé depuis la dernière construction.
func _reconstruire_batiments() -> void:
	var nouvelles: Array = []
	var refait := false
	for i in BATIMENTS.size():
		var cfg := _cfg_batiment(i)
		var change: bool = cfg != (BATIMENTS[i][1] as Dictionary)
		var sig := str(cfg) if change else ""
		if sig == str(_sig_bat.get(i, "")):
			continue
		refait = true
		_sig_bat[i] = sig
		var nom := "rue/batiment_%d" % i
		var r: Dictionary = Facades.batiment(cfg)
		var img: Image = r["image"]
		var o := Vector2i(0, img.get_height() - 1)
		_poser(nom, r, o)
		_auvents[nom] = r["auvent"]
		GrillePixel.enregistrer("neige/" + nom, neige_sur(img), o)
		nouvelles.append([nom, img])
		nouvelles.append(["neige/" + nom, GrillePixel.image("neige/" + nom)])
		_prechauffe_vu.erase(nom)
		_prechauffe_vu.erase("neige/" + nom)
	if not refait:
		return
	_taches_variantes(nouvelles)
	_mettre_en_prechauffe()
	_remplir_batiments()
	redessiner_tout()


## La banque du thème (porte vitrée, enseigne en caisson) ; mêmes dimensions et mêmes ancres que celle de 1984.
func _regenerer_banque(opts: Dictionary) -> void:
	var sig := str(opts) if not opts.is_empty() else ""
	if sig == _sig_banque:
		return
	_sig_banque = sig
	var r: Dictionary = Edifices.banque(91, opts)
	var img: Image = r["image"]
	var o := Vector2i(Edifices.BANQUE.x / 2, Edifices.BANQUE.y - 1)
	_poser("rue/banque", r, o)
	GrillePixel.enregistrer("neige/rue/banque", neige_sur(img), o)
	_taches_variantes([["rue/banque", img], ["neige/rue/banque", GrillePixel.image("neige/rue/banque")]])
	_prechauffe_vu.erase("rue/banque")
	_prechauffe_vu.erase("neige/rue/banque")
	_mettre_en_prechauffe()
	redessiner_tout()


## La Gazette du thème (écran plat) ; mêmes dimensions et mêmes ancres.
static var _sig_gazette := ""


func _regenerer_gazette(opts: Dictionary) -> void:
	var sig := str(opts) if not opts.is_empty() else ""
	if sig == _sig_gazette:
		return
	_sig_gazette = sig
	var g: Dictionary = Edifices.gazette(93, opts)
	var img: Image = g["image"]
	var o := Vector2i(Edifices.GAZETTE.x / 2, Edifices.GAZETTE.y - 1)
	_poser("rue/gazette", g, o)
	GrillePixel.enregistrer("neige/rue/gazette", neige_sur(img), o)
	_taches_variantes([["rue/gazette", img], ["neige/rue/gazette", GrillePixel.image("neige/rue/gazette")]])
	_prechauffe_vu.erase("rue/gazette")
	_prechauffe_vu.erase("neige/rue/gazette")
	_mettre_en_prechauffe()
	redessiner_tout()


## Distributeur gris et combiné sans fil du thème (la banque lit objet_theme).
func _regler_objets_theme(table: Dictionary) -> void:
	_objets_theme = {}
	if str(table.get("distributeur", "")) == "gris":
		_enregistrer_decor("edifice/distributeur_gris", Decor.distributeur_gris(), Vector2i.ZERO)
		_objets_theme["distributeur"] = "edifice/distributeur_gris"
	elif str(table.get("distributeur", "")) == "couleur":
		_enregistrer_decor("edifice/distributeur_couleur", Decor2.distributeur_couleur(), Vector2i.ZERO)
		_objets_theme["distributeur"] = "edifice/distributeur_couleur"
	if str(table.get("combine", "")) == "sans_fil":
		_enregistrer_decor("objet/combine_sans_fil", Decor.combine_sans_fil(), Vector2i(3, 13))
		_objets_theme["combine"] = "objet/combine_sans_fil"
	redessiner_tout()


## Nom d'image d'un objet selon le thème (« distributeur », « combine ») ; defaut si le thème n'en change pas.
func objet_theme(cle: String, defaut: String) -> String:
	return str(_objets_theme.get(cle, defaut))


## Modèles des voitures de base (index 0 à 3 de `voitures`) selon le thème : {"4l": "berline_1995"}.
func _regler_voitures_theme() -> void:
	var carte: Dictionary = (_theme_table.get("voitures", {}) as Dictionary).merged(_date_modeles, true)
	for i in mini(VOITURES_BASE.size(), voitures.size()):
		var m := str(carte.get(VOITURES_BASE[i], VOITURES_BASE[i]))
		if str(voitures[i].get("modele")) != m:
			_enregistrer_voiture(m)
			voitures[i].set("modele", m)
			voitures[i].queue_redraw()
	# Voiture garée devant la maison : « voiture_garee » du thème, sinon le modèle de la 205 selon les variantes datées
	if voiture_maison != null:
		var g := str(_theme_table.get("voiture_garee", _date_modeles.get("205", "205")))
		if str(voiture_maison.get("modele")) != g:
			_enregistrer_voiture(g)
			voiture_maison.set("modele", g)
			voiture_maison.queue_redraw()

## Ajoute à la file de préchauffage les textures (jour, nuit, orage) des images apparues depuis le dernier appel.
func _mettre_en_prechauffe() -> void:
	for n in GrillePixel.noms():
		if not _prechauffe_vu.has(n):
			_prechauffe_vu[n] = true
			for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
				_prechauffe.append([n, v])


## Crée les textures en attente, dans un budget de temps par image (A11 : aucune texture créée en direct à la
## première nuit ni au premier orage). Une variante pas encore calculée par une tâche de fond attend la tâche.
func _prechauffer() -> void:
	if _prechauffe.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	var attente: Array = []
	var i := 0
	while i < _prechauffe.size() and Time.get_ticks_usec() - t0 < BUDGET_PRECHAUFFE_US:
		var p: Array = _prechauffe[i]
		i += 1
		if not GrillePixel.existe(p[0]) or GrillePixel.texture_prete(p[0], p[1]):
			continue
		if not GrillePixel.variante_prete(p[0], p[1]) and not _taches.is_empty():
			attente.append(p)
			continue
		GrillePixel.texture(p[0], p[1])
	_prechauffe = attente + _prechauffe.slice(i)


## Immeubles de fond (générés en tâche de fond) : posés quand toutes leurs images sont prêtes.
func _construire_fond() -> void:
	if _fond_pret:
		return
	for i in FONDS.size():
		if not GrillePixel.existe("rue/fond_%d" % i):
			return
	_fond_pret = true
	for i in FONDS.size():
		var nom := "rue/fond_%d" % i
		var x: int = FONDS[i][0]
		_fond.image(nom, Vector2i(x, SOL - 1))
		_fond.image("neige/" + nom, Vector2i(x, SOL - 1), 0, "hiver")
		_allumer(_fond, fenetres(nom), Vector2i(x, SOL - GrillePixel.taille(nom).y), 0.2, 600 + i)
	_fond.queue_redraw()


func _batiment(chemin: String, image: String, x: int) -> Node2D:
	var b := Node2D.new()
	b.set_script(load(chemin))
	b.set("rue", self)
	b.set("image_nom", image)
	b.position = Vector2(x, SOL)
	add_child(b)
	_dessinables.append(b)
	return b


func _voiture(modele: String, x: float, y: int, vitesse: float, sens: int) -> Node2D:
	var v := Node2D.new()
	v.set_script(load("res://scripts/ville/voiture.gd"))
	v.set("rue", self)
	v.set("modele", modele)
	v.set("vitesse", vitesse)
	v.set("sens", sens)
	v.set("x_monde", x)
	v.position.y = y
	trafic.add_child(v)
	_dessinables.append(v)
	return v


## Ajoute une figurine qui marche sur le trottoir (qui : gerard, passant_1..3, voisins de docs/15).
func ajouter_passant(qui: String, x: float, sens: int, vitesse: float, y := PIEDS) -> Node2D:
	Voisins.enregistrer(qui)
	var p := Node2D.new()
	p.set_script(load("res://scripts/ville/passant.gd"))
	p.set("rue", self)
	p.set("qui", qui)
	p.set("vitesse", vitesse)
	p.set("sens", sens)
	p.set("x_monde", x)
	p.position.y = y
	trafic.add_child(p)
	_dessinables.append(p)
	return p


## Accessoire des séquences (images animées à cadence im/s), au-dessus de la rue ou dans le trafic.
func ajouter(images: Array, pos: Vector2, cadence := 0.0, dans_la_rue := false) -> Node2D:
	var a := Node2D.new()
	a.set_script(load("res://scripts/ville/accessoire.gd"))
	a.set("rue", self)
	a.set("images", images)
	a.set("cadence", cadence)
	a.set("pos", pos)
	(trafic if dans_la_rue else effets).add_child(a)
	_dessinables.append(a)
	return a


func oublier(n: Node) -> void:
	_dessinables.erase(n)


func _arbre(i: int) -> void:
	var a := _mobile("Arbre%d" % i)
	a.position = Vector2(ARBRES[i][0], SOL - 1)
	_arbres.append([a, "rue/arbre_m%d_" % ARBRES[i][1]])


func _allumer(c: Couche, liste: Array, coin: Vector2i, part: float, graine: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	for f in liste:
		var r: Rect2i = f
		if part >= 1.0 or rng.randf() < part:
			c.rect(Rect2i(coin + r.position, r.size), "lumiere", "nuit")


func _couche(n: String) -> Couche:
	var c := Couche.new()
	c.name = n
	c.rue = self
	add_child(c)
	_couches.append(c)
	_dessinables.append(c)
	return c


func _mobile(n: String) -> Mobile:
	var m := Mobile.new()
	m.name = n
	m.rue = self
	add_child(m)
	_dessinables.append(m)
	return m


# --- Variantes et dessin --------------------------------------------------------------------------------------

## Variantes à dessiner, dans l'ordre, avec leur alpha : [[variante, alpha], …].
func variantes() -> Array:
	return _variantes


## Règle le mélange jour / nuit et l'orage (valeurs quantifiées ; redessin seulement si elles changent).
func regler_ciel(nuit_v: float, orage_v: float) -> void:
	var m := roundf(clampf(nuit_v, 0.0, 1.0) * QUANTUM) / QUANTUM
	var o := roundf(clampf(orage_v, 0.0, 1.0) * QUANTUM) / QUANTUM
	if m == melange and o == orage:
		return
	melange = m
	orage = o
	var v: Array = []
	if m < 1.0 and o < 1.0:
		v.append([PalettePixel.JOUR, 1.0])
	if o > 0.0 and m < 1.0:
		v.append([PalettePixel.ORAGE, o if not v.is_empty() else 1.0])
	if m > 0.0:
		v.append([PalettePixel.NUIT, m if not v.is_empty() else 1.0])
	_variantes = v
	redessiner_tout()
	_maj_lumieres()


func redessiner_tout() -> void:
	for d in _dessinables:
		if is_instance_valid(d):
			d.queue_redraw()


## Variante dominante (contrôles) : "jour", "nuit" ou "orage".
func variante_nom() -> String:
	if melange >= 1.0:
		return "nuit"
	if orage >= 1.0:
		return "orage"
	return "jour" if melange == 0.0 and orage == 0.0 else "fondu"


func image(ci: CanvasItem, nom: String, pos: Vector2i, alpha := 1.0) -> void:
	if not GrillePixel.existe(nom):
		return
	var o := Vector2(pos - GrillePixel.origine(nom))
	for v in _variantes:
		ci.draw_texture(GrillePixel.texture(nom, v[0]), o, Color(Color.WHITE, v[1] * alpha))


## Partie src d'une image, coin haut gauche en pos (bustes aux fenêtres).
func image_region(ci: CanvasItem, nom: String, pos: Vector2i, src: Rect2i, alpha := 1.0) -> void:
	if not GrillePixel.existe(nom):
		return
	for v in _variantes:
		ci.draw_texture_rect_region(GrillePixel.texture(nom, v[0]), Rect2(pos, src.size), Rect2(src), Color(Color.WHITE, v[1] * alpha))


func rect(ci: CanvasItem, r: Rect2i, couleur: String, alpha := 1.0) -> void:
	for v in _variantes:
		ci.draw_rect(Rect2(r), PalettePixel.couleur_alpha(couleur, v[1] * alpha, v[0]))


## Couleur émissive (identique dans toutes les variantes) : un seul passage.
func emissif(ci: CanvasItem, r: Rect2i, couleur: String, alpha := 1.0) -> void:
	ci.draw_rect(Rect2(r), PalettePixel.couleur_alpha(couleur, alpha))


## Lumière « nuit seulement » (vitres allumées) : variante nuit, alpha = melange × part.
func lumiere_nuit(ci: CanvasItem, r: Rect2i, part := 1.0) -> void:
	if melange > 0.0:
		ci.draw_rect(Rect2(r), PalettePixel.couleur_alpha("lumiere", melange * part, PalettePixel.NUIT))


func _maj_lumieres() -> void:
	if _lumieres != null:
		_lumieres.visible = lumieres_visibles and melange > 0.0
		_lumieres.modulate = Color(Color.WHITE, melange)


func afficher_lumieres(v: bool) -> void:
	lumieres_visibles = v
	_maj_lumieres()


# --- Saisons, météo -----------------------------------------------------------------------------------------

## Saison (été = référence) et année (variantes d'époque).
func regler_saison(mois: int, p_annee: int) -> void:
	var s := "ete"
	if mois == 12 or mois <= 2:
		s = "hiver"
	elif mois <= 5:
		s = "printemps"
	elif mois >= 9:
		s = "automne"
	annee = p_annee
	if s != saison:
		saison = s
		_maj_arbres()
		redessiner_tout()
	_meteo.neige = s == "hiver"
	for b in [maison, banque, media]:
		b.set("annee", p_annee)
		b.set("hiver", s == "hiver")
		b.queue_redraw()


func regler_pluie(v: bool) -> void:
	_meteo.pluie = v
	_meteo.queue_redraw()


## Arbres de la saison du moment (chaque arbre arrive avec ses 4 saisons : jamais de feuillage d'été en hiver,
## A3 ; tant que la tâche de fond n'a pas fini, l'arbre n'est pas dessiné).
func _maj_arbres() -> void:
	for a in _arbres:
		(a[0] as Mobile).poser([[a[1] + "%d_%s" % [_arbre_image, saison], Vector2i.ZERO]])
	_premier_plan.poser([["rue/premier_plan_%d_%s" % [_arbre_image, saison], Vector2i(0, -585)]])


# --- Animation ----------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	_placer_plans()
	_fondu_premier_plan(delta)
	if not _taches.is_empty() and _recolter():
		_construire_fond()
		_mettre_en_prechauffe()
		redessiner_tout()
	_prechauffer()
	if not anime:
		return
	_meteo.avancer(delta)
	_animer_feuilles(delta)
	_nuage_t += delta
	if _nuage_t >= 1.4:
		_nuage_t -= 1.4
		for i in _nuages_x.size():
			_nuages_x[i] += 1.0
			if _nuages_x[i] > DROITE + 900:
				_nuages_x[i] = GAUCHE - 900
	_arbre_t += delta
	if _arbre_t >= 1.0:
		_arbre_t -= 1.0
		_arbre_image = 1 - _arbre_image
		_maj_arbres()
	var phares: Array = []
	if melange > 0.0:
		for v in voitures:
			phares.append(v.call("point_phare"))
	_halos_phares.centres = phares
	_halos_phares.queue_redraw()


## Plans en parallaxe (nuages 0,1 ; skyline 0,15) et arbre de premier plan contre le bord droit de la vue.
func _placer_plans() -> void:
	var cx := vue.get_center().x
	for i in _nuages.size():
		var n: Node2D = _nuages[i]
		var x := roundi(_nuages_x[i] + cx * 0.9)
		if n.position.x != x:
			n.position.x = x
	if _skyline != null:
		var sx := roundi(cx * 0.85)
		if _skyline.position.x != sx:
			_skyline.position.x = sx
	var p := Vector2(int(vue.end.x) - PREMIER_PLAN_MARGE, 495)
	if _premier_plan.position != p:
		_premier_plan.position = p
	_premier_plan.visible = not mode_titre


## M1 (recette PX1-bis) : l'arbre de premier plan n'apparaît jamais d'un coup (« Jouer » rapide avant la fin de sa
## tâche de fond, sortie de l'écran titre) : fondu de PREMIER_PLAN_FONDU_S dès que son image est prête, par pas
## de 1/PREMIER_PLAN_PAS ; retiré tout de suite en mode titre.
func _fondu_premier_plan(delta: float) -> void:
	var pret := GrillePixel.existe("rue/premier_plan_%d_%s" % [_arbre_image, saison])
	if mode_titre or not pret:
		_premier_plan_alpha = 0.0
	else:
		_premier_plan_alpha = move_toward(_premier_plan_alpha, 1.0, delta / PREMIER_PLAN_FONDU_S)
	var a := floorf(_premier_plan_alpha * PREMIER_PLAN_PAS) / PREMIER_PLAN_PAS
	if _premier_plan.modulate.a != a:
		_premier_plan.modulate.a = a


## Alpha affiché de l'arbre de premier plan (contrôles M1).
func premier_plan_alpha() -> float:
	return _premier_plan.modulate.a if _premier_plan.visible else 0.0


func _animer_feuilles(delta: float) -> void:
	var visibles := saison in ["automne", "ete"]
	for f in _feuilles:
		var m: Mobile = f[0]
		m.visible = visibles
		f[3] += delta
		if f[2] <= 0.0 or f[2] > SOL + 10:
			f[1] = _premier_plan.position.x - _rng.randi_range(45, 390)
			f[2] = _rng.randi_range(60, 165)
		f[1] -= (14.0 + 6.0 * sin(f[3] * 1.7)) * delta
		f[2] += (10.0 + 7.0 * sin(f[3] * 2.3)) * delta
		m.position = Vector2(int(f[1] + 4.0 * sin(f[3] * 2.0)), int(f[2]))
		m.poser([["rue/feuille_%d" % (int(f[3] * 3.0) % 2), Vector2i.ZERO]])


## Pose déterministe pour les captures (nuages, Gérard, feuilles).
func preparer_capture() -> void:
	for i in _nuages_x.size():
		_nuages_x[i] = float(GAUCHE + i * 420 + [0, 40, -30, 60, 10, -50, 30, 0, 20][i])
	if gerard != null:
		gerard.call("poser_capture", 66.0, 1)
	_arbre_image = 0
	_maj_arbres()
	_placer_plans()
	var poses_f := [Vector2(-105, 225), Vector2(-255, 318), Vector2(-375, 180)]
	for i in _feuilles.size():
		var fe: Array = _feuilles[i]
		fe[1] = _premier_plan.position.x + poses_f[i].x
		fe[2] = poses_f[i].y
		fe[3] = i * 2.1


func figurines_planche() -> Array:
	return ["gerard", "tata", "matelas", "jeanmi", "lopez", "lefranc", "morel", "passant_1", "passant_2", "passant_3"]
