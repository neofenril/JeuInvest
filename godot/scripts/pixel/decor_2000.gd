extends RefCounted
## Décor du thème « 2000 » (2004-2008, lot 13-décor, docs/59 §2.2) et panneaux électoraux (docs/59 §2.1) : écran plat de la
## Gazette, cinq affiches du panneau 4 × 3, distributeur à écran couleur, vitrines, chevalet, potelets, panneaux
## d'élection. Tout est dessiné en code **dans la palette de 67 couleurs** (0 couleur ajoutée).

const M := preload("res://scripts/pixel/matieres.gd")

const AFFICHES := ["pub_ecran_plat", "pub_tnt", "pub_mp3", "pub_gps", "pub_tactile"]
const AFFICHE := Vector2i(90, 60)


# --- Panneaux d'élection (réutilisable) -----------------------------------------------------------------------------

## Quatre panneaux métalliques numérotés (72 × 40) : cadre sombre, numéro blanc, affiche = aplat de couleur sans visage ni
## nom (une déchirée). Origine par défaut : milieu du bas.
static func panneaux_election() -> Image:
	var img := M.vide(72, 40)
	var couleurs := ["bleu_vif", "rouge_auvent", "vert", "or"]
	for k in 4:
		var x := k * 18
		M.rect(img, x + 7, 30, 2, 10, "goudron_sombre")                          # pied
		M.rect(img, x, 0, 16, 30, "goudron_sombre")
		M.rect(img, x, 0, 16, 1, "ardoise")
		M.texte(img, x + 6, 2, str(k + 1), "blanc_chaud", 1)
		M.rect(img, x + 2, 9, 12, 19, "blanc_chaud")
		M.rect(img, x + 3, 10, 10, 11, couleurs[k])
		M.rect(img, x + 3, 22, 10, 2, "pierre_claire")
		M.rect(img, x + 3, 25, 6, 1, "pierre_claire")
		if k == 1 or k == 3:                                                      # affiche déchirée
			for i in 5:
				M.px(img, x + 9 + i % 4, 9 + i, "goudron_sombre")
				M.px(img, x + 10 + i % 3, 9 + i, "pierre")
	return img


# --- Objets de la rue --------------------------------------------------------------------------------------------

## Chevalet d'ardoise du café (12 × 20) : trois lignes de craie illisibles. Origine : milieu du bas.
static func chevalet() -> Image:
	var img := M.vide(12, 20)
	M.rect(img, 1, 8, 2, 12, "goudron_sombre")
	M.rect(img, 9, 8, 2, 12, "goudron_sombre")
	M.rect(img, 0, 0, 12, 14, "bois_sombre")
	M.rect(img, 1, 1, 10, 12, "ardoise_sombre")
	for j in 3:
		M.rect(img, 2, 3 + j * 3, 8 - j * 2, 1, "blanc_chaud")
	return img


## Potelet anti-stationnement (3 × 16) : fût sombre, tête claire.
static func potelet() -> Image:
	var img := M.vide(3, 16)
	M.rect(img, 0, 0, 3, 16, "goudron_sombre")
	M.rect(img, 0, 0, 3, 3, "zinc_clair")
	return img


## Distributeur à écran couleur (18 × 34, même taille que le gris) : boîtier alu, bandeau bleu, écran gel avec une bande ambre.
static func distributeur_couleur() -> Image:
	var img := M.vide(18, 34)
	M.rect(img, 0, 0, 18, 34, "zinc_clair")
	M.rect(img, 0, 0, 18, 1, "blanc_chaud")
	M.rect(img, 16, 0, 2, 34, "gris_pierre")
	M.rect(img, 1, 1, 15, 4, "bleu_vif")
	M.rect(img, 2, 2, 7, 1, "blanc_chaud")
	M.rect(img, 2, 7, 12, 10, "goudron_sombre")
	M.rect(img, 3, 8, 10, 8, "gel")
	M.rect(img, 3, 8, 10, 2, "ambre")
	M.rect(img, 4, 12, 6, 1, "bleu_nuit")
	M.rect(img, 4, 14, 8, 1, "bleu_nuit")
	for j in 4:
		for i in 3:
			M.rect(img, 3 + i * 4, 19 + j * 3, 3, 2, "ardoise")
	M.rect(img, 3, 31, 12, 2, "nuit")
	M.cadre(img, 0, 0, 18, 34, "goudron_sombre")
	return img


