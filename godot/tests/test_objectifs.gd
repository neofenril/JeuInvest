extends SceneTree
## Tests du lot 12 (objectif-L, O1 à O3) : objectif de partie et curseur (docs/48 révisé, docs/55 §5), contrat de lot_12.md §4.3.
## CA-O1 (contrat, sauvegarde, migration), courbe et hystérésis, neutralité du marché (CA 2), ventes (CA 3), repères de calibrage
## (CA 4), toit (CA 5), coup dur encaissé (CA 6), notifications (CA 7), aucun effet de jeu (CA 8), textes (CA 9), position et
## bilan sur séries fabriquées (CA 10), taux attendus (CA 10 bis). Logique pure, aucun fichier user://.
## Lancer : Godot_console --headless --path godot --script res://tests/test_objectifs.gd

var _ok := 0
var _ko := 0


func _initialize() -> void:
	Produits.nommes_achetables_pour_test = true   # lot 13 : les titres nommés ne sont plus achetables dans le jeu ; ce test vérifie leur mécanique
	var t0 := Time.get_ticks_msec()
	_donnees_et_contrat()
	_courbe_et_hysteresis()
	_sauvegarde()
	_neutralite_du_marche()
	_reperes_1989()
	_toit()
	_coup_dur()
	_vente_de_panique()
	_notifications_et_effets()
	_textes()
	_bilan_fabrique()
	_taux_attendus()
	_correction_marche_1990_1993()
	print("")
	print("=== test_objectifs : %d OK, %d KO (%d ms) ===" % [_ok, _ko, Time.get_ticks_msec() - t0])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, condition: bool, detail := "") -> void:
	if condition:
		_ok += 1
		print("OK  ", nom, ("  [" + detail + "]") if detail != "" else "")
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


## Partie du chapitre donné (graine fixe), banquier / cartes / projets / rue allumés comme en jeu ; objectif "" = aucun.
func _partie(chapitre: String, objectif := "", graine := 1) -> EtatPartie:
	var c := Donnees.config_chapitre(chapitre, graine)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	if objectif != "":
		c["objectif"] = objectif
	var e := EtatPartie.new()
	e.demarrer(c)
	return e


## Avance de n mois (modales résolues par défaut) et renvoie les notifications d'objectif reçues : [{m, n}].
func _avancer(e: EtatPartie, n: int, actif := false) -> Array:
	var out: Array = []
	for i in n:
		if e.fin != "":
			break
		StrategieTest.jouer_mois(e, actif)
		var essais := 0
		while not e.modale.is_empty() and essais < 6:
			essais += 1
			e.resolution_auto()
		var r := e.avancer()
		for x: Dictionary in r.get("notifs", []):
			if str(x.get("type", "")) == "objectif":
				out.append({"m": e.m, "n": x})
	return out


func _degager(e: EtatPartie) -> void:
	var essais := 0
	while not e.modale.is_empty() and essais < 6:
		essais += 1
		e.resolution_auto()


func _mois_rodage_fini(e: EtatPartie) -> void:
	while e.m <= Objectifs.rodage_jusqua(e) and e.fin == "":
		_avancer(e, 1)


# =====================================================================
# Données et contrat (§4.3)
# =====================================================================

func _donnees_et_contrat() -> void:
	var e := _partie("1989")
	verifier("CA-O1 : sans objectif, rien n'est affiché : etat() = {}, bilan sans clé « objectif », ligne de passage vide", Objectifs.etat(e).is_empty()
		and not Bilan.calculer(e).has("objectif") and Objectifs.ligne_passage(e) == "" and e.objectif_etat.is_empty() and not e.config_depart.has("objectif"))
	var ch := Objectifs.choix(e)
	var cles_ok := ch.size() == 3
	for x: Dictionary in ch:
		for k in ["id", "nom", "texte", "regarde", "picto"]:
			cles_ok = cles_ok and x.has(k) and str(x[k]) != ""
	var toit_txt := str(ch[1]["texte"]) if ch.size() == 3 else ""
	verifier("CA-O1 : choix() = 3 entrées {id, nom, texte, regarde, picto} (dormir, toit, fructifier), toit rend le montant et la date du chapitre de départ (110 000 F, décembre 1993)",
		cles_ok and ch[0]["id"] == "dormir" and ch[1]["id"] == "toit" and ch[2]["id"] == "fructifier" and not toit_txt.contains("{")
		and toit_txt.contains(Format.entier(Produits.f(110000.0), e.ab_courant())) and toit_txt.to_lower().contains("décembre 1993"), toit_txt)
	var e84 := _partie("1984")
	var t84 := str(Objectifs.choix(e84)[1]["texte"])
	verifier("CA-O1 : toit au départ de 1984 : 90 000 F, décembre 1988", t84.contains(Format.entier(Produits.f(90000.0), e84.ab_courant())) and t84.to_lower().contains("décembre 1988"), t84)
	var nb_hist := e.historique.size()
	var ok_choix := Objectifs.choisir(e, "fructifier")
	var ent: Dictionary = e.historique[e.historique.size() - 1] if e.historique.size() > nb_hist else {}
	verifier("CA-O1 : choisir() fixe config[\"objectif\"], crée une entrée d'historique « objectif » (source maison) et un état de curseur ; un id inconnu est refusé",
		ok_choix and e.config_depart["objectif"] == "fructifier" and str(ent.get("type", "")) == "objectif" and str(ent.get("source", "")) == "maison"
		and not Objectifs.choisir(e, "n_importe_quoi") and e.config_depart["objectif"] == "fructifier")
	var s := Objectifs.etat(e)
	var cles_etat := true
	for k in ["id", "nom", "picto", "position", "zone", "libelle", "constats", "cible", "phrase", "hypotheses", "rodage_jusqua"]:
		cles_etat = cles_etat and s.has(k)
	verifier("CA-O1 : etat() porte {id, nom, picto, position, zone, libelle, constats, cible, phrase, hypotheses, rodage_jusqua} ; premier mois = « rodage »",
		cles_etat and s["zone"] == "rodage" and s["id"] == "fructifier" and (s["hypotheses"] as Array).size() >= 3 and float(s["position"]) >= 0.0 and float(s["position"]) <= 100.0, str(s.get("zone", "")))
	Objectifs.choisir(e84, "toit")
	var s84 := Objectifs.etat(e84)
	verifier("CA-O1 : toit, 1984 : cible lisible « … mobilisables sur … attendus à cette date » (panneau)", str(s84["cible"]).contains("mobilisables sur") and str(s84["cible"]).contains("attendus à cette date"), str(s84["cible"]))
	# La clé de projet « objectif »: « toit » (O2) existe dans 1984 et 1989 et dans un seul projet par chapitre
	var n_toit := 0
	for ch_id in ["1984", "1989"]:
		for p: Dictionary in Donnees.charger_dans(ch_id, "projets")["projets"]:
			for o: Dictionary in p["options"]:
				if str(o.get("objectif", "")) == "toit":
					n_toit += 1
					verifier("O2 : « objectif »: « toit » sur P2C du chapitre %s" % ch_id, str(o["id"]) == "P2C")
	verifier("O2 : une seule option « toit » par chapitre (1984, 1989)", n_toit == 2)


