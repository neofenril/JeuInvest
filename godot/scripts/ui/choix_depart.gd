class_name ChoixDepart
extends RefCounted
## Morceau de Modales : choix du départ d'une nouvelle partie (lot 10b, I9 ; D6 ; lot 13, docs/59 §1).
## Une carte par chapitre ouvert, en GRILLE (n <= 3 : une rangée ; n = 4 : 2 x 2 ; au-delà : 3 colonnes), dans l'ordre chronologique.
## Carte : rang + « JANVIER 1977 », nom du chapitre, qui l'on joue (titre.qui), durée de la partie, record. Aucune carte en style principal :
## le focus (cadre ambre + ›) est posé sur le dernier départ choisi (préférence locale), sinon sur le chapitre par défaut.
## Toucher une carte ferme avec l'id du chapitre ; RETOUR, Échap ou clic extérieur : « retour ». Touches 1 à 9, flèches, Entrée.

var m: Modales
var infos := {}   # contrôles : cartes, colonnes, rangées, focus, boutons

var _boutons: Array = []
var _ids: Array = []


func _init(modales: Modales) -> void:
	m = modales


## Cartes des chapitres ouverts, triées par date de début : [{id, titre, sous, nom, qui, annees, fin_texte, record}].
## `records` : contenu de records.sav (vide : lu sur disque, isolé en test et en capture).
static func cartes(records := {}) -> Array:
	var stock: Dictionary = records if not records.is_empty() else Records.lire(Partie.chemin_records)
	var out: Array = []
	var fin_an := Donnees.derniere_annee()
	for c: Dictionary in Donnees.chapitres():
		var id := str(c["id"])
		var inf := Donnees.infos_chapitre(id)
		var debut := str(inf.get("config", {}).get("debut", c.get("debut", "")))
		var ab := Dates.lire(debut)
		var an_debut := int(debut.left(4))
		var ch: Dictionary = (stock.get("chapitres", {}) as Dictionary).get(id, {})
		var rp: Dictionary = (ch.get("records_partie", {}) as Dictionary).get(str(fin_an), {})
		out.append({"id": id, "titre": Dates.texte(ab, true), "sous": str(inf.get("titre", {}).get("sous_titre", str(c.get("nom", id)))),
			"nom": str(c.get("nom", id)), "qui": Gabarits.titre_qui(id), "ab": ab,
			"annees": maxi(0, fin_an - an_debut + 1), "fin_an": fin_an,
			"record": float(rp["ecart_pct"]) if rp.has("ecart_pct") else NAN})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["ab"]) < int(b["ab"]))
	return out


## Colonnes de la grille (docs/59 §1.1) : n <= 3 une rangée, n = 4 deux colonnes, sinon 3.
static func colonnes(n: int) -> int:
	if n <= 3:
		return maxi(1, n)
	return 2 if n == 4 else 3


func ouvrir(liste: Array) -> void:
	m.compact = Ecran.compact()
	var compact := m.compact
	m.genre_courant = "depart"
	m.assombrir(0.65)
	var vue := m.get_viewport_rect().size
	var p := PanelContainer.new()
	p.name = "ChoixDepart"
	var sf := Style.panneau(22)
	sf.content_margin_left = 24 if compact else 40
	sf.content_margin_right = 24 if compact else 40
	sf.content_margin_top = 12 if compact else 28
	sf.content_margin_bottom = 12 if compact else 28
	p.add_theme_stylebox_override("panel", sf)
	var n := liste.size()
	var cols := colonnes(n)
	var largeur := (vue.x - 40.0) if compact else minf(1600.0 if cols >= 3 else 1000.0, vue.x - 60.0)
	p.custom_minimum_size = Vector2(largeur, 0)
	var utile := largeur - (48.0 if compact else 80.0)
	var ecart := 12.0 if compact else 20.0
	var l_carte := floorf((utile - ecart * (cols - 1)) / cols)
	var h_carte := (190.0 if Ecran.cible_min() >= 84.0 else 176.0) if compact else 196.0
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10 if compact else 16)
	p.add_child(v)
	var titre := Style.label("CHOISISSEZ VOTRE DÉPART", 36 if compact else 44, Style.neon(), Style.ACCENT)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titre)
	var grille := GridContainer.new()
	grille.name = "Cartes"
	grille.columns = cols
	grille.add_theme_constant_override("h_separation", int(ecart))
	grille.add_theme_constant_override("v_separation", int(ecart if not compact else 10.0))
	_boutons.clear()
	_ids.clear()
	var voulu := Reglages.dernier_depart()
	if voulu == "" or not liste.any(func(c: Dictionary) -> bool: return str(c["id"]) == voulu):
		voulu = str(Donnees.index().get("chapitre_defaut", ""))
	var rang := 0
	var focus_id := ""
	for c: Dictionary in liste:
		var b := _carte(c, rang, compact, l_carte, h_carte)
		b.pressed.connect(_choisir.bind(str(c["id"])))
		grille.add_child(b)
		_boutons.append(b)
		_ids.append(str(c["id"]))
		if str(c["id"]) == voulu:
			focus_id = voulu
		rang += 1
	if focus_id == "" and not _ids.is_empty():
		focus_id = str(_ids[0])
	var centre := CenterContainer.new()
	centre.add_child(grille)
	v.add_child(centre)
	var retour := Style.bouton("RETOUR", false, maxf(72.0, Style.cible_min()) if compact else 84)
	retour.name = "Retour"
	retour.custom_minimum_size.x = 320.0 if compact else 360.0
	retour.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	retour.pressed.connect(m.fermer.bind("retour"))
	v.add_child(retour)
	infos = {"cartes": liste.duplicate(true), "boutons": _boutons.size() + 1, "colonnes": cols, "rangees": int(ceil(float(n) / float(cols))), "focus": focus_id}
	m.poser(p)
	await m.centrer(p)
	if is_instance_valid(p) and not _boutons.is_empty():
		var i := _ids.find(focus_id)
		(_boutons[maxi(0, i)] as Button).grab_focus.call_deferred()