# --- Vitrines -------------------------------------------------------------------------------------------------

## Téléphonie 2004 : deux étagères de téléphones à clapet (3 × 6, charnière 1 px gris) sous une banderole bleue.
static func vitrine_clapets(img: Image, vx: int, vy: int, vl: int, _vh: int) -> void:
	M.rect(img, vx + 3, vy + 4, vl - 14, 6, "bleu_vif")
	M.rect(img, vx + 3, vy + 4, vl - 14, 1, "ciel")
	for rang in 2:
		var y := vy + 14 + rang * 12
		var x := vx + 5
		var k := 0
		while x + 5 <= vx + vl - 12:
			M.rect(img, x, y, 3, 6, "ardoise_sombre" if k % 3 != 1 else "zinc_clair")
			M.px(img, x + 1, y + 1, "gel")
			M.rect(img, x, y + 3, 3, 1, "gris_pierre")
			x += 6
			k += 1
		M.rect(img, vx + 3, y + 6, vl - 14, 1, "zinc_clair")


## Agence immobilière (2007) : annonces (8 × 10, vignette 3 × 3 ciel ou brique, aucun prix lisible).
static func vitrine_immobilier(img: Image, vx: int, vy: int, vl: int, vh: int) -> void:
	var k := 0
	for rang in 2:
		var x := vx + 5
		while x + 8 <= vx + vl - 12:
			var y := vy + 6 + rang * 14
			M.rect(img, x, y, 8, 10, "blanc_chaud")
			M.rect(img, x + 1, y + 1, 3, 3, "ciel" if k % 2 == 0 else "brique")
			M.rect(img, x + 1, y + 5, 6, 1, "pierre")
			M.rect(img, x + 1, y + 7, 4, 1, "pierre")
			x += 11
			k += 1
	M.rect(img, vx + 2, vy + vh - 6, vl - 12, 3, "bois")


## Affichettes de promotion (rectangles or) sur la vitrine de la supérette.
static func affichettes(img: Image, vx: int, vy: int, vl: int) -> void:
	var x := vx + 6
	var k := 0
	while x + 9 <= vx + vl - 14:
		M.rect(img, x, vy + 5 + (k % 2) * 3, 9, 7, "or")
		M.rect(img, x + 1, vy + 6 + (k % 2) * 3, 7, 1, "blanc_chaud")
		M.rect(img, x + 1, vy + 8 + (k % 2) * 3, 4, 1, "perte_papier")
		x += 14
		k += 1


# --- Affiches du panneau 4 × 3 -----------------------------------------------------------------------------------

## Texte en lettres 3 × 5 agrandies, avec un M à la main (le M de la police 3 × 5 se lit « H »).
static func _texte(img: Image, x: int, y: int, t: String, nom: String, e: int) -> void:
	var cx := x
	for ch in t:
		if ch == "M":
			var cells := ["10001", "11011", "10101", "10001", "10001"]
			for j in 5:
				for i in 5:
					if String(cells[j])[i] == "1":
						M.rect(img, cx + i * e, y + j * e, e, e, nom)
			cx += 6 * e
		else:
			M.texte(img, cx, y, ch, nom, e)
			cx += 4 * e


static func _largeur(t: String, e: int) -> int:
	var w := 0
	for ch in t:
		w += (6 if ch == "M" else 4) * e
	return w - e


