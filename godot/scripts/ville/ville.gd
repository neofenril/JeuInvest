extends Node2D
## « Ma rue » en pixel art (lot PX1, docs/16 §9) : la rue de briques de PX0 quater, plus large que l'écran.
## La rue (scripts/ville/rue.gd) est rendue dans le SubViewport d'une VuePixel plein écran, dans un CanvasLayer
## sous le HUD : 540 px d'art de haut sur tous les écrans, rendue à N entier ≥ 2 puis réduite (§2.3).
## La caméra glisse vers le bâtiment qui parle (viser, aller_vers) puis revient ; le joueur fait défiler la rue
## (glisser, molette, flèches ← →, inertie courte). La ville ne calcule rien : elle lit Partie et montre.
## API conservée : lot_px1 §2.1 ; ajouts : §2.2.

signal batiment_touche(id: String)
signal camera_bougee

const RUE := preload("res://scripts/ville/rue.gd")
const PERSONNAGES := ["gerard", "tata", "matelas", "jeanmi", "lopez", "lefranc", "morel", "passant_1", "passant_2", "passant_3"]
const CYCLE := 60.0
const SEUIL_TOUCHER := 14.0
const HAUT_MAISON := 140.0               # haut de la cheminée (144) moins une marge
const INERTIE_MAX_S := 0.35
const BAS_MAX := 504.0                   # bas du rectangle libre au plus (haut de la frise à 1080p)
const PORTE_VISIBLE_MIN := 8.0           # px d'art de porte visibles pour que les pièces en partent (porte_ecran)
## D7 (lot 02, à l'essai, réversible) : temps qui tourne (hors pause, hors saut, hors séquence) et rue non touchée
## depuis RETOUR_AUTO_S secondes → la caméra revient seule à la maison en RETOUR_DUREE_S. 0 = jamais.
const RETOUR_AUTO_S := 10.0
const RETOUR_DUREE_S := 0.8

var anime := true
var facteur_trafic := 1.0
var interactif := false
var mode_titre := false
var phase := 0.12
var nuit := 0.0
var krach := 0.0
var gel := 0.0
var signal_t := -1.0                     # compatibilité (le signal est un accessoire des séquences)
var pluie: bool = false:
	set(v):
		pluie = v
		if rue != null:
			rue.call("regler_pluie", v)
var camera: Camera2D
var maison: Batiment
var media: Batiment
var banque: Batiment
var voiture_maison: Node2D
var potelet: Node2D
var passants: Array = []
var _voitures: Array = []
var vue: VuePixel
var rue: Node2D

var _calque: CanvasLayer
var _libre := Rect2(0, 0, 1920, 1080)
var _cx := 114.0
var _cy := 0.0
var _haut := HAUT_MAISON
var _repos_cx := 114.0
var _repos_auto := true
var _avant := NAN
var _vise := false
var _cam_tween: Tween
var _appui := false
var _appui_pos := Vector2.ZERO
var _glisse := false
var _vitesse_glisse := 0.0
var _inertie := 0.0
var _frein := 0.0
var _survol: Batiment = null
var _humeur := 1
var _calme := 0.0                        # secondes de temps qui tourne sans toucher la rue (D7)
var _controle := false
var _theme := "1980"                  # thème du décor appliqué (lot 09-V)
var _theme_voulu := ""                # thème demandé pendant une séquence animée : appliqué à sa fin


func _ready() -> void:
	_calque = CanvasLayer.new()
	_calque.name = "CalqueRue"
	_calque.layer = -5
	add_child(_calque)
	vue = VuePixel.new()
	vue.mode_reduction = true
	_calque.add_child(vue)
	rue = Node2D.new()
	rue.set_script(RUE)
	vue.monde.add_child(rue)
	camera = vue.camera
	maison = rue.get("maison")
	banque = rue.get("banque")
	media = rue.get("media")
	voiture_maison = rue.get("voiture_maison")
	potelet = rue.get("potelet")
	passants = rue.get("passants")
	_voitures = rue.get("voitures")
	vue.vue_change.connect(_recalculer)
	_recalculer()
	_controle = "--controle" in OS.get_cmdline_user_args()
	# D10 (lot 04) : la ville suit seule l'humeur de Sylvie et les traces des cartes
	var p := get_node_or_null("/root/Partie")
	if p != null:
		p.connect("partie_commencee", _foyer_change)
		p.connect("mois_passe", _foyer_change_res)
		p.connect("modale_fermee", _foyer_change_res)
		p.connect("modale_fermee", _passage_ferme)


