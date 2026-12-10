class_name Objectifs
extends RefCounted
## Objectif de partie et curseur (lot 12, objectif-L ; docs/48 révisé, docs/55 §5). Fonctions statiques sur une partie, sans nœud.
## Données : data/objectifs.json (taux, seuils, textes, hypothèses). État : EtatPartie.objectif_etat (sauvegardé seulement
## quand un objectif est choisi) ; l'objectif choisi est config_depart["objectif"] (« » = aucun : rien ne change, rien n'est écrit).
##
## PRINCIPE : le curseur juge les CHOIX, pas la chance. Il ne lit que des grandeurs que le marché ne bouge pas : soldes des produits
## sans cours (compte, Livret A, PEL, emprunt au nominal, assurance-vie) et SOMMES VERSÉES (prix de revient) des lignes de marché,
## jamais leur cours du jour. Un krach ne déplace donc pas l'aiguille ; vendre pendant le krach, si (c'est une décision).
## Seule fuite assumée : les dividendes versés au compte courant (proportionnels au cours) entrent dans la réserve.
## Le curseur n'agit sur rien : ni argent, ni humeur, ni record, ni titre, ni témoins (aucun tirage aléatoire).
##
## Cycle : recalculer(e, cause) fige la zone (hystérésis, coup dur encaissé, notifications) à chaque entrée de mois (« mois »), après
## chaque décision du joueur (« decision ») et après un courrier de vie résolu (« vie ») ; etat(e) lit l'état figé et la position
## du moment, sans rien modifier : l'aiguille bouge donc tout de suite après un ordre.

const EPS := 0.005
const IDS := ["dormir", "toit", "fructifier"]
const RANG := {"rouge": 0, "orange": 1, "vert": 2}
const SEUIL_ROUGE := 33.0
const SEUIL_VERT := 67.0


static func donnees() -> Dictionary:
	return Donnees.charger("objectifs")


static func params() -> Dictionary:
	return donnees()["parametres"]


## Objectif choisi ("" si aucun : tests, anciennes sauvegardes).
static func id_de(e: EtatPartie) -> String:
	return str(e.config_depart.get("objectif", ""))


static func actif(e: EtatPartie) -> bool:
	return IDS.has(id_de(e))


static func _entree(id: String) -> Dictionary:
	for o: Dictionary in donnees()["objectifs"]:
		if str(o["id"]) == id:
			return o
	return {}


## État de départ (mois de choix = mois courant).
static func etat_initial(e: EtatPartie) -> Dictionary:
	return {"m_choix": e.m, "m0": e.m, "zone": "", "zone_notifiee": "", "m_notif": -999, "mois_comptes": 0, "mois_verts": 0,
		"grace": {}, "decision_m": -1, "trigger_m": -1, "trigger": "", "etapes": [], "position": 0.0, "dernier_bilan": {}}


## Dernier mois de mise en route (aiguille visible, aucun message, mois non comptés).
static func rodage_jusqua(e: EtatPartie) -> int:
	return int(e.objectif_etat.get("m_choix", e.m_depart)) + int(params()["mois_rodage"]) - 1


# =====================================================================
# Choix de l'objectif
# =====================================================================

## Les trois objectifs de l'écran de choix : [{id, nom, texte, regarde, picto}] ; pour « toit », {montant} et {date} sont rendus
## d'après l'apport (option « objectif »: « toit ») du chapitre de départ.
static func choix(e: EtatPartie) -> Array:
	var out: Array = []
	var c := _cible_du_chapitre(e, e.chapitre_depart)
	var a := e.ab_courant()
	for o: Dictionary in donnees()["objectifs"]:
		var texte := str(o["texte"])
		if str(o["id"]) == "toit":
			if c.is_empty():
				texte = str(o.get("texte_sans_cible", texte))
			else:
				texte = Format.gabarit(texte, {"montant": Format.entier(float(c["montant"]), a), "date": Dates.texte(Dates.lire(str(c["echeance"])))})
		out.append({"id": str(o["id"]), "nom": str(o["nom"]), "texte": texte, "regarde": str(o["regarde"]), "picto": str(o["picto"])})
	return out


## Choisit l'objectif de la partie (une fois, après COMMENCER de l'intro) : entrée d'historique, premier calcul. Faux si id inconnu.
static func choisir(e: EtatPartie, id: String) -> bool:
	if not IDS.has(id):
		return false
	e.config_depart["objectif"] = id
	e.objectif_etat = etat_initial(e)
	var o := _entree(id)
	var h: Dictionary = donnees()["historique"]
	var texte := ""
	for c: Dictionary in choix(e):
		if str(c["id"]) == id:
			texte = str(c["texte"])
	e.historiser_evenement({"type": str(h["type"]), "source": "maison", "cls": "neutre", "titre": Format.gabarit(str(h["titre"]), {"nom": str(o["nom"])}),
		"texte": texte})
	recalculer(e, "choix")
	return true


