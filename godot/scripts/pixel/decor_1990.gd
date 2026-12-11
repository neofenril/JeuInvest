extends RefCounted
## Décor de la décennie 1994-2003, thème « 1990 » (lot 12, docs/52 §6) : caissons lumineux, panneau 4 × 3 et ses
## affiches, vitrines de la rue (vidéo club, téléphonie, cybercafé), porte vitrée et distributeur de la banque,
## combiné sans fil, parabole, drapeaux, fanions, étiquettes « € ». Tout est dessiné en code **dans la palette
## existante** (67 couleurs, aucune ajoutée) : alu = zinc_clair / gris_pierre, anthracite = goudron_sombre,
## écrans = gel (émissif), euro = bleu_vif + or. Pas de class_name (preload) ; sans dépendance à facades.gd.

const M := preload("res://scripts/pixel/matieres.gd")

const PANNEAU := Vector2i(96, 78)          # cadre 96 × 72, + 6 de consoles sous le cadre
const AFFICHE := Vector2i(90, 60)
const AFFICHES := ["pub_3615", "pub_portable", "pub_point_com", "pub_euro", "pub_internet"]
const PANNEAU_EN_HAUT := 9                  # spots au-dessus du cadre (le dessin du panneau les compte)


# --- Caissons d'enseigne -------------------------------------------------------------------------------------

## Caisson lumineux : cadre alu, face blanc chaud, lettres en couleur (émissives : elles restent allumées la nuit).
## e : échelle des lettres (2 pour une barre de 17, 3 pour 19+).
static func caisson(img: Image, x: int, y: int, l: int, h: int, texte: String, couleur: String, e := 2, dx := 0, face := "blanc_chaud") -> void:
	M.rect(img, x, y, l, h, "zinc_clair")
	M.rect(img, x, y, l, 1, "blanc_chaud")
	M.rect(img, x, y + h - 1, l, 1, "gris_pierre")
	M.rect(img, x + l - 1, y, 1, h, "gris_pierre")
	M.rect(img, x + 2, y + 2, l - 4, h - 4, face)
	M.rect(img, x + 2, y + h - 4, l - 4, 2, "creme" if face == "blanc_chaud" else "bleu_nuit")
	var tw := M.largeur_texte(texte, e)
	var tx := x + (l - tw) / 2 + dx          # dx : décalage du texte (lampadaire devant le caisson)
	var ty := y + (h - 5 * e) / 2
	if PalettePixel.emissive(couleur):
		M.texte(img, tx + 1, ty + 1, texte, "bois_sombre", e)
	M.texte(img, tx, ty, texte, couleur, e)
	for px in [x + 3, x + l - 4]:
		M.px(img, px, y + h - 2, "ardoise")          # pattes de fixation


## Petit caisson « LOTO » du tabac : 36 × 14, face rouge d'auvent, lettres blanches.
static func loto(img: Image, x: int, y: int) -> void:
	M.rect(img, x, y, 36, 14, "zinc_clair")
	M.rect(img, x + 2, y + 2, 32, 10, "rouge_auvent")
	M.rect(img, x + 2, y + 10, 32, 2, "brique")
	M.texte(img, x + 3, y + 2, "LOTO", "blanc_chaud", 2)
	M.rect(img, x, y, 36, 1, "blanc_chaud")
	M.rect(img, x + 35, y, 1, 14, "gris_pierre")
	M.rect(img, x, y + 13, 36, 1, "gris_pierre")


# --- Panneau publicitaire 4 × 3 (pignon aveugle) ----------------------------------------------------------------