# =====================================================================
# Temps : jour / nuit, orage, gel, trafic
# =====================================================================

func _process(delta: float) -> void:
	_passage_en_attente()                     # amorce `_chap_ref` dès la première image d'une partie (A5)
	if _theme_voulu != "" and not _sequence_animee() and not _passage_en_attente():
		regler_theme(_theme_voulu)
	if anime and not mode_titre:
		phase = fmod(phase + delta / CYCLE, 1.0)
	var jc := _jour_couchant(phase)
	nuit = 1.0 - jc.x
	rue.call("regler_ciel", nuit, krach)
	vue.teinter(Color.WHITE.lerp(PalettePixel.couleur("gel"), clampf(gel, 0.0, 1.0) * 0.35))
	var cible := 0.0
	if mode_titre:
		cible = 1.0
	elif anime:
		cible = Partie.facteur_trafic(maxi(1, Partie.vitesse))
	var rythme := Donnees.charger("rythme")
	var transition := maxf(0.05, float(rythme.get("transition_trafic_s", 0.6)))
	var plus_rapide: float = float(rythme["trafic"].max())
	facteur_trafic = move_toward(facteur_trafic, cible, delta * plus_rapide / transition)
	rue.set("facteur", facteur_trafic)
	rue.set("anime", anime)
	rue.set("mode_titre", mode_titre)
	maison.set("anime", anime)
	media.set("anime", anime)
	if _inertie != 0.0:
		_cx += _inertie * delta
		_inertie = move_toward(_inertie, 0.0, _frein * delta)
		_repos_cx = _cx
		_appliquer()
		_repos_cx = _cx
	_retour_auto(delta)


## D7 : retour automatique de la caméra à la maison (voir RETOUR_AUTO_S). Le compteur n'avance que pendant que
## le temps tourne ; il repart de zéro à chaque toucher de la rue (glisser, molette, flèches, étiquette).
func _retour_auto(delta: float) -> void:
	if RETOUR_AUTO_S <= 0.0 or mode_titre or not interactif or _appui or not _temps_tourne():
		return
	if a_la_maison():
		_calme = 0.0
		return
	if _cam_tween != null and _cam_tween.is_valid():
		return
	_calme += delta
	if _calme >= RETOUR_AUTO_S:
		if _controle:
			print("RUE camera retour apres=%.1f glissement=%.1f" % [_calme, RETOUR_DUREE_S])
		_calme = 0.0
		plonger_vers_maison(RETOUR_DUREE_S)


## Le temps tourne pour le joueur : vitesse > 0, hors saut, partie en cours, sans modale ni fenêtre qui bloque.
func _temps_tourne() -> bool:
	return Partie.vitesse > 0 and not Partie.saut_actif and not Partie.bloquee and Partie.etat != null \
		and Partie.etat.modale.is_empty() and Partie.etat.fin == ""


## Vrai si la caméra est au repos sur la maison (position automatique, ou ramenée à la main au même endroit).
func a_la_maison() -> bool:
	if _vise:
		return false
	return _repos_auto or absf(_cx - clampf(_cx_pour(maison.position.x), bornes_rue().x, bornes_rue().y)) < 1.0


## Secondes de temps qui tourne depuis le dernier toucher de la rue (contrôles D7).
func calme() -> float:
	return _calme