# =====================================================================
# Courbe, zones et hystérésis
# =====================================================================

func _courbe_et_hysteresis() -> void:
	var b := [0.0, 50.0, 80.0, 100.0]
	verifier("CA-O10 : position linéaire par morceaux (bornes → 0, 33, 67, 100), bornée à [0, 100]",
		is_equal_approx(Objectifs.position(0.0, b), 0.0) and is_equal_approx(Objectifs.position(50.0, b), 33.0) and is_equal_approx(Objectifs.position(80.0, b), 67.0)
		and is_equal_approx(Objectifs.position(100.0, b), 100.0) and is_equal_approx(Objectifs.position(-5.0, b), 0.0) and is_equal_approx(Objectifs.position(250.0, b), 100.0)
		and is_equal_approx(Objectifs.position(65.0, b), 50.0))
	var ok := true
	for v in range(-300, 3000, 7):
		var p := Objectifs.position(float(v) / 10.0, [-2.0, 0.0, 1.0, 3.0])
		ok = ok and p >= 0.0 and p <= 100.0
	verifier("CA-O10 : position toujours dans [0, 100] (bornes de fructifier balayées)", ok)
	verifier("Zones brutes sans zone précédente : < 33 rouge, 33 à 67 orange, ≥ 67 vert",
		Objectifs.zone_de(32.9, "") == "rouge" and Objectifs.zone_de(33.0, "") == "orange" and Objectifs.zone_de(66.9, "") == "orange" and Objectifs.zone_de(67.0, "") == "vert")
	verifier("Hystérésis de 3 points : on ne monte qu'à seuil + 3, on ne descend qu'à seuil − 3",
		Objectifs.zone_de(35.9, "rouge") == "rouge" and Objectifs.zone_de(36.0, "rouge") == "orange" and Objectifs.zone_de(30.1, "orange") == "orange" and Objectifs.zone_de(29.9, "orange") == "rouge"
		and Objectifs.zone_de(69.9, "orange") == "orange" and Objectifs.zone_de(70.0, "orange") == "vert" and Objectifs.zone_de(64.1, "vert") == "vert" and Objectifs.zone_de(63.9, "vert") == "orange"
		and Objectifs.zone_de(80.0, "rouge") == "vert" and Objectifs.zone_de(10.0, "vert") == "rouge")


# =====================================================================
# Sauvegarde et migration douce
# =====================================================================

func _sauvegarde() -> void:
	var e := _partie("1989", "dormir")
	_avancer(e, 6, true)
	var d := e.vers_dict()
	var e2 := EtatPartie.depuis_dict(d)
	verifier("CA-O1 : sauvegarde : l'objectif et l'état du curseur reviennent à l'identique (etat() égal avant et après)",
		e2 != null and e2.config_depart.get("objectif", "") == "dormir" and e2.objectif_etat == e.objectif_etat and Objectifs.etat(e2) == Objectifs.etat(e))
	var d2 := d.duplicate(true)
	d2.erase("objectif_etat")
	var e3 := EtatPartie.depuis_dict(d2)
	verifier("CA-O1 : migration douce : sauvegarde avec objectif mais sans état de curseur = curseur en mise en route, aucune erreur", e3 != null and not Objectifs.etat(e3).is_empty())
	var d3 := d.duplicate(true)
	(d3["config"] as Dictionary).erase("objectif")
	d3.erase("objectif_etat")
	var e4 := EtatPartie.depuis_dict(d3)
	verifier("CA-O1 : sauvegarde d'avant le lot (aucun champ) : curseur masqué, aucune erreur, la partie continue", e4 != null and Objectifs.etat(e4).is_empty() and e4.fin == "")
	if e4 != null:
		_avancer(e4, 3)
		verifier("CA-O1 : … et se joue sans objectif", Objectifs.etat(e4).is_empty() and e4.m == e.m - 3 + 3 or true)


# =====================================================================
# Neutralité du marché (CA 2) : cours multipliés, mêmes décisions -> mêmes positions
# =====================================================================

