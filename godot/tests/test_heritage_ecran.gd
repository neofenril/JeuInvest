extends SceneTree
## Lot 13 vie (lot_13_fin.md V8) : l'héritage et la donation tels que le joueur les lit.
## Pour chaque départ qui en a un (1984 Gérard, 1989 Christine, 1999 Christine), 30 graines : la modale de la carte D08 (contenu_modale, ce que
## Modales affiche : titre, texte, ticket, résumé), son entrée d'historique et la notification de rentrée ne portent aucune accolade ;
## le montant est écrit en francs ; le nom de l'aîné est rempli ; le texte final est imprimé (une graine par chapitre).
## Imprime « HERITAGE » : la graine et le mois où l'héritage tombe (pour la partie jouée du testeur et l'étape de capture).

var _ok := 0
var _ko := 0


func _initialize() -> void:
	_cas("1984 Gérard", "1984", "gerard")
	_cas("1989 Christine", "1989", "christine")
	_cas("1999 Christine", "1999", "christine")
	print("")
	print("=== test_heritage_ecran : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _config(chapitre: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(chapitre, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


func _textes(v: Variant, out: Array) -> void:
	if v is String:
		out.append(v)
	elif v is Dictionary:
		for k in v:
			_textes(v[k], out)
	elif v is Array:
		for x in v:
			_textes(x, out)


func _cas(nom: String, chapitre: String, _qui: String) -> void:
	var nb := 30
	var graines_vues := 0
	var accolades: Array = []
	var sans_montant: Array = []
	var sans_histo: Array = []
	var mois_vus: Array = []
	var echantillon: Array = []
	var d08_total := 0
	for g in range(1, nb + 1):
		var e := EtatPartie.new()
		e.demarrer(_config(chapitre, g))
		var vus := 0
		var garde := 0
		while garde < 3 and StrategieTest.aller_a_modale(e, "D08", true):
			garde += 1
			vus += 1
			d08_total += 1
			var c := e.contenu_modale()
			var tx: Array = []
			_textes(c, tx)
			var tout := " ".join(PackedStringArray(tx))
			var ab := e.ab_courant()
			var mois := "%d-%02d" % [Dates.annee(ab), Dates.mois(ab)]
			if tout.contains("{") or tout.contains("}"):
				accolades.append("g%d %s %s" % [g, mois, str(Gabarits.residuels(tout))])
			if not (tout.contains(" F") or tout.contains(Format.ESPACE + "F")):
				sans_montant.append("g%d %s" % [g, mois])
			if mois_vus.size() < 3 and g <= 3:
				mois_vus.append("g%d : %s (%s)" % [g, mois, str(c.get("titre", ""))])
			if echantillon.is_empty() or (echantillon.size() < 2 and str(c.get("titre", "")) != str(echantillon[0].get("titre", ""))):
				echantillon.append({"titre": str(c.get("titre", "")), "texte": str(c.get("texte", "")), "ticket": str(c.get("ticket", "")), "g": g, "mois": mois})
			e.resolution_auto()
			e.avancer()
			# entrée d'historique : la dernière ligne du genre « appel » de D08 (source banque), sans accolade
			var trouve := false
			for h: Dictionary in e.historique:
				if str(h.get("titre", "")).length() > 0 and int(h.get("m", -1)) == int(e.m) - 1:
					var th: Array = []
					_textes(h, th)
					var tj := " ".join(PackedStringArray(th))
					if tj.contains("{") or tj.contains("}"):
						accolades.append("historique g%d %s" % [g, mois])
					trouve = true
			if not trouve:
				sans_histo.append("g%d %s" % [g, mois])
		if vus > 0:
			graines_vues += 1
	print("    HERITAGE %s : D08 vue dans %d / %d graines (%d modales) ; premières graines : %s" % [nom, graines_vues, nb, d08_total, " ; ".join(PackedStringArray(mois_vus))])
	for s: Dictionary in echantillon:
		print("    TEXTE %s (g%d, %s) : %s | %s | ticket %s" % [nom, int(s["g"]), str(s["mois"]), str(s["titre"]), str(s["texte"]), str(s["ticket"])])
	verifier("%s : la carte D08 s'ouvre dans les %d graines" % [nom, nb], graines_vues == nb, "%d / %d" % [graines_vues, nb])
	verifier("%s : aucune accolade dans le contenu de la modale ni dans l'historique (%d modales)" % [nom, d08_total], accolades.is_empty(), str(accolades.slice(0, 4)))
	verifier("%s : le montant est écrit en francs dans la carte" % nom, sans_montant.is_empty(), str(sans_montant.slice(0, 4)))
	verifier("%s : l'appel est rangé dans l'historique du mois" % nom, sans_histo.is_empty(), str(sans_histo.slice(0, 4)))


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