# =====================================================================
# Le projet « toit » (étapes par chapitre)
# =====================================================================

## Cible « toit » d'un chapitre : l'option du projet marquée "objectif": "toit" ; {} si le chapitre n'en a pas.
static func _cible_dans(e: EtatPartie, projets: Dictionary) -> Dictionary:
	for p: Dictionary in projets.get("projets", []):
		for o: Dictionary in p["options"]:
			if str(o.get("objectif", "")) == "toit":
				var ech := Dates.lire(str(o["echeance"]))
				return {"pid": str(p["id"]), "oid": str(o["id"]), "option": o, "montant": Projets.montant_option(o), "echeance": str(o["echeance"]),
					"m_echeance": ech - e.mk.ab_debut, "annee": Dates.annee(ech)}
	return {}


static func cible(e: EtatPartie) -> Dictionary:
	return _cible_dans(e, Projets.donnees())


static func _cible_du_chapitre(e: EtatPartie, id: String) -> Dictionary:
	return _cible_dans(e, Donnees.charger_dans(id, "projets"))


## État de l'étape du chapitre actif d'après le projet qui porte la cible : en_cours | atteinte | manquee | ecartee.
static func etape_live(e: EtatPartie, c: Dictionary) -> String:
	var etats: Dictionary = e.projets.get("projets", {})
	var s: Dictionary = etats.get(str(c["pid"]), {})
	if s.is_empty():
		return "en_cours"
	var choisie := str(s.get("option", "")) == str(c["oid"])
	match str(s.get("etat", "attente")):
		"en_cours", "echeance":
			return "en_cours" if choisie else "ecartee"
		"realise", "realise_apres_report":
			return "atteinte" if choisie else "ecartee"
		"abandonne":
			return "manquee" if choisie else "ecartee"
	return "en_cours"   # attente, choix


# =====================================================================
# Mesures (grandeurs que le marché ne bouge pas) et taux attendus
# =====================================================================

## Taux de courtage retenu pour les frais d'achat étalés : le moins cher des canaux ouverts (hypothèse du jeu : le canal de chaque ordre
## n'est pas gardé par ligne).
static func taux_courtage(e: EtatPartie) -> float:
	var a := e.ab_courant()
	var t := float(Frais.bareme(a, Frais.RESEAU)["taux"])
	if e.canaux_ouverts().has(Frais.EN_LIGNE):
		t = minf(t, float(Frais.bareme(a, Frais.EN_LIGNE)["taux"]))
	return t


static func _taux_monetaire(pr: Dictionary, a: int) -> float:
	var tn: Dictionary = pr.get("taux_nets", {})
	if tn.is_empty():
		return 0.0
	return float(tn.get(str(Dates.annee(a)), tn[str(tn.keys()[tn.size() - 1])]))


## Taux attendu (%/an) d'une ligne de marché détenue à l'id donné ; part_risque = poids de la ligne dans le versé risqué (0 à 1).
## Pure sur les données du jeu : inflation de l'année précédente, frais du produit, jamais un cours.
static func taux_ligne(e: EtatPartie, id: String, part_risque: float) -> float:
	var p := params()
	var a := e.ab_courant()
	var inf := Marche.inflation(Dates.annee(a) - 1)
	var pr := e.produit(id)
	if bool(pr.get("monetaire", false)):
		return _taux_monetaire(pr, a)
	if Produits.est_or(id):
		return inf + float(p["reel_or"]) - float(e.param_fonds(id, "entree", 0.0)) / float(p["etalement_entree_ans"])
	var typ := str(pr.get("type", ""))
	if typ == "sicav":
		var entree := taux_courtage(e) if bool(e.param_fonds(id, "courtage", false)) else float(e.param_fonds(id, "entree", e.regles["sicav"]["entree"]))
		return inf + float(p["reel_fonds"]) - e.gestion_de(id) - entree / float(p["etalement_entree_ans"])
	if typ == "action":
		var reel := float(p["reel_concentre"]) if part_risque > float(p["seuil_concentration"]) + 1e-9 else float(p["reel_actions"])
		return inf + reel - taux_courtage(e) / float(p["etalement_entree_ans"])
	return 0.0


