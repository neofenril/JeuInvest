class_name PanneauObjectif
extends PanelContainer
## Panneau d'explication du curseur d'objectif (lot 12, objectif-I ; docs/52 §2.6) : ouvert par le toucher du talon, une notification d'objectif
## ou la touche O ; NE met PAS le temps en pause. En-tête (picto, nom, glyphe + mot de la zone : le seul endroit du téléphone où le mot est écrit),
## barre ×2 (autre image du même dessin, texel de 6 px), cible chiffrée (toit), 3 constats au plus (✓ vert, ✗ ambre : jamais rouge, un constat
## n'est pas un reproche), phrase permanente, hypothèses du jeu (data/objectifs.json, E6 : celles de docs/48 révisé). Le corps défile si
## besoin. Se ferme : × de 56 px, Échap, O, ou un toucher ailleurs (calque posé par le HUD). Rien n'est calculé ici : l'état vient d'Objectifs.etat().

signal ferme

var etat: Dictionary = {}
var compact := false
var defilant: ScrollContainer
var infos := {}   # contrôles : constats, hypothèses, texte de mise en route
var _col: VBoxContainer
var _entete_h := 0.0


## Barre ×2 : même dessin que le talon, texel de 6 px.
class _Barre extends Control:
	var position_aiguille := 0.0
	var zone := ""

	func _init() -> void:
		custom_minimum_size = Vector2(58.0 * 6.0, 6.0 * 6.0 + 6.0 * 4.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		ObjectifUi.dessiner_barre(self, Vector2(6.0, 4.0 * 6.0 + 6.0), 6.0, position_aiguille, zone)


func construire(s: Dictionary, telephone: bool) -> void:
	etat = s
	compact = telephone
	name = "PanneauObjectif"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	var sf := Style.panneau(22)
	sf.content_margin_left = 24.0
	sf.content_margin_right = 24.0
	sf.content_margin_top = 12.0 if compact else 18.0
	sf.content_margin_bottom = 18.0 if compact else 24.0
	add_theme_stylebox_override("panel", sf)
	var largeur := 760.0 if compact else 820.0
	custom_minimum_size = Vector2(largeur, 0)
	var interieur := largeur - 48.0
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8 if compact else 12)
	add_child(v)
	var zone := str(s.get("zone", ""))
	# En-tête : picto, nom, glyphe + mot de zone, croix
	var h := HBoxContainer.new()
	h.name = "Entete"
	h.add_theme_constant_override("separation", 12)
	var pic := ObjectifUi.picto(str(s.get("id", "")))
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(pic)
	var nom := Style.label(str(s.get("nom", "")).to_upper(), 26 if compact else 28, Style.neon(), Style.TEXTE)
	nom.name = "Nom"
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nom.clip_text = true
	h.add_child(nom)
	var g := ObjectifUi.glyphe(zone)
	if g != null:
		g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(g)
	var lib := Style.label(ObjectifUi.libelle(s), 20, Style.ui_gras(), ObjectifUi.couleur(zone))
	lib.name = "Libelle"
	lib.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(lib)
	var x := Style.bouton("×", false, 56)
	x.name = "Fermer"
	x.custom_minimum_size = Vector2(maxf(56.0, Style.cible_min()), maxf(56.0, Style.cible_min()))
	x.focus_mode = Control.FOCUS_NONE
	x.pressed.connect(func() -> void: ferme.emit())
	h.add_child(x)
	v.add_child(h)
	var barre := _Barre.new()
	barre.name = "BarreAgrandie"
	barre.position_aiguille = float(s.get("position", 0.0))
	barre.zone = zone
	barre.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(barre)
	# Corps défilant
	defilant = ScrollContainer.new()
	defilant.name = "Defilant"
	defilant.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	defilant.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 8 if compact else 10)
	_col.custom_minimum_size.x = interieur - 16.0
	defilant.add_child(_col)
	v.add_child(defilant)
	var larg_texte := interieur - 16.0
	var n_constats := 0
	if str(s.get("cible", "")) != "":
		var lc := Style.label(str(s["cible"]), 24, Style.ui_gras(), Style.TEXTE)
		lc.name = "Cible"
		lc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lc.custom_minimum_size.x = larg_texte
		_col.add_child(lc)
		infos["cible"] = str(s["cible"])
	if zone == "rodage":
		var lm := Style.label(_texte_rodage(s), 22, Style.ui(), Style.TEXTE)
		lm.name = "MiseEnRoute"
		lm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lm.custom_minimum_size.x = larg_texte
		_col.add_child(lm)
		infos["rodage"] = lm.text
	else:
		for c: Dictionary in (s.get("constats", []) as Array).slice(0, 3):
			_col.add_child(_ligne_constat(c, larg_texte))
			n_constats += 1
	infos["constats"] = n_constats
	var filet := ColorRect.new()
	filet.color = Style.FILET
	filet.custom_minimum_size = Vector2(0, 3)
	_col.add_child(filet)
	var lp := Style.label(str(s.get("phrase", "")), 20, Style.ui(), Style.TEXTE)
	lp.name = "Phrase"
	lp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lp.custom_minimum_size.x = larg_texte
	_col.add_child(lp)
	var hyp: Array = s.get("hypotheses", [])
	infos["hypotheses"] = hyp.size()
	if not hyp.is_empty():
		var th := Style.label("HYPOTHÈSES DU JEU", 20, Style.capitales(), Style.TEXTE_2)
		_col.add_child(th)
		for i in hyp.size():
			var lh := Style.label(str(hyp[i]), 20, Style.ui(), Style.TEXTE_2)
			lh.name = "Hypothese%d" % i
			lh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lh.custom_minimum_size.x = larg_texte
			_col.add_child(lh)


