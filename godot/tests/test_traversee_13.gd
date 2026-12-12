extends SceneTree
## Lot 13, socle (S1 à S4, CA-S1) : chapitres 1977 (84 mois) et 2004, période de marché P0, fin de partie en 12/2008.
## Les chapitres 1977 et 2004 sont fermés pour le joueur (ouvert: false) : ouverts ici par Donnees.ouvrir_pour_test.
## - le marché P0 (fenêtre reculée à janvier 1977) donne, de 1978 à 2008, EXACTEMENT les mêmes cours que P1 (au bit) ;
## - les cours de P1 (1978 à 2003) ne changent pas quand 2004 s'ouvre (au bit, preuve par empreinte md5 des 312 premiers mois) ;
## - sans le chapitre 1977 ouvert, P0 = P1 ; sans 2004, la partie finit en 12/2003 ;
## - des parties de Gérard 1977 -> 12/2008 et des départs en 2004 vont au bout (sauvegarde relue, bilan et titre calculés) ;
## - une partie partie de 1977 arrive en 1984 avec les produits déjà vus sautés et les cartes de 1984 présentes ;
## - un chapitre sans « un an après » est accepté (krach.json sans mois_un_an_apres).
## Lourd (tests/niveaux.txt) : lancé avec -Chapitre 1977 ou 2004. Niveau branche : 2 graines au lieu de 20.

const GARDE := 600

var _ok := 0
var _ko := 0
var _graines := Donnees.echelle(20, 2)


