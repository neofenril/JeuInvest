extends SceneTree
## Lot 14 (retour du joueur : « présenter les actions individuelles AVANT la SICAV, qui les regroupe »). Pour les 6 départs et les graines P-REF,
## parties jusqu'à la fin (passages de chapitre compris) :
## - les actions sont présentées avant la SICAV ;
## - chaque produit de la file d'accueil est présenté une fois, et avant la fin de sa fenêtre pour ceux du départ ;
## - aucune fenêtre vue ne dit « Après la SICAV » ;
## - départ 1984 : le PEL (D02) au plus tard en juillet 1984.
## Puis une sauvegarde 0.9 en cours de 1984 (SICAV vue avant les actions) : la suite reprend sans rien rejouer.

const DEPARTS := ["1977", "1984", "1989", "1994", "1999", "2004"]

var _ok := 0
var _ko := 0
var _nb := Donnees.echelle(200, 8)


func _initialize() -> void:
	Donnees.fermer_pour_test()
	for d: String in DEPARTS:
		_depart(d)
	_reprise(["D05"], "D06", "actions")
	_reprise(["D06"], "D05", "sicav")
	print("")
	print("=== test_ordre_actions : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _config(chapitre: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(chapitre, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


## Note les présentations apparues depuis le dernier appel : vus[produit] = [[id, mois relatif au départ], …].
func _noter(e: EtatPartie, connus: Dictionary, vus: Dictionary) -> void:
	for id: String in e.banque.get("presentes", {}):
		if connus.has(id):
			continue
		connus[id] = true
		var pr := Banquier._pres(id)
		# Présentation « message » d'un produit déjà vu (B1, AB2) : simple écriture en mémoire, rien n'est montré au joueur
		if str(pr.get("mode", "")) == "message" and (pr.get("produits", []) as Array).all(func(p: Variant) -> bool: return vus.has(p)):
			continue
		for pid: String in pr.get("produits", []):
			if not vus.has(pid):
				vus[pid] = []
			(vus[pid] as Array).append([id, int(e.banque["presentes"][id]) - e.m_depart])


func _depart(chapitre: String) -> void:
	var accueil := Banquier.accueil_params()
	var file: Array = (accueil.get("ordre", []) as Array) + (accueil.get("sans_pause", []) as Array)
	var debut := Dates.lire(chapitre + "-01")
	var fin_partie := Dates.ab(2008, 12)
	# Fenêtre des produits disponibles au départ (mois après le départ) : 1984 garde sa suite D01-D06 et annonce la SCPI jusqu'au mois 40 ;
	# ailleurs, la file d'accueil (au plus 26 mois, plafond mesuré de test_accueil).
	var fenetre := 40 if chapitre == "1984" else 26
	var en_ordre := 0
	var desordre: Array = []
	var doubles: Array = []
	var absents: Array = []
	var apres_sicav: Array = []
	var pel_tard: Array = []
	var plus_tard := 0
	var traversees := 0
	for g in range(1, _nb + 1):
		var e := EtatPartie.new()
		e.demarrer(_config(chapitre, g))
		var profil := StrategieTest.profil_reference(g)
		var connus := {}
		var vus := {}
		var annonces := {}   # produit -> notifications de présentation montrées
		var garde := 0
		_noter(e, connus, vus)
		while e.fin == "" and garde < 600:
			garde += 1
			if not e.modale.is_empty() and str(e.modale.get("kind", "")) == "banquier":
				if var_to_str(e.contenu_modale()).contains("Après la SICAV"):
					apres_sicav.append("g%d %s" % [g, str(e.modale.get("id", ""))])
			StrategieTest.jouer_mois_profil(e, profil)
			_noter(e, connus, vus)
			var res: Dictionary = e.avancer()
			for n: Dictionary in res.get("notifs", []):
				if str(n.get("type", "")) == "message" and str(n.get("source", "")) == "banque" and n.has("produit"):
					annonces[n["produit"]] = int(annonces.get(n["produit"], 0)) + 1
			_noter(e, connus, vus)
		for pid: String in annonces:
			if int(annonces[pid]) > 1:
				doubles.append("g%d %s annoncé %d fois" % [g, pid, int(annonces[pid])])
		if e.chapitre != chapitre:
			traversees += 1
		var ordre := Banquier.produits_vus(e)
		if ordre.has("actions") and ordre.has("sicav") and ordre.find("actions") < ordre.find("sicav") and int(vus["actions"][0][1]) < int(vus["sicav"][0][1]):
			en_ordre += 1
		else:
			desordre.append("g%d %s" % [g, str(ordre)])
		for pid: String in file:
			var naissance := Dates.lire(str(Donnees.produit(pid).get("naissance", "1950-01")))
			if naissance > fin_partie - 24:
				continue
			if not ordre.has(pid):
				absents.append("g%d %s jamais présenté" % [g, pid])
				continue
			if not vus.has(pid):
				continue   # annoncé par un message du chapitre (mode « message ») : produit vu sans entrée de présentation
			# Une seule fois ; exception voulue (lot 13, M4) : l'assurance-vie est rejouée à la naissance (D04, « rejouer_si_vu »)
			var fois := (vus[pid] as Array).filter(func(x: Array) -> bool: return not (pid == "av" and str(x[0]) == "D04")).size()
			if fois > 1:
				doubles.append("g%d %s %s" % [g, pid, str(vus[pid])])
			if naissance <= debut and pid in accueil.get("ordre", []):
				var m := int(vus[pid][0][1])
				plus_tard = maxi(plus_tard, m)
				if m > fenetre:
					absents.append("g%d %s au mois %d" % [g, pid, m])
		if chapitre == "1984":
			var m_pel := int(vus["pel"][0][1]) if vus.has("pel") else 999
			if m_pel > Dates.lire("1984-07") - debut:
				pel_tard.append("g%d mois %d" % [g, m_pel])
	print("ORDRE depart=%s actions_avant_sicav=%d/%d" % [chapitre, en_ordre, _nb])
	print("    MESURE ordre %s : produit du départ le plus tardif au mois %d ; %d parties avec un passage de chapitre" % [chapitre, plus_tard, traversees])
	verifier("Départ %s : les actions sont présentées avant la SICAV dans toutes les parties (%d graines)" % [chapitre, _nb], en_ordre == _nb, str(desordre.slice(0, 3)))
	verifier("Départ %s : chaque produit de la file est présenté, ceux du départ au plus tard au mois %d" % [chapitre, fenetre], absents.is_empty(), "%d : %s" % [absents.size(), str(absents.slice(0, 6))])
	verifier("Départ %s : aucun produit de la file n'est présenté deux fois" % chapitre, doubles.is_empty(), "%d : %s" % [doubles.size(), str(doubles.slice(0, 4))])
	verifier("Départ %s : aucune fenêtre vue ne dit « Après la SICAV »" % chapitre, apres_sicav.is_empty(), str(apres_sicav.slice(0, 4)))
	if chapitre == "1984":
		verifier("Départ 1984 : le PEL (D02) au plus tard en juillet 1984 dans toutes les parties", pel_tard.is_empty(), "%d : %s" % [pel_tard.size(), str(pel_tard.slice(0, 6))])


## Sauvegarde 0.9 en cours de 1984 : « deja » a été vue et pas « attendue » ; après relecture, « attendue » finit par venir, « deja » n'est pas rejouée.
func _reprise(deja: Array, attendue: String, produit: String) -> void:
	var e := EtatPartie.new()
	e.demarrer(_config("1984", 7))
	var garde := 0
	while e.ab_courant() < Dates.ab(1986, 1) and garde < 100:
		garde += 1
		StrategieTest.jouer_mois(e, false)
		while not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	# État d'une sauvegarde d'avant le lot : la suite D01-D03 et « deja » vues, rien d'autre de « attendue »
	var presentes: Dictionary = e.banque["presentes"]
	for id in ["D05", "D06"]:
		presentes.erase(id)
		(e.banque["en_file"] as Dictionary).erase(id)
	e.file = e.file.filter(func(x: Dictionary) -> bool: return not str(x.get("id", "")) in ["D05", "D06"])
	if str(e.modale.get("id", "")) in ["D05", "D06"]:
		e.modale = {}
	Banquier.produits_vus(e).erase("sicav")
	Banquier.produits_vus(e).erase("actions")
	for id: String in deja:
		presentes[id] = e.m - 3
	var vus_avant := Banquier.produits_vus(e).duplicate()
	var chemin := "user://test_ordre_actions_%d.sav" % OS.get_process_id()
	Sauvegarde.ecrire(e, {}, chemin)
	var c := Sauvegarde.charger(Sauvegarde.lire(chemin))
	DirAccess.remove_absolute(chemin)
	var rejouee: Array = []
	var venue := -1
	garde = 0
	while c != null and c.fin == "" and garde < 60:
		garde += 1
		if not c.modale.is_empty() and str(c.modale.get("kind", "")) == "banquier":
			var id := str(c.modale.get("id", ""))
			if id in deja:
				rejouee.append(id)
			if id == attendue and venue < 0:
				venue = c.m
		StrategieTest.jouer_mois(c, false)
		while not c.modale.is_empty():
			c.resolution_auto()
		c.avancer()
	verifier("Sauvegarde reprise (%s vue, %s pas encore) : %s vient, rien n'est rejoué" % [str(deja[0]), attendue, attendue],
		c != null and venue >= 0 and rejouee.is_empty() and Banquier.produits_vus(c).has(produit) and vus_avant.size() < Banquier.produits_vus(c).size(), "venue au mois %d, rejouées %s" % [venue, str(rejouee)])