## (jour, couchant) selon la phase du cycle.
static func _jour_couchant(p: float) -> Vector2:
	if p < 0.5:
		return Vector2(1, 0)
	if p < 0.6:
		var k := (p - 0.5) / 0.1
		return Vector2(1.0 - k, sin(k * PI))
	if p < 0.85:
		return Vector2(0, 0)
	if p < 0.95:
		var k2 := (p - 0.85) / 0.1
		return Vector2(k2, sin(k2 * PI) * 0.6)
	return Vector2(1, 0)


## Lot 09-V : thème du décor (tranche de 10 ans), valable au démarrage et en cours de partie. Sans effet si c'est le
## thème actuel ; la rue n'est refaite que si le thème change, et jamais pendant une séquence animée (appliqué à sa fin).
func regler_theme(id: String) -> void:
	if id == _theme and _theme_voulu == "":
		_noter_chapitre()
		return
	if _sequence_animee() or _passage_en_attente():
		_theme_voulu = id
		return
	_theme_voulu = ""
	_noter_chapitre()
	if id == _theme:
		return
	_theme = id
	rue.call("appliquer_theme", ThemeDecor.table(id))
	_maj_variantes()
	if _controle:
		print("THEME %s" % id)


## Lot 12-F (A1, A5) : une carte de passage de chapitre est attendue et pas encore ouverte : le décor ne change pas ; il change
## quand la porte de la maison est ouverte (la carte s'ouvre), sous son voile. Le moteur change de chapitre (`etat.chapitre`)
## AVANT de poser la modale « passage » : on ne lit donc pas la modale, on compare le chapitre de la partie à celui du dernier
## décor appliqué (`_chap_ref`). Une partie nouvelle ou chargée (autre objet `etat`) ne diffère jamais ; un chapitre sans bloc
## « passage » (bascule silencieuse) non plus ; une carte déjà fermée (`_passage_clos`) non plus.
var _etat_ref: Object = null
var _chap_ref := ""
var _passage_clos := false


func _passage_en_attente() -> bool:
	var e: EtatPartie = Partie.etat
	if e == null:
		return false
	if e != _etat_ref:
		_etat_ref = e
		_chap_ref = e.chapitre
		_passage_clos = false
		return false
	if e.chapitre == _chap_ref:
		return false
	if not (Donnees.infos_chapitre(e.chapitre).get("passage", null) is Dictionary) or _passage_clos:
		return false
	return maison == null or int(maison.get("porte_ouverte")) < 3


## Le décor du chapitre en cours est en place : plus de carte de passage à attendre.
func _noter_chapitre() -> void:
	if Partie.etat != null and Partie.etat == _etat_ref:
		_chap_ref = Partie.etat.chapitre
		_passage_clos = false


func _passage_ferme(_r: Dictionary) -> void:
	if Partie.etat != null and Partie.etat == _etat_ref and Partie.etat.chapitre != _chap_ref:
		_passage_clos = true

func theme_actuel() -> String:
	return _theme


## Une séquence (vedette) a posé des accessoires d'effets dans la rue.
func _sequence_animee() -> bool:
	var e: Node = rue.get("effets")
	return e != null and e.get_child_count() > 0


## Saison et époque selon le mois du jeu.
func regler_mois(mois: int, annee: int) -> void:
	rue.call("regler_saison", mois, annee)


# =====================================================================
# Caméra
# =====================================================================

## Rectangle libre (laissé par le HUD) en px d'art, dans la vue.
func _libre_art() -> Rect2:
	var a := vue.art_par_virtuel()
	return Rect2(_libre.position * a, _libre.size * a)


## y de la caméra pour que « haut » (px d'art du monde) soit sous le haut du rectangle libre, le sol
## restant au-dessus de son bas.
func _cy_pour(haut: float) -> float:
	var la := _libre_art()
	var y_bas := clampf(haut - 4.0 + la.size.y, RUE.SOL + 4.0, BAS_MAX)
	return y_bas - la.end.y