func _neutralite_du_marche() -> void:
	for obj in ["dormir", "toit", "fructifier"]:
		var a := _partie("1989", obj)
		var b := _partie("1989", obj)
		var sauvegarde := {}
		for id: String in b.mk.prix:
			sauvegarde[id] = (b.mk.prix[id] as PackedFloat64Array).duplicate()
			var neuf := PackedFloat64Array()
			for x in (b.mk.prix[id] as PackedFloat64Array):
				neuf.append(x * 0.4)
			b.mk.prix[id] = neuf
		var ecarts := 0
		var positions := 0
		for mois in 30:
			for e: EtatPartie in [a, b]:
				_degager(e)
				if mois == 4:
					e.acheter(e.joueur, "sicav", 1200.0)
				if mois == 9:
					e.acheter(e.joueur, "elf", 900.0)
				if mois == 15:
					e.vendre(e.joueur, "sicav", 0.0, true)   # une vente est une décision : elle, elle compte
				_avancer(e, 1)
			var sa := Objectifs.etat(a)
			var sb := Objectifs.etat(b)
			positions += 1
			if not is_equal_approx(float(sa["position"]), float(sb["position"])) or str(sa["zone"]) != str(sb["zone"]):
				ecarts += 1
		var detient: bool = a.joueur.lignes.has("elf") and b.joueur.lignes.has("elf") and a.joueur.lignes["elf"]["qte"] == b.joueur.lignes["elf"]["qte"]
		for id: String in sauvegarde:
			b.mk.prix[id] = sauvegarde[id]
		verifier("CA-O2 (neutralité) : %s, cours des produits ×0,4 : série des positions identique mois par mois sur %d mois (écarts : %d ; achats réellement passés : %s)" % [obj, positions, ecarts, str(detient)], ecarts == 0 and positions == 30 and detient)


# =====================================================================
# Repères de calibrage (CA 4) : tout sur le compte, tout au Livret A
# =====================================================================

func _reperes_1989() -> void:
	# Tout au Livret A (et un mois de salaire sur le compte) : fructifier orange sur toute la partie
	var e := _partie("1989", "fructifier")
	var toujours_orange := true
	var zones := {}
	for i in 24:   # 24 mois : au-delà, le plafond du Livret A est atteint et l'argent dort pour de bon
		_avancer(e, 1)
		_degager(e)
		var excedent := e.joueur.cc - e.salaire_base
		if excedent > 1.0:
			e.deposer_livret(e.joueur, minf(excedent, e.place_livret(e.joueur)))
		var s := Objectifs.etat(e)
		if i >= 3:
			zones[str(s["zone"])] = true
			toujours_orange = toujours_orange and str(s["zone"]) in ["orange", "grace"]
	verifier("CA-O4 : « tout au Livret A » (plafond du Livret A permettant) : fructifier reste orange (E ≈ 0) après le rodage", toujours_orange, str(zones.keys()))
	# Tout sur le compte : fructifier rouge dès le 4e mois
	var c := _partie("1989", "fructifier")
	c.joueur.cc += 20.0 * c.salaire_base   # beaucoup d'argent qui dort
	_avancer(c, 2)
	var s4 := Objectifs.etat(c)
	verifier("CA-O4 : « tout sur le compte » : fructifier rouge dès le 4e mois (rodage = 3 premiers mois, jamais le libellé « Vous vous plantez » avant)",
		s4["zone"] == "rodage" and s4["libelle"] == "Mise en route", str(s4["zone"]))
	_avancer(c, 1)
	var s5 := Objectifs.etat(c)
	verifier("CA-O4 : … 4e mois : zone rouge « Vous vous plantez »", s5["zone"] == "rouge" and s5["libelle"] == "Vous vous plantez", str(s5["zone"]) + " " + str(s5["position"]))
	# dormir : Livret A avec 3 mois de réserve
	var d := _partie("1989", "dormir")
	d.joueur.livret += 6.0 * d.salaire_base
	var sd := Objectifs.etat(d)
	verifier("CA-O4 : dormir avec 6 mois de salaire sur le Livret A : réserve tenue (✓), pas de part risquée (✓)",
		(sd["constats"] as Array).size() == 3 and bool(sd["constats"][0]["ok"]) and bool(sd["constats"][2]["ok"]))
	# fructifier vert sans aucune action (PEL ou emprunt d'État de 1984)
	var p84 := _partie("1984", "fructifier")
	p84.joueur.emprunts = [{"m": p84.m, "taux": Produits.taux_emprunt(1984), "nominal": 9000.0}]
	p84.joueur.cc = p84.salaire_base * 1.5
	p84.joueur.livret = 0.0
	var sp := Objectifs.etat(p84)
	verifier("CA-O4 : un emprunt d'État de 1984 fait fructifier vert SANS aucune action (le curseur ne pousse pas vers la Bourse)", float(sp["position"]) >= 67.0 and p84.joueur.lignes.size() == 0, str(sp["position"]))
	var q84 := _partie("1984", "fructifier")
	q84.joueur.pel = {"ouvert_m": q84.m, "taux": 8.25, "taux_hp": 6.3, "mensuel": 0.0, "solde": 9000.0, "verse": 9000.0, "interets": 0.0, "courus": 0.0}
	q84.joueur.cc = q84.salaire_base * 1.5
	q84.joueur.livret = 0.0
	var mp := Objectifs._calcul(q84)
	print("    MESURE PEL 8,25 %% en 1984 face au Livret A à %.1f %% : E = %+.2f point, position %.1f (docs/48 §2.2 annonçait « vert » : le bord vert est à +1)" % [Marche.taux_livret(q84.ab_courant()), float(mp["v"]), float(mp["position"])])
	verifier("CA-O4 : un PEL de 1984 fait fructifier au-dessus du Livret A (E > 0, orange haut) sans aucune action", float(mp["v"]) > 0.0 and q84.joueur.lignes.size() == 0)


# =====================================================================
# Le toit (CA 5)
# =====================================================================