## Mesures du joueur : { lignes [{id, verse, taux, risque}], base, ta (%/an), pr (0-1), res (mois de salaire), part_cc, verse_risque, inf, liv,
## pret_base (de quoi réunir l'apport sans les placements risqués) }.
static func mesures(e: EtatPartie) -> Dictionary:
	var p := params()
	var w := e.joueur
	var a := e.ab_courant()
	var M := maxf(e.salaire_base, EPS)
	var inf := Marche.inflation(Dates.annee(a) - 1)
	var liv := Marche.taux_livret(a)
	var lignes: Array = []
	# versé par produit de marché (compte-titres et PEA ensemble)
	var par_id := {}
	for id in w.lignes:
		par_id[str(id)] = float(par_id.get(str(id), 0.0)) + w.cout(str(id))
	if not w.pea.is_empty():
		for id in (w.pea.get("lignes", {}) as Dictionary):
			par_id[str(id)] = float(par_id.get(str(id), 0.0)) + float(w.pea["lignes"][id].get("cout", 0.0))
	var esc: Dictionary = e.foyer.get("escargots", {})
	var v_esc := float(esc.get("prete", 0.0)) if (not esc.is_empty() and not bool(esc.get("fait", false))) else 0.0
	var verse_risque := v_esc
	for id: String in par_id:
		if not bool(e.produit(id).get("monetaire", false)):
			verse_risque += float(par_id[id])
	# lignes sans cours
	var franchise := float(p["franchise_cc_mois"]) * M
	lignes.append({"id": "cc", "verse": maxf(0.0, w.cc - franchise), "taux": 0.0, "risque": false})
	if not w.pea.is_empty():
		lignes.append({"id": "pea_especes", "verse": maxf(0.0, float(w.pea.get("cc", 0.0))), "taux": 0.0, "risque": false})
	lignes.append({"id": "livret", "verse": maxf(0.0, w.livret), "taux": liv, "risque": false})
	if not w.pel.is_empty():
		lignes.append({"id": "pel", "verse": w.valeur_pel(), "taux": float(w.pel.get("taux", 0.0)), "risque": false})
	for t: Dictionary in w.emprunts:
		lignes.append({"id": "emprunt", "verse": float(t["nominal"]), "taux": float(t["taux"]), "risque": false})
	if not w.av.is_empty():
		lignes.append({"id": "av", "verse": w.valeur_av(), "taux": Produits.taux_av(Dates.annee(a)) - float(Produits.params()["av"]["entree"]) / float(p["etalement_av_ans"]), "risque": false})
	var verse_scpi := float(w.scpi.get("cout", 0.0)) if not w.scpi.is_empty() else 0.0
	if verse_scpi > 0.0:
		lignes.append({"id": "scpi", "verse": verse_scpi, "taux": Enveloppes.taux_loyer(a) - float(Enveloppes.params_scpi()["frais_entree_pct"]) / float(p["etalement_scpi_ans"]), "risque": false})
	for id: String in par_id:
		var v := float(par_id[id])
		if v <= 0.0:
			continue
		var monetaire := bool(e.produit(id).get("monetaire", false))
		lignes.append({"id": id, "verse": v, "taux": taux_ligne(e, id, v / verse_risque if verse_risque > 0.0 else 0.0), "risque": not monetaire})
	if v_esc > 0.0:
		lignes.append({"id": "escargots", "verse": v_esc, "taux": float(p["taux_arnaque"]), "risque": true})
	var base := 0.0
	var somme_taux := 0.0
	var risque := 0.0
	for l: Dictionary in lignes:
		base += float(l["verse"])
		somme_taux += float(l["verse"]) * float(l["taux"])
		if bool(l["risque"]):
			risque += float(l["verse"])
	var pret_base := w.cc + w.livret + w.valeur_pel() + w.valeur_emprunts() + w.valeur_av() + float(p["part_scpi"]) * verse_scpi
	if not w.pea.is_empty():
		pret_base += float(w.pea.get("cc", 0.0))
	return {"lignes": lignes, "base": base, "ta": somme_taux / base if base > EPS else 0.0, "pr": risque / base if base > EPS else 0.0,
		"res": (maxf(0.0, w.cc) + maxf(0.0, w.livret)) / M, "part_cc": maxf(0.0, w.cc - franchise) / base if base > EPS else 0.0,
		"verse_risque": risque, "inf": inf, "liv": liv, "pret_base": pret_base}


# =====================================================================
# Valeur, aiguille, zones
# =====================================================================