## x du centre de la vue qui met x_monde au milieu du rectangle libre.
func _cx_pour(x_monde: float) -> float:
	var la := _libre_art()
	return x_monde - la.get_center().x + vue.taille_vue().x / 2.0


## Accesseur public de _cx_pour (lot 03, D10) : même calcul, pour les séquences, tests et captures.
func cx_pour(x_monde: float) -> float:
	return _cx_pour(x_monde)


## x mini et maxi du centre de la vue (px d'art).
func bornes_rue() -> Vector2:
	var demi := vue.taille_vue().x / 2.0
	var a := RUE.GAUCHE + 200.0 + demi
	var b := RUE.DROITE - 200.0 - demi
	if a > b:
		a = (a + b) / 2.0
		b = a
	return Vector2(a, b)


func position_camera() -> float:
	return _cx


func _recalculer() -> void:
	if _repos_auto:
		_repos_cx = _cx_pour(maison.position.x)
	if not _vise and (_cam_tween == null or not _cam_tween.is_valid()):
		_cy = _cy_pour(_haut)
	_appliquer()


func _appliquer() -> void:
	var b := bornes_rue()
	_cx = clampf(_cx, b.x, b.y)
	var tv := vue.taille_vue()
	var p := Vector2(roundf(_cx - tv.x / 2.0), roundf(_cy))
	rue.set("vue", Rect2(p, Vector2(tv)))
	if camera.position != p:
		camera.position = p
		camera_bougee.emit()


func _aller(cx: float, haut: float, duree: float, trans := Tween.TRANS_CUBIC) -> Tween:
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	_inertie = 0.0
	_haut = haut
	var b := bornes_rue()
	var cible := Vector2(clampf(cx, b.x, b.y), _cy_pour(haut))
	if duree <= 0.0 or Juice.animations_reduites:
		_cx = cible.x
		_cy = cible.y
		_appliquer()
		# Tween vide renvoyé à l'appelant ; pas gardé comme glissement en cours (sinon _recalculer ne recadre plus)
		_cam_tween = null
		var vide := create_tween()
		vide.tween_interval(0.0)
		return vide
	_cam_tween = create_tween().set_trans(trans).set_ease(Tween.EASE_IN_OUT)
	_cam_tween.tween_method(_poser_camera, Vector2(_cx, _cy), cible, duree)
	return _cam_tween


func _poser_camera(p: Vector2) -> void:
	_cx = p.x
	_cy = p.y
	_appliquer()


## libre : rectangle de l'écran (px virtuels) non couvert par le HUD. Le sol au-dessus de son bas, la
## cheminée de la maison sous son haut ; la position horizontale est gardée (la maison reste centrée tant que
## le joueur n'a pas fait défiler la rue).
func cadrer(libre: Rect2, duree := 0.0) -> void:
	_libre = libre
	if mode_titre:
		_aller(media.position.x, media.position.y - media.taille().y - 40.0, 0.0)
		return
	if _repos_auto:
		_repos_cx = _cx_pour(maison.position.x)
	if _vise:
		return
	_aller(_repos_cx, HAUT_MAISON, duree)


## Glisse horizontalement pour centrer b dans le rectangle libre (pas de zoom : zoom_en_plus ignoré).
func viser(b: Batiment, duree := 0.35, _zoom_en_plus := 1.06) -> void:
	if b == null:
		return
	if not _vise:
		_avant = _cx
	_vise = true
	_aller(_cx_pour(b.position.x), minf(HAUT_MAISON, b.position.y - b.taille().y), duree)


## Glisse vers un bâtiment sans changer la position de repos (flèche de bord touchée : compte comme un toucher).
func aller_vers(id: String, duree := 0.5) -> Tween:
	_calme = 0.0
	var b := batiment(id)
	if b == null:
		return _aller(_cx, _haut, 0.0)
	if not _vise:
		_avant = _cx
	_vise = true
	return _aller(_cx_pour(b.position.x), minf(HAUT_MAISON, b.position.y - b.taille().y), duree)