## Cadre anthracite de 96 × 72 (face vide : crème), deux spots au-dessus, deux consoles dessous. Le coin haut gauche
## du **cadre** est (x, y) ; l'affiche (90 × 60) se pose en (x + 3, y + 3).
static func panneau(img: Image, x: int, y: int) -> void:
	for sx in [x + 22, x + 70]:
		M.rect(img, sx, y - 7, 2, 7, "goudron_sombre")                      # bras des spots
		M.rect(img, sx - 4, y - 9, 10, 3, "ardoise_sombre")                 # tête
		M.rect(img, sx - 3, y - 6, 8, 1, "or")                              # lentille
		M.rect(img, sx - 4, y - 9, 10, 1, "gris_pierre")
	M.rect(img, x, y, 96, 72, "goudron_sombre")
	M.rect(img, x, y, 96, 1, "ardoise")
	M.rect(img, x, y, 1, 72, "ardoise")
	M.rect(img, x + 95, y, 1, 72, "encre")
	M.rect(img, x, y + 71, 96, 1, "encre")
	M.rect(img, x + 3, y + 3, 90, 60, "creme")
	M.rect(img, x + 3, y + 63, 90, 9, "goudron_sombre")                      # tablette
	M.rect(img, x + 3, y + 63, 90, 1, "ardoise_sombre")
	for cx in [x + 12, x + 80]:
		M.rect(img, cx, y + 72, 4, 6, "ardoise_sombre")                      # consoles
		M.rect(img, cx, y + 72, 1, 6, "gris_pierre")
	for i in range(0, 96, 2):
		M.px(img, x + i, y + 78, "ombre_froide")


## Affiche du panneau (90 × 60) : « pub_3615 », « pub_portable », « pub_point_com », « pub_euro », « pub_internet ».
## Formes et un mot en lettres 5 × 7 (3 × 5 agrandies) : lisible sans lire.
static func affiche(id: String) -> Image:
	var a := M.vide(AFFICHE.x, AFFICHE.y)
	match id:
		"pub_3615":
			M.rect(a, 0, 0, 90, 60, "bleu_nuit")
			_minitel(a, 6, 12)
			M.texte(a, 42, 12, "3615", "ambre", 3)
			M.rect(a, 42, 31, 45, 1, "ambre")
			M.texte(a, 51, 36, "GAZETTE", "blanc_chaud", 1)
		"pub_portable":
			M.rect(a, 0, 0, 90, 60, "ciel")
			M.rect(a, 0, 44, 90, 16, "ciel_clair")
			_portable(a, 6, 5)
			M.texte(a, 33, 17, "FORFAIT", "bleu_nuit", 2)
			M.texte(a, 32, 16, "FORFAIT", "blanc_chaud", 2)
			for i in 5:
				M.rect(a, 34 + i * 10, 36, 6, 2, "blanc_chaud")
		"pub_point_com":
			M.rect(a, 0, 0, 90, 60, "bleu_vif")
			_point_com(a, 8, 9, "bleu_nuit")
			_point_com(a, 7, 8, "blanc_chaud")
			_arobase(a, 35, 36, "ambre")
			for i in 3:
				M.rect(a, 62 + i * 8, 40 + i * 3, 5, 2, "ciel")
		"pub_euro":
			M.rect(a, 0, 0, 90, 60, "bleu_vif")
			var cx := 45
			var cy := 30
			for k in 12:
				var ang := k * TAU / 12.0
				var sx := cx + roundi(sin(ang) * 24.0)
				var sy := cy - roundi(cos(ang) * 24.0)
				M.rect(a, sx - 1, sy, 3, 1, "lumiere")
				M.rect(a, sx, sy - 1, 1, 3, "lumiere")
			_euro(a, cx - 14, cy - 14, 3, "bleu_nuit")
			_euro(a, cx - 14, cy - 15, 3, "lumiere")
		"pub_internet":
			M.rect(a, 0, 0, 90, 60, "bleu_nuit")
			M.texte(a, 14, 5, "INTERNET", "blanc_chaud", 2)
			M.texte(a, 22, 19, "RAPIDE", "ambre", 2)
			M.rect(a, 33, 32, 24, 18, "creme")                                # moniteur
			M.rect(a, 35, 34, 20, 13, "gel")
			M.rect(a, 36, 36, 9, 1, "bleu_nuit")
			M.rect(a, 36, 39, 14, 1, "bleu_nuit")
			M.rect(a, 36, 42, 11, 1, "bleu_nuit")
			M.rect(a, 42, 50, 6, 3, "pierre_claire")
			M.rect(a, 37, 53, 16, 2, "pierre")
		_:
			M.rect(a, 0, 0, 90, 60, "creme")
	M.cadre(a, 0, 0, 90, 60, "blanc_chaud")
	return a