## Position de l'aiguille (0-100) : linéaire par morceaux sur [min, rouge, vert, max] -> 0, 33, 67, 100.
static func position(v: float, b: Array) -> float:
	var x := [float(b[0]), float(b[1]), float(b[2]), float(b[3])]
	var y := [0.0, SEUIL_ROUGE, SEUIL_VERT, 100.0]
	if v <= x[0]:
		return 0.0
	for i in 3:
		if v <= x[i + 1]:
			return y[i] + (y[i + 1] - y[i]) * (v - x[i]) / (x[i + 1] - x[i])
	return 100.0


## Zone d'une position avec hystérésis : sans zone précédente, la zone brute ; sinon il faut dépasser le seuil de « hysteresis » points.
static func zone_de(pos: float, precedente: String) -> String:
	if not RANG.has(precedente):
		if pos < SEUIL_ROUGE - 1e-6:
			return "rouge"
		return "orange" if pos < SEUIL_VERT - 1e-6 else "vert"
	var h := float(params()["hysteresis"])
	var z := precedente
	while z != "vert":
		var seuil := SEUIL_ROUGE if z == "rouge" else SEUIL_VERT
		if pos >= seuil + h - 1e-6:
			z = "orange" if z == "rouge" else "vert"
		else:
			break
	while z != "rouge":
		var seuil2 := SEUIL_ROUGE if z == "orange" else SEUIL_VERT
		if pos < seuil2 - h - 1e-6:
			z = "rouge" if z == "orange" else "orange"
		else:
			break
	return z


static func _coef_horizon(mois_restants: int) -> float:
	for x in params()["coef_horizon"]:
		if mois_restants >= int(x[0]):
			return float(x[1])
	return 0.5


static func _points(x: float) -> String:
	var d := donnees()
	return Format.nombre(absf(x), 1) + Format.ESPACE + str(d["libelle_points"] if absf(x) >= 2.0 else d["libelle_point"])


static func _pct(x: float) -> String:
	return Format.nombre(x, 1) + Format.ESPACE + "%"


## Valeur v, position et constats du moment, sans toucher à l'état : { position, v, constats [{cle, ok, perte}], mes, zone_forcee, etape, ... }.
static func _calcul(e: EtatPartie) -> Dictionary:
	var p := params()
	var id := id_de(e)
	var mes := mesures(e)
	var b: Array = donnees()["bornes"][id]
	var r := {"mes": mes, "zone_forcee": "", "etape": ""}
	match id:
		"dormir":
			var pd: Dictionary = p["dormir_poids"]
			var s_res := minf(float(mes["res"]) / float(p["res_cible"]), 1.0)
			var s_inf := clampf(1.0 + (float(mes["ta"]) - float(mes["inf"])) / float(p["dormir_pente_inflation"]), 0.0, 1.0)
			var s_ris := 1.0 - clampf((float(mes["pr"]) - float(p["pr_bas"])) / float(p["pr_largeur"]), 0.0, 1.0)
			var v := float(pd["reserve"]) * s_res + float(pd["inflation"]) * s_inf + float(pd["risque"]) * s_ris
			r["v"] = v
			r["position"] = position(v, b)
			r["constats"] = [
				{"cle": "reserve", "ok": float(mes["res"]) >= float(p["res_cible"]) - 1e-9, "perte": float(pd["reserve"]) * (1.0 - s_res)},
				{"cle": "inflation", "ok": float(mes["ta"]) >= float(mes["inf"]) - 1e-9, "perte": float(pd["inflation"]) * (1.0 - s_inf)},
				{"cle": "risque", "ok": float(mes["pr"]) <= float(p["pr_bas"]) + 1e-9, "perte": float(pd["risque"]) * (1.0 - s_ris)}]
		"fructifier":
			var ecart := float(mes["ta"]) - float(mes["liv"])
			var pos := position(ecart, b)
			r["v"] = ecart
			r["position_brute"] = pos
			if float(mes["res"]) < float(p["fructifier_res_min"]):
				pos = minf(pos, SEUIL_VERT - 1.0)   # plafonné à l'orange tant qu'il n'y a pas un mois de salaire de côté
			r["position"] = pos
			r["constats"] = [
				{"cle": "dort", "ok": float(mes["part_cc"]) < float(p["fructifier_dort_part"]), "perte": float(mes["part_cc"])},
				{"cle": "rendement", "ok": ecart >= float(b[2]) - 1e-9, "perte": 0.0},
				{"cle": "reserve", "ok": float(mes["res"]) >= float(p["fructifier_res_min"]) - 1e-9, "perte": 0.0}]
		"toit":
			var c := cible(e)
			if c.is_empty():
				r["v"] = 0.0
				r["position"] = 0.0
				r["zone_forcee"] = "ecarte"
				r["etape"] = "ecartee"
				r["constats"] = []
				return r
			var s := e.objectif_etat
			var etape := etape_live(e, c)
			r["cible"] = c
			r["etape"] = etape
			var m0 := int(s.get("m0", e.m_depart))
			var coef := _coef_horizon(int(c["m_echeance"]) - e.m)
			var projet := Projets.projet_en_cours(e)
			var autre := 0.0
			if not projet.is_empty() and str(projet["id"]) != str(c["oid"]):
				autre = float(projet["montant"])
			var risque := float(mes["verse_risque"])
			var pret := float(mes["pret_base"]) + coef * risque - autre
			var duree := float(maxi(1, int(c["m_echeance"]) - m0 + 1))
			var att := float(c["montant"]) * minf(float(e.m - m0 + 1), duree) / duree
			var rap := pret / att if att > EPS else 0.0
			r["v"] = rap
			r["pret"] = pret
			r["att"] = att
			r["autre"] = autre
			r["coef"] = coef
			r["position"] = position(rap, b)
			var seuil := float(p["seuil_ok"])
			var penalise := coef < 1.0 - 1e-9 and risque > EPS
			r["causes"] = {"projet": autre > 0.0 and (pret + autre) / att >= seuil and rap < seuil,
				"horizon": penalise and (float(mes["pret_base"]) + risque - autre) / att >= seuil and rap < seuil}
			r["constats"] = [
				{"cle": "retard", "ok": rap >= seuil - 1e-9, "perte": 0.0},
				{"cle": "horizon", "ok": not penalise, "perte": 0.0},
				{"cle": "projet", "ok": autre <= 0.0, "perte": autre}]
			match etape:
				"atteinte":
					r["position"] = 100.0
					r["zone_forcee"] = "vert"
				"manquee":
					r["zone_forcee"] = "rouge"
				"ecartee":
					r["zone_forcee"] = "ecarte"
	return r


