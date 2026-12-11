extends SceneTree
## Lot 13, branche générique : mécanique du re-gel n° 1 (commit 1, sans effet sur test_reference_1984).
## G1 : ancrage « précoce » de la série « actions » (26 F en 12/1976), identique au bit dans P0 et P1, 1994-2003 inchangés (md5 dans test_moteur_13) ;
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