## « .COM » : le M de la police 3 × 5 se lisait « H » ; M dessiné à la main (17 × 25, deux jambages et un V central).
static func _point_com(img: Image, x: int, y: int, nom: String) -> void:
	M.texte(img, x, y, ".CO", nom, 5)
	var mx := x + M.largeur_texte(".CO", 5) + 5
	M.rect(img, mx, y, 4, 25, nom)
	M.rect(img, mx + 13, y, 4, 25, nom)
	M.rect(img, mx + 4, y, 3, 10, nom)
	M.rect(img, mx + 10, y, 3, 10, nom)
	M.rect(img, mx + 7, y + 8, 3, 8, nom)


static func _minitel(img: Image, x: int, y: int) -> void:
	M.rect(img, x, y, 28, 24, "creme")                                       # boîtier
	M.rect(img, x, y, 28, 1, "blanc_chaud")
	M.rect(img, x + 27, y, 1, 24, "pierre_ombre")
	M.rect(img, x + 3, y + 3, 22, 14, "encre")                               # écran
	M.rect(img, x + 4, y + 4, 20, 12, "gel")
	M.rect(img, x + 6, y + 6, 12, 1, "encre")
	M.rect(img, x + 6, y + 9, 15, 1, "encre")
	M.rect(img, x + 6, y + 12, 8, 1, "encre")
	M.rect(img, x - 2, y + 22, 32, 8, "pierre_claire")                        # clavier
	M.rect(img, x - 2, y + 22, 32, 1, "blanc_chaud")
	for i in 7:
		M.rect(img, x + i * 4, y + 24, 3, 2, "pierre_ombre")
	M.rect(img, x - 2, y + 29, 32, 1, "pierre_ombre")


static func _portable(img: Image, x: int, y: int) -> void:
	M.rect(img, x + 10, y, 2, 7, "ardoise")                                  # antenne
	M.rect(img, x + 10, y, 2, 1, "or")
	M.rect(img, x, y + 6, 22, 44, "ardoise_sombre")
	M.rect(img, x, y + 6, 22, 1, "gris_pierre")
	M.rect(img, x, y + 6, 1, 44, "ardoise")
	M.rect(img, x + 3, y + 10, 16, 12, "encre")
	M.rect(img, x + 4, y + 11, 14, 10, "gel")
	M.rect(img, x + 5, y + 13, 8, 1, "bleu_nuit")
	M.rect(img, x + 5, y + 16, 10, 1, "bleu_nuit")
	for j in 4:
		for i in 3:
			M.rect(img, x + 3 + i * 6, y + 26 + j * 5, 4, 3, "zinc_clair")


static func _arobase(img: Image, x: int, y: int, nom: String) -> void:
	for yy in range(-10, 11):
		for xx in range(-10, 11):
			var d := sqrt(float(xx * xx + yy * yy))
			var ring := d <= 10.2 and d > 8.0
			var inner := d <= 5.2 and d > 3.0
			var stem := xx >= 4 and xx <= 5 and yy >= -4 and yy <= 4
			if (ring and not (xx > 2 and yy > 1 and yy < 7)) or inner or stem:
				M.px(img, x + 10 + xx, y + 10 + yy, nom)