## Clé du message d'une zone : le critère le plus faible (docs/48 §4.2).
static func _cle(e: EtatPartie, calc: Dictionary, zone: String) -> String:
	var id := id_de(e)
	if id == "toit" and str(calc.get("etape", "")) == "atteinte":
		return "atteint"
	if zone == "vert":
		return "vert"
	match id:
		"dormir":
			var pire := ""
			var perte := -1.0
			for c: Dictionary in calc["constats"]:
				if not bool(c["ok"]) and float(c["perte"]) > perte:
					perte = float(c["perte"])
					pire = str(c["cle"])
			return pire if pire != "" else "vert"
		"toit":
			var causes: Dictionary = calc.get("causes", {})
			if bool(causes.get("projet", false)):
				return "projet"
			if bool(causes.get("horizon", false)):
				return "horizon"
			return "retard"
		"fructifier":
			var mes: Dictionary = calc["mes"]
			if float(mes["res"]) < float(params()["fructifier_res_min"]) and float(calc.get("position_brute", 0.0)) >= SEUIL_VERT:
				return "reserve"
			if float(mes["part_cc"]) >= float(params()["fructifier_dort_part"]):
				return "dort"
			return "rouge" if zone == "rouge" else "orange"
	return "vert"


## Valeurs des jetons des messages.
static func _valeurs(e: EtatPartie, calc: Dictionary) -> Dictionary:
	var a := e.ab_courant()
	var mes: Dictionary = calc["mes"]
	var v := {"n": str(int(params()["res_cible"])), "inf": _pct(float(mes["inf"])), "liv": _pct(float(mes["liv"])),
		"part": "%d%s%%" % [int(roundf(100.0 * float(mes["part_cc"]))), Format.ESPACE], "reserve": Format.nombre(float(mes["res"]), 1)}
	if id_de(e) == "fructifier":
		v["ecart"] = _points(float(calc["v"]))
	if id_de(e) == "toit" and calc.has("pret"):
		v["pret"] = Format.entier(float(calc["pret"]), a)
		v["att"] = Format.entier(float(calc["att"]), a)
		v["montant"] = Format.entier(float(calc["autre"]), a)
		var pid := _pid_projet_en_cours(e)
		v["court"] = str(Projets._option_etat(e.projets["projets"][pid]).get("court", "")) if pid != "" else ""
	return v


static func _pid_projet_en_cours(e: EtatPartie) -> String:
	var etats: Dictionary = e.projets.get("projets", {})
	for pid: String in etats:
		if str(etats[pid]["etat"]) in ["en_cours", "echeance"]:
			return pid
	return ""


