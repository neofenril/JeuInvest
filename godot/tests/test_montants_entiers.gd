extends Node
## Lot 11, recette M2 / M3 : plus de centimes dans les textes joueur sous 1 000 F (« 355,38 F de plus chaque mois », « Enfants (1) 704,82 F »,
## « Il manque 6,33 F »), et « Il manque » cohérent avec les montants affichés autour (facture 9 738 F, compte 9 731 F -> 7 F).

var _ok := 0
var _ko := 0
var _centimes := RegEx.create_from_string("\\d,\\d\\d")


func _ready() -> void:
	_manque()
	_textes_vie()
	_foyer()
	print("")
	print("=== test_montants_entiers : %d OK, %d KO ===" % [_ok, _ko])
	get_tree().quit(1 if _ko > 0 else 0)


func verifier(nom: String, ok: bool, detail: String = "") -> void:
	if ok:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, "  ", detail)


func _f(francs: float) -> float:
	return francs / Format.TAUX_EURO


func _manque() -> void:
	var a := Dates.lire("1991-12")
	var facture := _f(9737.60)
	var compte := _f(9731.27)
	var t := Format.manque(facture, compte, a)
	verifier("Il manque : facture %s, compte %s -> « %s » (7 F, la différence des montants affichés)" % [Format.entier(facture, a), Format.entier(compte, a), t],
		t == "7" + Format.ESPACE + "F" and Format.entier(facture, a) == "9" + Format.ESPACE + "738" + Format.ESPACE + "F" and Format.entier(compte, a) == "9" + Format.ESPACE + "731" + Format.ESPACE + "F", t)
	verifier("Il manque : sans centimes (3,4 F de plus que le compte arrondi -> entier)", not _centimes.search(Format.manque(_f(500.4), _f(300.0), a)) and Format.manque(_f(500.4), _f(300.0), a) == "200" + Format.ESPACE + "F")
	verifier("Il manque : jamais négatif", Format.manque(_f(100.0), _f(900.0), a) == "0" + Format.ESPACE + "F")
	verifier("Il manque : en euros après 2002", Format.manque(1500.4, 700.0, Dates.lire("2003-01")) == "800" + Format.ESPACE + "€")


func _textes_vie() -> void:
	var e := EtatPartie.new()
	e.demarrer(Donnees.config_chapitre("1989", 5))
	var impact := _f(355.38)
	var aug := e.texte_vie({"type": "augmentation", "pct": 4.0, "duree": -1, "impact": impact, "montant": 0.0})
	verifier("courrier d'augmentation : « 355 F de plus chaque mois », sans centimes", aug.contains("355" + Format.ESPACE + "F") and not _centimes.search(aug), aug)
	var naiss := e.texte_vie({"type": "naissance", "n": 1, "prenoms": ["Léa"], "montant": _f(677.09)})
	verifier("naissance : « 677 F » sans centimes", not _centimes.search(naiss) and naiss.contains("677" + Format.ESPACE + "F"), naiss)
	var voiture := e.texte_vie({"type": "voiture", "montant": _f(704.82)})
	verifier("événement de coût sous 1 000 F : « 705 F » sans centimes", not _centimes.search(voiture) and voiture.contains("705" + Format.ESPACE + "F"), voiture)


func _foyer() -> void:
	var e := EtatPartie.new()
	e.demarrer(Donnees.config_chapitre("1984", 5))
	e.enfants = 1
	var lignes := ModaleFoyer.lignes_foyer(e)
	var sans := true
	var vus := []
	for l: Array in lignes:
		if str(l[0]) == "Baguette":
			continue   # un prix : toujours 2 décimales
		vus.append("%s %s" % [l[0], l[1]])
		if _centimes.search(str(l[1])):
			sans = false
	verifier("« Mon foyer » : salaire, loyer, vie courante, enfants, reste du mois sans centimes", sans, str(vus))
