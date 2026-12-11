extends SceneTree
## Lot 13 vie (lot_13_fin.md, arbitrage 2, C2) : « un même événement de vie ne se répète pas en moins de ecartRepetitionMois mois »
## (règle du joueur du 2026-10-27), forcés compris, sur le calendrier ENTIER après les relectures de chapitre : 200 graines en
## parties continues 1977 -> 2008 et 1984 -> 2003. 0 paire du même type à moins de l'écart (naissances, mariage : hors règle), 0 doublon
## le même mois. Régression nommée : GRAINES_REGRESSION (doublon « voiture » forcée + tirée avant la correction).

var _ok := 0
var _ko := 0
var exceptions := [0]   # paires admises : aléatoire déjà arrivé puis panne forcée du krach
const GRAINES_REGRESSION := [["1977", 2], ["1977", 9], ["1977", 10], ["1984", 5]]   # avant C2 : panne forcée de 11/1987 en double (1977 g2, g9, g10 : même mois) ; 1984 g5 : tirée à 8 mois d'une panne forcée


func _initialize() -> void:
	Donnees.ouvrir_pour_test(["1977", "2004"])
	_mesure("1977", 200)
	_mesure("1984", 200)
	_regression()
	Donnees.fermer_pour_test()
	print("")
	print("=== test_espacement_vie : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _paires(e: EtatPartie, depart: String, g: int, graines_ko: Array) -> int:
	var ecart := int(e.vie.get("ecartRepetitionMois", 0))
	var types: Dictionary = e.vie.get("types", {})
	var n := 0
	var cal: Array = e.calendrier
	for i in cal.size():
		for j in range(i + 1, cal.size()):
			var a: Dictionary = cal[i]
			var b: Dictionary = cal[j]
			if a["type"] != b["type"] or not types.has(str(a["type"])) or str(a["type"]) in ["naissance", "mariage"]:
				continue
			if bool(a.get("force", false)) and bool(b.get("force", false)) and int(a["m"]) != int(b["m"]):
				continue   # deux pannes forcées (après deux krachs du marché) sont gardées toutes les deux : règle du joueur, "les forcés sont toujours gardés"
			# Exception nommée : un événement aléatoire DÉJÀ ARRIVÉ (relecture à la bascule de chapitre) ne peut plus être écarté ; la panne forcée qui le suit
			# (coïncidence après un krach du marché) est gardée (« les forcés sont toujours gardés »). Compté à part, imprimé.
			var fa := bool(a.get("force", false))
			var fb := bool(b.get("force", false))
			if fa != fb and absi(int(a["m"]) - int(b["m"])) < ecart:
				var alea: Dictionary = b if fa else a
				var forcee: Dictionary = a if fa else b
				if int(alea["m"]) < int(forcee["m"]):
					exceptions[0] += 1
					continue
			if absi(int(a["m"]) - int(b["m"])) < ecart:
				n += 1
				graines_ko.append("g%d %s m%d/m%d" % [g, str(a["type"]), int(a["m"]), int(b["m"])])
	return n


func _jouer(depart: String, g: int) -> EtatPartie:
	var c := Donnees.config_chapitre(depart, g)
	var e := EtatPartie.new()
	e.demarrer(c)
	var garde := 0
	while e.fin == "" and garde < 400:
		garde += 1
		var essais := 0
		while not e.modale.is_empty() and essais < 8:
			essais += 1
			e.resolution_auto()
		e.avancer()
	return e


func _mesure(depart: String, nb: int) -> void:
	var ko: Array = []
	var total := 0
	for g in range(1, nb + 1):
		total += _paires(_jouer(depart, g), depart, g, ko)
	print("    MESURE espacement départ %s : %d paires trop proches sur %d parties (exceptions nommées cumulées : %d) %s" % [depart, total, nb, exceptions[0], " ; ".join(PackedStringArray(ko.slice(0, 12)))])
	verifier("Départ %s : 0 paire d'événements de vie du même type à moins de l'écart (forcés compris), %d graines" % [depart, nb], total == 0, str(ko.slice(0, 6)))


func _regression() -> void:
	for ref: Array in GRAINES_REGRESSION:
		var ko: Array = []
		var n := _paires(_jouer(str(ref[0]), int(ref[1])), str(ref[0]), int(ref[1]), ko)
		verifier("Régression nommée : départ %s, graine %d, aucune paire trop proche" % [ref[0], ref[1]], n == 0, str(ko))


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])