## Une carte : 5 lignes lues dans les données (docs/59 §1.2).
func _carte(c: Dictionary, rang: int, compact: bool, largeur: float, hauteur: float) -> Button:
	var b := Button.new()
	b.name = "Depart_%s" % str(c["id"])
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(largeur, hauteur)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var cadre := StyleBoxFlat.new()   # focus : cadre ambre, sans fond (aucune carte n'est « principale »)
	cadre.draw_center = false
	cadre.set_border_width_all(4)
	cadre.border_color = Style.ACCENT
	b.add_theme_stylebox_override("focus", cadre)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 14.0 if compact else 18.0
	col.offset_right = -(14.0 if compact else 18.0)
	col.offset_top = 8.0 if compact else 10.0
	col.offset_bottom = -(8.0 if compact else 10.0)
	col.alignment = BoxContainer.ALIGNMENT_BEGIN   # lignes alignées d'une carte à l'autre même si « qui » manque
	col.add_theme_constant_override("separation", 0 if compact else 2)
	b.add_child(col)
	var utile := largeur - 2.0 * (14.0 if compact else 18.0)
	var l1 := HBoxContainer.new()
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l1.add_theme_constant_override("separation", 12)
	var r := Style.label(str(rang + 1), 20, Style.ui(), Style.TEXTE_2)
	r.name = "Rang"
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l1.add_child(r)
	var date := Style.label(str(c["titre"]), 30 if compact else 34, Style.ui_gras(), Style.TEXTE)
	date.name = "Date"
	date.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l1.add_child(date)
	var fl := Style.label("›", 30 if compact else 34, Style.ui_gras(), Style.ACCENT)
	fl.name = "Focus"
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fl.modulate.a = 0.0   # visible seulement avec le focus ; la place est réservée (pas de saut de mise en page)
	l1.add_child(fl)
	b.focus_entered.connect(func() -> void: fl.modulate.a = 1.0)
	b.focus_exited.connect(func() -> void: fl.modulate.a = 0.0)
	col.add_child(l1)
	col.add_child(_ligne(str(c["nom"]), 22 if compact else 26, Style.ui(), Style.TEXTE, utile, "Nom"))
	if str(c["qui"]) != "":
		col.add_child(_ligne(str(c["qui"]), 20 if compact else 22, Style.ui(), Style.TEXTE_2, utile, "Qui"))
	var an := int(c["annees"])
	var fin_an := int(c["fin_an"])
	var long_t := "%d ans de jeu, jusqu'en décembre %d" % [an, fin_an]
	var court_t := "%d ans · jusqu'à fin %d" % [an, fin_an]
	var police: Font = Style.ui()
	var t4 := long_t if (not compact and police.get_string_size(long_t, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x <= utile) else court_t
	col.add_child(_ligne(t4, 20 if compact else 22, Style.ui(), Style.TEXTE, utile, "Duree"))
	var rec := float(c.get("record", NAN))
	var l5: Label
	if is_nan(rec):
		l5 = _ligne("Pas encore joué", 20, Style.ui(), Style.TEXTE_2, utile, "Record")
	else:
		# le signe (+ / −) dit le sens : la police du jeu n'a pas ▲ ▼
		l5 = _ligne("Record %s" % ModaleReleveFin.pct_texte(rec), 20 if compact else 22, Style.ui_gras(), Style.GAIN if rec >= 0.0 else Style.PERTE, utile, "Record")
	col.add_child(l5)
	return b


## Une ligne de carte : jamais à la ligne, « … » si elle dépasse (docs/59 §1.2).
func _ligne(texte: String, taille: int, police: Font, couleur: Color, largeur: float, nom: String) -> Label:
	var l := Style.label(texte, taille, police, couleur)
	l.name = nom
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size.x = 0
	return l


func _choisir(id: String) -> void:
	Reglages.memoriser_depart(id)
	m.fermer(id)


## Touches 1 à 9 : choisit la carte de ce rang.
func choisir_rang(i: int) -> void:
	if i >= 0 and i < _ids.size():
		_choisir(str(_ids[i]))