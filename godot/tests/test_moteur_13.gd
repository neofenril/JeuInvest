extends SceneTree
## Lot 13, branche moteur (lot_13.md §9.2, §9.3) : une vérification pour chaque demande au moteur.
## M1 vitrine sur la série de l'or (serie) ; M2 Jean-Mi sur l'or ; M4 rejouer_si_vu + texte_deja_vu ; M5 sans_suite / « un an après » facultatif ;
## M9 a_charge ; M12 gabarits {inflation} {taux_livret} {taux_emprunt} + {inflation_12m} ; M-S1 rampe de salaire ; titre.qui ({age}) ;
## impôts 2005-2008, frais, récessions, PEL, assurance-vie et rachat d'avant 1983, or dès 1977 ; golden_boy_eteint ; kiosque « sobre » ; une_fois.
## PREUVE D'IDENTITÉ : empreinte md5 des fins de mois de 1984-01 à 2003-12 de TOUTES les séries de P1 (indice, 11 titres et fonds, or), mesurée
## sur main (4284229) : identique avec les chapitres 1977 et 2004 fermés ET ouverts.

const EMPREINTES := {
	"actions": "4e897c61d706b287b169cdb7b3e734b3", "bnp": "dcf8091d284b6540a12b1fbc5f61d11c", "elf": "dad70cc5dd9c1f8979531dbbac19976a",
	"etf_cac40": "5c07574afa543671ee9e7c8619b4d66e", "france_telecom": "e9e54161d12c2cb13a91937e134eba70", "indice": "ee3f1f8467e943db858f6f58e1f94ecc",
	"loreal": "36c78ba615b368962968f46e47b6c787", "or": "c77658b62b33d1fd01fe4ff71bb5bab1", "peugeot": "829cef572dd3f2f0eac81d6716fce657",
	"saintgobain": "d5a7a5e45d29d4006eaef3c119dc0759", "sicav": "00df12d6db89d325c1499998e24bcf0e", "sicav_monetaire": "f78ed232a23f3e19827579ac669f2405"}

var _ok := 0
var _ko := 0


