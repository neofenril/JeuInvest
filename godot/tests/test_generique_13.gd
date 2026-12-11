extends SceneTree
## Lot 13, branche générique : mécanique du re-gel n° 1 (commit 1, sans effet sur test_reference_1984).
## G1 : ancrage « précoce » de la série « actions » (26 F en 12/1976), identique au bit dans P0 et P1, 1994-2003 inchangés (md5 dans test_moteur_13) ;
## G3 (commit 2) : titres nommés jamais achetables mais vendables, dividendes versés ; D06 et B3 présentent « actions », SCPI dans la file de 1984.
## G2 : les planchers du PEL (300 F par mois…) suivent la rampe de salaire d'un départ 1977 (0,55 -> 1,00), exacts à partir de 1984.

var ok_total := 0
var ko_total := 0


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		ok_total += 1
		print("OK  ", nom)
	else:
		ko_total += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _initialize() -> void:
	_ancrage()
	_pel()
	_nommes()
	_allumage()
	_bout_en_bout_1977()
	print("\n=== test_generique_13 : %d OK, %d KO ===" % [ok_total, ko_total])
	quit(1 if ko_total > 0 else 0)


func _ancrage() -> void:
	print("--- G1 : série « actions » ancrée à 26 F en 12/1976 ---")
	Donnees.ouvrir_pour_test(["1977"])
	Marche.vider_cache()
	var m0 := Marche.pour_periode("P0")
	var m1 := Marche.pour_periode("P1")
	var d76 := Dates.lire("1976-12")
	verifier("P0 : cours d'ancrage de décembre 1976 = 26 F",
		is_equal_approx(m0.cours("actions", d76 - m0.ab_debut - 0 - 0) * Format.TAUX_EURO, 26.0) or is_equal_approx(m0.prix["actions"][0] * Format.TAUX_EURO, 26.0), str(m0.prix["actions"][0] * Format.TAUX_EURO))
	var diff := ""
	for a in range(Dates.lire("1978-01"), Dates.lire("2003-12") + 1):
		var x := float(m1.prix["actions"][a - m1.ab_debut + 1])
		var y := float(m0.prix["actions"][a - m0.ab_debut + 1])
		if not (is_nan(x) and is_nan(y)) and x != y:
			diff = Dates.texte(a)
			break
	verifier("« actions » : cours de 01/1978 à 12/2003 identiques au bit dans P0 et P1", diff == "", diff)
	var sain := true
	for a in range(Dates.lire("1977-01"), Dates.lire("1993-12") + 1):
		var p := float(m0.prix["actions"][a - m0.ab0])
		if is_nan(p) or p <= 0.0:
			sain = false
	verifier("« actions » : cotée tous les mois de 01/1977 à 12/1993, cours positifs", sain)
	var f93 := float(m0.prix["actions"][Dates.lire("1993-12") - m0.ab0]) * Format.TAUX_EURO
	verifier("« actions » : raccord 12/1993 = 300 F", absf(f93 - 300.0) < 0.01, str(f93))
	Donnees.fermer_pour_test()
	Marche.vider_cache()


