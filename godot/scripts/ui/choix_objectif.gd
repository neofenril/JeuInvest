class_name ChoixObjectif
extends RefCounted
## Morceau de Modales : écran « QUEL EST VOTRE OBJECTIF ? » (lot 12, objectif-I ; docs/52 §1). Ouvert après COMMENCER de la pop-up de début,
## à chaque nouvelle partie (jamais à la reprise). Trois cartes identiques (même lignes, même style : aucune n'est mise en avant, aucune
## présélectionnée) ; toucher une carte la sélectionne (fond ambre), CHOISIR valide ; choix obligatoire : ni Échap ni clic extérieur.
## Clavier : 1 à 3 et ← → sélectionnent, Entrée / Espace valident (ou sélectionnent la carte visée si rien n'est choisi).
## Textes : Objectifs.choix(e) (data/objectifs.json), jamais écrits ici. Émet choix_fait("objectif", id).

var m: Modales
var infos := {}   # contrôles : cartes, tailles de police, sélection

var _cartes: Array = []     # [{bouton, col, picto, nom_picto, k, etiquettes: [[Label, Color]]}]
var _ids: Array = []
var _choisi := -1
var _vise := 0              # carte visée au clavier (Entrée la sélectionne si rien n'est choisi)
var _valider: Button
var _panneau: Control


func _init(modales: Modales) -> void:
	m = modales


func ouvrir(e: EtatPartie) -> void:
	var d := Objectifs.donnees()
	var liste := Objectifs.choix(e)
	m.compact = Ecran.compact()
	var compact := m.compact
	m.genre_courant = "objectif"
	m.assombrir(0.65)
	var vue := m.get_viewport_rect().size
	var p := PanelContainer.new()
	p.name = "ChoixObjectif"
	_panneau = p
	var sf := Style.panneau(22)
	sf.content_margin_left = 24 if compact else 40
	sf.content_margin_right = 24 if compact else 40
	sf.content_margin_top = 12 if compact else 28
	sf.content_margin_bottom = 12 if compact else 28
	p.add_theme_stylebox_override("panel", sf)
	var largeur := (vue.x - 40.0) if compact else minf(1500.0, vue.x - 60.0)
	p.custom_minimum_size = Vector2(largeur, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6 if compact else 16)
	p.add_child(v)
	var titre := Style.label(str(d["choix_titre"]), 36 if compact else 44, Style.neon(), Style.ACCENT)
	titre.name = "TitreChoix"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titre)
	var sous := Style.label(str(d["choix_sous_titre"]), 22 if compact else 24, Style.ui(), Style.TEXTE_2)
	sous.name = "SousTitreChoix"
	sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sous)
	var rang := HBoxContainer.new()
	rang.name = "Cartes"
	rang.add_theme_constant_override("separation", 12 if compact else 16)
	var interieur := largeur - (48.0 if compact else 80.0)
	var larg_carte := (interieur - (rang.get_theme_constant("separation") * 2.0)) / 3.0
	_cartes.clear()
	_ids.clear()
	_choisi = -1
	_vise = 0
	var t_nom := 30 if compact else 36
	var t_texte := 22 if compact else 24
	for i in liste.size():
		var o: Dictionary = liste[i]
		var b := Button.new()
		b.name = "Objectif_%s" % str(o["id"])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 300 if compact else 520)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var marge := 12.0 if compact else 20.0
		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		col.offset_left = marge
		col.offset_right = -marge
		col.offset_top = marge
		col.offset_bottom = -marge
		col.add_theme_constant_override("separation", 4 if compact else 10)
		var etiquettes: Array = []
		var larg_texte := larg_carte - 2.0 * marge - 6.0
		if not compact:
			var l_num := Style.label(str(i + 1), 20, Style.ui(), Style.TEXTE_2)
			l_num.name = "Raccourci"
			l_num.mouse_filter = Control.MOUSE_FILTER_IGNORE
			col.add_child(l_num)
			etiquettes.append([l_num, Style.TEXTE_2])
		var nom_p := ObjectifUi.nom_picto(str(o["id"]), not compact)
		var pic := CadresPixel.icone(nom_p, {}, 3)
		pic.name = "Picto"
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(pic)
		var l_nom := Style.label(str(o["nom"]).to_upper(), t_nom, Style.neon(), Style.TEXTE)
		l_nom.name = "Nom"
		l_nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l_nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_nom.custom_minimum_size.x = larg_texte
		l_nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(l_nom)
		etiquettes.append([l_nom, Style.TEXTE])
		var l_txt := Style.label(str(o["texte"]), t_texte, Style.ui(), Style.TEXTE)
		l_txt.name = "Texte"
		l_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_txt.custom_minimum_size.x = larg_texte
		l_txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(l_txt)
		etiquettes.append([l_txt, Style.TEXTE])
		var filet := ColorRect.new()
		filet.color = Style.FILET
		filet.custom_minimum_size = Vector2(0, 3)
		filet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(filet)
		var l_reg := Style.label("LE CURSEUR REGARDE", 20, Style.capitales(), Style.TEXTE_2)
		l_reg.name = "TitreRegarde"
		l_reg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l_reg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(l_reg)
		etiquettes.append([l_reg, Style.TEXTE_2])
		var l_ph := Style.label(str(o["regarde"]), 20, Style.ui(), Style.TEXTE)
		l_ph.name = "Regarde"
		l_ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l_ph.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_ph.custom_minimum_size.x = larg_texte
		l_ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(l_ph)
		etiquettes.append([l_ph, Style.TEXTE])
		b.add_child(col)
		b.pressed.connect(_on_carte.bind(i))
		rang.add_child(b)
		_cartes.append({"bouton": b, "col": col, "picto": pic, "nom_picto": nom_p, "k": 3, "etiquettes": etiquettes})
		_ids.append(str(o["id"]))
	v.add_child(rang)
	if not compact:
		var rec := Style.label(str(d.get("choix_record", "Faire mieux que Tata Livret reste le record, quel que soit l'objectif.")), 20, Style.ui(), Style.TEXTE_2)
		rec.name = "RappelRecord"
		rec.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(rec)
	_valider = Style.bouton(str(d["choix_bouton"]), true, 72 if compact else 84)
	_valider.name = "Choisir"
	_valider.disabled = true
	_valider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_valider.custom_minimum_size.x = 420
	_valider.pressed.connect(valider)
	v.add_child(_valider)
	infos = {"cartes": liste.duplicate(true), "taille_nom": t_nom, "taille_texte": t_texte, "choisi": ""}
	m.poser(p)
	await m.centrer(p)
	if is_instance_valid(p):
		await _ajuster(p, compact)