## Euro 9 × 9 agrandi de k (barres horizontales du milieu).
const _EURO := ["..#####..", ".##...##.", "##.......", "#######..", "##.......", "#######..", "##.......", ".##...##.", "..#####.."]


static func _euro(img: Image, x: int, y: int, k: int, nom: String) -> void:
	for j in 9:
		for i in 9:
			if String(_EURO[j])[i] == "#":
				M.rect(img, x + i * k, y + j * k, k, k, nom)


# --- Vitrines -----------------------------------------------------------------------------------------------

## Vidéo club : deux rangées de jaquettes (rectangles de couleur, sans titre) et une rangée de cassettes.
static func vitrine_video(img: Image, vx: int, vy: int, vl: int, vh: int) -> void:
	var cols := ["rouge_auvent", "bleu_vif", "orange", "vert", "sarcelle", "or", "brique", "ciel"]
	for rang in 2:
		var y := vy + 5 + rang * 14
		var k := 0
		var x := vx + 4
		while x + 7 <= vx + vl - 12:
			var c: String = cols[(k * 3 + rang * 5) % cols.size()]
			M.rect(img, x, y, 6, 10, c)
			M.rect(img, x, y, 6, 1, "blanc_chaud")
			M.rect(img, x + 1, y + 4, 4, 2, "nuit")
			M.rect(img, x, y + 9, 6, 1, "ardoise_sombre")
			x += 8
			k += 1
	M.rect(img, vx + 2, vy + vh - 9, vl - 14, 1, "ardoise_sombre")
	var x2 := vx + 4
	while x2 + 7 <= vx + vl - 12:
		M.rect(img, x2, vy + vh - 8, 6, 4, "nuit")
		M.rect(img, x2 + 1, vy + vh - 7, 4, 1, "zinc_clair")
		x2 += 8


## Téléphonie : deux étagères de portables (3 × 6, écran gel) sous une banderole bleue.
static func vitrine_telephonie(img: Image, vx: int, vy: int, vl: int, vh: int) -> void:
	M.rect(img, vx + 3, vy + 4, vl - 14, 6, "bleu_vif")
	M.rect(img, vx + 3, vy + 4, vl - 14, 1, "ciel")
	for rang in 2:
		var y := vy + 14 + rang * 12
		var x := vx + 5
		var k := 0
		while x + 5 <= vx + vl - 12:
			M.rect(img, x, y, 3, 6, "ardoise_sombre" if k % 3 != 1 else "zinc_clair")
			M.px(img, x + 1, y + 1, "gel")
			M.px(img, x + 1, y + 3, "gris_pierre")
			x += 6
			k += 1
		M.rect(img, vx + 3, y + 6, vl - 14, 1, "zinc_clair")


## Cybercafé : trois écrans beiges (10 × 8, écran gel) sur un comptoir.
static func vitrine_cyber(img: Image, vx: int, vy: int, vl: int, vh: int) -> void:
	var n := maxi(2, (vl - 16) / 24)
	for i in n:
		var x := vx + 6 + i * ((vl - 26) / maxi(1, n - 1)) if n > 1 else vx + 8
		var y := vy + vh - 24
		M.rect(img, x, y, 14, 12, "pierre_claire")
		M.rect(img, x, y, 14, 1, "blanc_chaud")
		M.rect(img, x + 2, y + 2, 10, 8, "gel")
		M.rect(img, x + 3, y + 4, 5, 1, "bleu_nuit")
		M.rect(img, x + 3, y + 7, 7, 1, "bleu_nuit")
		M.rect(img, x + 5, y + 12, 4, 3, "pierre")
		M.rect(img, x + 2, y + 15, 10, 1, "pierre_ombre")
	M.rect(img, vx + 2, vy + vh - 8, vl - 12, 3, "bois")
	M.rect(img, vx + 2, vy + vh - 8, vl - 12, 1, "caramel")


# --- Banque ---------------------------------------------------------------------------------------------------