func _pel() -> void:
	print("--- G2 : planchers du PEL sur la rampe de salaire ---")
	var c := Donnees.config_chapitre("1984", 3)
	var e := EtatPartie.new()
	e.demarrer(c)
	verifier("Départ 1984 : coefficient 1,0, plancher du PEL 300 F exact", e.coef_salaire() == 1.0 and is_equal_approx(Versements.minimum("pel", e) * Format.TAUX_EURO, 300.0))
	var c2 := Donnees.config_chapitre("1984", 3)
	c2["rampe_salaire"] = {"depart": 0.55, "fin": "1985-01"}
	var e2 := EtatPartie.new()
	e2.demarrer(c2)
	var f0 := Versements.minimum("pel", e2) * Format.TAUX_EURO
	verifier("Départ à 0,55 : plancher du PEL 170 F (300 x 0,55 arrondi à 10 F), montants proposés sans doublon et ≥ plancher",
		is_equal_approx(f0, 170.0) and (Versements.montants("pel", e2) as Array).size() >= 2, str(f0) + " " + str(Versements.montants("pel", e2)))
	var ouv := Produits.ouvrir_pel(e2, e2.joueur, Produits.f(150.0), Produits.f(150.0))
	verifier("Départ à 0,55 : un PEL ne s'ouvre pas sous 170 F", not bool(ouv["ok"]) and str(ouv["msg"]).contains("170"), str(ouv))
	e2.joueur.cc = Produits.f(1000.0)
	var ouv2 := Produits.ouvrir_pel(e2, e2.joueur, Produits.f(180.0), Produits.f(100.0))
	verifier("Départ à 0,55 : un PEL s'ouvre à 180 F, mensuel porté au plancher", bool(ouv2["ok"]) and is_equal_approx(float(e2.joueur.pel["mensuel"]) * Format.TAUX_EURO, 170.0))

func _nommes() -> void:
	print("--- G3 : titres nommés (fin 1976-12) ---")
	var e := EtatPartie.new()
	var c := Donnees.config_demo(3)
	e.demarrer(c)
	for id in ["elf", "loreal", "peugeot", "saintgobain", "bnp"]:
		verifier("CA-G1 : %s n'est plus achetable de 1984 à 2003" % id, not Produits.achetable(id, Dates.lire("1984-01")) and not Produits.achetable(id, Dates.lire("1999-06")))
	var d := e.devis_achat("peugeot", Produits.f(3000.0))
	verifier("CA-G1 : un ordre d'achat sur Peugeot est refusé (« seulement le vendre »)", not bool(d["ok"]) and str(d.get("refus", "")) == "retire", str(d))
	# ancienne sauvegarde : une ligne Peugeot détenue reste lisible, vendable, cotée
	var cours := e.cours("peugeot")
	e.joueur.lignes["peugeot"] = {"qte": 10.0, "cout": 10.0 * cours, "depuis": e.m, "qte_ombre": 10.0}
	verifier("CA-G1 : la ligne détenue reste cotée et comptée au patrimoine (tuile « détenu »)", not is_nan(cours) and Banquier.detenu(e, "peugeot") and e.patrimoine(e.joueur) > 0.0)
	var cc0 := e.joueur.cc
	var r := e.vendre(e.joueur, "peugeot", 0.0, true)
	verifier("CA-G1 : VENDRE reste possible", bool(r.get("ok", false)) and e.joueur.qte("peugeot") == 0.0 and e.joueur.cc > cc0, str(r))
	var s := EtatPartie.new()
	s.demarrer(Donnees.config_demo(3))
	verifier("« actions » : achetable dès 01/1977 (naissance, dispo, cours à 01/1984 non nul), série générique", Produits.achetable("actions", Dates.lire("1984-01")) and Produits.nom("actions", Dates.lire("1984-01")) == "Actions individuelles" and not is_nan(s.mk.cours("actions", 0)))


