extends SceneTree
## Lot 13, branche vie : mécanique de la vie complète (commit 1 : données du monde absentes, test_reference_1984 identique).
## V1 : naissance tirée dans une fenêtre, jumeaux 1/6 ; V2 : héritage tiré dans une fenêtre (exclusions, nom de l'aîné {aine}) ;
## V3 : décès d'un parent (tirage, deux temps, trois cas, rentrées différées, note de transmission, R-MIROIR) ;
## V4 : signes de la rue et mois sobre ; V5 : fusion du fichier du monde et du fragment de chapitre (M10) ;
## V6 : créneau de carte relatif à la naissance (M7). Les paramètres du décès sont injectés ici (le fichier du monde arrive au commit 2).

var ok_total := 0
var ko_total := 0

const PARAMS := {
	"picto": "coeur", "titre": "Un deuil", "obseques_M": 0.3, "apres_depart_mois": 3,   # (données du jeu : 21, après la file d'accueil) "ecart_vitrine_mois": 6,
	"parents": {"technicien": [{"qui": "père", "an": 1931}, {"qui": "mère", "an": 1934}], "christine": [{"qui": "père", "an": 1927}, {"qui": "mère", "an": 1930}]},
	"mortalite": [[65, 0.01], [75, 0.02], [85, 0.05], [200, 0.12]],
	"cas": {"a": 0.25, "b": 0.45, "c": 0.30}, "gain_M": {"a": [2, 4], "b": [2, 6], "c": [3, 6]}, "cas_b_mois": 6, "cas_c_mois": [12, 24],
	"textes": {"premier": "{Parent} nous a quittés, à {age} ans. {Parent_survivant} garde la maison.", "a": "{Parent} nous a quittés, à {age} ans.",
		"b": "{Parent} nous a quittés, à {age} ans.", "c": "La maison de vos parents revient à leurs enfants, en indivision."},
	"titre_rentree": "Une succession", "journal_rentree": "Rentrée d'une succession",
	"textes_rentree": {"a": "Assurance-vie à votre nom : {montant}.", "b": "Succession réglée : {montant}.", "c": "Maison vendue : {montant}."},
	"notes": {"aide": "Au premier décès, le conjoint garde l'usage de la maison.",
		"chez_vous": {"concubin_sans_av": "Vous n'êtes pas mariés : {proche} n'hériterait de rien.", "concubin_av": "Votre assurance-vie ira à qui vous avez désigné.",
			"marie_sans_av": "Vous êtes mariés : {proche} hériterait.", "marie_av": "Votre assurance-vie désigne ses bénéficiaires."}}}


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		ok_total += 1
		print("OK  ", nom)
	else:
		ko_total += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _initialize() -> void:
	_naissance()
	_heritage()
	_deces()
	_effets_du_deces()
	_signes()
	_fusion()
	print("\n=== test_vie_13 : %d OK, %d KO ===" % [ok_total, ko_total])
	quit(1 if ko_total > 0 else 0)


func _naissance() -> void:
	print("--- V1 : naissance en fenêtre ---")
	var dans := 0
	var jumeaux := 0
	var mois := {}
	var n := 200
	for g in range(1, n + 1):
		var c := Donnees.config_demo(g)
		c["naissance"] = {"fenetre": ["1984-10", "1985-12"], "jumeaux_proba": 1.0 / 6.0}
		var e := EtatPartie.new()
		e.demarrer(c)
		for ev: Dictionary in e.calendrier:
			if str(ev["type"]) == "naissance":
				var ab := e.ab_de(int(ev["m"]))
				if ab >= Dates.lire("1984-10") and ab <= Dates.lire("1985-12"):
					dans += 1
				mois[ab] = true
				if int(ev["n"]) == 2:
					jumeaux += 1
	verifier("%d naissances sur %d, toutes dans 1984-10 -> 1985-12" % [dans, n], dans == n)
	verifier("la date varie (%d mois différents sur 15)" % mois.size(), mois.size() >= 12)
	verifier("jumeaux : %d / %d (1 sur 6, 8 à 25 %%)" % [jumeaux, n], jumeaux >= int(0.08 * n) and jumeaux <= int(0.25 * n))
	var c0 := Donnees.config_demo(3)
	c0["naissance"] = {"d": "1985-04", "jumeaux_proba": 0.25}
	var e0 := EtatPartie.new()
	e0.demarrer(c0)
	var f := 0
	for ev: Dictionary in e0.calendrier:
		if str(ev["type"]) == "naissance":
			f = e0.ab_de(int(ev["m"]))
	verifier("sans « fenetre » : la date fixe « d » reste en 1985-04", f == Dates.lire("1985-04"))


