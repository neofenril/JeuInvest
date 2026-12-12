extends Node
## Lot 14 (retour du joueur : « l'or disparaît de la liste des produits ») : à chaque passage de chapitre, tout produit présenté et détenu reste au
## carnet (ce que le joueur voit : PanneauBanque.ordre_courant et ses tuiles), détenu, à la même valeur, vendable, et achetable s'il l'est à la date.
## 1. Le cas du joueur : départ 1977, or acheté en 1980, passage à 1984.
## 2. Les 5 passages : au dernier mois du chapitre N, tous les produits disponibles sont présentés et détenus (dont un titre nommé, jeu d'essai).

const PASSAGES := [["1977", "1983-12"], ["1984", "1988-12"], ["1989", "1993-12"], ["1994", "1998-12"], ["1999", "2003-12"]]
const PRODUITS := ["livret", "pel", "emprunt", "av", "sicav", "sicav_monetaire", "actions", "scpi", "or", "pea", "etf_cac40", "courtage_en_ligne"]
const TITRE := "peugeot"

var _ok := 0
var _ko := 0


func _ready() -> void:
	Donnees.fermer_pour_test()
	_cas_du_joueur()
	for p: Array in PASSAGES:
		_passage(str(p[0]), str(p[1]))
	Donnees.regler_chapitre("")
	print("")
	print("=== test_passages_produits : %d OK, %d KO ===" % [_ok, _ko])
	get_tree().quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _partie(chapitre: String) -> EtatPartie:
	Donnees.regler_chapitre(chapitre)
	var c := Donnees.config_chapitre(chapitre, 7)
	c["banquier"] = true
	var e := EtatPartie.new()
	e.demarrer(c)
	return e


func _liberer(e: EtatPartie) -> void:
	var garde := 0
	while not e.modale.is_empty() and garde < 8:
		garde += 1
		e.resolution_auto()


func _aller_a(e: EtatPartie, ab: int) -> void:
	var garde := 0
	while e.fin == "" and e.ab_courant() < ab and garde < 500:
		garde += 1
		StrategieTest.jouer_mois(e, false)
		_liberer(e)
		e.avancer()
	_liberer(e)


## Présentation vue, sans passer par la fenêtre du banquier.
func _presenter(e: EtatPartie, pid: String) -> void:
	var vus := Banquier.produits_vus(e)
	if not vus.has(pid):
		vus.append(pid)


## Ce que le carnet de la banque liste (la fonction de l'interface).
func _carnet(e: EtatPartie) -> Array:
	var pb := PanneauBanque.new()
	pb.e = e
	var l := pb.ordre_courant()
	pb.free()
	return l


## Le joueur a-t-il de l'argent sur ce produit (compte-titres, PEA, SCPI) ?
func _detient(e: EtatPartie, pid: String) -> bool:
	match pid:
		"pea":
			return Enveloppes.a_pea(e.joueur)
		"scpi":
			return Enveloppes.parts(e.joueur) > 0.0
	return Banquier.detenu(e, pid)


func _cas_du_joueur() -> void:
	var e := _partie("1977")
	_aller_a(e, Dates.ab(1980, 3))
	_presenter(e, "or")
	e.joueur.cc += Produits.f(20000.0)
	var r := e.acheter(e.joueur, "or", Produits.f(10000.0))
	_aller_a(e, Dates.ab(1984, 1))
	verifier("Cas du joueur : or acheté en 1980, toujours détenu en 01/1984 (chapitre 1984)", bool(r.get("ok", false)) and e.chapitre == "1984" and e.joueur.qte("or") > 0.0, str(r.get("msg", "")))
	verifier("Cas du joueur : l'or est listé au carnet en 1984", _carnet(e).has("or"), str(_carnet(e)))
	var pb := PanneauBanque.new()
	add_child(pb)
	pb.construire(e, "", -1.0)
	var tuile: Variant = pb._cartes.get("or")
	verifier("Cas du joueur : la tuile de l'or est visible et « détenu » dans la fenêtre Banque", tuile != null and tuile.visible and tuile.etat == "detenu",
		"tuiles : %s" % str(pb._cartes.keys()))
	pb.queue_free()
	# Garde-fou : même si un chapitre oublie un produit dans son ordre_carnet, il reste au carnet (détenu, puis seulement présenté)
	var ordre: Array = Banquier.donnees()["ordre_carnet"]
	var avant := ordre.duplicate()
	ordre.erase("or")
	var detenu := _carnet(e)
	e.vendre(e.joueur, "or", 0.0, true)
	var vendu := _carnet(e)
	verifier("Cas du joueur : or oublié par le chapitre : toujours au carnet, détenu puis vendu (présenté)", detenu.has("or") and e.joueur.qte("or") == 0.0 and vendu.has("or") and vendu.count("or") == 1 and not vendu.has("cc"), "%s / %s" % [detenu, vendu])
	Banquier.donnees()["ordre_carnet"] = avant