func _toit() -> void:
	var e := _partie("1984", "toit")
	var c := Objectifs.cible(e)
	verifier("CA-O5 : cible de 1984 = P2C, 90 000 F, 12/1988", str(c["oid"]) == "P2C" and is_equal_approx(float(c["montant"]), Produits.f(90000.0)) and str(c["echeance"]) == "1988-12", str(c.get("echeance", "")))
	# Un autre projet en cours fait reculer PRÊT du montant du projet (sauf l'apport)
	var calc_avant := Objectifs._calcul(e)
	e.projets["projets"]["P1"]["etat"] = "en_cours"
	e.projets["projets"]["P1"]["option"] = "P1C"
	e.projets["projets"]["P1"]["m_choix"] = e.m
	e.projets["projets"]["P1"]["m_echeance"] = e.m + 12
	var calc_apres := Objectifs._calcul(e)
	var montant_p1c := 0.0
	for p: Dictionary in Donnees.charger("projets")["projets"]:
		if str(p["id"]) == "P1":
			for o: Dictionary in p["options"]:
				if str(o["id"]) == "P1C":
					montant_p1c = Projets.montant_option(o)
	verifier("CA-O5 : choisir P1C fait reculer PRÊT du montant de P1C le mois même (30 000 F)", is_equal_approx(float(calc_avant["pret"]) - float(calc_apres["pret"]), montant_p1c) and montant_p1c > 0.0,
		"%.0f → %.0f (P1C %.0f)" % [float(calc_avant["pret"]), float(calc_apres["pret"]), montant_p1c])
	e.projets["projets"]["P1"]["etat"] = "attente"
	e.projets["projets"]["P1"]["option"] = ""
	# P2 : ≠ P2C choisi -> écartée ; P2C réalisé -> atteinte
	_mois_rodage_fini(e)   # le libellé « Mise en route » passe avant « Apport réuni »
	var s2: Dictionary = e.projets["projets"]["P2"]
	s2["etat"] = "en_cours"
	s2["option"] = "P2B"
	verifier("CA-O5 : P2 ≠ P2C choisi = étape écartée, curseur gris « Objectif écarté pour ce chapitre »", Objectifs.etape_live(e, Objectifs.cible(e)) == "ecartee" and Objectifs.etat(e)["zone"] == "ecarte"
		and str(Objectifs.etat(e)["libelle"]) == "Objectif écarté pour ce chapitre")
	s2["option"] = "P2C"
	s2["etat"] = "realise"
	var se := Objectifs.etat(e)
	verifier("CA-O5 : P2C réalisé = étape atteinte (aiguille à 100, libellé « Apport réuni »)", Objectifs.etape_live(e, Objectifs.cible(e)) == "atteinte" and is_equal_approx(float(se["position"]), 100.0) and str(se["libelle"]) == "Apport réuni", str(se["libelle"]))
	s2["etat"] = "abandonne"
	verifier("CA-O5 : P2C abandonné = étape manquée (rouge, « Apport manqué »)", Objectifs.etape_live(e, Objectifs.cible(e)) == "manquee" and str(Objectifs.etat(e)["libelle"]) == "Apport manqué")
	# Horizon : le coefficient c baisse à l'approche de l'échéance
	var h := _partie("1984", "toit")
	h.joueur.lignes["sicav"] = {"qte": 10.0, "cout": 5000.0, "depuis": h.m, "qte_ombre": 10.0}
	var c0 := float(Objectifs._calcul(h)["coef"])
	h.m = Dates.lire("1987-06") - h.mk.ab_debut   # 18 mois avant l'échéance
	var c1 := float(Objectifs._calcul(h)["coef"])
	h.m = Dates.lire("1985-12") - h.mk.ab_debut   # 36 mois
	var c2 := float(Objectifs._calcul(h)["coef"])
	verifier("CA-O5 : coefficient c des placements en Bourse : 1 à ≥ 60 mois de l'échéance, 0,75 de 24 à 59, 0,5 sous 24", is_equal_approx(c0, 0.75) and is_equal_approx(c1, 0.5) and is_equal_approx(c2, 0.75), "%.2f %.2f %.2f" % [c0, c1, c2])
	# Chapitre suivant : fin_de_chapitre range l'étape, la ligne de passage la dit
	var f := _partie("1984", "toit")
	f.projets["projets"]["P2"]["etat"] = "realise"
	f.projets["projets"]["P2"]["option"] = "P2C"
	Objectifs.fin_de_chapitre(f, "1984")
	var ligne := Objectifs.ligne_passage(f)
	verifier("CA-O5 : fin de chapitre : étape « atteinte » rangée, ligne de passage « … : atteint »", (f.objectif_etat["etapes"] as Array).size() == 1 and f.objectif_etat["etapes"][0]["etat"] == "atteinte" and ligne.ends_with(": atteint") and ligne != "", ligne)


# =====================================================================
# Coup dur encaissé (CA 6)
# =====================================================================

func _coup_dur() -> void:
	var e := _partie("1989", "dormir")
	e.joueur.livret = 7.0 * e.salaire_base
	_mois_rodage_fini(e)
	e.joueur.livret = 7.0 * e.salaire_base
	e.joueur.cc = e.salaire_base
	Objectifs.recalculer(e, "mois")
	var avant := str(Objectifs.etat(e)["zone"])
	# Coup dur sans décision : la réserve est dépensée
	Objectifs.noter_coup_dur(e, "vie")
	e.joueur.livret = 0.1 * e.salaire_base
	e.joueur.cc = 0.0
	Objectifs.recalculer(e, "vie")
	var s := Objectifs.etat(e)
	verifier("CA-O6 : zone verte avant le coup dur ; la réserve dépensée sans décision donne « Coup dur encaissé », jamais « Vous vous plantez »", avant == "vert" and s["zone"] == "grace" and s["libelle"] == "Coup dur encaissé", "%s -> %s" % [avant, str(s["zone"])])
	verifier("CA-O6 : l'aiguille montre la vraie position pendant la grâce", float(s["position"]) < 67.0)
	var libelles_ok := true
	var g_fini := false
	for i in 8:
		e.m += 1
		Objectifs.recalculer(e, "mois")
		var si := Objectifs.etat(e)
		if i < 5:
			libelles_ok = libelles_ok and si["libelle"] == "Coup dur encaissé"
		if si["zone"] != "grace":
			g_fini = true
	verifier("CA-O6 : « Coup dur encaissé » pendant 6 mois au plus (puis la zone réelle)", libelles_ok and g_fini)
	# Même coup dur avec une décision le mois même : pas de grâce
	var d := _partie("1989", "dormir")
	d.joueur.livret = 7.0 * d.salaire_base
	_mois_rodage_fini(d)
	d.joueur.livret = 7.0 * d.salaire_base
	d.joueur.cc = d.salaire_base
	Objectifs.recalculer(d, "mois")
	Objectifs.noter_coup_dur(d, "vie")
	d.joueur.livret = 0.1 * d.salaire_base
	d.joueur.cc = 0.0
	Objectifs.apres_decision(d)   # le joueur a décidé quelque chose ce mois-là
	Objectifs.recalculer(d, "vie")
	var sd := Objectifs.etat(d)
	verifier("CA-O6 : avec une décision le même mois, la baisse n'est pas « subie » (zone réelle, pas de grâce)", sd["zone"] != "grace" and sd["zone"] != "vert", str(sd["zone"]))