## Met x_monde au milieu du rectangle libre, comme un défilement du joueur (la position devient celle de
## repos ; captures et scénarios).
func centrer_sur(x_monde: float, duree := 0.0) -> Tween:
	_manuel()
	var t := _aller(_cx_pour(x_monde), HAUT_MAISON, duree)
	_repos_cx = clampf(_cx_pour(x_monde), bornes_rue().x, bornes_rue().y)
	return t


## Revient à la position d'avant le dernier viser / aller_vers (ou à la maison).
func revenir(duree := 0.35) -> void:
	_vise = false
	if _repos_auto:
		_repos_cx = _cx_pour(maison.position.x)
	var x := _repos_cx if is_nan(_avant) else _avant
	_avant = NAN
	_aller(x, HAUT_MAISON, duree)


## Écran titre → jeu : la caméra glisse de la Gazette vers la maison.
func plonger_vers_maison(duree := 0.8) -> Tween:
	_vise = false
	_avant = NAN
	_repos_auto = true
	_repos_cx = _cx_pour(maison.position.x)
	return _aller(_repos_cx, HAUT_MAISON, duree, Tween.TRANS_QUART)


func position_ecran(monde: Vector2) -> Vector2:
	return vue.monde_vers_ecran(monde)


func ecran_batiment(b: Batiment, decalage := Vector2.ZERO) -> Vector2:
	return position_ecran(b.position + decalage)


func batiment(id: String) -> Batiment:
	return {"maison": maison, "media": media, "banque": banque}.get(id, null)


## Point de l'étiquette d'un bâtiment (px virtuels) : sur la chaussée, sous son milieu.
func point_etiquette(id: String) -> Vector2:
	var b := batiment(id)
	if b == null:
		return Vector2(-1, -1)
	# Sur la chaussée, et l'étiquette (≈ 40 px d'art sous ce point) toujours au-dessus du bas du rectangle libre (la caméra descend vers la Gazette au téléphone)
	return position_ecran(Vector2(b.position.x, minf(RUE.SOL + 56.0, libre_monde().end.y - 40.0)))


## Vrai si le bâtiment est entièrement dans le rectangle libre.
func est_visible(id: String) -> bool:
	var b := batiment(id)
	if b == null:
		return false
	var t := b.taille()
	var r := Rect2(b.position.x - t.x / 2.0, b.position.y - t.y, t.x, t.y)
	var la := _libre_art()
	var libre_monde := Rect2(camera.position + la.position, la.size).grow(1.0)
	return libre_monde.encloses(r)


## Point d'écran (px virtuels) de la porte d'un bâtiment (maison, banque) : milieu de sa partie visible dans le
## rectangle libre, ou Vector2(-1, -1) si moins de PORTE_VISIBLE_MIN px d'art de porte s'y voient (pièces du mois,
## lot 02 : à 1080p, panneau ouvert, les deux portes tiennent ensemble à l'écran, pas les deux façades).
func porte_ecran(id: String) -> Vector2:
	var b := batiment(id)
	if b == null or not b.has_method("porte"):
		return Vector2(-1, -1)
	var r: Rect2 = b.call("porte")
	r.position += b.position
	var vu := r.intersection(libre_monde())
	if vu.size.x < PORTE_VISIBLE_MIN or vu.size.y < PORTE_VISIBLE_MIN:
		return Vector2(-1, -1)
	return position_ecran(vu.get_center())


## Panneau INDICE de la Gazette en px d'écran logiques (les cartouches l'évitent ; lot 04, m1 de 03-V).
func panneau_indice_ecran() -> Rect2:
	var r: Rect2 = media.call("panneau")
	var p0 := position_ecran(media.position + r.position)
	var p1 := position_ecran(media.position + r.end)
	return Rect2(p0, p1 - p0)


## Rectangle libre en px d'art du monde (contrôles des captures).
func libre_monde() -> Rect2:
	var la := _libre_art()
	return Rect2(camera.position + la.position, la.size)


# =====================================================================
# Sylvie, voisins
# =====================================================================

