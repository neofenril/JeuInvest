extends SceneTree
## Recette du testeur (lot 13 socle) : parties jouées de bout en bout, journal des interruptions.
## - Gérard 1977 -> 12/2008 : présentations de produits (aucun doublon, Livret A et PEL avant 1984), cartes de 1984, cartes de passage ;
## - départ en 2004 : fin en 12/2008, sauvegarde écrite puis relue à l'identique, bilan et titres calculés.
## Variables : TESTEUR_GRAINES (liste, défaut 1,2,3), TESTEUR_ACTIF (0/1).

func _cfg(id: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(id, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


func _initialize() -> void:
	Donnees.ouvrir_pour_test(["1977", "2004"])
	var graines: Array = []
	for s in (OS.get_environment("TESTEUR_GRAINES") if OS.get_environment("TESTEUR_GRAINES") != "" else "1,2,3").split(",", false):
		graines.append(int(s))
	var actif := OS.get_environment("TESTEUR_ACTIF") != "0"
	var ko := 0
	var chaps: Array = (OS.get_environment("TESTEUR_CHAPS") if OS.get_environment("TESTEUR_CHAPS") != "" else "1977,2004").split(",", false)
	for ch in chaps:
		for g: int in graines:
			ko += _partie(str(ch), g, actif)
	print("RECETTE13 bilan : %d anomalie(s)" % ko)
	Donnees.fermer_pour_test()
	quit(1 if ko > 0 else 0)


func _partie(chap: String, g: int, actif: bool) -> int:
	var anomalies := 0
	var e := EtatPartie.new()
	e.demarrer(_cfg(chap, g))
	var pres: Array = []        # [date, id] des cartes banquier
	var cartes: Array = []      # [date, id] des cartes de dilemme
	var passages: Array = []
	var modales := {}
	var garde := 0
	var chemin := "user://testeur_recette13_%d.sav" % OS.get_process_id()
	var relu_ok := -1
	while e.fin == "" and garde < 600:
		garde += 1
		if not e.modale.is_empty():
			var k := str(e.modale.get("kind", ""))
			modales[k] = int(modales.get(k, 0)) + 1
			if k == "passage":
				passages.append(Dates.texte(e.ab_courant()))
				print("RECETTE13   PASSAGE %s : %s" % [Dates.texte(e.ab_courant()), str(e._contenu_passage()).substr(0, 1400)])
			elif k == "banquier":
				pres.append([Dates.texte(e.ab_courant()), str(e.modale.get("id", ""))])
			elif k == "carte":
				cartes.append([Dates.texte(e.ab_courant()), str(e.modale.get("id", ""))])
		StrategieTest.jouer_mois(e, actif)
		var essais := 0
		while not e.modale.is_empty() and essais < 6:
			essais += 1
			var k2 := str(e.modale.get("kind", ""))
			if k2 == "banquier":
				pres.append([Dates.texte(e.ab_courant()), str(e.modale.get("id", ""))])
			elif k2 == "carte":
				cartes.append([Dates.texte(e.ab_courant()), str(e.modale.get("id", ""))])
			e.resolution_auto()
		if e.ab_courant() == Dates.ab(2008, 6) and chap == "2004" or (chap == "1977" and e.ab_courant() == Dates.ab(2007, 6)):
			if relu_ok == -1 and e.modale.is_empty():
				Sauvegarde.ecrire(e, {}, chemin)
				var c2 := Sauvegarde.charger(Sauvegarde.lire(chemin))
				relu_ok = 1 if (c2 != null and var_to_str(c2.vers_dict()) == var_to_str(e.vers_dict())) else 0
		e.avancer()
		if e.fin != "":
			break
	# sauvegarde finale (état de fin)
	Sauvegarde.ecrire(e, {}, chemin)
	var cf := Sauvegarde.charger(Sauvegarde.lire(chemin))
	var relu_fin := cf != null and var_to_str(cf.vers_dict()) == var_to_str(e.vers_dict())
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
	var b := Bilan.calculer(e)
	var t := Titres.calculer(e)
	print("RECETTE13 chapitre %s graine %d : fin « %s » en %s ; mois joués %d ; bilan %d clés ; titres %d ; relue(2007-2008) %d ; relue(fin) %s" % [chap, g, e.fin, Dates.texte(e.ab_courant()), garde, b.size(), t.size(), relu_ok, str(relu_fin)])
	print("RECETTE13   modales vues : %s" % str(modales))
	print("RECETTE13   passages : %s" % str(passages))
	# doublons de présentation
	var vus := {}
	for p: Array in pres:
		vus[p[1]] = int(vus.get(p[1], 0)) + 1
	var dbl := []
	for k in vus:
		if int(vus[k]) > 1:
			dbl.append("%s x%d" % [k, vus[k]])
	print("RECETTE13   cartes banquier : %d ; doublons : %s" % [pres.size(), str(dbl)])
	var tr := {}
	for p: Array in cartes:
		var an := int(str(p[0]).right(4))
		var cle := "%d-%d" % [an - (an - 1977) % 5, an - (an - 1977) % 5 + 4]
		tr[cle] = int(tr.get(cle, 0)) + 1
	print("RECETTE13   cartes de dilemme par tranche de 5 ans : %s ; ids : %s" % [str(tr), str(cartes.map(func(p: Array) -> String: return p[0] + ":" + p[1]))])
	if chap == "1977":
		var avant84 := pres.filter(func(p: Array) -> bool: return int(str(p[0]).right(4)) < 1984)
		var apres84 := pres.filter(func(p: Array) -> bool: return int(str(p[0]).right(4)) >= 1984 and int(str(p[0]).right(4)) <= 1988)
		print("RECETTE13   présentations avant 1984 : %s" % str(avant84))
		print("RECETTE13   présentations 1984-1988 : %s" % str(apres84.map(func(p: Array) -> String: return p[0] + ":" + p[1])))
		var c84 := cartes.filter(func(p: Array) -> bool: return int(str(p[0]).right(4)) >= 1984 and int(str(p[0]).right(4)) <= 1988)
		var c77 := cartes.filter(func(p: Array) -> bool: return int(str(p[0]).right(4)) < 1984)
		print("RECETTE13   cartes de dilemme 1977-1983 : %d ; 1984-1988 : %d ; ids 1984-88 : %s" % [c77.size(), c84.size(), str(c84.map(func(p: Array) -> String: return p[0] + ":" + p[1]))])
		for pid in ["livret", "pel"]:
			if int(vus.get(pid, 0)) > 1:
				anomalies += 1
	if e.fin != "fin" or e.ab_courant() != Dates.ab(2008, 12):
		anomalies += 1
	if not relu_fin:
		anomalies += 1
	return anomalies