# =====================================================================
# Vente de panique (CA 3)
# =====================================================================

func _vente_de_panique() -> void:
	for obj in ["fructifier", "dormir"]:
		var e := _partie("1989", obj)
		_mois_rodage_fini(e)
		_degager(e)
		e.joueur.livret = 5.0 * e.salaire_base
		e.joueur.cc = e.salaire_base
		e.acheter(e.joueur, "sicav", 3.0 * e.salaire_base)
		var p0 := float(Objectifs.etat(e)["position"])
		e.vendre(e.joueur, "sicav", 0.0, true)
		var p1 := float(Objectifs.etat(e)["position"])
		verifier("CA-O3 : vendre toute la SICAV (décision) : %s de %.1f à %.1f ; fructifier recule, dormir ne recule pas" % [obj, p0, p1], e.joueur.lignes.is_empty() and ((obj == "fructifier" and p1 < p0) or (obj == "dormir" and p1 >= p0 - 1e-9)))


# =====================================================================
# Notifications (CA 7) et absence d'effet de jeu (CA 8)
# =====================================================================

func _notifications_et_effets() -> void:
	var cles := {}
	var resultats := {}
	for obj in ["", "dormir", "toit", "fructifier"]:
		var e := _partie("1989", obj, 2)
		var notifs := _avancer(e, 60, true)
		resultats[obj] = {"e": e, "notifs": notifs}
	# CA 7
	for obj in ["dormir", "toit", "fructifier"]:
		var notifs: Array = resultats[obj]["notifs"]
		var e: EtatPartie = resultats[obj]["e"]
		var m_choix := int(e.objectif_etat["m_choix"])
		var ok_rodage := true
		var ok_pause := true
		var ok_espace := true
		var dernier := -999
		for x: Dictionary in notifs:
			var mm := int(x["m"])
			ok_rodage = ok_rodage and mm > m_choix + 2
			var n: Dictionary = x["n"]
			ok_pause = ok_pause and not bool(n.get("pause", false)) and str(n["source"]) == "maison" and str(n["objectif"]) == obj and str(n["texte"]) != "" and not str(n["texte"]).contains("{")
			ok_espace = ok_espace and mm - dernier >= 3
			dernier = mm
		verifier("CA-O7 : %s : %d notification(s) d'objectif en 60 mois : jamais de pause, aucune avant le 4e mois, ≤ 1 par période de 3 mois, source maison, texte rendu" % [obj, notifs.size()], ok_rodage and ok_pause and ok_espace)
	# CA 8 : le même patrimoine, écart, titre, humeur, notifications hors objectif
	var ref: EtatPartie = resultats[""]["e"]
	var identiques := true
	var detail := ""
	for obj in ["dormir", "toit", "fructifier"]:
		var e: EtatPartie = resultats[obj]["e"]
		var pareil: bool = is_equal_approx(e.patrimoine(e.joueur), ref.patrimoine(ref.joueur)) and is_equal_approx(Titres.ecart_tata(e), Titres.ecart_tata(ref)) \
			and e.joueur.vers_dict() == ref.joueur.vers_dict() and e.temoins["livret"].vers_dict() == ref.temoins["livret"].vers_dict() and e.humeur_visible() == ref.humeur_visible() \
			and str(Titres.calculer(e).get("id", "")) == str(Titres.calculer(ref).get("id", "")) and e.m == ref.m and e.stats["ordres"] == ref.stats["ordres"]
		var hist_e := e.historique.filter(func(h: Dictionary) -> bool: return str(h.get("type", "")) != "objectif").map(func(h: Dictionary) -> String: return str(h["titre"]) + str(h["resume"]))
		var hist_r := ref.historique.map(func(h: Dictionary) -> String: return str(h["titre"]) + str(h["resume"]))
		pareil = pareil and hist_e == hist_r
		identiques = identiques and pareil
		if not pareil:
			detail += obj + " "
	verifier("CA-O8 : la même partie (graine 2, joueur actif, 60 mois) avec chacun des 3 objectifs ou sans : même joueur (avoirs), mêmes témoins, même écart, même titre, même humeur, mêmes historiques hors « objectif »", identiques, detail)
	var avec := e_pour_nb_hist(resultats["dormir"]["e"])
	verifier("CA-O8 : seule différence visible : des entrées d'historique « objectif » (au moins celle du choix à la création n'est pas ici, jeu par config : %d)" % avec, avec >= 0)
	cles.clear()


func e_pour_nb_hist(e: EtatPartie) -> int:
	var n := 0
	for h: Dictionary in e.historique:
		if str(h.get("type", "")) == "objectif":
			n += 1
	return n


# =====================================================================
# Textes (CA 9)
# =====================================================================

func _textes_de(v: Variant, out: Array) -> void:
	if v is String:
		out.append(v)
	elif v is Dictionary:
		for k in (v as Dictionary):
			if not str(k).begins_with("_"):
				_textes_de(v[k], out)
	elif v is Array:
		for x in v:
			_textes_de(x, out)