## Porte vitrée à deux vantaux (alu et verre, reflets) dans le cadre PORTE_BANQUE (l × h) ; l'encadrement de
## pierre et l'arc de l'ancienne porte sont déjà dessinés par l'appelant.
static func porte_vitree(img: Image, x: int, y: int, l: int, h: int) -> void:
	M.rect(img, x, y, l, h, "ardoise_sombre")
	for k in 2:
		var bx := x + 1 + k * (l / 2)
		var bl := l / 2 - 2
		M.rect(img, bx, y + 1, bl, h - 1, "zinc_clair")
		M.rect(img, bx + 2, y + 3, bl - 4, h - 14, "bleu_ardoise")
		M.rect(img, bx + 2, y + 3, bl - 4, 2, "bleu_nuit")
		for i in 9:                                                       # reflets en diagonale
			M.px(img, bx + bl - 8 - i, y + 6 + i, "vitre_reflet")
			M.px(img, bx + bl - 9 - i, y + 6 + i, "ciel")
			M.px(img, bx + bl - 14 - i, y + 26 + i, "vitre_reflet")
		M.rect(img, bx + 2, y + 36, bl - 4, 1, "blanc_chaud")             # bande de sécurité
		M.rect(img, bx + 2, y + h - 10, bl - 4, 8, "ardoise")             # plinthe
		M.rect(img, bx, y + 1, bl, 1, "blanc_chaud")
	var cx := x + l / 2
	M.rect(img, cx - 5, y + 30, 2, 18, "gris_pierre")                     # poignées verticales
	M.rect(img, cx + 3, y + 30, 2, 18, "gris_pierre")
	M.rect(img, cx - 5, y + 30, 1, 18, "blanc_chaud")
	M.rect(img, cx + 3, y + 30, 1, 18, "blanc_chaud")


## Distributeur de billets de 1994 : boîtier gris, bandeau bleu, écran gel (émissif), pavé, fente, 18 × 34.
static func distributeur_gris() -> Image:
	var img := M.vide(18, 34)
	M.rect(img, 0, 0, 18, 34, "zinc_clair")
	M.rect(img, 0, 0, 18, 1, "blanc_chaud")
	M.rect(img, 16, 0, 2, 34, "gris_pierre")
	M.rect(img, 1, 1, 15, 4, "bleu_vif")                                  # bandeau
	M.rect(img, 2, 2, 5, 1, "blanc_chaud")
	M.rect(img, 2, 7, 12, 9, "ardoise_sombre")
	M.rect(img, 3, 8, 10, 7, "gel")
	M.rect(img, 4, 10, 6, 1, "bleu_nuit")
	M.rect(img, 4, 12, 8, 1, "bleu_nuit")
	for j in 4:
		for i in 3:
			M.rect(img, 3 + i * 4, 18 + j * 3, 3, 2, "ardoise")
	M.rect(img, 3, 30, 12, 2, "nuit")
	M.cadre(img, 0, 0, 18, 34, "ardoise")
	return img


## Combiné sans fil (7 × 14) : corps sombre, antenne, touches, écran ; origine : milieu du bas.
static func combine_sans_fil() -> Image:
	var img := M.vide(7, 14)
	M.rect(img, 5, 0, 1, 4, "gris_pierre")                                # antenne
	M.rect(img, 1, 3, 5, 11, "ardoise_sombre")
	M.rect(img, 1, 3, 5, 1, "gris_pierre")
	M.rect(img, 2, 5, 3, 2, "gel")
	for j in 2:
		M.px(img, 2, 8 + j * 2, "zinc_clair")
		M.px(img, 4, 8 + j * 2, "zinc_clair")
	M.px(img, 3, 12, "zinc_clair")
	M.cadre(img, 1, 3, 5, 11, "encre")
	return img


# --- Gazette --------------------------------------------------------------------------------------------------