static func affiche(id: String) -> Image:
	var a := M.vide(AFFICHE.x, AFFICHE.y)
	match id:
		"pub_ecran_plat":
			M.rect(a, 0, 0, 90, 60, "bleu_vif")
			M.rect(a, 18, 8, 54, 32, "goudron_sombre")
			M.rect(a, 20, 10, 50, 28, "nuit")
			for i in 10:
				M.px(a, 56 - i, 11 + i, "vitre_reflet")
				M.px(a, 57 - i, 11 + i, "ciel")
			M.rect(a, 41, 40, 8, 4, "goudron_sombre")
			M.rect(a, 34, 44, 22, 2, "goudron_sombre")
			_texte(a, 30, 48, "PLAT", "ambre", 2)
		"pub_tnt":
			M.rect(a, 0, 0, 90, 60, "bleu_nuit")
			M.rect(a, 8, 20, 32, 24, "ardoise_sombre")
			M.rect(a, 10, 22, 28, 20, "nuit")
			M.rect(a, 12, 24, 24, 16, "gel")
			M.rect(a, 12, 14, 24, 6, "zinc_clair")
			M.rect(a, 12, 14, 24, 1, "blanc_chaud")
			M.px(a, 32, 17, "ambre")
			for i in 4:
				M.rect(a, 46 + i * 2, 10 + i * 6, 16 - i * 3, 2, "blanc_chaud")
			_texte(a, 48, 38, "TNT", "ambre", 3)
		"pub_mp3":
			M.rect(a, 0, 0, 90, 60, "neon_rose")
			M.rect(a, 38, 14, 10, 10, "encre")                                     # tête
			M.rect(a, 36, 24, 14, 18, "encre")                                     # corps
			M.rect(a, 50, 18, 3, 3, "encre")                                       # bras levé
			M.rect(a, 53, 12, 3, 8, "encre")
			M.rect(a, 32, 28, 4, 3, "encre")
			M.rect(a, 36, 42, 5, 16, "encre")
			M.rect(a, 45, 42, 5, 14, "encre")
			for j in 14:                                                           # fil d'écouteurs
				M.px(a, 37, 22 + j, "blanc_chaud")
			M.px(a, 38, 18, "blanc_chaud")
			_texte(a, 62, 38, "MP3", "blanc_chaud", 2)
		"pub_gps":
			M.rect(a, 0, 0, 90, 60, "vert")
			M.rect(a, 0, 26, 90, 7, "blanc_chaud")
			M.rect(a, 38, 0, 7, 60, "blanc_chaud")
			for i in 26:
				M.rect(a, 56 + i, 33 + i, 5, 2, "blanc_chaud")
			for i in 11:                                                           # flèche
				M.rect(a, 62 - i, 6 + i, 2 * i + 1, 1, "ambre")
			M.rect(a, 60, 17, 5, 8, "ambre")
			_texte(a, 6, 8, "GPS", "blanc_chaud", 2)
		"pub_tactile":
			M.rect(a, 0, 0, 90, 60, "ciel")
			M.rect(a, 0, 46, 90, 14, "ciel_clair")
			M.rect(a, 30, 4, 24, 46, "goudron_sombre")
			M.rect(a, 32, 8, 20, 36, "gel")
			M.rect(a, 34, 12, 10, 2, "bleu_nuit")
			M.rect(a, 34, 18, 14, 2, "bleu_nuit")
			M.rect(a, 34, 24, 8, 2, "bleu_nuit")
			M.rect(a, 54, 28, 10, 24, "peau_claire")                               # main
			M.rect(a, 50, 30, 4, 4, "peau_claire")
			M.rect(a, 54, 28, 2, 24, "peau_ombre")
			_texte(a, 4, 50, "TACTILE", "bleu_nuit", 1)
		_:
			M.rect(a, 0, 0, 90, 60, "creme")
	M.cadre(a, 0, 0, 90, 60, "blanc_chaud")
	return a