## Humeur de Sylvie (0 contente, 1 neutre, 2 fâchée) : clignement puis nouvelle image ; rien si elle ne change pas.
func regler_humeur_sylvie(h: int) -> void:
	_humeur = clampi(h, 0, 2)
	maison.call("changer_humeur", _humeur)


func humeur_sylvie() -> int:
	return _humeur


# =====================================================================
# Foyer : humeur de Sylvie et traces des cartes (lot 04, 03-V2, D10, D11)
# =====================================================================

const TRACES := preload("res://scripts/ville/traces_foyer.gd")
## Traces posées sur le trottoir (dans le trafic, triées en y, derrière les passants) : [images, x, cadence].
const TRACES_SOL := {
	"poussette": [["objet/poussette"], 158, 0.0], "poussette_double": [["objet/poussette_double"], 166, 0.0],
	"tricycle": [["objet/tricycle"], 160, 0.0], "tricycles": [["objet/tricycles"], 166, 0.0],
	"niche": [["objet/niche"], 244, 0.0], "chien": [["objet/chien_1", "objet/chien_2"], 270, 2.0],
}
const Y_TRACES_SOL := 409
var _traces_sol := {}                    # nom -> Accessoire


func _foyer_change() -> void:
	suivre_foyer(Partie.etat)


func _foyer_change_res(_r: Dictionary) -> void:
	suivre_foyer(Partie.etat)


# =====================================================================
# Foyer paramétrable, variantes datées, télévision (lot 10b-ville : V1, V2, V3)
# =====================================================================

const FOYER := preload("res://scripts/ville/foyer_visuel.gd")
const VARIANTES := preload("res://scripts/ville/variantes_datees.gd")
const VOISINS := preload("res://scripts/pixel/voisins.gd")
const ANNEE_ETENDUE := "1989-01"          # avant : décor et foyer de 1984-1988, identiques à main (D1)
var _ab := -1                             # mois courant connu (Dates) ; -1 : inconnu (tests, titre)
var _foyer := {}                          # dernier foyer_visuel() reçu
var _foyer_sig := ""                      # empreinte du plan appliqué (idempotence)
var _foyer_joueur := "gerard"
var _enfants_foyer: Array = []            # accessoires des enfants (trottoir)
var _vd_liste: Array = []
var _vd_theme := ""


## Contrat de 10b-interface : appelé au démarrage, à la reprise, chaque janvier, à chaque naissance ou mariage avec
## EtatPartie.foyer_visuel(). Idempotent : un foyer inchangé ne touche à rien.
func regler_foyer_visuel(d: Dictionary) -> void:
	_foyer = d.duplicate(true)
	_appliquer_foyer()


func _etendu() -> bool:
	return _ab < 0 or _ab >= Dates.lire(ANNEE_ETENDUE)


func _appliquer_foyer() -> void:
	if _foyer.is_empty() or rue == null:
		return
	var plan: Dictionary = FOYER.plan(_foyer, _etendu())
	var sig := str(plan)
	if sig == _foyer_sig:
		return
	_foyer_sig = sig
	_foyer_joueur = str(plan["joueur"])
	rue.call("regler_joueur", _foyer_joueur)
	maison.set("proche", str(plan["proche"]))
	for a in _enfants_foyer:
		if is_instance_valid(a):
			a.call("liberer")
	_enfants_foyer.clear()
	if not (plan["enfants"] as Array).is_empty():
		VOISINS.enregistrer_foyer()
	for e: Dictionary in plan["enfants"]:
		_enfants_foyer.append(rue.call("ajouter", e["images"], Vector2(e["x"], Y_TRACES_SOL), 1.5 if (e["images"] as Array).size() > 1 else 0.0, true))


## Ce que la ville montre du foyer (contrôles : « RUE foyer= » des tests et des captures).
func foyer_decrit() -> Dictionary:
	var enfants: Array = []
	for a in _enfants_foyer:
		if is_instance_valid(a):
			enfants.append(str((a.get("images") as Array)[0]))
	return {"joueur": _foyer_joueur, "proche": str(maison.get("proche")), "enfants": enfants}