func _heritage() -> void:
	print("--- V2 : héritage en fenêtre ---")
	var h: Dictionary = Banquier.donnees()["heritage"]
	var av_orig: Dictionary = (h["av"] as Dictionary).duplicate(true)
	h["av"]["fenetre"] = ["1986-06", "1988-09"]
	h["av"]["exclusions"] = [["1987-04", "1987-11"], ["1988-01", "1988-03"]]
	h["av"]["apres_naissance"] = 7
	h["av"]["noms"] = ["tante Odette", "tante Josiane", "oncle Marcel", "tante Lucienne"]
	var bons := 0
	var noms := {}
	var n := 120
	for g in range(1, n + 1):
		var c := Donnees.config_demo(g)
		c["naissance"] = {"fenetre": ["1984-10", "1985-12"], "jumeaux_proba": 1.0 / 6.0}
		var e := EtatPartie.new()
		e.demarrer(c)
		var ab := Banquier.heritage_ab(e)
		var ok_f := ab >= Dates.lire("1986-06") and ab <= Dates.lire("1988-09")
		for ex in h["av"]["exclusions"]:
			if ab >= Dates.lire(str(ex[0])) and ab <= Dates.lire(str(ex[1])):
				ok_f = false
		var nai := 0
		for ev: Dictionary in e.calendrier:
			if str(ev["type"]) == "naissance":
				nai = e.ab_de(int(ev["m"]))
		if ab < nai + 7:
			ok_f = false
		if ok_f and Banquier.heritage_ab(e) == ab:
			bons += 1
		noms[Banquier.aine_nom(e)] = true
	verifier("héritage : %d / %d dans la fenêtre, hors exclusions, 7 mois après la naissance, stable d'un appel à l'autre" % [bons, n], bons == n)
	verifier("quatre aînés tirés (%d)" % noms.size(), noms.size() == 4)
	var e1 := EtatPartie.new()
	e1.demarrer(Donnees.config_demo(5))
	var v := Banquier.variables(e1)
	verifier("jetons {aine} et {AINE}", str(v["aine"]) != "" and str(v["AINE"]) == str(v["aine"]).to_upper())
	h["av"] = av_orig


func _etat_avec_lourds(graine: int, profil_ancien := "technicien") -> EtatPartie:
	var e := EtatPartie.new()
	e.demarrer(Donnees.config_demo(graine))
	e.vie["lourds"] = {"deces_parent": PARAMS.duplicate(true)}
	e.profil = profil_ancien
	return e