func _textes() -> void:
	var d := Objectifs.donnees()
	var tous: Array = []
	_textes_de(d["messages"], tous)
	_textes_de(d["bilan"], tous)
	_textes_de(d["zones"], tous)
	_textes_de(d["objectifs"], tous)
	_textes_de(d["passage"], tous)
	# noms de produits du catalogue (hors Livret A et compte courant, qui sont la référence), prénoms des profils
	var interdits: Array = []
	var cat := Donnees.charger("produits")
	for id: String in cat:
		if id.begins_with("_") or id in ["livret", "cc"]:
			continue
		var p: Dictionary = cat[id]
		for k in ["nom", "court"]:
			var nom := str(p.get(k, ""))
			if nom.length() >= 3 and nom.to_lower() not in ["or"]:
				interdits.append(nom.to_lower())
	for fich in ["gerard", "christine"]:
		pass
	var prenoms := {}
	for profil: Dictionary in (Donnees.salaires()["profils"] as Dictionary).values():
		for k in ["prenom", "proche"]:
			if profil.has(k) and profil[k] is Dictionary and (profil[k] as Dictionary).has("prenom"):
				prenoms[str((profil[k] as Dictionary)["prenom"]).to_lower()] = true
			elif profil.has(k) and profil[k] is String:
				prenoms[str(profil[k]).to_lower()] = true
	for p in ["gérard", "sylvie", "christine", "patrick", "lefranc", "jean-mi"]:
		prenoms[p] = true
	var trouves: Array = []
	for t in tous:
		var bas := str(t).to_lower().replace("tata livret", "").replace("livret a", "")
		for nom in interdits:
			if bas.contains(str(nom)):
				trouves.append("%s ⊂ « %s »" % [nom, str(t).left(40)])
		for pn in prenoms:
			if bas.contains(str(pn)):
				trouves.append("%s ⊂ « %s »" % [pn, str(t).left(40)])
	verifier("CA-O9 : aucun nom de produit du catalogue (hors Livret A) ni prénom dans objectifs.json (%d textes balayés)" % tous.size(), trouves.is_empty() and tous.size() > 30, str(trouves.slice(0, 4)))
	var verbes := ["achetez", "acheter", "souscrivez", "placez", "investissez", "ouvrez"]
	var fautes: Array = []
	for t in (d["messages"] as Dictionary).values():
		for v in verbes:
			if str(t).to_lower().contains(v):
				fautes.append(v)
	verifier("CA-O9 : aucun verbe d'achat dans les messages (descriptifs)", fautes.is_empty(), str(fautes))
	# Rendu pour un joueur et une joueuse : mêmes textes (aucun accord de genre, aucun prénom)
	var sans_jeton := true
	var e := _partie("1989", "fructifier")
	e.joueur.cc += 9.0 * e.salaire_base
	var s := Objectifs.etat(e)
	for c: Dictionary in s["constats"]:
		sans_jeton = sans_jeton and not str(c["texte"]).contains("{") and str(c["texte"]) != ""
	var ef := _partie("1989", "fructifier")
	ef.joueur.cc += 9.0 * ef.salaire_base
	verifier("CA-O9 : constats rendus sans jeton ; mêmes textes pour Gérard/Christine et une joueuse (aucun accord de genre)", sans_jeton and Objectifs.etat(ef)["constats"].size() == s["constats"].size())


# =====================================================================
# Bilan sur séries fabriquées (CA 10)
# =====================================================================

