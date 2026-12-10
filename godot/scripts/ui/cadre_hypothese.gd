class_name CadreHypothese
extends PanelContainer
## Cadre pointillé marqué « HYPOTHÈSE » (lot 12, I2, docs/52 §4 : principe 19, un chiffre qui n'est pas une promesse). Un texte d'exemple
## et deux barres lisses (zinc clair pour le point de comparaison, vert clair pour le produit), le montant écrit au bout ; aucune barre
## rouge. Données : { "texte": String, "barres": [ { "nom": String, "texte": String, "valeur": float, "produit": bool } ] }.
## Lecture seule, sans animation de choc.

var donnees: Dictionary = {}
var compact := false
var largeur := 600.0
var _zone: Control


func construire(d: Dictionary, est_compact: bool, larg: float) -> CadreHypothese:
	donnees = d
	compact = est_compact
	largeur = larg
	name = "CadreHypothese"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", Style.boite(Color(Style.PANNEAU_ELEVE, 0.0), 0, 14, 8))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	var etiquette := Style.label("HYPOTHÈSE", 18, Style.petites_capitales(), Style.ACCENT)
	etiquette.name = "EtiquetteHypothese"
	v.add_child(etiquette)
	var t := Style.label(str(d.get("texte", "")), 18 if compact else 20, Style.ui(), Style.TEXTE)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = larg - 40.0
	v.add_child(t)
	_zone = Control.new()
	_zone.name = "BarresHypothese"
	_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zone.custom_minimum_size = Vector2(larg - 40.0, (d.get("barres", []) as Array).size() * (34.0 if compact else 40.0))
	_zone.draw.connect(_dessiner_barres)
	v.add_child(_zone)
	draw.connect(_dessiner_cadre)
	return self


func _dessiner_cadre() -> void:
	var r := Rect2(Vector2.ZERO, size).grow(-2.0)
	var c := Style.TEXTE_2
	var coins := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		draw_dashed_line(coins[i], coins[(i + 1) % 4], c, 3.0, 9.0)


func _dessiner_barres() -> void:
	var barres: Array = donnees.get("barres", [])
	if barres.is_empty():
		return
	var maxi := 1.0
	for b: Dictionary in barres:
		maxi = maxf(maxi, float(b.get("valeur", 0.0)))
	var h := _zone.size.y / barres.size()
	var epaisseur := minf(26.0, h * 0.7)
	var police := Style.ui()
	var gras := Style.ui_gras()
	var gauche := 190.0 if not compact else 150.0
	var place := _zone.size.x - gauche - (150.0 if not compact else 120.0)
	for i in barres.size():
		var b: Dictionary = barres[i]
		var y := h * i + (h - epaisseur) / 2.0
		_zone.draw_string(police, Vector2(0, y + epaisseur * 0.8), str(b.get("nom", "")), HORIZONTAL_ALIGNMENT_LEFT, gauche - 8.0, 18 if compact else 20, Style.TEXTE)
		var w := maxf(4.0, place * float(b.get("valeur", 0.0)) / maxi)
		var couleur: Color = Style.CATEGORIES["sicav"] if bool(b.get("produit", false)) else Style.TEXTE_2
		_zone.draw_rect(Rect2(gauche, y, w, epaisseur), couleur)
		_zone.draw_string(gras, Vector2(gauche + w + 10.0, y + epaisseur * 0.8), str(b.get("texte", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Style.TEXTE)