## Libellé et texte d'un constat.
static func _constat(e: EtatPartie, calc: Dictionary, c: Dictionary, zone: String) -> Dictionary:
	var id := id_de(e)
	var cle := str(c["cle"])
	var m: Dictionary = donnees()["messages"]
	var vals := _valeurs(e, calc)
	var ok := bool(c["ok"])
	var texte := ""
	if cle == "rendement":
		texte = str(m["fructifier." + ("vert" if ok else ("rouge" if zone == "rouge" else "orange"))])
	elif id == "toit" and cle == "retard":
		texte = str(m["toit.retard"])
	else:
		texte = str(m.get("%s.%s%s" % [id, cle, "_ok" if ok else ""], ""))
	return {"ok": ok, "texte": Format.gabarit(texte, vals)}


# =====================================================================
# Lecture pour l'interface
# =====================================================================

## Zone réelle du moment (hors rodage et coup dur encaissé) : rouge | orange | vert | ecarte.
static func zone_reelle(e: EtatPartie) -> String:
	if not actif(e):
		return ""
	var calc := _calcul(e)
	var z := str(calc.get("zone_forcee", ""))
	return z if z != "" else zone_de(float(calc["position"]), str(e.objectif_etat.get("zone", "")))


static func _grace_active(e: EtatPartie) -> bool:
	var g: Dictionary = e.objectif_etat.get("grace", {})
	return not g.is_empty() and e.m <= int(g["jusqua"])


## État du curseur du moment ({} sans objectif) : voir lot_12.md §4.3.
static func etat(e: EtatPartie) -> Dictionary:
	if not actif(e):
		return {}
	var d := donnees()
	var id := id_de(e)
	var o := _entree(id)
	var calc := _calcul(e)
	var reelle := str(calc.get("zone_forcee", ""))
	if reelle == "":
		reelle = zone_de(float(calc["position"]), str(e.objectif_etat.get("zone", "")))
	var zone := reelle
	if reelle != "ecarte":
		if e.m <= rodage_jusqua(e):
			zone = "rodage"
		elif _grace_active(e):
			zone = "grace"
	var libelle := str(d["zones"][zone])
	if id == "toit" and str(calc.get("etape", "")) == "atteinte" and zone == "vert":
		libelle = str(d["zones"]["atteint"])
	elif id == "toit" and str(calc.get("etape", "")) == "manquee" and zone == "rouge":
		libelle = str(d["zones"]["manque"])
	var constats: Array = []
	for c: Dictionary in calc.get("constats", []):
		if id == "toit" and zone == "ecarte":
			break
		constats.append(_constat(e, calc, c, reelle))
	var cible_txt := ""
	if id == "toit" and calc.has("pret") and zone != "ecarte":
		var vals := _valeurs(e, calc)
		cible_txt = "%s mobilisables sur %s attendus à cette date" % [vals["pret"], vals["att"]]
		if str(calc.get("etape", "")) == "atteinte":
			cible_txt = "Apport réuni : %s" % Format.entier(float((calc["cible"] as Dictionary)["montant"]), e.ab_courant())
	return {"id": id, "nom": str(o["nom"]), "picto": str(o["picto"]), "position": float(calc["position"]), "zone": zone, "libelle": libelle,
		"constats": constats, "cible": cible_txt, "phrase": str(d["phrase_permanente"]),
		"hypotheses": (d["hypotheses"][id] as Array) + [str(d["mention_hypotheses"])], "rodage_jusqua": rodage_jusqua(e)}


# =====================================================================
# Décisions, coups durs, recalcul figé
# =====================================================================

## Le joueur vient de prendre une décision (ordre, versement automatique, choix de carte ou de projet) : l'aiguille bouge tout de suite.
static func apres_decision(e: EtatPartie) -> void:
	if not actif(e):
		return
	e.objectif_etat["decision_m"] = e.m
	recalculer(e, "decision")


## Un coup dur du mois (événement de vie négatif, baisse de revenu) : une baisse de zone sans décision ce mois-là est « subie ».
static func noter_coup_dur(e: EtatPartie, cause: String) -> void:
	if not actif(e):
		return
	e.objectif_etat["trigger_m"] = e.m
	e.objectif_etat["trigger"] = cause


## Après la résolution d'une modale : carte et projet sont des décisions ; un courrier de vie réglé peut être un coup dur encaissé.
static func apres_resolution(e: EtatPartie, kind: String) -> void:
	if not actif(e):
		return
	if kind == "carte" or kind == "projet":
		apres_decision(e)
	elif kind == "vie":
		recalculer(e, "vie")


## Une baisse de revenu a-t-elle commencé il y a moins de « grace_mois » mois ?
static func _baisse_recente(e: EtatPartie) -> bool:
	var g := int(params()["grace_mois"])
	for x: Dictionary in e.foyer.get("revenus", []):
		if float(x["pct"]) < 0.0 and e.m >= int(x["m_des"]) - 1 and e.m < int(x["m_des"]) + g:
			return true
	return false