func _deces() -> void:
	print("--- V3 : décès d'un parent, tirage ---")
	var tires := 0
	var hors := 0
	var premiers := 0
	var n := 400
	for g in range(1, n + 1):
		var e := _etat_avec_lourds(g)
		var r := VieLourde.tirer(e, e.m_depart + 1, e.m_depart + 60, "1984")
		if r.size() > 1:
			hors += 1
		if r.size() == 1:
			tires += 1
			var ev: Dictionary = r[0]
			if int(ev["m"]) < e.m_depart + 4 or int(ev["m"]) > e.m_depart + 60:
				hors += 1
			if str(ev["cas"]) == "premier":
				premiers += 1
	verifier("tirage : au plus un décès par chapitre, dans la fenêtre (%d écarts)" % hors, hors == 0)
	verifier("probabilité par chapitre : %d / %d (≈ 10 %%, entre 4 et 18 %%)" % [tires, n], tires >= int(0.04 * n) and tires <= int(0.18 * n))
	verifier("les deux parents vivants : le premier décès est « premier » (%d / %d)" % [premiers, tires], premiers == tires)
	# second décès : un seul parent vivant, âgé
	var cas := {"a": 0, "b": 0, "c": 0}
	var vus := 0
	for g in range(1, 601):
		var e := _etat_avec_lourds(g)
		(e.foyer["parents"] as Dictionary)["vivants"] = [0]
		e.foyer["parents"]["deces"] = [e.m_depart - 20]
		(e.vie["lourds"]["deces_parent"]["parents"]["technicien"][0] as Dictionary)["an"] = 1905   # 79 ans en 1984 : 5 % par an
		e.foyer.erase("lourd_chap")
		var r := VieLourde.tirer(e, e.m_depart + 1, e.m_depart + 60, "1984")
		if r.size() == 1:
			vus += 1
			cas[str(r[0]["cas"])] += 1
	var pa := float(cas["a"]) / maxf(1.0, vus)
	var pb := float(cas["b"]) / maxf(1.0, vus)
	var pc := float(cas["c"]) / maxf(1.0, vus)
	verifier("second décès (%d) : a %.0f %%, b %.0f %%, c %.0f %% (25 / 45 / 30 à 10 points)" % [vus, pa * 100, pb * 100, pc * 100],
		vus > 100 and absf(pa - 0.25) < 0.10 and absf(pb - 0.45) < 0.10 and absf(pc - 0.30) < 0.10)
	# jamais deux chapitres de suite
	var e2 := _etat_avec_lourds(7)
	e2.foyer["lourd_chap"] = "1984"
	var ids: Array = []
	for c: Dictionary in Donnees.chapitres(true):
		ids.append(str(c["id"]))
	var suivant: String = str(ids[ids.find("1984") + 1])
	verifier("jamais deux chapitres de suite : aucun tirage dans %s après un décès en 1984" % suivant, VieLourde.tirer(e2, e2.m_depart + 60, e2.m_depart + 120, suivant).is_empty())
	var e3 := _etat_avec_lourds(7)
	verifier("{donateur} : « vos parents » si les deux vivent", VieLourde.donateur(e3) == "vos parents")
	(e3.foyer["parents"] as Dictionary)["vivants"] = [1]
	verifier("{donateur} : « votre mère » si le père est décédé", VieLourde.donateur(e3) == "votre mère")
	(e3.foyer["parents"] as Dictionary)["vivants"] = []
	verifier("{donateur} : vide si les deux sont décédés", VieLourde.donateur(e3) == "")


var _deuil: Dictionary = {}


func _mois_jusqua(e: EtatPartie, m_cible: int) -> void:
	var garde := 0
	while e.fin == "" and e.m < m_cible and garde < 400:
		garde += 1
		StrategieTest.jouer_mois(e, false)
		var n := 0
		while not e.modale.is_empty() and n < 6:
			n += 1
			var c := e.contenu_modale()
			if str(c.get("titre", "")) == "Un deuil":
				_deuil = c
			e.resolution_auto()
		e.avancer()
		if not e.modale.is_empty() and str(e.contenu_modale().get("titre", "")) == "Un deuil":
			_deuil = e.contenu_modale()