## Ligne néon sous l'enseigne (gel, émissif), lettres 3 × 5 doublées : « 3615 GAZETTE » puis « GAZETTE.FR ».
static func ligne_neon(texte: String) -> Image:
	var l := M.largeur_texte(texte, 2)
	var img := M.vide(l + 2, 10)
	M.texte(img, 1, 0, texte, "gel", 2)
	return img


## Parabole 12 × 12 sur son mât ; origine : milieu du bas.
static func parabole() -> Image:
	var img := M.vide(12, 12)
	for y in 9:
		for x in 10:
			var dx := x - 4.5
			var dy := y - 4.0
			var d := sqrt(dx * dx + dy * dy)
			if d <= 4.7:
				M.px(img, x, y, "blanc_chaud" if (dx < 0 and dy < 0) else ("zinc_clair" if d < 3.2 else "gris_pierre"))
			if d <= 4.7 and d > 3.6:
				M.px(img, x, y, "ardoise")
	for i in 5:
		M.px(img, 5 + i / 2 + 1, 4 - i * 4 / 5, "ardoise_sombre")        # bras du récepteur
	M.rect(img, 5, 9, 2, 3, "ardoise_sombre")                              # mât
	return img


# --- Petits objets de la rue ----------------------------------------------------------------------------------

## Drapeau tricolore sur sa hampe : 6 × 4 en haut d'une hampe d'un pixel, 12 de haut ; origine : bas de la hampe.
static func drapeau() -> Image:
	var img := M.vide(7, 12)
	M.rect(img, 0, 0, 1, 12, "ardoise_sombre")
	for j in 4:
		M.px(img, 1, j, "bleu_vif")
		M.px(img, 2, j, "bleu_vif")
		M.px(img, 3, j, "blanc_chaud")
		M.px(img, 4, j, "blanc_chaud")
		M.px(img, 5, j, "rouge_auvent")
		M.px(img, 6, j, "rouge_auvent")
	return img


## Guirlande de fanions entre deux lampadaires : l × (affaissement + 6), ficelle d'un pixel, fanions tricolores.
static func fanions(l: int, creux := 14) -> Image:
	var img := M.vide(l, creux + 8)
	var k := 0
	for x in l:
		var t := float(x) / float(maxi(1, l - 1))
		var y := roundi(4.0 * t * (1.0 - t) * creux)
		M.px(img, x, y, "ardoise_sombre")
		if x % 12 == 6:
			var c: String = ["bleu_vif", "blanc_chaud", "rouge_auvent"][k % 3]
			M.rect(img, x - 1, y + 1, 3, 3, c)
			M.px(img, x, y + 4, c)
			k += 1
	return img


## Étiquette de double affichage F / € : 5 × 5, blanc chaud, un « € » orangé (illisible à ×1 : voulu).
static func etiquette_euro() -> Image:
	var img := M.vide(5, 5)
	M.rect(img, 0, 0, 5, 5, "blanc_chaud")
	M.px(img, 1, 1, "orange")
	M.px(img, 2, 1, "orange")
	M.px(img, 1, 2, "orange")
	M.px(img, 1, 3, "orange")
	M.px(img, 2, 3, "orange")
	M.px(img, 3, 2, "orange")
	return img


## Affiche « € » du tabac à l'arrivée de l'euro : 16 × 12, euro or sur bleu vif et deux sachets de pièces.
static func affiche_tabac_euro() -> Image:
	var img := M.vide(16, 12)
	M.rect(img, 0, 0, 16, 12, "bleu_vif")
	M.cadre(img, 0, 0, 16, 12, "blanc_chaud")
	_euro(img, 2, 2, 1, "or")
	M.rect(img, 11, 3, 3, 5, "blanc_chaud")
	M.rect(img, 11, 3, 3, 1, "pierre_ombre")
	M.px(img, 12, 5, "or")
	M.rect(img, 6, 8, 3, 2, "or")
	return img
