extends SceneTree
## Lot 11, S6 (CA-S6) : traversée des chapitres squelettes 1994-1998 et 1999-2003 (ouverts pour le test seulement).
## - sans ouverture, une partie finit toujours en 12/1993 ;
## - avec Donnees.ouvrir_pour_test(["1994", "1999"]) : 20 parties de Gérard 1984 -> 2003 (graines 1 à 20, joueur passif
##   et actif en alternance), 20 départs en 1994 et 20 départs en 1999 vont au bout sans erreur de script ;
## - carte de passage en 01/1994 et en 01/1999 (partie venue du chapitre précédent) ;
## - cours continus aux raccords (pas de trou, pas de saut absurde) ; francs jusqu'en 12/2001, euros dès 01/2002 ;
## - une sauvegarde relue à l'identique en 06/2000 (état identique, puis même fin de partie).
## Lourd (tests/niveaux.txt) : lancé avec -Chapitre 1994 ou 1999.

const GRAINES := 20
const GARDE := 400

var _ok := 0
var _ko := 0


func _initialize() -> void:
	_sans_ouverture()
	Donnees.restreindre_pour_test(["1984", "1989", "1994", "1999"])   # lot 13-F : 1977 et 2004 sont ouverts dans le jeu ; ce test mesure 1984-2003
	_chapitres_ouverts()
	_marche()
	_traversees()
	_departs()
	Donnees.fermer_pour_test()
	_apres_fermeture()
	print("")
	print("=== test_traversee : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _cfg_gerard(g: int) -> Dictionary:
	var c := Donnees.config_chapitre("1984", g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


func _sans_ouverture() -> void:
	print("--- sans ouverture ---")
	Donnees.restreindre_pour_test(["1984", "1989"])   # lot 12-F : 1994 et 1999 sont ouverts dans le jeu ; on les referme pour ce cas
	verifier("chapitres() : 1984 et 1989 seulement ; chapitres(true) : 6 (1977 et 2004 fermés compris) ; derniere_annee = 1993",
		Donnees.chapitres().size() == 2 and Donnees.chapitres(true).size() == 6 and Donnees.derniere_annee() == 1993)
	var e := EtatPartie.new()
	e.demarrer(_cfg_gerard(3))
	var garde := 0
	while e.fin == "" and garde < GARDE:
		garde += 1
		_jouer_un_mois(e, false, [])
	verifier("Sans ouverture : la partie de Gérard finit en 12/1993", e.fin == "fin" and e.ab_courant() <= Dates.ab(1993, 12), str(e.fin) + " " + Dates.texte(e.ab_courant()))
	verifier("Sans ouverture : le marché reste de 193 cases (1978-1993)", Marche.pour_periode("P1").n_cases == 193)
	Donnees.fermer_pour_test()


func _apres_fermeture() -> void:
	print("--- après fermeture ---")
	verifier("fermer_pour_test : retour aux 6 chapitres ouverts du jeu (lot 13-F), 373 cases (1978-2008)", Donnees.chapitres().size() == 6 and Marche.pour_periode("P1").n_cases == 373 and Donnees.derniere_annee() == 2008)


func _chapitres_ouverts() -> void:
	print("--- chapitres ouverts pour le test ---")
	verifier("ouvrir_pour_test : 4 chapitres ouverts, dernière année 2003", Donnees.chapitres().size() == 4 and Donnees.derniere_annee() == 2003)
	verifier("chapitre_de : 01/1994 -> 1994 ; 12/1998 -> 1994 ; 01/1999 -> 1999 ; 12/2003 -> 1999",
		Donnees.chapitre_de(Dates.lire("1994-01")) == "1994" and Donnees.chapitre_de(Dates.lire("1998-12")) == "1994" and Donnees.chapitre_de(Dates.lire("1999-01")) == "1999" and Donnees.chapitre_de(Dates.lire("2003-12")) == "1999")
	verifier("Francs jusqu'en 12/2001, euros dès 01/2002 (Format.devise)", Format.devise(Dates.lire("2001-12")) == "F" and Format.devise(Dates.lire("2002-01")) == "€")


func _marche() -> void:
	print("--- marché prolongé ---")
	Marche.vider_cache()
	var mk := Marche.pour_periode("P1")
	verifier("Marché : 2003 inclus (313 cases)", mk.n_cases == 313 and mk.nb_mois() == 312, "%d cases" % mk.n_cases)
	var sain := true
	var pire := 0.0
	var detail := ""
	for k in range(1, mk.n_cases):
		var r := mk.indice[k] / mk.indice[k - 1]
		pire = maxf(pire, absf(log(r)))
		if is_nan(r) or r <= 0.0:
			sain = false
	verifier("Indice continu et fini sur 26 ans (plus forte variation mensuelle < 40 %)", sain and pire < log(1.4), "pire %.3f" % pire)
	# Raccords : le premier mois d'un segment part de la valeur de décembre précédente (aucun trou, aucun saut absurde).
	var ids_ok := true
	for id: String in mk.prix:
		var serie: PackedFloat64Array = mk.prix[id]
		var vu := false
		for k in range(1, mk.n_cases):
			if is_nan(serie[k]):
				if vu:
					ids_ok = false
					detail = "%s trou en case %d" % [id, k]
				continue
			vu = true
			if not is_nan(serie[k - 1]) and absf(log(serie[k] / serie[k - 1])) > 0.7:
				ids_ok = false
				detail = "%s saut en case %d (%.2f -> %.2f)" % [id, k, serie[k - 1], serie[k]]
	verifier("Titres et fonds : aucun trou après la disponibilité, aucun saut > 100 % en un mois, raccords 12/1993 -> 01/1994 et 12/1998 -> 01/1999 compris", ids_ok, detail)
	# Les cours déjà joués ne bougent pas (indice et titres de 1978 à 1993)
	var mk_ref := Marche.new(_periode_sans_segments())
	var identiques := true
	for k in range(0, 193):
		if mk.indice[k] != mk_ref.indice[k]:
			identiques = false
	for id: String in mk_ref.prix:
		for k in range(0, 193):
			var a: float = (mk.prix[id] as PackedFloat64Array)[k]
			var b: float = (mk_ref.prix[id] as PackedFloat64Array)[k]
			if not (is_nan(a) and is_nan(b)) and a != b:
				identiques = false
	verifier("Les cours de 1978 à 1993 (indice et tous les titres) sont identiques au bit avec ou sans les segments", identiques)


func _periode_sans_segments() -> Dictionary:
	var p := Donnees.periode("P1").duplicate(true)
	p.erase("segments")
	p["fin"] = 1993
	var produits: Array = []
	for pr: Dictionary in p["produits"]:
		if pr.has("dispo") and Dates.lire(str(pr["dispo"])) > Dates.ab(1993, 12) and not pr.has("suit"):
			continue   # produit né après 1993 (ETF, actions génériques) : hors de cette période tronquée
		var anc: Array = []
		for a in pr.get("ancrages", []):
			if Dates.lire(str(a[0])) <= Dates.ab(1993, 12):
				anc.append(a)
		if pr.has("ancrages"):
			pr["ancrages"] = anc
		produits.append(pr)
	p["produits"] = produits
	var anc_i: Array = []
	for a in p.get("ancragesIndice", []):
		if Dates.lire(str(a[0])) <= Dates.ab(1993, 12):
			anc_i.append(a)
	p["ancragesIndice"] = anc_i
	return p


func _traversees() -> void:
	print("--- Gérard 1984 -> 2003 ---")
	var fins := 0
	var passages_ok := 0
	var relues := 0
	var identiques := 0
	var detail := ""
	for g in range(1, GRAINES + 1):
		var actif := g % 2 == 0
		var e := EtatPartie.new()
		e.demarrer(_cfg_gerard(g))
		var passages: Array = []
		# Jusqu'en 06/2000 : sauvegarde relue
		var garde := 0
		var copie: EtatPartie = null
		var chemin := "user://test_traversee_%d.sav" % OS.get_process_id()
		while e.fin == "" and garde < GARDE:
			garde += 1
			if copie == null and e.ab_courant() >= Dates.lire("2000-06") and e.modale.is_empty():   # le premier mois sans modale dès 06/2000
				Sauvegarde.ecrire(e, {}, chemin)
				copie = Sauvegarde.charger(Sauvegarde.lire(chemin))
				if copie != null and var_to_str(copie.vers_dict()) == var_to_str(e.vers_dict()):
					relues += 1
				else:
					detail = "graine %d : relecture différente" % g
			var r := _jouer_un_mois(e, actif, passages)
			if r:
				break
		if FileAccess.file_exists(chemin):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
		if e.fin == "fin" and e.ab_courant() <= Dates.ab(2003, 12):
			fins += 1
		if passages.has(Dates.lire("1994-01")) and passages.has(Dates.lire("1999-01")):
			passages_ok += 1
		else:
			detail = "graine %d : passages %s" % [g, str(passages)]
		# La copie rechargée mène à la même fin
		if copie != null:
			var gc := 0
			var p2: Array = []
			while copie.fin == "" and gc < GARDE:
				gc += 1
				if _jouer_un_mois(copie, actif, p2):
					break
			if var_to_str(copie.vers_dict()) == var_to_str(e.vers_dict()):
				identiques += 1
			else:
				detail = "graine %d : fin différente après rechargement" % g
	verifier("%d parties de Gérard 1984 -> 12/2003 vont au bout" % GRAINES, fins == GRAINES, "%d / %d" % [fins, GRAINES])
	verifier("Carte de passage en 01/1994 et en 01/1999 dans chaque partie", passages_ok == GRAINES, detail)
	verifier("Sauvegarde relue à l'identique en 06/2000 (état identique)", relues == GRAINES, "%d / %d %s" % [relues, GRAINES, detail])
	verifier("Partie rechargée en 06/2000 : même fin de partie que l'originale", identiques == GRAINES, "%d / %d %s" % [identiques, GRAINES, detail])


## Un mois de jeu ; renvoie true si la partie est terminée.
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


func _departs() -> void:
	for id in ["1994", "1999"]:
		print("--- départ en %s ---" % id)
		var fins := 0
		var detail := ""
		var fin_attendue := Dates.ab(2003, 12)
		for g in range(1, GRAINES + 1):
			var c := Donnees.config_chapitre(id, g)
			c["banquier"] = true
			c["cartes"] = true
			c["projets"] = true
			c["rue"] = true
			var e := EtatPartie.new()
			e.demarrer(c)
			var passages: Array = []
			var garde := 0
			while e.fin == "" and garde < GARDE:
				garde += 1
				if _jouer_un_mois(e, g % 2 == 0, passages):
					break
			if e.fin == "fin" and e.ab_courant() <= fin_attendue:
				fins += 1
			else:
				detail = "graine %d : fin « %s » en %s" % [g, e.fin, Dates.texte(e.ab_courant())]
		verifier("%d départs en %s vont au bout (12/2003)" % [GRAINES, id], fins == GRAINES, "%d / %d %s" % [fins, GRAINES, detail])