## Hauteur commune des trois cartes = la plus haute (les filets s'alignent) ; le panneau est recentré.
func _ajuster(p: Control, compact: bool) -> void:
	var haut := 0.0
	var marge := 12.0 if compact else 20.0
	# Les lignes de même rang ont la même hauteur dans les trois cartes : les filets et les intertitres s'alignent
	for nom_ligne: String in ["Nom", "Texte", "Regarde"]:
		var plus_haut := 0.0
		for c: Dictionary in _cartes:
			var l := (c["col"] as Control).find_child(nom_ligne, true, false) as Label
			plus_haut = maxf(plus_haut, l.get_combined_minimum_size().y)
		for c: Dictionary in _cartes:
			((c["col"] as Control).find_child(nom_ligne, true, false) as Label).custom_minimum_size.y = plus_haut
	for c: Dictionary in _cartes:
		haut = maxf(haut, (c["col"] as Control).get_combined_minimum_size().y + 2.0 * marge)
	for c: Dictionary in _cartes:
		(c["bouton"] as Control).custom_minimum_size.y = haut
	await m.get_tree().process_frame
	if not is_instance_valid(p):
		return
	p.reset_size()
	p.position = ((m.get_viewport_rect().size - p.size) / 2.0).max(Vector2(0, 6))
	p.pivot_offset = p.size / 2.0


func _on_carte(i: int) -> void:
	if i == _choisi:
		return   # retoucher la carte choisie ne valide pas : le choix est définitif seulement avec CHOISIR
	choisir_rang(i)


## Sélectionne la carte i (touche 1 à 3, flèches, toucher) ; sans effet sur une autre fenêtre.
func choisir_rang(i: int) -> void:
	if i < 0 or i >= _cartes.size() or i == _choisi:
		return
	_choisi = i
	_vise = i
	for k in _cartes.size():
		var c: Dictionary = _cartes[k]
		var sel := k == i
		var b: Button = c["bouton"]
		b.theme_type_variation = "BoutonPrincipal" if sel else ""
		for et: Array in c["etiquettes"]:
			(et[0] as Label).add_theme_color_override("font_color", Style.ENCRE_ACCENT if sel else et[1])
		(c["picto"] as TextureRect).texture = CadresPixel.texture(str(c["nom_picto"]), int(c["k"]), {"creme": "nuit"} if sel else {})
	_valider.disabled = false
	infos["choisi"] = _ids[i]
	# La carte « saute » d'un texel (0,08 s aller-retour), sans agrandissement
	var col: Control = _cartes[i]["col"]
	if not Juice.animations_reduites and is_instance_valid(col):
		var t := col.create_tween()
		t.tween_property(col, "position:y", col.position.y - 3.0, 0.04)
		t.tween_property(col, "position:y", col.position.y, 0.04)


## Touches : 1 à 3, ← →, Entrée / Espace (voir Modales._unhandled_key_input).
func touche(code: Key) -> bool:
	if code >= KEY_1 and code <= KEY_3:
		choisir_rang(code - KEY_1)
		return true
	if code == KEY_RIGHT or code == KEY_LEFT:
		var pas := 1 if code == KEY_RIGHT else -1
		var depart := _choisi if _choisi >= 0 else (-1 if pas > 0 else _cartes.size())
		choisir_rang(clampi(depart + pas, 0, _cartes.size() - 1))
		return true
	if code == KEY_ENTER or code == KEY_KP_ENTER or code == KEY_SPACE:
		if _choisi >= 0:
			valider()
		else:
			choisir_rang(_vise)
		return true
	return false


func choisi() -> String:
	return str(_ids[_choisi]) if _choisi >= 0 and _choisi < _ids.size() else ""


## CHOISIR : ferme avec l'id de l'objectif. La position du picto de la carte est gardée (infos.picto_pos) pour son envol vers le talon.
func valider() -> void:
	if _choisi < 0 or m.courant == null or m.genre_courant != "objectif":
		return
	var pic: TextureRect = _cartes[_choisi]["picto"]
	infos["picto_pos"] = pic.get_global_rect().get_center() if is_instance_valid(pic) else Vector2.ZERO
	infos["picto_nom"] = ObjectifUi.nom_picto(_ids[_choisi])
	m.fermer(_ids[_choisi])