## ✓ (gain) ou ✗ (ambre) + phrase du constat (docs/48 §4.2).
func _ligne_constat(c: Dictionary, larg_texte: float) -> Control:
	var r := HBoxContainer.new()
	r.name = "Constat"
	r.add_theme_constant_override("separation", 10)
	var ok := bool(c.get("ok", false))
	var ic := CadresPixel.icone("glyphe_vert" if ok else "glyphe_non", {"creme": "gain" if ok else "ambre"}, 3)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	ic.custom_minimum_size = Vector2(24, 30)
	r.add_child(ic)
	var l := Style.label(str(c.get("texte", "")), 22 if compact else 22, Style.ui(), Style.TEXTE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = larg_texte - 34.0
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(l)
	return r


## « Le curseur se met en route : premiers constats en {mois}. » (3 premiers mois, aucun constat à lire).
func _texte_rodage(s: Dictionary) -> String:
	var e := Partie.etat
	var mois := ""
	if e != null:
		var ab := e.ab_de(int(s.get("rodage_jusqua", 0)) + 1)
		mois = "%s %d" % [Dates.MOIS[Dates.mois(ab) - 1].to_lower(), Dates.annee(ab)]
	return "Le curseur se met en route : premiers constats en %s." % mois


## Hauteur : le corps défile si le contenu dépasse `dispo` (px virtuels de hauteur totale permise).
func ajuster(dispo: float) -> void:
	if defilant == null or _col == null:
		return
	var sb := get_theme_stylebox("panel")
	var entete := 0.0
	for n in get_child(0).get_children():
		if n != defilant:
			entete += (n as Control).get_combined_minimum_size().y + 8.0
	var corps := _col.get_combined_minimum_size().y
	var permis := maxf(96.0, dispo - entete - sb.content_margin_top - sb.content_margin_bottom)
	defilant.custom_minimum_size = Vector2(0, minf(corps, permis))
	infos["corps"] = corps
	infos["defile"] = corps > permis + 0.5
	reset_size()
