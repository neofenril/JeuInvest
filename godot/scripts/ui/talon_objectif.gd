class_name TalonObjectif
extends Control
## Le « talon » du curseur d'objectif (lot 12, objectif-I ; docs/52 §2) : une étiquette accrochée SOUS la barre haute, à gauche sous la date
## (la barre masque son bord supérieur : il paraît en sortir). Picto de l'objectif 16 × 16 (×3) + barre à 3 zones (56 × 4 texels) +
## aiguille + glyphe de zone (+ libellé au PC seulement). La zone se lit par 4 indices : position de l'aiguille, glyphe, mot (PC ; panneau
## au téléphone), couleur. Toucher / clic : demande le panneau d'explication. Rien n'est calculé ici : l'état vient d'Objectifs.etat().
## Sans objectif (config.objectif == "", tests, anciennes sauvegardes) : caché.

signal demande

const CACHE := 9.0            # px cachés sous la barre haute
const VISIBLE := 66.0         # px visibles sous la barre
const ZONE_TACTILE := 18.0    # téléphone : zone transparente sous le talon (cible de 84 px virtuels)
const MOTS_LONGS := ["VOUS VOUS PLANTEZ", "À SURVEILLER", "BONNE DIRECTION", "COUP DUR ENCAISSÉ", "ÉCARTÉ CE CHAPITRE", "MISE EN ROUTE", "APPORT RÉUNI", "APPORT MANQUÉ"]

var etat: Dictionary = {}
var compact := false
var _pos := 0.0                 # position affichée (0-100)
var _deplie := 1.0              # 0 à 1 : talon replié / déplié
var _flash := -1
var _flash_on := false
var _tween: Tween
var _style: StyleBoxTexture
var _largeur_libelle := 0.0
var zone_avant := ""            # zone avant le dernier réglage (contrôles)


func _init() -> void:
	name = "TalonObjectif"
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _ready() -> void:
	_style = CadresPixel.style_marges("panneau", 15, 6, 15, 12)
	disposer(Ecran.compact())


## Mise en page : téléphone = sans libellé, zone tactile élargie.
func disposer(telephone: bool) -> void:
	compact = telephone
	var police := Style.ui_gras()
	_largeur_libelle = 0.0
	for mot: String in MOTS_LONGS:
		_largeur_libelle = maxf(_largeur_libelle, police.get_string_size(mot, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x)
	var w := 15.0 + 48.0 + 12.0 + 168.0 + 12.0 + 24.0 + 15.0
	if not compact:
		w += 12.0 + ceilf(_largeur_libelle)
	custom_minimum_size = Vector2(w, CACHE + VISIBLE + (ZONE_TACTILE if compact else 0.0))
	size = custom_minimum_size
	set_meta("cible", true)
	queue_redraw()


## Largeur du talon visible (px virtuels).
func largeur() -> float:
	return custom_minimum_size.x


## Rectangle visible sous la barre (coordonnées globales) : zone cliquable et pose des notifications.
func rect_visible() -> Rect2:
	return Rect2(global_position + Vector2(0, CACHE), Vector2(size.x, VISIBLE * _deplie))


## Place l'état du curseur (Objectifs.etat) ; {} cache le talon. `anime` : l'aiguille glisse (0,4 s), un changement de zone clignote.
func regler(s: Dictionary, anime := true) -> void:
	zone_avant = str(etat.get("zone", ""))
	var avant := etat
	etat = s
	if s.is_empty():
		visible = false
		return
	visible = true
	var cible := float(s.get("position", 0.0))
	var zone := str(s.get("zone", ""))
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if anime and not avant.is_empty() and not Juice.animations_reduites and is_inside_tree():
		_tween = create_tween()
		_tween.tween_method(_poser_aiguille, _pos, cible, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if zone != zone_avant and zone in ["rouge", "orange", "vert"]:
			_flash = ObjectifUi.segment(cible)
			for k in 2:
				_tween.tween_callback(_basculer_flash.bind(true))
				_tween.tween_interval(0.12)
				_tween.tween_callback(_basculer_flash.bind(false))
				_tween.tween_interval(0.12)
	else:
		_pos = cible
		_flash = -1
		queue_redraw()


func _poser_aiguille(v: float) -> void:
	_pos = v
	queue_redraw()


func _basculer_flash(on: bool) -> void:
	_flash_on = on
	queue_redraw()


## Apparition après CHOISIR (docs/52 §2.5) : le talon se déplie en 3 images (0,05 s chacune), l'aiguille part de la gauche.
func deplier(anime := true) -> void:
	if etat.is_empty():
		return
	if not anime or Juice.animations_reduites or not is_inside_tree():
		_deplie = 1.0
		queue_redraw()
		return
	var cible := float(etat.get("position", 0.0))
	_deplie = 0.0
	_pos = 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	for f in [1.0 / 3.0, 2.0 / 3.0, 1.0]:
		_tween.tween_callback(_poser_deplie.bind(f))
		_tween.tween_interval(0.05)
	_tween.tween_method(_poser_aiguille, 0.0, cible, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _poser_deplie(f: float) -> void:
	_deplie = f
	queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	var b := ev as InputEventMouseButton
	if b != null and b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		demande.emit()


func _draw() -> void:
	if etat.is_empty():
		return
	var h := CACHE + VISIBLE * _deplie
	if _style == null:
		_style = CadresPixel.style_marges("panneau", 15, 6, 15, 12)
	_style.draw(get_canvas_item(), Rect2(0, 0, size.x, h))
	if _deplie < 1.0:
		return
	var zone := str(etat.get("zone", ""))
	var id := str(etat.get("id", ""))
	var y0 := CACHE + 6.0
	var pic := CadresPixel.texture(ObjectifUi.nom_picto(id), 3)
	if pic != null:
		draw_texture(pic, Vector2(15, y0))
	var bx := 15.0 + 48.0 + 12.0
	ObjectifUi.dessiner_barre(self, Vector2(bx, y0 + 24.0 - 6.0 + 3.0 + 3.0), 3.0, _pos, zone, _flash, _flash_on)
	var gx := bx + 168.0 + 12.0
	var glyphe := CadresPixel.texture(str(ObjectifUi.GLYPHES.get(zone, "")), 3, {"creme": ObjectifUi.nom_couleur(zone)}) if ObjectifUi.GLYPHES.has(zone) else null
	if glyphe != null:
		draw_texture(glyphe, Vector2(gx, y0 + 12.0))
	if not compact:
		var police := Style.ui_gras()
		var lib := ObjectifUi.libelle(etat)
		draw_string(police, Vector2(gx + 24.0 + 12.0, y0 + 24.0 + 7.0), lib, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ObjectifUi.couleur(zone))


## Contrôles (captures, tests) : ce que le talon montre.
func lecture() -> Dictionary:
	return {"visible": visible, "zone": str(etat.get("zone", "")), "libelle": ObjectifUi.libelle(etat) if not compact else "", "id": str(etat.get("id", "")),
		"position": float(etat.get("position", 0.0)), "pos_affichee": _pos, "largeur": custom_minimum_size.x, "compact": compact}
