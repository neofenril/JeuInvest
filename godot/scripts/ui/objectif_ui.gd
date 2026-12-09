class_name ObjectifUi
extends RefCounted
## Outils d'affichage communs de l'objectif de partie (lot 12, objectif-I ; docs/52 §1.5 et §2.3) : pictos, glyphes et couleurs de zone,
## libellés courts. Aucune règle de jeu ici : zone, position, textes viennent d'Objectifs (scripts/logique/objectifs.gd).

const PICTOS_16 := {"dormir": "objectif_dormir", "toit": "source_maison", "fructifier": "objectif_fructifier"}
const PICTOS_32 := {"dormir": "objectif_dormir_32", "toit": "objectif_toit_32", "fructifier": "objectif_fructifier_32"}
const GLYPHES := {"rouge": "glyphe_rouge", "orange": "glyphe_orange", "vert": "glyphe_vert", "grace": "glyphe_grace", "ecarte": "glyphe_ecarte"}
## Couleur de palette de chaque zone (le rouge, l'ambre et le vert sont réservés aux zones : aucun objectif n'a de couleur propre).
const COULEURS := {"rouge": "perte", "orange": "ambre", "vert": "gain", "grace": "zinc_clair", "ecarte": "ardoise", "rodage": "zinc_clair"}
const LIBELLES_COURTS := {"ecarte": "ÉCARTÉ CE CHAPITRE"}


static func nom_couleur(zone: String) -> String:
	return str(COULEURS.get(zone, "zinc_clair"))


static func couleur(zone: String) -> Color:
	return PalettePixel.couleur(nom_couleur(zone))


## Nom de l'image du picto d'un objectif (16 × 16 ou 32 × 32 texels).
static func nom_picto(id: String, grand := false) -> String:
	return str((PICTOS_32 if grand else PICTOS_16).get(id, "objectif_dormir"))


## Picto crème d'un objectif ; `k` = échelle (3 = taille normale d'un texel d'interface), `sur_ambre` : version sombre.
static func picto(id: String, grand := false, k := 3, sur_ambre := false) -> TextureRect:
	return CadresPixel.icone(nom_picto(id, grand), {"creme": "nuit"} if sur_ambre else {}, k)


## Glyphe 8 × 8 de la zone, teinté de la couleur de la zone ; null en mise en route (aucune forme : le mot suffit).
static func glyphe(zone: String, k := 3, couleur_forcee := "") -> TextureRect:
	if not GLYPHES.has(zone):
		return null
	return CadresPixel.icone(str(GLYPHES[zone]), {"creme": couleur_forcee if couleur_forcee != "" else nom_couleur(zone)}, k)


## Zone d'une ligne de passage (« Votre objectif : bonne direction », « L'apport du T3 : atteint ») d'après ses mots ; "" si inconnue.
static func zone_de_ligne(texte: String) -> String:
	var t := texte.to_lower()
	for k: String in ["vous vous plantez", "manqué"]:
		if t.contains(k):
			return "rouge"
	for k: String in ["à surveiller"]:
		if t.contains(k):
			return "orange"
	for k: String in ["bonne direction", "atteint"]:
		if t.contains(k):
			return "vert"
	if t.contains("écarté"):
		return "ecarte"
	if t.contains("coup dur"):
		return "grace"
	return ""


## Libellé de zone en capitales pour le talon et le panneau : celui de l'état (data/objectifs.json > zones), plus court pour « écarté ».
static func libelle(etat: Dictionary) -> String:
	var z := str(etat.get("zone", ""))
	if LIBELLES_COURTS.has(z):
		return str(LIBELLES_COURTS[z])
	return str(etat.get("libelle", "")).to_upper()


## Segment (0 rouge, 1 orange, 2 vert) qui contient la position 0-100 de l'aiguille.
static func segment(position: float) -> int:
	return 0 if position < Objectifs.SEUIL_ROUGE else (1 if position < Objectifs.SEUIL_VERT else 2)


## Barre à trois zones (56 × 4 texels, contour encre d'1 texel, graduations aux seuils) et aiguille (triangle 7 × 4 + trait traversant) ;
## `t` = côté d'un texel en px (3 au talon, 6 dans le panneau). `flash` : segment qui clignote (couleur <-> crème) quand `flash_on`.
## Écarté : segments ardoise, aiguille cachée. Position arrondie au texel (56 crans). Dessine sur le CanvasItem `c` à partir de `o` (coin haut gauche).
static func dessiner_barre(c: CanvasItem, o: Vector2, t: float, position: float, zone: String, flash := -1, flash_on := false) -> void:
	var encre := Style.ENCRE
	var creme := Style.TEXTE
	c.draw_rect(Rect2(o - Vector2(t, t), Vector2(58.0 * t, 6.0 * t)), encre)
	var ecarte := zone == "ecarte"
	var coul: Array = [PalettePixel.couleur("perte"), PalettePixel.couleur("ambre"), PalettePixel.couleur("gain")]
	var x0: Array = [0, 19, 37]
	var larg: Array = [19, 18, 19]
	for i in 3:
		var col: Color = PalettePixel.couleur("ardoise") if ecarte else coul[i]
		if i == flash and flash_on:
			col = creme
		c.draw_rect(Rect2(o + Vector2(float(x0[i]) * t, 0), Vector2(float(larg[i]) * t, 4.0 * t)), col)
	for g in [18, 36]:
		c.draw_rect(Rect2(o + Vector2(float(g) * t, 0), Vector2(t, 4.0 * t)), encre)
	if ecarte:
		return
	var nx := clampi(roundi(position / 100.0 * 56.0), 0, 55)
	# trait qui traverse la barre (crème, contour encre)
	c.draw_rect(Rect2(o + Vector2(float(nx - 1) * t, 0), Vector2(3.0 * t, 4.0 * t)), encre)
	c.draw_rect(Rect2(o + Vector2(float(nx) * t, 0), Vector2(t, 4.0 * t)), creme)
	# triangle pointe en bas au-dessus de la barre
	for r in 4:
		var demi := 3 - r
		var y := float(r - 4) * t
		c.draw_rect(Rect2(o + Vector2(float(nx - demi - 1) * t, y), Vector2(float(2 * demi + 3) * t, t)), encre)
	for r in 4:
		var demi := 3 - r
		var y := float(r - 4) * t
		c.draw_rect(Rect2(o + Vector2(float(nx - demi) * t, y), Vector2(float(2 * demi + 1) * t, t)), creme)