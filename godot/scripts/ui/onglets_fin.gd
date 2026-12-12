extends VBoxContainer
## Onglets de l'écran de fin (lot 14, retour du joueur « trop d'infos ») : une barre de boutons et, dessous, une seule page visible.
## Toucher / clic, touches ← → et 1 à 4. L'onglet courant est marqué par la couleur ACCENT ET un soulignement épais.
## Les pages sont toutes construites d'avance (les tests et les captures les lisent même cachées).

signal change(id: String)

var ids: Array = []                 # onglets présents, dans l'ordre
var courant := ""
var zone: PanelContainer            # les pages y sont empilées, seule la courante est visible
var actif := Callable()             # faux : la fenêtre n'est plus au premier plan (les touches sont ignorées)

var _barre: HBoxContainer
var _boutons := {}
var _pages := {}
var _groupe := ButtonGroup.new()


func _init() -> void:
	name = "OngletsFin"
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_barre = HBoxContainer.new()
	_barre.name = "BarreOnglets"
	_barre.add_theme_constant_override("separation", 6)
	add_child(_barre)
	zone = PanelContainer.new()
	zone.name = "ZoneOnglet"
	zone.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	zone.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(zone)


## page : le contenu de l'onglet ; defile : la page est posée dans une zone qui défile verticalement (téléphone).
func ajouter(id: String, libelle: String, page: Control, defile: bool, nouveau := false, compact := false) -> void:
	var b := Button.new()
	b.name = "Onglet_" + id
	b.text = libelle
	b.toggle_mode = true
	b.button_group = _groupe
	b.focus_mode = Control.FOCUS_NONE
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0, maxf(72.0 if compact else 64.0, Style.cible_min()))
	b.add_theme_font_override("font", Style.capitales())
	b.add_theme_font_size_override("font_size", 28)
	for etat: String in ["normal", "hover", "disabled"]:
		b.add_theme_stylebox_override(etat, _style(false))
	for etat: String in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(etat, _style(true))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k: String in ["font_color", "font_hover_color"]:
		b.add_theme_color_override(k, Style.TEXTE_2)
	for k: String in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Style.ACCENT)
	b.pressed.connect(montrer.bind(id))
	if nouveau:
		# Le libellé centré laisse la place de la pastille à sa droite : elle ne le recouvre jamais
		var pastille := _pastille_nouveau(compact)
		b.add_child(pastille)
		for etat: String in ["normal", "hover", "disabled", "pressed", "hover_pressed"]:
			var s := (b.get_theme_stylebox(etat) as StyleBoxFlat).duplicate() as StyleBoxFlat
			s.content_margin_right = pastille.get_combined_minimum_size().x + 12.0
			b.add_theme_stylebox_override(etat, s)
	_barre.add_child(b)
	var racine: Control = page
	if defile:
		var sc := ScrollContainer.new()
		sc.name = "Defilant_" + id
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.add_child(page)
		racine = sc
	racine.visible = false
	zone.add_child(racine)
	ids.append(id)
	_boutons[id] = b
	_pages[id] = racine


func montrer(id: String) -> void:
	if not _pages.has(id) or id == courant:
		return
	courant = id
	for k: String in ids:
		(_pages[k] as Control).visible = k == id
		(_boutons[k] as Button).set_pressed_no_signal(k == id)
	change.emit(id)


func bouton(id: String) -> Button:
	return _boutons.get(id) as Button


## La page de l'onglet (la zone qui défile au téléphone).
func page(id: String) -> Control:
	return _pages.get(id) as Control


func _input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or ids.is_empty() or not is_visible_in_tree():
		return
	if actif.is_valid() and not actif.call():
		return
	var i := ids.find(courant)
	var cible := -1
	if k.keycode == KEY_LEFT:
		cible = maxi(0, i - 1)
	elif k.keycode == KEY_RIGHT:
		cible = mini(ids.size() - 1, i + 1)
	elif k.keycode >= KEY_1 and k.keycode <= KEY_4:
		cible = k.keycode - KEY_1
	elif k.keycode >= KEY_KP_1 and k.keycode <= KEY_KP_4:
		cible = k.keycode - KEY_KP_1
	if cible < 0 or cible >= ids.size():
		return
	get_viewport().set_input_as_handled()
	montrer(ids[cible])


static func _style(choisi: bool) -> StyleBoxFlat:
	var s := Style.boite(Style.PANNEAU_SURVOL if choisi else Style.PANNEAU_ELEVE, 0, 9, 6)
	Style.bordure(s, Style.ACCENT if choisi else Style.FILET, 0, 0, 0, 9 if choisi else 3)
	return s


static func _pastille_nouveau(compact: bool) -> Control:
	var pc := PanelContainer.new()
	pc.name = "PastilleNouveau"
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_theme_stylebox_override("panel", Style.boite(Style.ACCENT, 0, 6, 0))
	var l := Style.label("NOUVEAU", 24 if compact else 20, Style.capitales(), Style.ENCRE)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(l)
	# À droite, centrée en hauteur : elle ne recouvre pas le libellé centré de l'onglet
	pc.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	pc.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	pc.offset_right = -6.0
	pc.offset_left = -6.0
	return pc
