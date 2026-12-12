extends SceneTree
## Lot 13-F (F2) : le banquier affiché suit la date. Plus aucun « M. Lefranc » affiché après le relais de 03/2002 (Mme Morel) :
## libellés `presente` / `pas_presente` (jeton {banquier}), titre d'historique des présentations, et parties de bout en bout
## (Gérard 1977 -> 2008, Christine 1999 -> 2008, Gérard 1984 -> 2008) dont tout l'historique daté d'après 03/2002 est lu.

var _ok := 0
var _ko := 0
var _graines := Donnees.echelle(4, 2)


func _initialize() -> void:
	Donnees.fermer_pour_test()
	_libelles()
	_refus_versement()
	_parties()
	print("")
	print("=== test_banquier_date : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _libelles() -> void:
	print("--- libellés du banquier selon la date ---")
	var avant := Dates.ab(2002, 2)
	var apres := Dates.ab(2002, 3)
	for id in ["1977", "1984", "1989", "1994", "1999", "2004"]:
		Donnees.regler_chapitre(id)
		var t := Banquier.libelle("presente", "", Donnees.premiere_annee() * 12)
		verifier("Chapitre %s : le libellé « presente » n'a plus de jeton et nomme un banquier" % id, not t.contains("{") and (t.begins_with("M. Lefranc") or t.begins_with("Mme Morel")), t)
	Donnees.regler_chapitre("1999")
	verifier("1999, 02/2002 : « M. Lefranc présente : »", Banquier.libelle("presente", "", avant) == "M. Lefranc présente : ", Banquier.libelle("presente", "", avant))
	verifier("1999, 03/2002 : « Mme Morel présente : »", Banquier.libelle("presente", "", apres) == "Mme Morel présente : ", Banquier.libelle("presente", "", apres))
	verifier("1999, 03/2002 : refus « Mme Morel ne vous a pas encore présenté ce produit. »", Banquier.libelle("pas_presente", "", apres) == "Mme Morel ne vous a pas encore présenté ce produit.")
	verifier("1999, 02/2002 : refus « M. Lefranc ne vous a pas encore présenté ce produit. »", Banquier.libelle("pas_presente", "", avant) == "M. Lefranc ne vous a pas encore présenté ce produit.")
	verifier("titre d'historique daté de 2005 : « Mme Morel présente : PEL » (même si le chapitre actif est 1999)", Banquier.titre_historique({"produits": ["pel"], "ab": Dates.ab(2005, 6)}).begins_with("Mme Morel présente : "), Banquier.titre_historique({"produits": ["pel"], "ab": Dates.ab(2005, 6)}))
	Donnees.regler_chapitre("2004")
	verifier("2004 : « Mme Morel présente : » et refus de Mme Morel", Banquier.libelle("presente", "") == "Mme Morel présente : " and Banquier.libelle("pas_presente", "", Dates.ab(2006, 1)).begins_with("Mme Morel ne vous"))
	Donnees.regler_chapitre("")


## Le refus d'un versement automatique sur un produit pas encore présenté nomme le banquier de la date.
func _refus_versement() -> void:
	var e := EtatPartie.new()
	e.demarrer(_config("2004", 5))
	var refus := ""
	for pid in ["livret", "av", "sicav", "pel"]:
		if Versements.reglable(pid) and not Banquier.presente(e, pid):
			refus = str(Versements.programmer(e, pid, 100.0).get("msg", ""))
			break
	verifier("Versement refusé (produit non présenté) en 2004 : « Mme Morel ne vous a pas encore présenté ce produit. »", refus == "Mme Morel ne vous a pas encore présenté ce produit.", refus)


func _config(chap: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(chap, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


## Cherche « Lefranc » dans une valeur imbriquée.
func _cherche(v: Variant, chemin: String, out: Array) -> void:
	if v is String:
		if (v as String).contains("Lefranc") or (v as String).contains("LEFRANC"):
			out.append("%s : %s" % [chemin, (v as String).left(80)])
	elif v is Dictionary:
		for k in v:
			_cherche(v[k], chemin + "." + str(k), out)
	elif v is Array:
		for i in (v as Array).size():
			_cherche(v[i], chemin + "[%d]" % i, out)


func _parties() -> void:
	print("--- parties de bout en bout : tout l'historique d'après 03/2002 est lu ---")
	var limite := Dates.ab(2002, 3)
	for chap in ["1977", "1999", "1984"]:
		var vus := 0
		var apres := 0
		var trouves: Array = []
		var fins := 0
		for g in range(1, _graines + 1):
			var e := EtatPartie.new()
			e.demarrer(_config(chap, g))
			var prof := StrategieTest.profil_reference(g)
			var garde := 0
			while e.fin == "" and garde < 500:
				garde += 1
				StrategieTest.jouer_mois_profil(e, prof)
				e.avancer()
			if e.fin != "":
				fins += 1
			for h: Dictionary in e.historique:
				vus += 1
				var ab := e.ab_de(int(h.get("m", 0)))
				if ab > limite or (ab == limite and not str(h.get("titre", "")).contains("retraite")):
					apres += 1
					_cherche(h, "g%d %s" % [g, Dates.texte(ab)], trouves)
		verifier("Départ %s : %d parties menées jusqu'au bout (%d entrées d'historique, %d datées d'après 03/2002) sans « Lefranc » affiché après le relais" % [chap, _graines, vus, apres], fins == _graines and apres > 0 and trouves.is_empty(), str(trouves.slice(0, 4)) + " fins=%d" % fins)