## Variantes datées (V2) : le mois courant (Dates) ; sans date connue ou avant 01/1989, aucune variante.
func regler_date(ab: int) -> void:
	_ab = ab
	_maj_variantes()
	_appliquer_foyer()


func _maj_variantes() -> void:
	if _vd_theme != _theme:
		_vd_theme = _theme
		_vd_liste = []
		if FileAccess.file_exists(ThemeDecor.DOSSIER + _theme + ".json"):
			_vd_liste = ThemeDecor.table(_theme).get("variantes_datees", [])
	rue.call("appliquer_variantes", VARIANTES.actives(_vd_liste, _ab) if _ab >= 0 else PackedStringArray())
	_regler_banquier()


## Lot 12 (D8) : le banquier à sa fenêtre suit Banquier.identite(a)["portrait"] (M. Lefranc, puis Mme Morel) ; date inconnue : M. Lefranc.
func _regler_banquier() -> void:
	if banque == null:
		return
	var qui := "lefranc"
	if _ab >= 0:
		qui = str(Banquier.identite(_ab).get("portrait", "lefranc"))
	banque.set("banquier", qui)


## V3 : la télé du salon montre un sujet (« golfe » : silhouettes de chars) pendant duree_s ; jamais de texte, ni pause, ni caméra.
func montrer_tele(sujet: String, duree_s := 6.0) -> void:
	maison.call("montrer_tele", sujet, duree_s)


## D10 : règle Sylvie (humeur visible si les cartes sont allumées, sinon neutre) et les traces des cartes ;
## idempotent (rien ne bouge si rien ne change) ; e null = rien.
func suivre_foyer(e: EtatPartie) -> void:
	if e == null:
		return
	_ab = e.ab_courant()
	_maj_variantes()
	_appliquer_foyer()
	regler_humeur_sylvie(e.humeur_visible() if e.cartes_actives() else 1)
	var t := traces_foyer(e)
	maison.set("traces", t)
	var voulues := {}
	for n in t:
		if n == "chien":
			voulues["niche"] = true
		if TRACES_SOL.has(n):
			voulues[n] = true
	for n in _traces_sol.keys():
		if not voulues.has(n):
			var a: Node2D = _traces_sol[n]
			if is_instance_valid(a):
				a.call("liberer")
			_traces_sol.erase(n)
	for n in voulues:
		if not _traces_sol.has(n) or not is_instance_valid(_traces_sol[n]):
			var cfg: Array = TRACES_SOL[n]
			_traces_sol[n] = rue.call("ajouter", cfg[0], Vector2(cfg[1], Y_TRACES_SOL), cfg[2], true)


## D11 : ids des traces présentes ce mois-ci (fonction pure, scripts/ville/traces_foyer.gd).
func traces_foyer(e: EtatPartie) -> PackedStringArray:
	return TRACES.de_partie(e)


## Traces effectivement dessinées (façade + trottoir), dans l'ordre de traces_foyer (contrôles des captures).
func traces_dessinees() -> PackedStringArray:
	var r := PackedStringArray()
	var facade: PackedStringArray = maison.get("traces")
	for n in TRACES.ORDRE:
		if TRACES_SOL.has(n):
			if _traces_sol.has(n) and is_instance_valid(_traces_sol[n]):
				r.append(n)
		elif n in facade:
			r.append(n)
	return r


## Point d'écran logique (px virtuels) juste au-dessus de la fenêtre de Sylvie (milieu du haut, 2 px d'art plus
## haut), pour une bulle (lot 03, vague 3) ; Vector2(-1, -1) si ce point ou le milieu de la fenêtre sort du
## rectangle libre (maison hors champ).
func point_sylvie() -> Vector2:
	var haut: Vector2 = maison.position + maison.call("point_sylvie") + Vector2(0, -2)
	var fs: Rect2 = maison.call("fenetre_sylvie")
	var milieu: Vector2 = maison.position + fs.get_center()
	var libre := libre_monde()
	if not libre.has_point(haut) or not libre.has_point(milieu):
		return Vector2(-1, -1)
	return position_ecran(haut)