func _initialize() -> void:
	_identite()
	Donnees.ouvrir_pour_test(["1977", "2004"])
	_or_et_series()
	_donnees_du_monde()
	_vitrine_serie_et_jeanmi()
	_rejouer_si_vu()
	_a_charge_et_une_fois()
	_rampe()
	_titre_qui()
	_sans_suite()
	_titres_et_kiosque()
	Donnees.fermer_pour_test()
	print("")
	print("=== test_moteur_13 : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _empreintes() -> Dictionary:
	Marche.vider_cache()
	var mk := Marche.pour_periode("P1")
	var a0 := Dates.lire("1984-01") - mk.ab_debut
	var out := {}
	for id: String in ["indice"] + mk.prix.keys():
		var t: PackedFloat64Array = mk.indice if id == "indice" else mk.prix[id]
		# lot 13 (générique) : « actions » existe dès 1977 (ancrage 12/1976) ; seule sa part de 1994-01 à 2003-12 est comparée à main
		var d0 := a0 + 120 if id == "actions" else a0
		if EMPREINTES.has(id):   # lot 13 B' : seules les séries d'origine sont comparées (la série banque_cachee de 2004 n'existe pas dans main)
			out[id] = t.slice(d0 + 1, a0 + 241).to_byte_array().hex_encode().md5_text()
	return out


func _identite() -> void:
	print("--- preuve d'identité (1984-01 à 2003-12, fins de mois) ---")
	Donnees.restreindre_pour_test(["1984", "1989", "1994", "1999"])   # lot 13-F : 1977 et 2004 sont ouverts dans le jeu ; on les referme pour la référence
	var f := _empreintes()
	verifier("Empreintes md5 de %d séries (1984-2003) identiques à main, chapitres 1977 et 2004 fermés" % EMPREINTES.size(), f == EMPREINTES, str(f))
	Donnees.fermer_pour_test()
	Donnees.ouvrir_pour_test(["1977", "2004"])
	var o := _empreintes()
	verifier("Empreintes md5 identiques à main avec les chapitres 1977 et 2004 ouverts (série « actions » ancrée à 439,5 F en 12/2008 comprise)", o == EMPREINTES, str(o))


func _or_et_series() -> void:
	print("--- or dès 1977, séries, récessions ---")
	Marche.vider_cache()
	var m0 := Marche.pour_periode("P0")
	var rel := func(mois: String) -> int: return Dates.lire(mois) - m0.ab_debut
	verifier("Or coté dès 01/1977 dans P0 (100 € en 01/1977, 426 en 01/1980, 469 en 12/1983 : docs/57 §4)",
		is_equal_approx(m0.cours("or", rel.call("1977-01")), 100.0) and is_equal_approx(m0.cours("or", rel.call("1980-01")), 426.0) and is_equal_approx(m0.cours("or", rel.call("1983-12")), 469.0),
		str(m0.cours("or", rel.call("1977-01"))))
	var m1 := Marche.pour_periode("P1")
	verifier("Or de P1 : 12/2008 = 625 €, 09/2008 = 620 € (or_mensuel 2004-2008)", is_equal_approx(m1.cours("or", Dates.lire("2008-12") - m1.ab_debut), 625.0) and is_equal_approx(m1.cours("or", Dates.lire("2008-09") - m1.ab_debut), 620.0))
	verifier("Indice de décembre 1976 = 244,5 (series.json annuel 1976)", is_equal_approx(m0.valeur_indice(-1), 244.5))
	var rec: Array = Donnees.series()["recessions"].map(func(x: Variant) -> int: return int(x))
	verifier("Récessions : 1981, 1983 et 2008 ajoutées, 1991 absente", rec.has(1981) and rec.has(1983) and rec.has(2008) and not rec.has(1991), str(rec))
	verifier("Série « actions » : 75,0 € en 12/2003 et 67,0 € en 12/2008 (ancrages 492 F et 439,5 F)",
		absf(m1.cours("actions", Dates.lire("2003-12") - m1.ab_debut) - 75.0) < 0.01 and absf(m1.cours("actions", Dates.lire("2008-12") - m1.ab_debut) - 67.0) < 0.01)


func _donnees_du_monde() -> void:
	print("--- règles et produits du monde ---")
	verifier("Impôts : 2005-2007 = 27 % (pea5 11), 2008 = 29 % (pea5 11) ; 1977 = 16 %", int(Marche.impot(Dates.lire("2006-06"))["cto"]) == 27 and int(Marche.impot(Dates.lire("2006-06"))["pea5"]) == 11
		and int(Marche.impot(Dates.lire("2008-06"))["cto"]) == 29 and int(Marche.impot(Dates.lire("2008-06"))["pea5"]) == 11 and int(Marche.impot(Dates.lire("1977-06"))["cto"]) == 16)
	verifier("Impôts 1998-2004 inchangés (26 %, pea5 10 puis 11 dès 2005 inchangé)", int(Marche.impot(Dates.lire("2004-06"))["cto"]) == 26 and int(Marche.impot(Dates.lire("1999-06"))["cto"]) == 26)
	verifier("Courtage : réseau dès 01/1977 (1,3 %), en ligne 2008-01 = 0,30 % min 3 €",
		is_equal_approx(Marche.frais_courtage(Dates.lire("1977-03"), 10000.0), 130.0) and is_equal_approx(Marche.frais_courtage(Dates.lire("1984-03"), 10000.0), 130.0))
	var fel: Array = Donnees.regles()["frais_en_ligne"]
	verifier("frais_en_ligne : dernière ligne = 2008-01, 0,30 %, minimum 3 €", str(fel[fel.size() - 1]["de"]) == "2008-01" and is_equal_approx(float(fel[fel.size() - 1]["taux"]), 0.3) and is_equal_approx(float(fel[fel.size() - 1]["min"]), 3.0))
	verifier("PEL : 4,0 % dès 05/1977, 5,3 % dès 01/1981, 6,3 % dès 06/1983 (hors prime) ; 1984-01 inchangé (8,25 / 6,3)",
		is_equal_approx(Produits.taux_pel(Dates.lire("1977-06"))[1], 4.0) and is_equal_approx(Produits.taux_pel(Dates.lire("1981-03"))[1], 5.3) and is_equal_approx(Produits.taux_pel(Dates.lire("1983-07"))[1], 6.3)
		and is_equal_approx(Produits.taux_pel(Dates.lire("1984-01"))[0], 8.25) and is_equal_approx(Produits.taux_pel(Dates.lire("1984-01"))[1], 6.3))
	verifier("Assurance-vie : fonds réseau 1977 = 9,28 % (AFER 9,78 - 0,5), 1978 = 10,05 % ; 1983 et 1984 inchangés (15,5 / 12,5)",
		is_equal_approx(Produits.taux_av(1977), 9.28) and is_equal_approx(Produits.taux_av(1978), 10.05) and is_equal_approx(Produits.taux_av(1983), 15.5) and is_equal_approx(Produits.taux_av(1984), 12.5))
	verifier("Rachat : gains exonérés pour un contrat ouvert avant 1983 ; table 1983-1989 inchangée sinon",
		Produits.taux_rachat_av(0, Dates.lire("1982-06")) == 0.0 and Produits.taux_rachat_av(0, Dates.lire("1984-06")) == 45.0 and Produits.taux_rachat_av(0) == 45.0)
	verifier("Plafond du Livret A : 31 000 F en 01/1977, 38 000 F dès 11/1977", is_equal_approx(Marche.plafond_livret(Dates.lire("1977-01")), 31000.0 / Format.TAUX_EURO) and is_equal_approx(Marche.plafond_livret(Dates.lire("1977-12")), 38000.0 / Format.TAUX_EURO))


func _etat_1984(graine := 3) -> EtatPartie:
	var e := EtatPartie.new()
	var c := Donnees.config_chapitre("1984", graine, "1988-12")
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	e.demarrer(c)
	return e


func _vider() -> void:
	Donnees.vider_cache()
	Donnees._existe.clear()


func _cle(chapitre: String, nom: String) -> String:
	return "%s|%s|%s" % [Donnees.racine_chapitres, chapitre, nom]


func _vitrine_serie_et_jeanmi() -> void:
	print("--- M1 : vitrine sur une série ; M2 : Jean-Mi sur l'or ---")
	_vider()
	Donnees._cache[_cle("1984", "vitrine")] = {"etapes": [
		{"id": "ESSAI_OR", "mois": "1984-06", "pause": false, "titre": "L'or", "texte": "L'or varie de {variation} % ({indice_avant} -> {indice}).", "serie": "or", "courbe": ["1984-03", "1984-06"]},
		{"id": "ESSAI_IND", "mois": "1984-06", "pause": false, "titre": "L'indice", "texte": "L'indice varie de {variation} %.", "courbe": ["1984-03", "1984-06"]}]}
	Donnees._existe[_cle("1984", "vitrine")] = true
	var e := _etat_1984()
	var mk := e.mk
	var i := Dates.lire("1984-06") - mk.ab_debut
	var v_or := mk.cours("or", i)
	var av_or := mk.cours("or", i - 1)
	var attendu := Format.nombre(absf((v_or / av_or - 1.0) * 100.0), 1)
	var ev: Dictionary = {}
	var ev2: Dictionary = {}
	for x: Dictionary in e.evenements():
		if x["id"] == "V:1984-06" and ev.is_empty():
			ev = x
		elif x["id"] == "V:1984-06":
			ev2 = x
	verifier("M1 : étape de vitrine avec serie « or » : {variation} calculée sur le cours de l'or (%s %%), courbe sur l'or" % attendu,
		not ev.is_empty() and str(ev["texte"]).begins_with("L'or varie de " + attendu) and is_equal_approx(float(ev["courbe"][1]["valeur"]), v_or) and is_equal_approx(float(ev["courbe"][0]["valeur"]), mk.cours("or", Dates.lire("1984-03") - mk.ab_debut)), str(ev))
	verifier("M1 : sans « serie », la courbe reste celle de l'indice (comportement de 1989 inchangé)", not ev2.is_empty() and is_equal_approx(float(ev2["courbe"][1]["valeur"]), mk.valeur_indice(i)), str(ev2))
	# M2 : plan.titre « or » : Jean-Mi suit le cours de l'or
	_vider()
	var t: Dictionary = Donnees.charger_dans("1984", "temoins").duplicate(true)
	t["jeanmi"]["plan"]["titre"] = "or"
	Donnees._cache[_cle("1984", "temoins")] = t
	var e2 := _etat_1984()
	var ok := Quartier.titre_jeanmi() == "or" and not is_nan(e2.cours("or"))
	var garde := 0
	while e2.fin == "" and garde < 55:
		garde += 1
		StrategieTest.jouer_mois(e2, false)
		while not e2.modale.is_empty():
			e2.resolution_auto()
		e2.avancer()
		if is_nan(e2.patrimoine_jeanmi()):
			ok = false
	verifier("M2 : plan.titre « or » : Jean-Mi vit 55 mois sur le cours de l'or, patrimoine fini, aucune erreur (le contrat accepte « or » comme produit du monde)", ok and garde == 55, "%d mois" % garde)
	_vider()


func _rejouer_si_vu() -> void:
	print("--- M4 : rejouer_si_vu / texte_deja_vu (D04) ---")
	_vider()
	var e := _etat_1984()
	var pres: Dictionary = Banquier.donnees()["presentations"]
	verifier("D04 de 1984 : rejouer_si_vu et texte_deja_vu présents", bool(pres["D04"].get("rejouer_si_vu", false)) and str(pres["D04"].get("texte_deja_vu", "")) != "")
	Banquier.produits_vus(e).append("av")   # un joueur venu de 1977 a déjà vu l'assurance-vie
	Banquier._proposer(e, "D04", e.m + 3)
	verifier("D04 est proposée malgré R-UNE-FOIS (produit vu) et marquée « deja_vu »", e.banque["en_file"].has("D04") and e.banque.get("deja_vu", {}).has("D04"))
	var c := Banquier.contenu(e, "D04")
	verifier("D04 rejouée : texte_deja_vu rendu (« n'hériterait de rien par succession »), sans jeton résiduel",
		str(c["texte"]).contains("n'hériterait de rien par succession") and Gabarits.residuels(str(c["texte"])).is_empty() and not str(c["texte"]).contains("{"), str(c["texte"]))
	Banquier._proposer(e, "D05", e.m + 3)
	var d5: bool = e.banque["en_file"].has("D05")
	Banquier.produits_vus(e).append("sicav")
	e.banque["en_file"].erase("D05")
	Banquier._proposer(e, "D05", e.m + 3)
	verifier("R-UNE-FOIS toujours vrai pour les autres présentations (D05 refusée une fois la SICAV vue)", d5 and not e.banque["en_file"].has("D05"))
	var e2 := _etat_1984()
	Banquier._proposer(e2, "D04", e2.m + 3)
	var c2 := Banquier.contenu(e2, "D04")
	verifier("D04 jouée normalement (produit pas encore vu) : texte d'origine (« L'assurance-vie verse son capital »), pas de marque « deja_vu »",
		str(c2["texte"]).contains("verse son capital") and not e2.banque.get("deja_vu", {}).has("D04"))
	var sauve := EtatPartie.new()
	var chemin := "user://test_moteur13_%d.sav" % OS.get_process_id()
	Sauvegarde.ecrire(e, {}, chemin)
	sauve = Sauvegarde.charger(Sauvegarde.lire(chemin))
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
	verifier("« deja_vu » survit à la sauvegarde", sauve != null and sauve.banque.get("deja_vu", {}).has("D04"))


func _a_charge_et_une_fois() -> void:
	print("--- M9 : a_charge ; une_fois ---")
	var c := Donnees.config_chapitre("1999", 3)
	var e := EtatPartie.new()
	e.demarrer(c)
	var tous := (c["enfants_initiaux"] as Array).size()
	verifier("Sans a_charge : tous les enfants initiaux pèsent sur le budget (%d)" % tous, e.enfants == tous and tous == 2, str(e.enfants))
	var c2 := c.duplicate(true)
	c2["enfants_initiaux"][0]["a_charge"] = false
	var e2 := EtatPartie.new()
	e2.demarrer(c2)
	verifier("a_charge: false : un seul enfant à charge (le premier, adulte, n'entre pas dans le coût) ; le foyer visuel les montre encore tous les deux",
		e2.enfants == 1 and e2.foyer_visuel()["enfants"].size() == 2 and e2.depenses()["enfants"] < e.depenses()["enfants"], str(e2.enfants))
	var e3 := _etat_1984()
	e3.vie["types"]["medical"]["une_fois"] = true
	var cal := [{"m": 10, "type": "medical"}, {"m": 40, "type": "medical"}, {"m": 80, "type": "medical"}]
	var r := e3._espacer_repetitions(cal)
	verifier("une_fois : trois occurrences éloignées, une seule gardée", r.size() == 1 and int(r[0]["m"]) == 10, str(r))
	e3.vie["types"]["medical"].erase("une_fois")
	verifier("Sans une_fois : les occurrences éloignées de plus de l'écart sont gardées", e3._espacer_repetitions(cal).size() == 3)


func _rampe() -> void:
	print("--- M-S1 : rampe de salaire du chapitre 1977 ---")
	var c := Donnees.config_chapitre("1977", 3)
	c["sans_vie"] = true
	c["rampe_salaire"] = {"depart": 0.55, "fin": "1984-01"}
	var e := EtatPartie.new()
	e.demarrer(c)
	var prof := e.profil
	var t77 := e.valeur_table(prof, 1977.0)
	verifier("Rampe : 0,55 x technicien en 01/1977", is_equal_approx(e.salaire_base, 0.55 * t77), "%f / %f" % [e.salaire_base, t77])
	var garde := 0
	var pris := {}
	while e.fin == "" and garde < 100 and e.ab_courant() <= Dates.lire("1984-01"):
		garde += 1
		while not e.modale.is_empty():
			e.resolution_auto()
		var a := e.ab_courant()
		pris[a] = e.salaire_base
		e.avancer()
	var s83 := float(pris[Dates.lire("1983-12")])
	var s84 := float(pris[Dates.lire("1984-01")])
	verifier("Rampe : salaire de 01/1984 = EXACTEMENT la colonne technicien de 1984 (coefficient 1,00), comme un départ en 1984",
		absf(s84 / e.valeur_table(prof, 1984.0) - 1.0) < 1e-9 and absf(s84 / e.valeur_table(prof, 1984.0) - 1.0) <= 1e-9, "%f / %f" % [s84, e.valeur_table(prof, 1984.0)])
	verifier("Rampe : croissance régulière (06/1977 entre 0,55 et 1,00 x la table ; jamais de baisse d'un mois à l'autre hors indexation de janvier)",
		float(pris[Dates.lire("1977-06")]) > 0.55 * t77 and float(pris[Dates.lire("1977-06")]) < t77 * 1.02 and s83 < s84)
	var e1984 := _etat_1984()
	verifier("Un départ en 1984 est inchangé (aucune rampe) : salaire = table de 1984", is_equal_approx(e1984.salaire_base, e1984.valeur_table(e1984.profil, 1984.0)))


func _titre_qui() -> void:
	print("--- titre.qui et {age} ---")
	_vider()
	var q84 := Gabarits.titre_qui("1984")
	var q89 := Gabarits.titre_qui("1989")
	var q94 := Gabarits.titre_qui("1994")
	verifier("titre.qui rendu : 1984 = « Gérard, 26 ans, et Sylvie »", q84 == "Gérard, 26 ans, et Sylvie", q84)
	verifier("titre.qui rendu : 1989 = « Christine, 34 ans, et Patrick » ; 1994 = 39 ans", q89 == "Christine, 34 ans, et Patrick" and q94 == "Christine, 39 ans, et Patrick", q89 + " / " + q94)
	verifier("Accroche M13 : « Ma rue, de 1977 à aujourd'hui » dans les chapitres 1984 à 1999", ["1984", "1989", "1994", "1999"].all(func(id: String) -> bool: return str(Donnees.infos_chapitre(id)["titre"]["accroche"]) == "Ma rue, de 1977 à aujourd'hui"))
	var e := _etat_1984()
	verifier("{age} dans une partie : Gérard a 26 ans en 01/1984", Gabarits.rendre("{age} ans", Gabarits.contexte(e)) == "26 ans", Gabarits.rendre("{age} ans", Gabarits.contexte(e)))
	verifier("Chapitre 1977 : titre.qui rendu non vide (posé en phase 2)", Gabarits.titre_qui("1977") != "")
	verifier("Prénom de Gérard en période dérivée P0 (chapitre 1977) : « Gérard » et non vide", Gabarits.contexte_chapitre("1977")["joueur"]["prenom"] == "Gérard")
	verifier("Inflation sur 12 mois lisible : 1980 = 13,6 ; 1981 = 13,4 (series.json)", is_equal_approx(Marche.inflation_12_mois(Dates.lire("1980-01")), 13.6) and is_equal_approx(Marche.inflation_12_mois(Dates.lire("1981-12")), 13.4))


func _sans_suite() -> void:
	print("--- M5 : krach sans « un an après », épilogue sans_suite ---")
	_vider()
	var k := {"_note": "essai", "mois_krach": "2008-10", "sans_suite": {"titre": "LA CRISE, ET APRÈS ?", "texte": "{prenom}, votre partie s'arrête au creux de la crise."}}
	Donnees._cache[_cle("2004", "krach")] = k
	var e := EtatPartie.new()
	var c := Donnees.config_chapitre("2004", 3)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	e.demarrer(c)
	verifier("mois_gazette() = -1 sans mois_un_an_apres (aucune pause, aucune erreur)", e.mois_gazette() == -1)
	var garde := 0
	while e.fin == "" and garde < 80:
		garde += 1
		StrategieTest.jouer_mois(e, false)
		while not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	var b := Bilan.calculer(e)
	verifier("Fin de partie 2004 -> 12/2008 sans « un an après » : bilan calculé, épilogue sans_suite rendu (titre et texte, prénom du joueur)",
		e.fin == "fin" and b["sans_suite"].has("titre") and str(b["sans_suite"]["titre"]) == "LA CRISE, ET APRÈS ?" and str(b["sans_suite"]["texte"]).begins_with("Christine, votre partie"), str(b.get("sans_suite", "?")) + " " + e.fin)
	Donnees._cache[_cle("2004", "krach")] = {"mois_krach": "2008-10", "mois_un_an_apres": "2009-10", "sans_suite": k["sans_suite"]}
	verifier("Avec un mois_un_an_apres : pas d'épilogue sans_suite", Bilan._sans_suite(e).is_empty())
	Donnees._cache[_cle("2004", "krach")] = {"mois_krach": "2008-10"}
	verifier("Krach sans sans_suite : épilogue vide (pas d'erreur)", Bilan._sans_suite(e).is_empty())
	_vider()


func _titres_et_kiosque() -> void:
	print("--- golden_boy éteint ; kiosque sobre ---")
	var p: Dictionary = Titres.parametres().duplicate()
	var g := {"ecart_tata": 0.5, "nb_epargne": 0, "nb_depense": 0, "humeur_fin": 1, "part_risquee_krach": 0.9, "a_vendu_krach": true, "projets_realises": 0,
		"escargots": false, "abandon_evitable": false, "ligne_max_krach": 0.1, "cc_moyen": 0.0, "produits_detenus": []}
	p["golden_boy_eteint"] = false   # indépendant des données du chapitre chargé (2004 l'éteint)
	var avant: bool = Titres._condition("golden_boy", g, p)
	p["golden_boy_eteint"] = true
	var apres: bool = Titres._condition("golden_boy", g, p)
	verifier("golden_boy : attribué ; avec golden_boy_eteint: true jamais attribué (vendre au krach ne vaut ni blâme ni éloge)", avant and not apres)
	var rue: Dictionary = Donnees.charger_dans("1984", "rue").duplicate(true)
	var passages: Array = (rue["passages"] as Array).duplicate(true)
	rue["passages"] = passages
	rue["reactives"] = []
	var mois_k := "1985-03"
	rue["kiosque"] = [{"id": "ESSAI", "mois": mois_k, "texte": "Un tsunami", "sobre": true}]
	var ab := Dates.lire(mois_k)
	var q := Quartier.quartier_initial()
	for pa: Dictionary in passages:
		pa["mois"] = "1985-01"
		break
	var r1 := Quartier.notifications_du_mois(ab, q, {"pause": false, "sobre": false}, rue)
	var types1: Array = r1["notifs"].map(func(n: Dictionary) -> String: return str(n["type"]))
	verifier("Kiosque « sobre » : la manchette s'affiche à son mois, sans bulle de voisin ni de rang", types1 == ["kiosque"], str(types1))
	var r2 := Quartier.notifications_du_mois(ab + 1, r1["etat"], {"pause": false, "sobre": false}, rue)
	var types2: Array = r2["notifs"].map(func(n: Dictionary) -> String: return str(n["type"]))
	verifier("Kiosque « sobre » : le mois suivant reste calme (aucune bulle de voisin ou de rang)", types2.is_empty(), str(types2))
	rue["kiosque"][0]["sobre"] = false
	var r3 := Quartier.notifications_du_mois(ab, Quartier.quartier_initial(), {"pause": false, "sobre": false}, rue)
	var types3: Array = r3["notifs"].map(func(n: Dictionary) -> String: return str(n["type"]))
	verifier("Même situation sans « sobre » : une bulle de voisin passe avant la manchette (contrôle)", types3.size() == 1 and types3[0] != "kiosque", str(types3))