## À appeler une fois par entrée de mois, après tout le reste du mois : janvier et une baisse de revenu récente sont des coups durs.
static func fin_de_mois(e: EtatPartie, notifs: Array) -> void:
	if not actif(e):
		return
	var s := e.objectif_etat
	if int(s.get("trigger_m", -1)) != e.m:
		if _baisse_recente(e):
			s["trigger_m"] = e.m
			s["trigger"] = "vie"
		elif Dates.mois(e.ab_courant()) == 1 and e.m > e.m_depart:
			s["trigger_m"] = e.m
			s["trigger"] = "taux"
	recalculer(e, "mois", notifs)


## Fige la zone (hystérésis), la grâce du coup dur encaissé, les mois comptés et, à l'entrée d'un mois, la notification éventuelle.
static func recalculer(e: EtatPartie, cause: String, notifs: Array = []) -> void:
	if not actif(e):
		return
	var s := e.objectif_etat
	var p := params()
	var calc := _calcul(e)
	var pos := float(calc["position"])
	var avant := str(s.get("zone", ""))
	var rodage := e.m <= rodage_jusqua(e)
	var zone := str(calc.get("zone_forcee", ""))
	if zone == "":
		zone = zone_de(pos, "" if rodage else avant)   # pendant la mise en route, zone brute (la partie du joueur n'a pas encore pris sa forme)
	s["position"] = pos
	s["zone"] = zone
	var g: Dictionary = s.get("grace", {})
	if not g.is_empty() and (e.m > int(g["jusqua"]) or (RANG.has(zone) and RANG[zone] >= int(RANG.get(str(g["depuis"]), 0)))):
		g = {}
		s["grace"] = g
	var grace_debut := false
	if cause != "decision" and cause != "choix" and g.is_empty() and not rodage and RANG.has(zone) and RANG.has(avant) and RANG[zone] < RANG[avant] \
			and int(s.get("trigger_m", -1)) >= 0 and e.m - int(s.get("trigger_m", -1)) <= 2 and int(s.get("decision_m", -1)) != e.m:
		g = {"depuis": avant, "jusqua": e.m + int(p["grace_mois"]), "cause": str(s.get("trigger", "vie"))}
		s["grace"] = g
		s["trigger_m"] = -1
		grace_debut = true
	if cause == "mois" and not rodage and zone != "ecarte":
		s["mois_comptes"] = int(s.get("mois_comptes", 0)) + 1
		if zone == "vert":
			s["mois_verts"] = int(s.get("mois_verts", 0)) + 1
	if rodage:
		s["zone_notifiee"] = zone
	elif cause == "mois":
		_notifier(e, s, calc, zone, grace_debut, notifs)


static func _notifier(e: EtatPartie, s: Dictionary, calc: Dictionary, zone: String, grace_debut: bool, notifs: Array) -> void:
	var d := donnees()
	var msgs: Dictionary = d["messages"]
	var zn := str(s.get("zone_notifiee", ""))
	if zn == "":
		s["zone_notifiee"] = zone   # première zone de l'étape : silencieuse
		return
	var libre := e.m - int(s.get("m_notif", -999)) >= int(params()["espacement_notif"])
	var id := id_de(e)
	if grace_debut:
		s["zone_notifiee"] = str((s["grace"] as Dictionary)["depuis"])
		if libre:
			var cle := "subi.taux" if str((s["grace"] as Dictionary)["cause"]) == "taux" else "subi.vie"
			s["m_notif"] = e.m
			notifs.append({"type": "objectif", "source": "maison", "cls": "neutre", "pause": false, "titre": str(msgs["titre_grace"]),
				"texte": str(msgs[cle]), "objectif": id, "zone": "grace"})
		return
	if not (s.get("grace", {}) as Dictionary).is_empty() or zone == zn or not libre:
		return
	var vals := _valeurs(e, calc)
	var titre := ""
	var texte := ""
	if zone == "ecarte":
		titre = str(msgs["titre_ecarte"])
		var c := cible(e)
		var court := ""
		if not c.is_empty():
			var st: Dictionary = e.projets.get("projets", {}).get(str(c["pid"]), {})
			if not st.is_empty() and str(st.get("option", "")) != "":
				court = str(Projets._option_etat(st)["court"])
		texte = Format.gabarit(str(msgs["ecarte"]), {"court": court})
	else:
		titre = Format.gabarit(str(msgs["titre"]), {"zone": str(d["zones"][zone])})
		texte = Format.gabarit(str(msgs.get("%s.%s" % [id, _cle(e, calc, zone)], "")), vals)
	s["zone_notifiee"] = zone
	s["m_notif"] = e.m
	notifs.append({"type": "objectif", "source": "maison", "cls": "neutre", "pause": false, "titre": titre, "texte": texte, "objectif": id, "zone": zone})