func _effets_du_deces() -> void:
	print("--- V3 bis : effets (obsèques, rentrées, note, R-MIROIR) ---")
	for cas in ["premier", "b", "a", "c"]:
		var e := _etat_avec_lourds(4)
		var m0 := e.m_depart + 10
		_deuil = {}
		e.calendrier.append({"m": m0, "type": "deces_parent", "M": 0.3, "lourd": true, "parent": 0, "age": 79, "cas": cas, "force": true})
		e.calendrier.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return x["m"] < z["m"])
		_mois_jusqua(e, m0 + 2)
		verifier("décès (%s) : modale « Un deuil » ouverte" % cas, not _deuil.is_empty())
		verifier("décès (%s) : note de transmission (≤ 60 mots) %s" % [cas, "présente" if str(_deuil.get("note_transmission", "")) != "" else "absente"],
			str(_deuil.get("note_transmission", "")) != "" and str(_deuil["note_transmission"]).split(" ").size() <= 60, str(_deuil.get("note_transmission", "")))
		verifier("décès (%s) : texte du cas, obsèques en négatif" % cas, str(_deuil.get("texte", "")).length() > 10 and float(_deuil.get("montant", 0.0)) < 0.0, str(_deuil.get("texte", "")))
		var st := e.foyer["parents"] as Dictionary
		verifier("décès (%s) : le parent n'est plus vivant" % cas, (st["vivants"] as Array).size() == 1)
		if cas == "premier":
			verifier("premier décès : aucune rentrée prévue", (e.foyer.get("rentrees", []) as Array).is_empty())
			continue
		var rent: Array = e.foyer.get("rentrees", [])
		verifier("décès (%s) : une rentrée différée est prévue (cas a : déjà versée le mois suivant)" % cas, rent.size() == 1 or cas == "a")
		if rent.size() == 1:
			var mr := int(rent[0]["m"])
			_mois_jusqua(e, mr + 1)
			verifier("décès (%s) : rentrée versée à l'échéance (mois +%d), plus rien en attente" % [cas, mr - m0], (e.foyer["rentrees"] as Array).is_empty() and e.m > mr)


func avant_t_inutile() -> void:
	pass

func _signes() -> void:
	print("--- V4 : signes de la rue, mois sobre ---")
	var e := _etat_avec_lourds(4)
	var m0 := e.m_depart + 10
	e.calendrier.append({"m": m0, "type": "deces_parent", "M": 0.3, "lourd": true, "parent": 0, "age": 79, "cas": "premier", "force": true, "declenche": true})
	e.calendrier.append({"m": m0 + 30, "type": "accrochage", "M": 0.8, "declenche": true})
	verifier("avant le décès : aucun signe", not bool(e.signes_rue(e.ab_de(m0 - 1))["deuil"]))
	verifier("le mois du décès : deuil", bool(e.signes_rue(e.ab_de(m0))["deuil"]))
	verifier("11 mois après : deuil", bool(e.signes_rue(e.ab_de(m0 + 11))["deuil"]))
	verifier("12 mois après : plus de deuil", not bool(e.signes_rue(e.ab_de(m0 + 12))["deuil"]))
	verifier("voiture cabossée pendant 12 mois après l'accrochage", bool(e.signes_rue(e.ab_de(m0 + 35))["voiture_cabossee"]) and not bool(e.signes_rue(e.ab_de(m0 + 43))["voiture_cabossee"]))
	verifier("séparation : toujours faux (non livrée dans ce lot)", not bool(e.signes_rue(e.ab_de(m0))["separation"]))
	verifier("mois sobre : le mois du décès et le suivant", e.mois_sobre(e.ab_de(m0)) and e.mois_sobre(e.ab_de(m0 + 1)) and not e.mois_sobre(e.ab_de(m0 + 2)))


func _fusion() -> void:
	print("--- V5 : fusion monde + fragment (M10) ---")
	var monde := {"parAn": {"min": 1, "max": 3}, "types": {"frigo": {"freq": 0.1}, "voiture": {"freq": 0.15}}, "lourds": {"deces_parent": {}}}
	var ch := {"parAn": {"min": 1, "max": 2}, "types": {"voiture": {"freq": 0.30}, "prime": {"freq": 0.3}}}
	var r := Donnees.fusionner_vie(monde, ch)
	verifier("types : ceux du chapitre remplacent ceux du monde, les autres s'ajoutent", float(r["types"]["voiture"]["freq"]) == 0.30 and r["types"].has("frigo") and r["types"].has("prime"))
	verifier("autres clés : celles du chapitre l'emportent, celles du monde restent", int(r["parAn"]["max"]) == 2 and r.has("lourds"))
	verifier("les entrées d'origine ne sont pas modifiées", float(monde["types"]["voiture"]["freq"]) == 0.15 and not (monde["types"] as Dictionary).has("prime"))