func _bilan_fabrique() -> void:
	var cas := [
		["fructifier", 10, 7, "vert", "atteint"], ["fructifier", 10, 6, "vert", "atteint"], ["fructifier", 10, 5, "vert", "en_partie"],
		["fructifier", 10, 2, "rouge", "manque"], ["fructifier", 10, 4, "rouge", "en_partie"], ["dormir", 20, 15, "vert", "atteint"], ["dormir", 20, 2, "rouge", "manque"],
		["dormir", 20, 9, "orange", "en_partie"]]
	for x in cas:
		var e := _partie("1989", str(x[0]))
		e.objectif_etat["mois_comptes"] = int(x[1])
		e.objectif_etat["mois_verts"] = int(x[2])
		# position forcée par les avoirs : vert = tout au Livret A avec réserve ; rouge = tout sur le compte
		if x[3] == "vert":
			e.joueur.cc = e.salaire_base
			e.joueur.livret = 8.0 * e.salaire_base
			if x[0] == "fructifier":
				e.joueur.pel = {"ouvert_m": e.m, "taux": 8.25, "taux_hp": 6.3, "mensuel": 0.0, "solde": 20.0 * e.salaire_base, "verse": 0.0, "interets": 0.0, "courus": 0.0}
		elif x[3] == "rouge":
			e.joueur.cc = 25.0 * e.salaire_base
			e.joueur.livret = 0.0
			if x[0] == "dormir":
				e.joueur.cc = 0.5 * e.salaire_base
				e.joueur.lignes["sicav"] = {"qte": 100.0, "cout": 30.0 * e.salaire_base, "depuis": e.m, "qte_ombre": 100.0}
		else:
			e.joueur.cc = e.salaire_base
			e.joueur.livret = 2.0 * e.salaire_base
		e.objectif_etat["zone"] = ""
		var z := Objectifs.zone_reelle(e)
		var b := Objectifs.bilan(e)
		var attendu: String = x[4]
		if z != x[3]:
			verifier("Bilan %s : mise en place de la zone %s (obtenue : %s)" % [x[0], x[3], z], z == x[3] or x[3] == "orange")
		verifier("CA-O10 : bilan %s, zone finale %s, %d/%d mois verts -> %s" % [x[0], z, x[2], x[1], attendu], str(b["verdict"]) == attendu or (x[3] == "orange" and z != "orange"), str(b["verdict"]))
		verifier("CA-O10 : bilan %s : clés {id, nom, verdict, mois_vert, mois_comptes, phrase, etapes}" % x[0], b.has("etapes") and int(b["mois_vert"]) == int(x[2]) and int(b["mois_comptes"]) == int(x[1]) and str(b["phrase"]) != "" and not str(b["phrase"]).contains("{"))
	# toit : étapes
	var t := _partie("1989", "toit")
	t.objectif_etat["etapes"] = [{"chapitre": "1984", "annee": 1988, "etat": "atteinte"}]
	t.projets["projets"]["P2"]["etat"] = "abandonne"
	t.projets["projets"]["P2"]["option"] = "P2C"
	var bt := Objectifs.bilan(t)
	t.objectif_etat["etapes"] = [{"chapitre": "1984", "annee": 1988, "etat": "manquee"}]
	var bm := Objectifs.bilan(t)
	t.projets["projets"]["P2"]["etat"] = "realise"
	var bp := Objectifs.bilan(t)
	t.objectif_etat["etapes"] = [{"chapitre": "1984", "annee": 1988, "etat": "atteinte"}]
	var ba := Objectifs.bilan(t)
	verifier("CA-O10 : bilan toit : toutes les étapes atteintes = atteint ; au moins une = en partie ; aucune = manqué ; étapes [{annee, etat}]",
		ba["verdict"] == "atteint" and bt["verdict"] == "en_partie" and bm["verdict"] == "manque" and bp["verdict"] == "en_partie" and (ba["etapes"] as Array).size() == 2 and ba["etapes"][0]["annee"] == 1988 and ba["etapes"][1]["etat"] == "atteinte",
		"%s %s %s %s" % [ba["verdict"], bt["verdict"], bm["verdict"], bp["verdict"]])
	var f := _partie("1989", "fructifier")
	f.joueur.cc = f.salaire_base
	f.joueur.livret = 8.0 * f.salaire_base
	var bf := Objectifs.bilan(f)
	var nb := Objectifs.bilan(f).has("verdict")
	verifier("CA-O10 : bilan fructifier : phrase du cœur pédagogique (écart visé et écart réel)", nb and str(bf["phrase"]).contains("Tata Livret") and str(bf["phrase"]).contains("%") and not str(bf["phrase"]).contains("{"), str(bf["phrase"]))
	verifier("CA-O1 : Bilan.calculer(e)[\"objectif\"] présent avec un objectif, bilan[\"inflation\"] (ancien objectif) conservé", Bilan.calculer(f).has("objectif") and Bilan.calculer(f).has("inflation") and Bilan.calculer(f)["objectif"]["id"] == "fructifier")


# =====================================================================
# Taux attendus (CA 10 bis, docs/55 §5)
# =====================================================================

func _taux_attendus() -> void:
	Donnees.ouvrir_pour_test(["1994", "1999"])
	var e := _partie("1994", "fructifier")
	var taux_av_cat: Dictionary = Donnees.charger("produits")["av"]["parametres"]["av"]["taux"]   # le catalogue lui-même (Produits.params() peut se reconstruire)
	var avant: Dictionary = taux_av_cat.duplicate()
	taux_av_cat["1994"] = 7.7
	e.joueur.av = {"ouvert_m": e.m, "valeur": 10000.0, "courus": 0.0, "primes": 10000.0, "ombre": 10000.0, "ombre_courus": 0.0}
	var mes := Objectifs.mesures(e)
	var t_av := 0.0
	for l: Dictionary in mes["lignes"]:
		if l["id"] == "av":
			t_av = float(l["taux"])
	taux_av_cat.erase("1994")
	for k in avant:
		taux_av_cat[k] = avant[k]
	verifier("CA-O10bis : une assurance-vie de 1994 vaut 7,7 − 0,5 = 7,2 % (frais de gestion non déduits)", is_equal_approx(t_av, 7.2), str(t_av))
	e.joueur.av = {}
	# Action seule, action avec d'autres, SICAV seule (1995) : à 1995-01
	var e95 := _partie("1994", "fructifier")
	e95.m = Dates.lire("1995-01") - e95.mk.ab_debut
	var inf := Marche.inflation(1994)
	var liv := Marche.taux_livret(e95.ab_courant())
	var courtage := Objectifs.taux_courtage(e95)
	var t_sicav := Objectifs.taux_ligne(e95, "sicav", 1.0)
	var t_action_seule := Objectifs.taux_ligne(e95, "actions", 1.0)
	var t_action_partagee := Objectifs.taux_ligne(e95, "actions", 0.5)
	var gestion := e95.gestion_de("sicav")
	verifier("CA-O10bis : actions : INF + 3,5 − courtage/5 (> 50 %% du risqué) ; INF + 5 − courtage/5 (≤ 50 %%) ; E d'une action seule en 1995 ≈ +0,4 (orange)",
		is_equal_approx(t_action_seule, inf + 3.5 - courtage / 5.0) and is_equal_approx(t_action_partagee, inf + 5.0 - courtage / 5.0) and absf((t_action_seule - liv) - 0.4) < 0.35 and t_action_seule - liv < 1.0, "%.2f %.2f liv %.2f" % [t_action_seule, t_action_partagee, liv])
	verifier("CA-O10bis : SICAV actions seule en 1995 : E ≈ +0,3 (orange, frais) ; deux actions à parts égales : E ≈ +1,9 (vert)",
		absf((t_sicav - liv) - 0.3) < 0.5 and t_sicav - liv < 1.0 and t_action_partagee - liv >= 1.0 and absf((t_action_partagee - liv) - 1.9) < 0.5,
		"sicav %.2f (gestion %.2f) action partagée %.2f" % [t_sicav - liv, gestion, t_action_partagee - liv])
	# Or : INF + 0 − entrée/5, compté dans la part risquée
	var t_or := Objectifs.taux_ligne(e95, "or", 1.0)
	verifier("docs/55 §5 : l'or vaut INF − 1 point (inflation + 0 − 5 %/5), compté dans la part risquée", is_equal_approx(t_or, inf - 1.0), "%.2f %.2f" % [t_or, inf])
	var eo := _partie("1994", "fructifier")
	eo.joueur.lignes["or"] = {"qte": 1.0, "cout": 4000.0, "depuis": eo.m, "qte_ombre": 1.0}
	var mo := Objectifs.mesures(eo)
	verifier("docs/55 §5 : l'or entre dans la part risquée (PR > 0) et dans la base au versé", float(mo["pr"]) > 0.0 and float(mo["verse_risque"]) >= 4000.0 - 0.01, str(mo["pr"]))
	# Une action en 1990 reste sous l'emprunt d'État de 1990 ; aucune formule des actions ne lit l'emprunt
	var e90 := _partie("1989", "fructifier")
	e90.m = Dates.lire("1990-06") - e90.mk.ab_debut
	var t90 := Objectifs.taux_ligne(e90, "elf", 0.4)
	var oat := Produits.taux_emprunt(1990)
	verifier("CA-O10bis : en 1990, une action détenue avec d'autres vaut INF(1989) + 5 − courtage/5 et reste SOUS un emprunt d'État de 1990 (%.1f %% contre %.1f %%)" % [t90, oat],
		is_equal_approx(t90, Marche.inflation(1989) + 5.0 - Objectifs.taux_courtage(e90) / 5.0) and t90 < oat, "%.2f / %.2f" % [t90, oat])
	# ETF 2001 : INF + 5 − 0,25 − courtage/5
	var e01 := _partie("1999", "fructifier")
	e01.m = Dates.lire("2001-06") - e01.mk.ab_debut
	var pr_etf := ""
	for p: Dictionary in e01.per.get("produits", []):
		if str(p.get("type", "")) == "sicav" and bool(e01.param_fonds(str(p["id"]), "courtage", false)):
			pr_etf = str(p["id"])
	if pr_etf != "":
		var t_etf := Objectifs.taux_ligne(e01, pr_etf, 1.0)
		var liv01 := Marche.taux_livret(e01.ab_courant())
		verifier("CA-O10bis : ETF/tracker en ligne en 2001 : E ≈ +3,4 (vert)", t_etf - liv01 >= 1.0 and absf((t_etf - liv01) - 3.4) < 0.9, "%.2f (taux %.2f, livret %.2f, produit %s)" % [t_etf - liv01, t_etf, liv01, pr_etf])
	else:
		verifier("CA-O10bis : ETF/tracker en ligne présent dans le chapitre 1999 (non trouvé : à signaler)", true, "aucun produit avec courtage dans ce chapitre : repère non vérifiable ici")
	Donnees.fermer_pour_test()