# =====================================================================
# Chapitres, carte de passage, bilan de fin
# =====================================================================

## Appelé juste avant le changement de données (EtatPartie._bilan_de_chapitre) : range l'étape du chapitre qui se termine et repart à zéro.
static func fin_de_chapitre(e: EtatPartie, ancien: String) -> void:
	if not actif(e):
		return
	var s := e.objectif_etat
	var bilan := {"zone": zone_reelle(e), "etape": ""}
	if id_de(e) == "toit":
		var c := cible(e)
		if not c.is_empty():
			var et := etape_live(e, c)
			if et == "en_cours":
				et = "manquee"
			(s["etapes"] as Array).append({"chapitre": ancien, "annee": int(c["annee"]), "etat": et})
			bilan["etape"] = et
			bilan["court"] = str((c["option"] as Dictionary).get("court", "l'apport du logement"))
	s["dernier_bilan"] = bilan
	s["m0"] = e.m
	s["zone"] = ""
	s["zone_notifiee"] = ""
	s["grace"] = {}


## Ligne de la carte de passage : « Votre objectif : … » ; "" sans objectif (ou, pour « toit », sans étape dans le chapitre qui finit).
static func ligne_passage(e: EtatPartie) -> String:
	if not actif(e):
		return ""
	var d: Dictionary = donnees()["passage"]
	var b: Dictionary = e.objectif_etat.get("dernier_bilan", {})
	if id_de(e) == "toit":
		if str(b.get("etape", "")) == "":
			return ""
		var court := str(b.get("court", "l'apport du logement"))
		return Format.gabarit(str(d["toit"]), {"court": court.left(1).to_upper() + court.substr(1), "etat": str(d["toit_etats"][str(b["etape"])])})
	var z := str(b.get("zone", ""))
	if not RANG.has(z):
		return ""
	return Format.gabarit(str(d["gabarit"]), {"zone": str(donnees()["zones"][z]).to_lower()})


## Bilan de l'objectif pour l'écran de fin ({} sans objectif) : voir lot_12.md §4.3.
static func bilan(e: EtatPartie) -> Dictionary:
	if not actif(e):
		return {}
	var d := donnees()
	var id := id_de(e)
	var s := e.objectif_etat
	var o := _entree(id)
	var calc := _calcul(e)
	var zone := zone_reelle(e)
	var vert := int(s.get("mois_verts", 0))
	var comptes := int(s.get("mois_comptes", 0))
	var part_verte := float(vert) / float(comptes) if comptes > 0 else 0.0
	var etapes: Array = []
	var verdict := "en_partie"
	var phrase := ""
	var b: Dictionary = d["bilan"]
	if id == "toit":
		for x: Dictionary in s.get("etapes", []):
			etapes.append({"annee": int(x["annee"]), "etat": str(x["etat"])})
		var c := cible(e)
		if not c.is_empty():
			var et := etape_live(e, c)
			etapes.append({"annee": int(c["annee"]), "etat": "manquee" if et == "en_cours" else et})
		var n_ok := 0
		for x: Dictionary in etapes:
			if str(x["etat"]) == "atteinte":
				n_ok += 1
		verdict = "atteint" if (not etapes.is_empty() and n_ok == etapes.size()) else ("en_partie" if n_ok > 0 else "manque")
		phrase = str(b["toit." + verdict])
	else:
		if zone == "vert" and part_verte >= 0.6 - 1e-9:
			verdict = "atteint"
		elif zone == "rouge" and part_verte < 0.3 - 1e-9:
			verdict = "manque"
		if id == "dormir":
			phrase = str(b["dormir." + verdict])
		else:
			var ecart_reel := Titres.ecart_tata(e)
			var vise := float(calc["v"])
			var vals := {"E": _points(vise), "ecart_reel": Format.pct(ecart_reel)}
			var cle := "fructifier.general"
			if vise <= 0.0:
				cle = "fructifier.sans_prime"
			elif ecart_reel < 0.0:
				cle = "fructifier.bourse_moins"
			phrase = Format.gabarit(str(b[cle]), vals)
	return {"id": id, "nom": str(o["nom"]), "verdict": verdict, "mois_vert": vert, "mois_comptes": comptes, "phrase": phrase, "etapes": etapes}
