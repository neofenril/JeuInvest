extends SceneTree
## Recette socle 12 : parties jouées en entier (Gérard 1984 -> 1993, Christine 1989 -> 1993), balayage de jetons {xxx},
## indemnité de licenciement (texte, montant, témoins), lecture des erreurs par le lanceur.

var _re := RegEx.new()
var _jetons := {}
var _textes := 0


func _initialize() -> void:
	_re.compile("\\{[A-Za-z_0-9]*\\}|\\bnull\\b|<null>|\\bNaN\\b|\\binf\\b")
	var depart := "1984"
	var graines: Array = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 37]
	var fins := 0
	var licenciements := 0
	var parties := 0
	for id in ["1984", "1989"]:
		for g in graines:
			parties += 1
			var c := Donnees.config_chapitre(id, g)
			c["banquier"] = true
			c["cartes"] = true
			c["projets"] = true
			c["rue"] = true
			var e := EtatPartie.new()
			e.demarrer(c)
			var garde := 0
			var vu_lic := {}
			while e.fin == "" and garde < 400:
				garde += 1
				if not e.modale.is_empty():
					var c0 := e.contenu_modale()
					_balayer(c0, "%s/g%d modale0" % [id, g])
					if c0.get("kind", "") == "vie" and c0.get("effet", "") == "revenu":
						_licenciement(e, c0, id, g, vu_lic)
				StrategieTest.jouer_mois(e, g % 2 == 0)
				var essais := 0
				while not e.modale.is_empty() and essais < 8:
					essais += 1
					var cm := e.contenu_modale()
					_balayer(cm, "%s/g%d modale" % [id, g])
					if cm.get("kind", "") == "vie" and cm.get("effet", "") == "revenu":
						_licenciement(e, cm, id, g, vu_lic)
					e.resolution_auto()
				var r := e.avancer()
				_balayer(r.get("notifs", []), "%s/g%d notifs" % [id, g])
				for n in r.get("notifs", []):
					if n.get("type", "") == "vie" and n.has("revenu"):
						_licenciement_notif(e, n, id, g, vu_lic)
			if e.fin == "fin":
				fins += 1
			_balayer(e.historique, "%s/g%d historique" % [id, g])
			_balayer(e.journal, "%s/g%d journal" % [id, g])
			var b := Bilan.calculer(e)
			_balayer(b, "%s/g%d bilan" % [id, g])
			licenciements += vu_lic.size()
	print("PARTIES ", parties, " finies ", fins, " textes balayes ", _textes, " licenciements vus ", licenciements)
	print("JETONS ", _jetons.size())
	for k in _jetons:
		print("  JETON ", k, " x", _jetons[k])
	quit(1 if (fins != parties or _jetons.size() > 0) else 0)


func _licenciement(e: EtatPartie, c: Dictionary, id: String, g: int, vu: Dictionary) -> void:
	var t := str(c.get("titre", ""))
	if t.to_lower().find("licenci") >= 0:
		var cle := "%s/g%d/%d" % [id, g, e.m]
		vu[cle] = true
		print("LIC modale ", cle, " ", Dates.texte(e.ab_courant()), " : ", c.get("texte", ""), " | revenu ", c.get("revenu", {}))


func _licenciement_notif(e: EtatPartie, n: Dictionary, id: String, g: int, vu: Dictionary) -> void:
	var t := str(n.get("titre", ""))
	if t.to_lower().find("licenci") >= 0:
		print("LIC notif ", id, "/g", g, " ", Dates.texte(e.ab_courant()), " : ", n.get("texte", ""), " | revenu ", n.get("revenu", {}))


func _balayer(v: Variant, ou: String) -> void:
	if v is String:
		_textes += 1
		var m := _re.search(v.replace("{mise}", ""))   # {mise} : gabarit de la légende du krach, rempli à l'affichage (préexistant, main compris)
		if m != null:
			var k := "%s : %s dans « %s »" % [ou, m.get_string(), (v as String).substr(0, 90)]
			_jetons[k] = int(_jetons.get(k, 0)) + 1
	elif v is Dictionary:
		for k in v:
			_balayer(v[k], ou)
	elif v is Array:
		for x in v:
			_balayer(x, ou)