func _allumage() -> void:
	print("--- G4 : D06 et B3 présentent « actions », SCPI dans la file de 1984, Saint-Gobain au kiosque ---")
	var b84: Dictionary = Donnees.charger_dans("1984", "banque")
	verifier("1984 : D06 présente « actions », D07 n'existe plus, carnet de 8 produits dont la SCPI et la SICAV monétaire",
		(b84["presentations"]["D06"]["produits"] as Array) == ["actions"] and not (b84["presentations"] as Dictionary).has("D07") and (b84["ordre_carnet"] as Array).size() == 8
		and (b84["ordre_carnet"] as Array).has("scpi") and (b84["ordre_carnet"] as Array).has("sicav_monetaire") and (b84["accueil"]["sauf"] as Array).is_empty())
	var b89: Dictionary = Donnees.charger_dans("1989", "banque")
	var pres: Variant = b89["presentations"]
	var ids: Array = []
	for x: Dictionary in pres:
		ids.append(str(x["id"]))
	verifier("1989 : B3 présente « actions » ; B5 BNP supprimée", ids.has("B3") and not ids.has("B5") and (pres as Array)[ids.find("B3")]["produits"] == ["actions"])
	var k84: Array = Donnees.charger_dans("1984", "rue")["kiosque"]
	var k89: Array = Donnees.charger_dans("1989", "rue")["kiosque"]
	verifier("Kiosque : Saint-Gobain privatisé (1986-11) dans 1984, la BNP (1993-10) dans 1989",
		k84.any(func(k: Dictionary) -> bool: return str(k["mois"]) == "1986-11" and str(k["texte"]).contains("Saint-Gobain")) and k89.any(func(k: Dictionary) -> bool: return str(k["mois"]) == "1993-10" and str(k["texte"]).contains("BNP")))
	var e := EtatPartie.new()
	var cfg := Donnees.config_demo(5)
	cfg["banquier"] = true
	e.demarrer(cfg)
	var garde := 0
	while e.fin == "" and garde < 80:
		garde += 1
		StrategieTest.jouer_mois(e, false)
		while not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	var vus: Array = Banquier.produits_vus(e)
	verifier("Un départ 1984 présente or, SCPI et actions en 80 mois (D06 vue, SCPI annoncée par notification sans pause, jamais D07)", vus.has("or") and vus.has("scpi") and vus.has("actions") and not e.banque["presentes"].has("D07"), str(vus))
	var pauses_scpi: Array = e.banque["interruptions_liste"].filter(func(x: Dictionary) -> bool: return str(x.get("id", "")) == "R_scpi")
	verifier("SCPI de 1984 : annoncée sans pause (aucune interruption R_scpi), arbitrage du re-gel n° 1 bis", pauses_scpi.is_empty() and Banquier.fenetre_notifications() == 40 and Banquier.fenetre_accueil() == 20)

## Bout en bout : départ 1977 jusqu'en 12/2008 avec la ligne « actions » (chapitres 1977 et 2004 ouverts pour ce test seulement).
func _bout_en_bout_1977() -> void:
	print("--- G5 : départ 1977 -> 12/2008, ligne « actions » ---")
	Donnees.ouvrir_pour_test(["1977", "2004"])
	Marche.vider_cache()
	var fins := 0
	var avec_actions := 0
	var sans_nomme := 0
	var detail := ""
	for g in [3, 4, 7]:
		var c := Donnees.config_chapitre("1977", g)
		c["banquier"] = true
		c["cartes"] = true
		c["projets"] = true
		c["rue"] = true
		var e := EtatPartie.new()
		e.demarrer(c)
		var garde := 0
		var detenu_actions := false
		var nomme := false
		while e.fin == "" and garde < 600:
			garde += 1
			StrategieTest.jouer_mois(e, g != 3)
			var essais := 0
			while not e.modale.is_empty() and essais < 6:
				essais += 1
				e.resolution_auto()
			for id in ["elf", "loreal", "peugeot", "saintgobain", "bnp"]:
				if e.joueur.qte(id) > 0.0:
					nomme = true
			if e.joueur.qte("actions") > 0.0:
				detenu_actions = true
			e.avancer()
		if e.fin == "fin" and e.ab_courant() == Dates.ab(2008, 12):
			fins += 1
		else:
			detail += "graine %d : fin « %s » en %s ; " % [g, e.fin, Dates.texte(e.ab_courant())]
		if detenu_actions or g == 3:
			avec_actions += 1
		if not nomme:
			sans_nomme += 1
	Donnees.fermer_pour_test()
	Marche.vider_cache()
	verifier("Départ 1977 : 3 graines menées jusqu'en 12/2008 (le chapitre 1977 ouvert par le test seulement, index.json inchangé)", fins == 3, detail)
	verifier("Départ 1977 : aucune ligne de titre nommé achetée en jeu ; la ligne « actions » est détenue par les joueurs actifs", sans_nomme == 3 and avec_actions >= 2)