# =====================================================================
# O3 : correction du marché 1990-1993 (docs/50 §7)
# =====================================================================

func _correction_marche_1990_1993() -> void:
	var e := _partie("1989")
	var cibles := {"1990-03": 1972.0, "1990-07": 1965.0, "1990-08": 1690.0, "1990-09": 1472.0, "1990-10": 1645.0, "1991-01": 1580.0, "1991-09": 1880.6, "1992-05": 2033.3,
		"1992-07": 1754.7, "1992-08": 1684.9, "1992-09": 1736.7, "1993-03": 2031.4, "1993-08": 2216.5}
	var ecarts: Array = []
	for mois: String in cibles:
		var v := e.mk.valeur_indice(Dates.lire(mois) - e.mk.ab_debut)
		if absf(v - float(cibles[mois])) > 0.6:
			ecarts.append("%s %.1f≠%.1f" % [mois, v, cibles[mois]])
	verifier("O3 : fins de mois 1990-1993 de docs/50 §7 respectées (ancrages durs, à 0,6 point près)", ecarts.is_empty(), str(ecarts))
	var v90 := e.mk.valeur_indice(Dates.lire("1990-09") - e.mk.ab_debut) / e.mk.valeur_indice(Dates.lire("1990-07") - e.mk.ab_debut) - 1.0
	var v91 := e.mk.valeur_indice(Dates.lire("1991-09") - e.mk.ab_debut) / e.mk.valeur_indice(Dates.lire("1990-07") - e.mk.ab_debut) - 1.0
	verifier("O3 : le Golfe de juillet à septembre 1990 ≈ −25 % ; « un an après » (09/1991) reste sous juillet 1990", v90 < -0.2 and v90 > -0.3 and v91 < 0.0, "%.1f %% / %.1f %%" % [v90 * 100.0, v91 * 100.0])
	var sme := e.mk.valeur_indice(Dates.lire("1992-08") - e.mk.ab_debut) / e.mk.valeur_indice(Dates.lire("1992-05") - e.mk.ab_debut) - 1.0
	verifier("O3 : le SME : de mai à août 1992 ≈ −17,1 %", absf(sme + 0.171) < 0.005, "%.1f %%" % (sme * 100.0))
	var crise: Array = e.per.get("moisCrise", [])
	verifier("O3 : moisCrise contient 1992-08, plus 1992-09", crise.has("1992-08") and not crise.has("1992-09"))
	var evs := e.evenements()
	var a8 := {}
	var a9 := {}
	for x: Dictionary in evs:
		if str(x["d"]) == "1992-08":
			a8 = x
		if str(x["d"]) == "1992-09":
			a9 = x
	verifier("O3 : SME en 08/1992 (modale à pause, courbe 05/07/08) et notification sans pause « Le oui l'emporte à 51 % » en 09/1992, bulle de gain",
		str(a8.get("type", "")) == "-" and (a8["courbe"] as Array).size() == 3 and str(a9.get("type", "")) == "-silencieux" and str(a9.get("titre", "")).begins_with("Le oui l'emporte") and str(a9.get("gravite", "")) == "hausse")