func _initialize() -> void:
	# Depuis le lot 13-F, 1977 et 2004 sont ouverts dans le jeu : la référence se prend avec eux FERMÉS (restreindre_pour_test), la preuve CA-S1 les rouvre ensuite.
	Donnees.restreindre_pour_test(["1984", "1989", "1994", "1999"])
	var md5_defaut := _empreintes_p1()
	Donnees.fermer_pour_test()
	Donnees.ouvrir_pour_test(["1977", "2004"])
	_chapitres()
	_marche(md5_defaut)
	_traversees_1977()
	_departs_2004()
	_sans_un_an_apres()
	Donnees.fermer_pour_test()
	print("")
	print("=== test_traversee_13 : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _table(mk: Marche, id: String) -> PackedFloat64Array:
	return mk.indice if id == "indice" else mk.prix[id]


## md5 de chaque table de P1 de janvier 1978 à décembre 2003 (312 mois + la case de décembre 1977).
func _empreintes_p1() -> Dictionary:
	Marche.vider_cache()
	var mk := Marche.pour_periode("P1")
	var n := Dates.ab(2003, 12) - mk.ab0 + 1
	var out := {"_n": n}
	for id: String in ["indice"] + mk.prix.keys():
		out[id] = _table(mk, id).slice(0, n).to_byte_array().hex_encode().md5_text()
	return out


func _chapitres() -> void:
	print("--- six chapitres ---")
	verifier("chapitres() : 1977, 1984, 1989, 1994, 1999, 2004 ; derniere_annee = 2008 ; premiere_annee = 1977",
		Donnees.chapitres().map(func(c: Dictionary) -> String: return str(c["id"])) == ["1977", "1984", "1989", "1994", "1999", "2004"]
		and Donnees.derniere_annee() == 2008 and Donnees.premiere_annee() == 1977)
	verifier("chapitre_de : 01/1977 et 12/1983 -> 1977 ; 01/1984 -> 1984 ; 01/2004 et 12/2008 -> 2004 ; 01/2009 vide",
		Donnees.chapitre_de(Dates.lire("1977-01")) == "1977" and Donnees.chapitre_de(Dates.lire("1983-12")) == "1977" and Donnees.chapitre_de(Dates.lire("1984-01")) == "1984"
		and Donnees.chapitre_de(Dates.lire("2004-01")) == "2004" and Donnees.chapitre_de(Dates.lire("2008-12")) == "2004" and Donnees.chapitre_de(Dates.lire("2009-01")) == "")
	var c := Donnees.config_chapitre("1977", 3)
	verifier("config 1977 : période P0, Gérard (technicien) à 19 ans, janvier 1977 -> décembre 2008",
		str(c["periode"]) == "P0" and str(c["profil"]) == "technicien" and int(c["age"]) == 19 and str(c["debut"]) == "1977-01" and str(c["fin"]) == "2008-12", str(c))
	var c4 := Donnees.config_chapitre("2004", 3)
	verifier("config 2004 : période P1, janvier 2004 -> décembre 2008", str(c4["periode"]) == "P1" and str(c4["debut"]) == "2004-01" and str(c4["fin"]) == "2008-12", str(c4))
	verifier("Un chapitre de 84 mois : 1977-01 -> 1983-12", Dates.lire("1983-12") - Dates.lire("1977-01") + 1 == 84)


func _marche(md5_defaut: Dictionary) -> void:
	print("--- marché : P0 et P1 ---")
	Marche.vider_cache()
	var m1 := Marche.pour_periode("P1")
	var m0 := Marche.pour_periode("P0")
	verifier("P1 : origine inchangée (janvier 1978), 31 ans de 1978 à 2008 = 373 cases ; P0 : janvier 1977, 385 cases",
		m1.ab_debut == Dates.ab(1978, 1) and m1.n_cases == 373 and m0.ab_debut == Dates.ab(1977, 1) and m0.n_cases == 385, "%d / %d" % [m1.n_cases, m0.n_cases])
	var dec := m1.ab_debut - m0.ab_debut
	var diff := ""
	for id: String in ["indice"] + m1.prix.keys():
		var a := _table(m1, id)
		var b := _table(m0, id)
		for k in a.size():
			if not ((is_nan(a[k]) and is_nan(b[k + dec])) or a[k] == b[k + dec]):
				diff = "%s case %d" % [id, k]
				break
		if diff != "":
			break
	verifier("Cours de 1978 à 2008 identiques au bit dans P0 et dans P1 (indice et %d séries)" % m1.prix.size(), diff == "", diff)
	verifier("P0 de 1977 : indice, Elf, L'Oréal, Peugeot et la SICAV actions cotés dès janvier 1977 (ancrage de décembre 1976)",
		not is_nan(m0.cours("elf", 0)) and not is_nan(m0.cours("loreal", 0)) and not is_nan(m0.cours("peugeot", 0)) and not is_nan(m0.cours("sicav", 0)) and m0.valeur_indice(0) > 0.0 and is_equal_approx(m0.valeur_indice(-1), 244.5),
		"%s %s" % [str(m0.cours("elf", 0)), str(m0.valeur_indice(-1))])
	var ok_sante := true
	for k in range(1, 13):
		var r := m0.indice[k] / m0.indice[k - 1]
		if is_nan(r) or r <= 0.0 or absf(log(r)) > log(1.4):
			ok_sante = false
	verifier("Indice de 1977 continu, fini, sans saut de plus de 40 % par mois ; raccord au 12/1977 (229,0)", ok_sante and is_equal_approx(m0.indice[12], 229.0))
	# Preuve CA-S1 : 1978-2003 identiques au bit avec 2004 ouvert (P1) ; l'empreinte de l'état par défaut vient d'être prise sans 1977 ni 2004
	var n: int = int(md5_defaut["_n"])
	var differents: Array = []
	for id: String in md5_defaut:
		if id == "_n":
			continue
		var h := _table(m1, id).slice(0, n).to_byte_array().hex_encode().md5_text()
		if h != str(md5_defaut[id]):
			differents.append(id)
	verifier("CA-S1 : cours de P1 de 1978 à 12/2003 (indice et %d séries) identiques au bit avec les chapitres 1977 et 2004 ouverts (empreintes md5 de %d cases)" % [md5_defaut.size() - 2, n], differents.is_empty(), str(differents))
	# P0 sans le chapitre 1977 : identique à P1 (aucun segment « avant »)
	Donnees.restreindre_pour_test(["1984", "1989", "1994", "1999", "2004"])
	Marche.vider_cache()
	var p0_ferme := Marche.pour_periode("P0")
	var p1_ferme := Marche.pour_periode("P1")
	var egal := p0_ferme.ab_debut == p1_ferme.ab_debut and p0_ferme.n_cases == p1_ferme.n_cases
	if egal:
		for id: String in ["indice"] + p1_ferme.prix.keys():
			var a := _table(p1_ferme, id)
			var b := _table(p0_ferme, id)
			for k in a.size():
				if not ((is_nan(a[k]) and is_nan(b[k])) or a[k] == b[k]):
					egal = false
	verifier("Sans le chapitre 1977 ouvert, P0 est identique à P1 (même origine, mêmes cours)", egal)
	Donnees.restreindre_pour_test(["1977", "1984", "1989", "1994", "1999"])
	Marche.vider_cache()
	var sans_2004 := Marche.pour_periode("P1")
	verifier("Sans le chapitre 2004 ouvert : la fenêtre de P1 s'arrête en 12/2003 (313 cases) et derniere_annee() = 2003", sans_2004.n_cases == 313 and Donnees.derniere_annee() == 2003)
	Donnees.fermer_pour_test()
	Donnees.ouvrir_pour_test(["1977", "2004"])
	Marche.vider_cache()


func _cfg(id: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(id, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


## Un mois de jeu ; renvoie true si la partie est terminée. passages : mois absolus des cartes de passage vues.
func _jouer_un_mois(e: EtatPartie, actif: bool, passages: Array) -> bool:
	if not e.modale.is_empty() and str(e.modale.get("kind", "")) == "passage":
		passages.append(e.ab_courant())
	StrategieTest.jouer_mois(e, actif)
	var essais := 0
	while not e.modale.is_empty() and essais < 6:
		essais += 1
		e.resolution_auto()
	e.avancer()
	return e.fin != ""


func _traversees_1977() -> void:
	print("--- Gérard 1977 -> 12/2008 ---")
	var fins := 0
	var passages_ok := 0
	var continuite := 0
	var cartes_1984 := 0
	var relues := 0
	var bilans := 0
	var detail := ""
	var cartes_de_1984: Array = []
	for cle in (Donnees.charger_dans("1984", "foyer").get("cartes", {}) as Dictionary):
		cartes_de_1984.append(str(cle))
	for g in range(1, _graines + 1):
		var actif := g % 2 == 0
		var e := EtatPartie.new()
		e.demarrer(_cfg("1977", g))
		var passages: Array = []
		var garde := 0
		var copie: EtatPartie = null
		var vus_en_1984: Array = []
		var jouees_avant_1984 := 0
		var chemin := "user://test_traversee13_%d.sav" % OS.get_process_id()
		while e.fin == "" and garde < GARDE:
			garde += 1
			if e.ab_courant() == Dates.lire("1984-01") and vus_en_1984.is_empty():
				vus_en_1984 = Banquier.produits_vus(e).duplicate()
				jouees_avant_1984 = (e.foyer.get("jouees", []) as Array).size()
			if copie == null and e.ab_courant() >= Dates.lire("1996-06") and e.modale.is_empty():
				Sauvegarde.ecrire(e, {}, chemin)
				copie = Sauvegarde.charger(Sauvegarde.lire(chemin))
				if copie != null and var_to_str(copie.vers_dict()) == var_to_str(e.vers_dict()):
					relues += 1
				else:
					detail = "graine %d : relecture différente" % g
			if _jouer_un_mois(e, actif, passages):
				break
		if FileAccess.file_exists(chemin):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
		if e.fin == "fin" and e.ab_courant() == Dates.ab(2008, 12):
			fins += 1
		else:
			detail = "graine %d : fin « %s » en %s" % [g, e.fin, Dates.texte(e.ab_courant())]
		var attendus := [Dates.lire("1984-01"), Dates.lire("1989-01"), Dates.lire("1994-01"), Dates.lire("1999-01"), Dates.lire("2004-01")]
		var tous := true
		for a: int in attendus:
			if not passages.has(a):
				tous = false
		if tous:
			passages_ok += 1
		else:
			detail = "graine %d : passages %s" % [g, str(passages.map(func(a: int) -> String: return Dates.texte(a)))]
		# CA-S1 : produits déjà vus sautés, cartes de 1984 présentes
		var sautes := true
		for pid in ["livret", "pel"]:
			if not vus_en_1984.has(pid):
				sautes = false
		var doublons := 0
		for pid in Banquier.produits_vus(e):
			if (Banquier.produits_vus(e) as Array).count(pid) > 1:
				doublons += 1
		if sautes and doublons == 0:
			continuite += 1
		else:
			detail = "graine %d : produits vus en 01/1984 %s, doublons %d" % [g, str(vus_en_1984), doublons]
		if (e.foyer.get("jouees", []) as Array).size() > jouees_avant_1984:
			cartes_1984 += 1
		# Bilan final et titre : aucun script en erreur
		var b := Bilan.calculer(e)
		var t := Titres.calculer(e)
		if not b.is_empty() and not t.is_empty():
			bilans += 1
	verifier("%d parties de Gérard 1977 -> 12/2008 vont au bout (fin « fin » exactement en 12/2008)" % _graines, fins == _graines, "%d / %d %s" % [fins, _graines, detail])
	verifier("Cartes de passage en 01/1984, 01/1989, 01/1994, 01/1999 et 01/2004 dans chaque partie", passages_ok == _graines, detail)
	verifier("CA-S1 : une partie de 1977 arrive en 1984 avec le Livret A et le PEL déjà vus (jamais présentés deux fois)", continuite == _graines, detail)
	verifier("CA-S1 : des cartes sont encore jouées à partir de 1984 (les cartes de 1984 sont présentes)", cartes_1984 == _graines, "%d / %d" % [cartes_1984, _graines])
	verifier("Sauvegarde relue à l'identique en 06/1996 (état identique)", relues == _graines, "%d / %d %s" % [relues, _graines, detail])
	verifier("Bilan final et titre calculés pour chaque partie", bilans == _graines, "%d / %d" % [bilans, _graines])


func _departs_2004() -> void:
	print("--- départ en 2004 ---")
	var fins := 0
	var detail := ""
	for g in range(1, _graines + 1):
		var e := EtatPartie.new()
		e.demarrer(_cfg("2004", g))
		var passages: Array = []
		var garde := 0
		while e.fin == "" and garde < GARDE:
			garde += 1
			if _jouer_un_mois(e, g % 2 == 0, passages):
				break
		if e.fin == "fin" and e.ab_courant() == Dates.ab(2008, 12) and not Bilan.calculer(e).is_empty():
			fins += 1
		else:
			detail = "graine %d : fin « %s » en %s" % [g, e.fin, Dates.texte(e.ab_courant())]
	verifier("%d départs en 2004 vont au bout (12/2008, bilan calculé)" % _graines, fins == _graines, "%d / %d %s" % [fins, _graines, detail])


## S3 : un chapitre peut n'avoir aucun « un an après » (le krach de l'automne 2008 tombe en fin de plage).
func _sans_un_an_apres() -> void:
	print("--- chapitre sans « un an après » ---")
	var e := EtatPartie.new()
	e.demarrer(_cfg("2004", 3))
	var avec := e.mois_gazette()
	Donnees._cache["%s|2004|krach" % Donnees.racine_chapitres] = {"mois_krach": "2008-09", "indice_nom": "x", "jours": []}
	var sans := e.mois_gazette()
	verifier("« Le krach, un an après » : mois lu quand krach.json le porte, -1 quand le chapitre n'en a pas (aucune pause, aucune erreur)", avec >= -1 and sans == -1, "%d / %d " % [avec, sans])
	Donnees.vider_cache()