## Un personnage traverse la rue sur le trottoir, d'un bord de la vue à l'autre (sens 1 : de gauche à droite),
## puis il est libéré. Aucune règle de jeu : le moment du passage est décidé ailleurs (lot 05).
func faire_passer(qui: String, sens := 1, vitesse := 1.0) -> Node2D:
	var v: Rect2 = rue.get("vue")
	var x := v.position.x - 40.0 if sens > 0 else v.end.x + 40.0
	var p: Node2D = rue.call("ajouter_passant", qui, x, signi(sens) if sens != 0 else 1, 30.0 * maxf(0.05, vitesse), RUE.PIEDS + 4)
	p.set("sortie", true)
	return p


## Au-dessus de la tête d'un personnage (px virtuels).
func point_tete(n: Node2D) -> Vector2:
	if n == null or not is_instance_valid(n):
		return Vector2(-1, -1)
	return position_ecran(n.position + Vector2(0, -70))


# =====================================================================
# Toucher, survol, défilement
# =====================================================================

func _unhandled_input(event: InputEvent) -> void:
	if not interactif:
		if _survol != null:
			_survol.survoler(false)
			_survol = null
		_appui = false
		return
	var mb := event as InputEventMouseButton
	if mb != null:
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_calme = 0.0
				_appui = true
				_glisse = false
				_appui_pos = mb.position
				_vitesse_glisse = 0.0
				_inertie = 0.0
			elif _appui:
				_appui = false
				if not _glisse:
					var b := _batiment_sous(vue.ecran_vers_monde(mb.position))
					if b != null:
						b.enfoncer()
						batiment_touche.emit(b.id)
						get_viewport().set_input_as_handled()
				else:
					_lancer(_vitesse_glisse)
					get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
			_lancer(-600.0)
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
			_lancer(600.0)
			get_viewport().set_input_as_handled()
		return
	var mm := event as InputEventMouseMotion
	if mm != null:
		if _appui and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if not _glisse and (mm.position - _appui_pos).length() >= SEUIL_TOUCHER:
				_glisse = true
				_manuel()
				_cx -= (mm.position.x - _appui_pos.x) * vue.art_par_virtuel().x
			elif _glisse:
				var dx := -mm.relative.x * vue.art_par_virtuel().x
				_cx += dx
				var dt := maxf(1.0 / 120.0, get_process_delta_time())
				_vitesse_glisse = lerpf(_vitesse_glisse, dx / dt, 0.5)
			if _glisse:
				_repos_cx = _cx
				_appliquer()
				_repos_cx = _cx
				get_viewport().set_input_as_handled()
			return
		var b2 := _batiment_sous(vue.ecran_vers_monde(mm.position))
		if b2 != _survol:
			if _survol != null:
				_survol.survoler(false)
			_survol = b2
			if b2 != null:
				b2.survoler(true)
		return
	var k := event as InputEventKey
	if k != null and k.pressed and k.keycode in [KEY_LEFT, KEY_RIGHT]:
		_lancer(-700.0 if k.keycode == KEY_LEFT else 700.0)
		get_viewport().set_input_as_handled()


## Défilement manuel : la position choisie devient la position de repos.
func _manuel() -> void:
	_calme = 0.0
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	_vise = false
	_avant = NAN
	_repos_auto = false


## Inertie courte (≤ 0,35 s) à partir d'une vitesse en px d'art par seconde.
func _lancer(v: float) -> void:
	_manuel()
	_inertie = clampf(v, -1600.0, 1600.0)
	_frein = absf(_inertie) / INERTIE_MAX_S


func _batiment_sous(monde: Vector2) -> Batiment:
	for b in [media, banque, maison]:
		if b.contient(monde - b.position):
			return b
	return null
