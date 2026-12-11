extends SceneTree
## Recette du testeur (lot 13 moteur) : salaires (rampe 1977-1983, 1984 inchangé) et parties jouées sans jeton non résolu.
## Variables : TESTEUR_CHAPS (défaut 1977,1984,1994), TESTEUR_GRAINES (défaut 1,2,3), TESTEUR_SAL=1 pour imprimer le salaire de chaque janvier.

func _cfg(id: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(id, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	if OS.get_environment("TESTEUR_RAMPE") == "1" and id == "1977":
		c["rampe_salaire"] = {"depart": 0.55, "fin": "1984-01"}
	return c


func _initialize() -> void:
	Donnees.ouvrir_pour_test(["1977", "2004"])
	var chaps: Array = (OS.get_environment("TESTEUR_CHAPS") if OS.get_environment("TESTEUR_CHAPS") != "" else "1977,1984,1994").split(",", false)
	var graines: Array = (OS.get_environment("TESTEUR_GRAINES") if OS.get_environment("TESTEUR_GRAINES") != "" else "1,2,3").split(",", false)
	var ko := 0
	var re := RegEx.new()
	re.compile("\\{(?!mise\\})[a-z_0-9]+\\}|squelette|\\bnull\\b|<null>")
	for ch in chaps:
		for gs in graines:
			var g := int(gs)
			var e := EtatPartie.new()
			e.demarrer(_cfg(str(ch), g))
			var sal0 := e.salaire_base
			var table0 := e.valeur_table(e.profil, Dates.annee(e.ab_courant()))
			var jans: Array = []
			var garde := 0
			while e.fin == "" and garde < 600:
				garde += 1
				if Dates.mois(e.ab_courant()) == 1 and (str(ch) == "1977" and Dates.annee(e.ab_courant()) <= 1984 or Dates.annee(e.ab_courant()) <= 1989):
					jans.append("%d:%.4f(table %.0f)" % [Dates.annee(e.ab_courant()), e.salaire_base, e.valeur_table(e.profil, Dates.annee(e.ab_courant()))])
				StrategieTest.jouer_mois(e, g % 2 == 0)
				var essais := 0
				while not e.modale.is_empty() and essais < 6:
					essais += 1
					e.resolution_auto()
				e.avancer()
			var txt := var_to_str(e.historique) + var_to_str(e.notifications_texte()) if e.has_method("notifications_texte") else var_to_str(e.historique)
			var trouves := {}
			for r in re.search_all(txt):
				trouves[r.get_string()] = int(trouves.get(r.get_string(), 0)) + 1
			print("MOT13 chap %s graine %d : fin %s %s ; salaire initial %.2f (table %.2f, coef %.4f) ; jetons/mots suspects %s ; historique %d entrées" % [ch, g, e.fin, Dates.texte(e.ab_courant()), sal0, table0, sal0 / table0, str(trouves), e.historique.size()])
			if OS.get_environment("TESTEUR_SAL") == "1":
				print("MOT13   janviers : %s" % ", ".join(jans))
			if e.fin != "fin" or not trouves.is_empty():
				ko += 1
	print("MOT13 bilan : %d anomalie(s)" % ko)
	Donnees.fermer_pour_test()
	quit(1 if ko > 0 else 0)