func _passage(chapitre: String, fin: String) -> void:
	var e := _partie(chapitre)
	var ab_fin := Dates.lire(fin)
	_aller_a(e, ab_fin)
	var w := e.joueur
	var poses: Array = []
	var echecs: Array = []
	for pid: String in PRODUITS + [TITRE]:
		var naissance := Dates.lire(str(Donnees.produit(pid).get("naissance", "1950-01")))
		var marche := not pid in ["livret", "pel", "emprunt", "av", "scpi", "pea", "courtage_en_ligne"]
		if naissance > ab_fin or (marche and not e.mk.disponible(pid, ab_fin)):
			continue
		_presenter(e, pid)
		w.cc = Produits.f(400000.0)
		var r: Dictionary = {"ok": true}
		Produits.nommes_achetables_pour_test = pid == TITRE   # jeu d'essai : le titre nommé n'est plus en vente dans le jeu
		match pid:
			"livret":
				r = e.deposer_livret(w, minf(Produits.f(3000.0), e.place_livret(w)))
			"pel":
				if w.pel.is_empty():
					r = e.ouvrir_pel(Produits.f(3000.0), Produits.f(500.0))
			"emprunt":
				r = e.acheter_emprunt(Produits.f(5000.0))
			"av":
				r = e.verser_av(Produits.f(10000.0))
			"pea":
				e.ouvrir_pea()
				Enveloppes.verser_pea(e, w, Produits.f(20000.0))
				r = e.acheter(w, "actions", Produits.f(5000.0), "pea")
			"courtage_en_ligne":
				pass
			_:
				r = e.acheter(w, pid, Produits.f(5000.0))
		Produits.nommes_achetables_pour_test = false
		if not bool(r.get("ok", false)):
			echecs.append("%s : %s" % [pid, str(r.get("msg", r))])
		poses.append(pid)
	w.cc = Produits.f(400000.0)
	verifier("Passage %s : tous les produits de la date sont présentés et détenus (%d)" % [chapitre, poses.size()], echecs.is_empty(), str(echecs))
	var m := e.m
	var avant := {}
	for pid: String in poses:
		avant[pid] = _releve(e, pid, m)
	e.avancer()
	var suivant := e.chapitre
	var absents: Array = []
	var non_detenus: Array = []
	var changes: Array = []
	var invendables: Array = []
	var non_achetables: Array = []
	var carnet := _carnet(e)
	var visibles := 0
	for pid: String in poses:
		if carnet.has(pid):
			visibles += 1
		else:
			absents.append(pid)
		if not Banquier.presente(e, pid) or (pid != "courtage_en_ligne" and not _detient(e, pid)):
			non_detenus.append(pid)
		var apres := _releve(e, pid, m)
		if apres[0] != avant[pid][0] or float(apres[1]) < float(avant[pid][1]) - 1e-9:
			changes.append("%s %s -> %s" % [pid, str(avant[pid]), str(apres)])
	verifier("Passage %s > %s : chaque produit reste au carnet" % [chapitre, suivant], suivant != chapitre and absents.is_empty(), "absents : %s ; carnet : %s" % [absents, carnet])
	verifier("Passage %s > %s : chaque produit reste présenté et détenu" % [chapitre, suivant], non_detenus.is_empty(), str(non_detenus))
	verifier("Passage %s > %s : quantités, cours du mois et soldes conservés" % [chapitre, suivant], changes.is_empty(), str(changes))
	# Tuiles de la vraie fenêtre
	var pb := PanneauBanque.new()
	add_child(pb)
	pb.construire(e, "", -1.0)
	var caches: Array = []
	for pid: String in poses:
		var t: Variant = pb._cartes.get(pid)
		if t == null or not t.visible:
			caches.append(pid)
	verifier("Passage %s > %s : une tuile visible par produit dans la fenêtre Banque" % [chapitre, suivant], caches.is_empty(), str(caches))
	pb.queue_free()
	# Achat possible si le produit est en vente à la date
	_liberer(e)
	var ab := e.ab_courant()
	w.cc = Produits.f(400000.0)
	for pid: String in poses:
		if not Produits.achetable(pid, ab):
			continue
		var ok := true
		match pid:
			"livret", "pel", "emprunt", "av":
				ok = e.produits_achetables().has(pid)
			"scpi":
				ok = bool(e.acheter(w, "scpi", Produits.f(2000.0)).get("ok", false))
			"pea":
				ok = bool(Enveloppes.verser_pea(e, w, Produits.f(1000.0)).get("ok", false))
			"courtage_en_ligne":
				ok = e.canaux_ouverts().has(Frais.EN_LIGNE)
			_:
				ok = e.produits_achetables().has(pid) and bool(e.devis_achat(pid, Produits.f(5000.0)).get("ok", false))
		if not ok:
			non_achetables.append(pid)
	verifier("Passage %s > %s : chaque produit en vente à la date est achetable" % [chapitre, suivant], non_achetables.is_empty(), str(non_achetables))
	# Vente
	var vendables := 0
	for pid: String in poses:
		var ok := true
		match pid:
			"livret":
				ok = bool(e.retirer_livret(w, w.livret).get("ok", false))
			"pel":
				ok = bool(e.cloturer_pel().get("ok", false))
			"emprunt":
				ok = bool(e.vendre_emprunt(0.0, true).get("ok", false))
			"av":
				ok = bool(e.racheter_av(0.0, true).get("ok", false))
			"scpi":
				ok = e.vendre_scpi(int(Enveloppes.parts(w) - Enveloppes.parts_en_vente(w)))
			"pea":
				ok = bool(e.vendre(w, "actions", 0.0, true, false, "pea").get("ok", false))
			"courtage_en_ligne":
				pass
			_:
				ok = bool(e.vendre(w, pid, 0.0, true).get("ok", false))
		if ok:
			vendables += 1
		else:
			invendables.append(pid)
	verifier("Passage %s > %s : chaque produit est vendable" % [chapitre, suivant], invendables.is_empty(), str(invendables))
	print("PASSAGE %s>%s produits=%d detenus_visibles=%d vendables=%d" % [chapitre, suivant, poses.size(), visibles, vendables])


## [quantité, valeur au mois de marché m] d'un produit (la valeur d'un solde peut croître des intérêts de fin de mois).
func _releve(e: EtatPartie, pid: String, m: int) -> Array:
	var w := e.joueur
	match pid:
		"livret":
			return [w.livret > 0.0, w.livret]
		"pel":
			return [not w.pel.is_empty(), w.valeur_pel()]
		"emprunt":
			return [w.emprunts.size(), w.valeur_emprunts()]
		"av":
			return [not w.av.is_empty(), w.valeur_av()]
		"scpi":
			return [Enveloppes.parts(w), 0.0]
		"pea":
			var l: Dictionary = (w.pea.get("lignes", {}) as Dictionary).get("actions", {})
			return [float(l.get("qte", 0.0)), e.cours("actions", m)]
		"courtage_en_ligne":
			return [true, 0.0]
	return [w.qte(pid), e.cours(pid, m)]
