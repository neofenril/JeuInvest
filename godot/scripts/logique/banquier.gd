class_name Banquier
extends RefCounted
## M. Lefranc, fil conducteur de la démo V2 (12 §2, 13 §1-5, 11 §2.5 et §4.0) : déclencheurs des
## présentations, textes chiffrés avec l'argent du joueur, comparatif « par rapport à ce que vous
## connaissez », états des cartes du carnet, messages de la banque, relevé de décembre, piles des frais.
## Aucune dépendance aux nœuds. L'état propre au banquier vit dans EtatPartie.banque (sauvegardé).

const CRITERES := [["rendement", "Rendement"], ["risque", "Risque"], ["dispo", "Disponible"], ["fisc", "Fiscalité"]]


static func donnees() -> Dictionary:
	var d := Donnees.charger("banque")
	# Lot 10a (C3) : `presentations` peut être une LISTE [{id, produit, quand, echeance, …}] ; elle est normalisée une fois en
	# dictionnaire { id : entrée } (forme lue par l'interface), avec `produits` = [produit].
	if d.get("presentations", null) is Array:
		var out := {}
		for p: Dictionary in d["presentations"]:
			var q := p.duplicate(true)
			if not q.has("produits"):
				q["produits"] = [str(q["produit"])]
			out[str(q["id"])] = q
		d["presentations"] = out
	return d


## Le banquier à la date a (lot 12 D8) : {"nom": "M. LEFRANC", "portrait": "lefranc"} ; à partir de chapitre.json > banquier.relais.d
## (relais {d, nom, portrait}), son successeur. Le portrait de repli est « lefranc ».
static func identite(a: int) -> Dictionary:
	var b: Dictionary = Donnees.infos_chapitre(Donnees.chapitre_a(a)).get("banquier", {})
	var res := {"nom": str(b.get("nom", "")), "portrait": str(b.get("portrait", "lefranc"))}
	var r: Dictionary = b.get("relais", {})
	if not r.is_empty() and Dates.lire(str(r["d"])) <= a:
		res = {"nom": str(r.get("nom", res["nom"])), "portrait": str(r.get("portrait", res["portrait"]))}
	return res


## Entrée de présentation : le chapitre, sinon une présentation de rattrapage « R_<produit> » fabriquée depuis le catalogue.
static func _pres(id: String) -> Dictionary:
	var d: Dictionary = donnees()["presentations"]
	if d.has(id):
		return d[id]
	if id.begins_with("R_"):
		var pid := id.trim_prefix("R_")
		var cat := Donnees.produit(pid)
		var mon: Variant = cat.get("presentation", null)   # présentation du monde (lot 12) : {titre, texte, ticket, plus, compare, risque} ; une chaîne = ancien id « D0x »
		if mon is Dictionary:
			var q: Dictionary = (mon as Dictionary).duplicate(true)
			q.merge({"id": id, "produit": pid, "produits": [pid], "titre": _nom_catalogue(cat, pid, -1).to_upper(), "titre_auto": true, "bouton": "OUVRIR", "compare": ["livret"], "ticket": _ticket_auto(cat), "plus": ""}, false)
			return q
		return {"id": id, "produit": pid, "produits": [pid], "titre": _nom_catalogue(cat, pid, -1).to_upper(), "titre_auto": true, "bouton": "OUVRIR", "compare": ["livret"],
			"texte": str(cat.get("fiche", cat.get("definition", ""))), "ticket": _ticket_auto(cat), "plus": "", "rattrapage": true}
	return {}


## Nom d'un produit du catalogue : chaîne, ou liste datée [[AAAA-MM, nom], …] (ab < 0 : le dernier nom).
## Bloc « AVEC VOTRE ARGENT » d'une carte fabriquée (sans présentation écrite) : l'indice et les frais du catalogue, jamais vide.
static func _ticket_auto(cat: Dictionary) -> Array:
	var tk: Array = []
	for cle in ["indice", "frais"]:
		var s := str(cat.get(cle, "")).strip_edges()
		if s != "":
			tk.append(s)
	if tk.is_empty():
		tk.append(str(cat.get("definition", cat.get("fiche", "Voir la fiche du produit"))))
	return tk


static func _nom_catalogue(cat: Dictionary, pid: String, ab: int) -> String:
	var n: Variant = cat.get("nom", pid)
	if n is Array and not (n as Array).is_empty():
		return str(((n as Array).back() as Array)[1]) if ab < 0 else Produits.nom(pid, ab)
	return str(n)


## Produits déjà présentés (identité = id de produit, lot 10a C2). Les sauvegardes d'avant le lot sont migrées depuis `presentes`.
static func produits_vus(e: EtatPartie) -> Array:
	var b := e.banque
	if not b.has("produits_vus"):
		b["produits_vus"] = []
	var l: Array = b["produits_vus"]
	for id in b.get("presentes", {}):
		for pid in _pres(str(id)).get("produits", []):
			if not l.has(pid):
				l.append(pid)
	return l


## Date de début du chapitre actif en mois de partie (au plus tôt le premier mois joué).
static func debut_chapitre(e: EtatPartie) -> int:
	for c: Dictionary in Donnees.chapitres(true):
		if str(c["id"]) == e.chapitre:
			return maxi(e.m_depart, Dates.lire(str(c["debut"])) - e.mk.ab_debut)
	return e.m_depart


static func etat_initial() -> Dictionary:
	return {"actif": true, "presentes": {}, "en_file": {}, "nouveaux": [], "messages": [], "interruptions": 0,
		"derniere_interruption": -99, "f01_vu": false, "produits_vus": [], "rattrapage_m": -99, "naissance_m": -1, "frais_annee": 0.0, "interets_annee": 0.0,
		"interruptions_liste": [], "versements_annee": {}, "vpa_vu": false, "premier_eligible_m": -1,
		"derniere_kind": "", "compteurs": Cadence.compteurs_vides(), "dividendes_annee": 0.0, "avoir_fiscal_vu": false}


## Libellé fixe du chapitre (banque.json > libelles) : nom du banquier, du parent défunt… jamais écrit dans le code (lot 10a).
## Lot 13-F (F2) : le jeton {banquier} du libellé devient le nom du banquier de la date `ab` (Mme Morel après le relais de
## 03/2002), sinon celui du chapitre actif.
static func libelle(cle: String, defaut: String, ab := -1) -> String:
	var t := str(donnees().get("libelles", {}).get(cle, defaut))
	if t.contains("{banquier}"):
		t = t.replace("{banquier}", nom_banquier(ab))
	return t


## « M. Lefranc » / « Mme Morel » : le nom du banquier de la date (chapitre actif si ab < 0), en capitales de mots (les abréviations
## « M. » gardent leur forme).
static func nom_banquier(ab := -1) -> String:
	var nom := ""
	if ab >= 0:
		nom = str(identite(ab).get("nom", ""))
	if nom == "":
		nom = str(Donnees.infos_chapitre().get("banquier", {}).get("nom", ""))
	if nom == "":
		return "Le banquier"
	var sortie: Array = []
	for m in nom.split(" ", false):
		if m.length() <= 2 and m.ends_with("."):
			sortie.append(m)
		else:
			sortie.append(m.substr(0, 1).to_upper() + m.substr(1).to_lower())
	return " ".join(PackedStringArray(sortie))


static func info_produit(pid: String) -> Dictionary:
	return Donnees.produit(pid)


static func couleur(pid: String) -> Color:
	var fam: String = info_produit(pid).get("famille", "cc")
	return Color(str(donnees()["familles"].get(fam, "8c96a8")))


static func presentation_de(pid: String) -> String:
	var d: Dictionary = donnees()["presentations"]
	for id in d:
		if str(d[id].get("produit", (d[id].get("produits", [""]) as Array)[0])) == pid:
			return str(id)
	var mon: Variant = info_produit(pid).get("presentation", "")
	return "R_" + pid if mon is Dictionary else str(mon)   # présentation du monde (lot 12) : id « R_<produit> »


## Le produit a été présenté par M. Lefranc (présentation vue au moins une fois : 12 R2).
static func presente(e: EtatPartie, pid: String) -> bool:
	if pid == "cc":
		return true
	return produits_vus(e).has(pid)


static func ordre_carnet() -> Array:
	return donnees()["ordre_carnet"]


## Produits à montrer au carnet à la date jouée (lot 14), dans l'ordre : l'ordre_carnet du chapitre, sans série cachée (un produit qui n'est
## plus en vente n'y reste que s'il est détenu, compte-titres, PEA ou parts) ; puis tout produit détenu ou déjà présenté absent de cet ordre
## (accueil > ordre du monde, puis catalogue). Un produit détenu ou présenté et encore en vente ne disparaît jamais, quel que soit le chapitre.
static func carnet(e: EtatPartie) -> Array:
	var a := e.ab_courant()
	var res: Array = []
	for pid: String in ordre_carnet():
		if Produits.cache(pid) or (not Produits.achetable(pid, a) and not possede(e, pid)):
			continue
		res.append(pid)
	var autres: Array = (accueil_params().get("ordre", []) as Array).duplicate()
	autres.append_array(Donnees.charger("produits").keys())
	for pid: String in autres:
		if res.has(pid) or pid == "cc" or pid.begins_with("_") or Produits.cache(pid):
			continue
		# Un « message » (PEP) n'a pas de fiche : jamais de tuile
		if possede(e, pid) or (presente(e, pid) and Produits.achetable(pid, a) and str(Donnees.produit(pid).get("type", "")) not in ["", "message"]):
			res.append(pid)
	return res


## Le joueur a-t-il de l'argent sur ce produit, toutes enveloppes comprises (compte-titres, PEA, parts de SCPI, PEA ouvert) ?
static func possede(e: EtatPartie, pid: String) -> bool:
	match pid:
		"cc":
			return true
		"pea":
			return Enveloppes.a_pea(e.joueur)
		"scpi":
			return Enveloppes.parts(e.joueur) > 0.0
	return detenu(e, pid) or (e.joueur.pea.get("lignes", {}) as Dictionary).has(pid)


static func nb_decouverts(e: EtatPartie) -> int:
	var n := 0
	for pid in carnet(e):
		if presente(e, pid):
			n += 1
	return n


## Le joueur détient-il ce produit ?
static func detenu(e: EtatPartie, pid: String) -> bool:
	var w := e.joueur
	match pid:
		"cc":
			return true
		"livret":
			return w.livret > Produits.f(1.0)
		"pel":
			return not w.pel.is_empty()
		"emprunt":
			return not w.emprunts.is_empty()
		"av":
			return not w.av.is_empty()
	return w.lignes.has(pid)


static func nb_detenus(e: EtatPartie) -> int:
	var n := 0
	for pid in carnet(e):
		if detenu(e, pid):
			n += 1
	return n


## Valeur actuelle d'un produit détenu (euros).
static func valeur(e: EtatPartie, pid: String) -> float:
	var w := e.joueur
	match pid:
		"cc":
			return w.cc
		"livret":
			return w.livret
		"pel":
			return w.valeur_pel()
		"emprunt":
			return w.valeur_emprunts()
		"av":
			return w.valeur_av()
	return e.valeur_ligne(w, pid)


## État d'une carte du carnet (13 §2.2) : silhouette | nouveau | presente | detenu.
static func etat_carte(e: EtatPartie, pid: String) -> String:
	if not presente(e, pid):
		return "silhouette"
	if detenu(e, pid):
		return "detenu"
	if e.banque.get("nouveaux", []).has(pid):
		return "nouveau"
	return "presente"


static func marquer_vu(e: EtatPartie, pid: String) -> void:
	e.banque.get("nouveaux", []).erase(pid)


# =====================================================================
# Déclencheurs (12 §2.2), évalués chaque mois
# =====================================================================

static func _proposer(e: EtatPartie, id: String, echeance: int, historique := false, accueil := false) -> void:
	var b := e.banque
	if b["presentes"].has(id) or b["en_file"].has(id):
		return
	# R-UNE-FOIS (lot 10a, C4) : un produit déjà vu n'est jamais représenté
	var prods: Array = _pres(id).get("produits", [])
	if not prods.is_empty() and prods.all(func(p: Variant) -> bool: return produits_vus(e).has(p)):
		if not bool(_pres(id).get("rejouer_si_vu", false)):
			return
		# Lot 13 (M4) : une présentation « rejouer_si_vu » (D04 : l'assurance-vie à la naissance) est rejouée même si le produit a été vu
		# dans un chapitre précédent, avec son « texte_deja_vu » s'il existe.
		if not b.has("deja_vu"):
			b["deja_vu"] = {}
		b["deja_vu"][id] = true
	b["en_file"][id] = true
	e.file.append({"kind": "banquier", "id": id, "m": e.m, "prio": 1 if historique else 3, "source": "banque",
		"echeance": echeance, "historique": historique, "accueil": accueil})


static func _vu(e: EtatPartie, id: String) -> bool:
	return e.banque["presentes"].has(id)


## Ancienneté (mois) du plus ancien produit à taux fixe détenu (PEL, emprunt d'État), -1 si aucun.
static func anciennete_taux_fixe(e: EtatPartie) -> int:
	var w := e.joueur
	var a := -1
	if not w.pel.is_empty():
		a = maxi(a, e.m - int(w.pel["ouvert_m"]))
	for t in w.emprunts:
		a = maxi(a, e.m - int(t["m"]))
	return a


## Une naissance est-elle au programme de la partie (déjà arrivée ou à venir) ?
static func naissance_prevue(e: EtatPartie) -> bool:
	for ev in e.calendrier:
		if ev["type"] == "naissance":
			return true
	return false


static func verifier(e: EtatPartie) -> void:
	var dd: Dictionary = donnees().get("declencheurs", {})
	if dd.is_empty():
		_verifier_generique(e)
		_accueil(e)
		return
	var rel := e.m - e.m_depart
	var w := e.joueur
	var dep := float(e.depenses()["total"])
	# Lot 14 : la suite se lit en produits vus, pas en ids D0x : un joueur venu de 1977 (produits vus sous R_*) ne la bloque jamais
	_proposer(e, "D01", e.m_depart)
	if presente(e, "livret"):
		var d2: Dictionary = dd["D02"]
		if w.livret >= float(d2["coussin_livret_mois"]) * dep or rel >= int(d2["echeance"]):
			_proposer(e, "D02", e.m_depart + int(d2["echeance"]))
	if presente(e, "pel") and not _accueil_avant(e, "D03"):   # D03 après l'or (file d'accueil)
		var d3: Dictionary = dd["D03"]
		if nb_detenus(e) >= int(d3["produits_detenus"]) or w.cc >= float(d3["cc_mois_salaire"]) * e.salaire_base or rel >= int(d3["echeance"]):
			_proposer(e, "D03", e.m_depart + int(d3["echeance"]))
	var mn := int(e.banque.get("naissance_m", -1))
	if mn >= 0:
		var d4: Dictionary = dd["D04"]
		if e.m >= mn + int(d4["apres_naissance_mois"]):
			_proposer(e, "D04", mn + int(d4["echeance_apres_naissance"]))
	# Lot 14 : les actions d'abord (D06), puis la SICAV (D05), qui les regroupe
	if presente(e, "emprunt"):
		var d6: Dictionary = dd["D06"]
		if anciennete_taux_fixe(e) >= int(d6["taux_fixe_depuis_mois"]) or rel >= int(d6["echeance"]):
			_proposer(e, "D06", e.m_depart + int(d6["echeance"]))
	# La SICAV après les actions, et après l'assurance-vie si un enfant est né
	if presente(e, "actions") and (presente(e, "av") or not naissance_prevue(e)):
		var d5: Dictionary = dd["D05"]
		var actions_age := e.m - int(w.lignes["actions"].get("depuis", e.m)) if w.lignes.has("actions") else -1
		if actions_age >= int(d5["actions_depuis_mois"]) or rel >= int(d5["echeance"]):
			_proposer(e, "D05", e.m_depart + int(d5["echeance"]))
	# Dates historiques
	for id in donnees()["presentations"]:
		var h: String = donnees()["presentations"][id].get("historique", "")
		if h != "" and Dates.lire(h) == e.ab_courant():
			_proposer(e, id, e.m, true)
	_verifier_generique(e)
	_accueil(e)


## Présentations d'un chapitre au format 10a (`presentations: [{id, produit, quand, echeance, apres?}]`, sans bloc `declencheurs`) :
## proposée au mois `quand` (relatif au début du chapitre) si son produit n'est pas vu et que `apres` l'est, avec l'échéance
## `echeance`. Les présentations de produits nés AVANT le chapitre (`_par_accueil`) n'ont pas de date : la file d'accueil les place.
static func _verifier_generique(e: EtatPartie) -> void:
	var d := donnees()
	if d.has("declencheurs"):
		return
	var base := debut_chapitre(e)
	var rel := e.m - base
	for id in d["presentations"]:
		var p: Dictionary = d["presentations"][id]
		if not p.has("quand") or _vu(e, str(id)) or str(p.get("mode", "")) == "message" or _par_accueil(p, e.ab_de(base)):   # message : voir messages_du_mois
			continue
		if rel >= int(p["quand"]) and (not p.has("apres") or _vu(e, str(p["apres"]))):
			_proposer(e, str(id), base + int(p.get("echeance", p["quand"])))


# =====================================================================
# File d'accueil du monde (lot 12, lot_12.md §0.6) : regles.json > accueil
# =====================================================================

static func accueil_params() -> Dictionary:
	return Donnees.regles().get("accueil", {})


## Fenêtre de la file d'accueil EN PAUSE (mois du chapitre) : celle du monde (regles.json).
static func fenetre_accueil() -> int:
	return int(accueil_params().get("fenetre", 12))


## Fenêtre des présentations SANS pause (notifications) : celle du chapitre (banque.json > accueil > fenetre, lot 13 : 1984 la porte à 40 pour
## que la SCPI, derrière les actions D06, soit présentée) ; sinon celle du monde. Ne touche jamais le calendrier des pauses.
static func fenetre_notifications() -> int:
	var ch: Variant = donnees().get("accueil", {})
	if ch is Dictionary and (ch as Dictionary).has("fenetre"):
		return int((ch as Dictionary)["fenetre"])
	return fenetre_accueil()


## Cases présentées sans pause : celles du monde, plus celles que le chapitre ajoute (banque.json > accueil > sans_pause, avec « apres » :
## la case n'est annoncée qu'une fois vues les présentations déclarées de la case citée).
static func _sans_pause() -> Array:
	var out: Array = (accueil_params().get("sans_pause", []) as Array).duplicate()
	var ch: Variant = donnees().get("accueil", {})
	if ch is Dictionary:
		for x in (ch as Dictionary).get("sans_pause", []):
			if not out.has(x):
				out.append(x)
	return out


## Produit disponible à la date ab : né, pas retiré (`fin`), pas une série cachée.
static func _produit_dispo(pid: String, ab: int) -> bool:
	var cat := Donnees.produit(pid)
	if cat.is_empty() or bool(cat.get("cache", false)):
		return false
	return Dates.lire(str(cat.get("naissance", "1950-01"))) <= ab and Produits.achetable(pid, ab)


## Cases de la file : regles.json > accueil > ordre, puis sans_pause (présentés par notification, ou en pause si le chapitre les déclare).
static func _cases_accueil() -> Array:
	var p := accueil_params()
	var out: Array = (p.get("ordre", []) as Array).duplicate()
	for x in _sans_pause():
		if not out.has(x):
			out.append(x)
	return out


## Produits écartés de la file pour le chapitre actif (banque.json > accueil > sauf).
static func _sauf() -> Array:
	return (donnees().get("accueil", {}) as Dictionary).get("sauf", [])


## Présentation du chapitre qui couvre la case (« actions » : une présentation de titres nommés) ; "" si le chapitre n'en déclare pas.
static func _declaree(case_id: String, ab: int) -> String:
	var pres: Dictionary = donnees()["presentations"]
	var trouvee := ""
	for id in pres:
		var pids: Array = pres[id].get("produits", [])
		if case_id == "actions":
			if str(pres[id].get("mode", "")) != "message" and pids.any(func(x: Variant) -> bool: return str(Donnees.produit(str(x)).get("type", "")) == "action" and _produit_dispo(str(x), ab)):
				trouvee = str(id)
		elif pids.has(case_id):
			trouvee = str(id)
	return trouvee


## La présentation déclarée par le chapitre est-elle prise en charge par la file d'accueil (produit d'une case, né avant le début du
## chapitre, donc sans date propre ; les présentations en mode message gardent leur `quand`) ? ab_debut : mois absolu du début du chapitre.
static func _par_accueil(p: Dictionary, ab_debut: int) -> bool:
	var cases := _cases_accueil()
	if cases.is_empty() or str(p.get("mode", "")) == "message":
		return false
	for x in p.get("produits", []):
		var cat := Donnees.produit(str(x))
		var case_id := "actions" if str(cat.get("type", "")) == "action" else str(x)
		if cases.has(case_id) and not _sauf().has(case_id):
			return Dates.lire(str(cat.get("naissance", "1950-01"))) < ab_debut
	return false


## Entrée de la file pour une case : {id, pause, declaree} ou {} si rien à présenter (produit indisponible).
static func _entree_accueil(case_id: String, ab: int) -> Dictionary:
	var pres: Dictionary = donnees()["presentations"]
	var decl := _declaree(case_id, ab)
	if decl != "":
		var pids: Array = pres[decl].get("produits", [])
		if pids.any(func(x: Variant) -> bool: return _produit_dispo(str(x), ab)):
			return {"id": decl, "pause": str(pres[decl].get("mode", "")) != "message", "declaree": true}
		# aucun produit de la présentation n'est disponible (titres nommés après leur « fin ») : repli sur la présentation du monde
	if not _produit_dispo(case_id, ab):
		return {}
	return {"id": "R_" + case_id, "pause": not _sans_pause().has(case_id), "declaree": false}


## Chapitre à « declencheurs » : une case non déclarée (l'or) qui précède dans l'ordre le produit de la présentation `pres_id` est-elle
## encore à présenter ? Alors `pres_id` (D03, emprunt d'État) attend qu'elle soit vue (lot 12, commit 3).
static func _accueil_avant(e: EtatPartie, pres_id: String) -> bool:
	var p := accueil_params()
	if p.is_empty():
		return false
	var cible := ""
	for x in donnees()["presentations"].get(pres_id, {}).get("produits", []):
		cible = str(x)
		break
	var ab := e.ab_courant()
	for case_id in p.get("ordre", []):
		if str(case_id) == cible:
			return false
		if _sauf().has(case_id):
			continue
		var en := _entree_accueil(str(case_id), ab)
		if en.is_empty() or bool(en["declaree"]) or not bool(en["pause"]):
			continue
		var pids: Array = _pres(str(en["id"])).get("produits", [])
		if not pids.all(func(x: Variant) -> bool: return produits_vus(e).has(x)):
			return true
	return false


## File d'accueil : au départ et à chaque passage de chapitre, chaque produit disponible et pas encore présenté est proposé, un par mois
## (case de rang k : au mois k + 1 du chapitre, k comptant les produits encore non vus qui la précèdent), jusqu'au mois « fenetre ».
## Une présentation du chapitre est utilisée si elle existe, sinon celle du monde, sinon la fiche. Chapitre à « declencheurs »
## (1984) : ses présentations déclarées gardent leur suite propre ; « accueil.sauf » écarte des produits pour ce chapitre.
static func _accueil(e: EtatPartie) -> void:
	var p := accueil_params()
	if p.is_empty():
		return
	var rel := e.m - debut_chapitre(e)
	if rel < 1 or rel > fenetre_accueil():
		return
	var ab := e.ab_courant()
	var avec_suite := donnees().has("declencheurs")
	var k := 0
	var attente := false
	# Passage de chapitre en cours de partie : la carte de passage occupe le mois 0, la file commence au mois 2 (R-CADENCE : 2 mois entre deux pauses) ; départ de partie : mois 1.
	var premier := 1 if debut_chapitre(e) == e.m_depart else int(p.get("ecart_min", 2))
	for case_id in _cases_accueil():
		if _sauf().has(case_id):
			continue
		var en := _entree_accueil(str(case_id), ab)
		if en.is_empty():
			continue
		var id := str(en["id"])
		var pids: Array = _pres(id).get("produits", [])
		if pids.all(func(x: Variant) -> bool: return produits_vus(e).has(x)):
			continue
		if avec_suite and bool(en["declaree"]):
			attente = true   # la suite D01-D06 du chapitre la présente à son rythme ; les cases non déclarées qui la suivent l'attendent
			continue
		if not bool(en["pause"]):
			continue   # notification : voir accueil_messages
		if avec_suite and attente:
			continue   # lot 12 (commit 3) : l'or n'est proposé qu'une fois vues les présentations déclarées qui le précèdent (D02 = PEL)
		if rel >= k + premier:
			_proposer(e, id, mini(e.m + int(p.get("echeance", 3)), maxi(e.m, debut_chapitre(e) + fenetre_accueil() - 2)), false, true)   # échéance au plus tard au mois « fenetre » - 2 (marge pour la cadence)
		k += 1


## Produits de la file d'accueil présentés SANS pause (notification, une fois) : « accueil.sans_pause » que le chapitre ne déclare pas.
static func accueil_messages(e: EtatPartie, notifs: Array) -> void:
	var p := accueil_params()
	var rel := e.m - debut_chapitre(e)
	if p.is_empty() or rel < 1 or rel > fenetre_notifications():
		return
	var ab := e.ab_courant()
	var apres: Dictionary = (donnees().get("accueil", {}) as Dictionary).get("apres", {})
	for case_id in _sans_pause():
		if _sauf().has(case_id) or _declaree(str(case_id), ab) != "" or not _produit_dispo(str(case_id), ab):
			continue
		var vus := produits_vus(e)
		if vus.has(case_id):
			continue
		if apres.has(case_id):
			var decl := _declaree(str(apres[case_id]), ab)
			if decl != "" and not (_pres(decl).get("produits", []) as Array).all(func(x: Variant) -> bool: return vus.has(x)):
				continue
		var pr := _pres("R_" + str(case_id))
		vus.append(case_id)
		e.banque["nouveaux"].append(case_id)
		e.banque["presentes"]["R_" + str(case_id)] = e.m
		notifs.append({"type": "message", "source": "banque", "cls": "neutre", "titre": str(pr["titre"]), "texte": str(pr["texte"]), "persistant": false,
			"produit": str(case_id), "long": str(pr.get("plus", "")), "texte_long": str(pr.get("plus", ""))})


## Mois (index m) des interruptions de la banque datées et déjà connues, pour l'anticipation de la cadence
## (docs/15 §0.1) : date limite de chaque présentation non faite dont les conditions de verifier() sont
## réunies (mêmes règles), dates historiques (Saint-Gobain) et héritage. { id -> m }.
static func dates_connues(e: EtatPartie) -> Dictionary:
	var out := {}
	var dd: Dictionary = donnees().get("declencheurs", {})
	var b := e.banque
	if dd.is_empty():
		pass
	elif not presente(e, "livret"):
		out["D01"] = e.m_depart
	if not dd.is_empty() and presente(e, "livret") and not presente(e, "pel"):
		out["D02"] = e.m_depart + int(dd["D02"]["echeance"])
	if not dd.is_empty() and presente(e, "pel") and not presente(e, "emprunt") and not _accueil_avant(e, "D03"):
		out["D03"] = e.m_depart + int(dd["D03"]["echeance"])
	var mn := int(b.get("naissance_m", -1))
	if not dd.is_empty() and mn >= 0 and not _vu(e, "D04"):
		out["D04"] = mn + int(dd["D04"]["echeance_apres_naissance"])
	if not dd.is_empty() and presente(e, "emprunt") and not presente(e, "actions"):
		out["D06"] = e.m_depart + int(dd["D06"]["echeance"])
	if not dd.is_empty() and presente(e, "actions") and (presente(e, "av") or not naissance_prevue(e)) and not presente(e, "sicav"):
		out["D05"] = e.m_depart + int(dd["D05"]["echeance"])
	for id in donnees()["presentations"]:
		var h: String = donnees()["presentations"][id].get("historique", "")
		if h != "" and not _vu(e, id):
			out[id] = Dates.lire(h) - e.mk.ab_debut
	if dd.is_empty():
		for id in donnees()["presentations"]:
			var p: Dictionary = donnees()["presentations"][id]
			if p.has("quand") and not _vu(e, str(id)) and not out.has(id) and str(p.get("mode", "")) != "message" and not _par_accueil(p, e.ab_de(debut_chapitre(e))):
				out[id] = debut_chapitre(e) + int(p.get("echeance", p["quand"]))
	if not _vu(e, "D08") and donnees().get("heritage", {}).has("av") and heritage_ab(e) >= 0:
		out["D08"] = heritage_ab(e) - e.mk.ab_debut
	return out


# =====================================================================
# Textes chiffrés (11 §4.0) et comparatif (12 R8, 13 §1.1)
# =====================================================================

static func taux_txt(x: float) -> String:
	var s := Format.nombre(x, 2)
	if s.ends_with(",00"):
		return s.left(s.length() - 3)
	if s.ends_with("0"):
		return s.left(s.length() - 1)
	return s


## Montant d'exemple rond : part × base, arrondi au pas (francs), borné (euros en sortie).
static func exemple(base_eur: float, part: float, pas_F: float, mini_F: float, maxi_F: float) -> float:
	var v := floorf(base_eur * Format.TAUX_EURO * part / pas_F) * pas_F
	return clampf(v, mini_F, maxi_F) / Format.TAUX_EURO


static func liquide(e: EtatPartie) -> float:
	return maxf(0.0, e.joueur.cc) + e.joueur.livret


static func coussin_mois(e: EtatPartie) -> float:
	return liquide(e) / maxf(1e-6, float(e.depenses()["total"]))


static func prenoms_enfants(e: EtatPartie) -> String:
	var initiaux := []
	for x: Dictionary in e.config_depart.get("enfants_initiaux", []):
		initiaux.append(str(x["prenom"]))
	if not initiaux.is_empty():
		return " et ".join(PackedStringArray(initiaux))
	for ev in e.calendrier:
		if ev["type"] == "naissance" and ev.get("declenche", false):
			return " et ".join(PackedStringArray(ev.get("prenoms", [])))
	return "votre enfant"


static func jumeaux(e: EtatPartie) -> bool:
	return e.enfants >= 2


## Produit à taux fixe détenu (emprunt d'État d'abord, référence de la SICAV, puis PEL) : [nom, taux] ;
## sinon le Livret A.
static func produit_fixe(e: EtatPartie) -> Array:
	var w := e.joueur
	if not w.emprunts.is_empty():
		return ["emprunt d'État", float(w.emprunts[0]["taux"])]
	if not w.pel.is_empty():
		return ["PEL", float(w.pel["taux"])]
	return ["Livret A", Marche.taux_livret(e.ab_courant())]


static func variables(e: EtatPartie) -> Dictionary:
	var a := e.ab_courant()
	var y := Dates.annee(a)
	var mt := func(eur: float) -> String: return Format.entier(eur, a)
	var v := {}
	v["prenom"] = e.prenom()
	v["conjointe"] = str(donnees().get("conjointe", ""))
	var cc_ex := exemple(maxf(0.0, e.joueur.cc), 1.0, 100.0, 100.0, 1e9)
	v["cc"] = mt.call(cc_ex)
	var tl := Marche.taux_livret(a)
	v["taux_livret"] = taux_txt(tl)
	v["interets_cc"] = mt.call(cc_ex * tl / 100.0)
	v["inflation"] = str(int(round(Marche.inflation(y))))
	v["inflation_12m"] = Format.nombre(Marche.inflation_12_mois(a), 1)   # lot 13 : une décimale, comme l'interface (« 13,6 »)
	v["plafond"] = mt.call(Marche.plafond_livret(a))
	# PEL : versement d'exemple d'environ 30 % de l'épargne du mois (300 à 1 000 F)
	var tp: Array = Produits.taux_pel(a)
	v["taux_pel"] = taux_txt(float(tp[0]))
	var mens := exemple(maxf(0.0, e.epargne_du_mois()), 0.3, 100.0, Produits.suivre_rampe(300.0, e), Produits.suivre_rampe(1000.0, e))
	v["v"] = mt.call(mens)
	var i := pow(1.0 + float(tp[0]) / 100.0, 1.0 / 12.0) - 1.0
	v["fv_pel"] = mt.call(mens * (pow(1.0 + i, 48) - 1.0) / i)
	# Emprunt d'État
	var te := Produits.taux_emprunt(y)
	v["taux_emprunt"] = taux_txt(te)
	var m_emp := exemple(liquide(e), 0.5, 1000.0, 1000.0, 10000.0)
	v["m_emprunt"] = mt.call(m_emp)
	v["coupon"] = mt.call(m_emp * te / 100.0)
	v["coupon_net"] = mt.call(m_emp * te / 100.0 * (1.0 - float(Produits.params()["emprunt"]["impot_coupons"]) / 100.0))
	v["annee10"] = str(y + 10)
	# Assurance-vie
	v["enfants"] = prenoms_enfants(e)
	v["e"] = mt.call(exemple(e.patrimoine(e.joueur), 1.0, 1000.0, 1000.0, 1e9))
	v["taux_av_an_dernier"] = taux_txt(Produits.taux_av(y - 1))
	v["taux_av"] = taux_txt(Produits.taux_av(y - 1))
	# SICAV
	var fixe := produit_fixe(e)
	v["produit_fixe"] = fixe[0]
	v["taux_fixe"] = taux_txt(float(fixe[1]))
	var m_sicav := exemple(liquide(e), 0.2, 1000.0, 1000.0, 10000.0)
	v["m_sicav"] = mt.call(m_sicav)
	v["frais_m"] = mt.call(m_sicav * 0.02)
	# Actions : un ordre d'exemple d'environ 10 % de l'épargne disponible (1 000 à 5 000 F)
	var m_act := exemple(liquide(e), 0.1, 1000.0, 1000.0, 5000.0)
	var courtage := Marche.frais_courtage(a, m_act)
	v["m_action"] = mt.call(m_act)
	v["courtage_m"] = mt.call(courtage)
	v["pct_courtage"] = Format.nombre(courtage / m_act * 100.0, 1) + Format.ESPACE + "%"
	# Saint-Gobain
	var m_sg := exemple(liquide(e), 0.2, 1000.0, 1000.0, 10000.0)
	v["m_sg"] = mt.call(m_sg)
	v["nb_sg"] = str(int(floor(m_sg * Format.TAUX_EURO / 310.0)))
	# PEL : le même taux partout (celui du plan détenu, sinon celui d'un plan ouvert ce mois-ci)
	v["taux_pel_detail"] = texte_taux_pel(e)
	# Héritage : un seul pot, comparé à la même somme passée par la succession (facultatif depuis le lot 12 : D6, D5)
	if donnees().get("heritage", {}).has("av"):
		var hr := heritage_chiffres()
		v["av_montant"] = mt.call(hr["av"])
		v["droits"] = mt.call(hr["droits"])
		v["succ_net"] = mt.call(hr["net"])
		var aine := aine_nom(e)
		v["aine"] = aine
		v["AINE"] = aine.to_upper()
		var don := VieLourde.donateur(e)   # lot 13 (M11) : donation des parents
		v["donateur"] = don
		v["donateur_fait"] = don + (" vous font" if don == "vos parents" else " vous fait")
	var p04 := int(e.banque.get("presentes", {}).get("D04", -1))
	v["annee_d04"] = str(Dates.annee(e.ab_de(p04))) if p04 >= 0 else "1985"
	return v


## Mois absolu de l'héritage (assurance-vie de l'aîné). Date fixe « d », ou (lot 13, M7, docs/58 §5.3) tirée dans « fenetre » à la première
## demande, une fois par chapitre, dans un flux propre (graine de vie) : hors des « exclusions » [[début, fin]…], au moins « apres_naissance »
## mois après la naissance du calendrier (D04 vue avant) ; le nom de l'aîné est tiré dans « noms » (jeton {aine}). Mémorisé dans e.banque.
static func heritage_ab(e: EtatPartie) -> int:
	var av: Dictionary = donnees().get("heritage", {}).get("av", {})
	if av.is_empty():
		return -1
	if bool(av.get("donateur", false)) and VieLourde.donateur(e) == "":
		return -1   # donation : plus de donateur vivant (lot 13, M11)
	if not av.has("fenetre"):
		return Dates.lire(str(av["d"]))
	var cle := "heritage_" + e.chapitre
	var m: Dictionary = e.banque.get("heritage_tire", {})
	if not m.has(cle):
		var d0 := Dates.lire(str(av["fenetre"][0]))
		var d1 := Dates.lire(str(av["fenetre"][1]))
		var apres := 0
		for ev: Dictionary in e.calendrier:
			if str(ev["type"]) == "naissance":
				apres = e.ab_de(int(ev["m"])) + int(av.get("apres_naissance", 0))
		var ok: Array = []
		for x in range(d0, d1 + 1):
			var exclu := x < apres
			for ex in av.get("exclusions", []):
				if x >= Dates.lire(str(ex[0])) and x <= Dates.lire(str(ex[1])):
					exclu = true
			if not exclu:
				ok.append(x)
		if ok.is_empty():
			ok.append(d1)
		var rng := Hasard.new(e.graine_vie * 29 + 7003 + int(e.chapitre))
		var noms: Array = av.get("noms", [])
		m[cle] = {"ab": int(ok[int(rng.u() * ok.size())]), "aine": int(rng.u() * maxf(1.0, noms.size())) if not noms.is_empty() else -1}
		e.banque["heritage_tire"] = m
	return int((m[cle] as Dictionary)["ab"])


## Nom de l'aîné décédé (jeton {aine}) : « tante Odette » ; "" si le chapitre n'en tire pas (texte fixe).
static func aine_nom(e: EtatPartie) -> String:
	var av: Dictionary = donnees().get("heritage", {}).get("av", {})
	var noms: Array = av.get("noms", [])
	if noms.is_empty():
		return ""
	heritage_ab(e)
	var i := int(((e.banque.get("heritage_tire", {}) as Dictionary).get("heritage_" + e.chapitre, {}) as Dictionary).get("aine", 0))
	return str(noms[clampi(i, 0, noms.size() - 1)])


## Héritage de tante Odette (euros) : { av, droits, net } — les 60 000 F de l'assurance-vie, et ce qu'il en
## serait resté par succession (abattement du neveu, puis droits au taux du neveu).
static func heritage_chiffres() -> Dictionary:
	var h: Dictionary = donnees().get("heritage", {})
	if not h.has("av"):   # chapitre sans héritage (lot 12 D6)
		return {"av": 0.0, "droits": 0.0, "net": 0.0, "comparaison": false}
	var av := Produits.f(float(h["av"]["montant_F"]))
	if not h.has("comparaison_succession"):   # héritage sans comparaison (lot 12 D5) : rien à comparer, ticket à une colonne
		return {"av": av, "droits": 0.0, "net": av, "comparaison": false}
	var cs: Dictionary = h["comparaison_succession"]
	var droits := maxf(0.0, av - Produits.f(float(cs["abattement_F"]))) * float(cs["droits_pct"]) / 100.0
	return {"av": av, "droits": droits, "net": av - droits, "comparaison": true}


## Taux du PEL, écrit de la même façon partout (11 §1.7.1) : « 6,30 % + prime d'État ≈ 8,25 % ».
## Celui du plan détenu s'il y en a un, sinon celui d'un plan ouvert à la date courante.
## court : « ≈ 8,25 % garanti » (carte du carnet). Le calcul des intérêts utilise le taux prime comprise.
static func texte_taux_pel(e: EtatPartie, court := false) -> String:
	var t := taux_pel_joueur(e)
	if court:
		return "≈ %s %% fixe" % taux_txt(t[0])
	return "%s %% + prime d'État ≈ %s %%" % [Format.nombre(t[1], 2), taux_txt(t[0])]


## [taux prime comprise, taux hors prime] du PEL détenu, sinon de l'offre du mois.
static func taux_pel_joueur(e: EtatPartie) -> Array:
	var w := e.joueur
	if not w.pel.is_empty():
		return [float(w.pel["taux"]), float(w.pel.get("taux_hp", Produits.taux_pel(e.ab_de(int(w.pel["ouvert_m"])))[1]))]
	var tp := Produits.taux_pel(e.ab_courant())
	return [float(tp[0]), float(tp[1])]


## Montant d'exemple proposé dans le formulaire d'ordre après « Ouvrir » (12 §2.3 : rien d'autre n'est prérempli).
static func montant_exemple(e: EtatPartie, pid: String) -> float:
	match pid:
		"livret":
			return exemple(maxf(0.0, e.joueur.cc), 1.0, 100.0, 100.0, 1e9)
		"pel":
			return exemple(liquide(e), 0.15, 100.0, 300.0, 5000.0)
		"emprunt":
			return exemple(liquide(e), 0.5, 1000.0, 1000.0, 10000.0)
		"av":
			return exemple(liquide(e), 0.3, 1000.0, 1000.0, 20000.0)
		"sicav", "saintgobain":
			return exemple(liquide(e), 0.2, 1000.0, 1000.0, 10000.0)
	return exemple(liquide(e), 0.1, 1000.0, 1000.0, 5000.0)


static func _remplir(t: String, v: Dictionary, id: String) -> String:
	# Le montant {m} dépend de la présentation
	var cle_m := {"D03": "m_emprunt", "D05": "m_sicav", "D06": "m_action", "D07": "m_sg"}
	if cle_m.has(id):
		t = t.replace("{m}", str(v[cle_m[id]]))
	return Format.gabarit(t, v)


## Nombre de mots d'un texte (chaque nombre compte pour un mot, comme le décompte de 11 §4.0).
static func nb_mots(t: String) -> int:
	var n := 0
	var propre := t.replace("’", " ").replace("'", " ").replace(Format.ESPACE, "")
	for mot in propre.split(" ", false):
		var garde := false
		for c in mot:
			if c.to_lower() != c.to_upper() or (c >= "0" and c <= "9"):
				garde = true
				break
		if garde:
			n += 1
	return n


## Produit de référence du comparatif : le premier détenu de la liste, sinon le premier déjà présenté.
static func produit_reference(e: EtatPartie, compare: Array) -> String:
	for pid in compare:
		if detenu(e, pid):
			return pid
	for pid in compare:
		if presente(e, pid):
			return pid
	return compare[0] if not compare.is_empty() else "cc"


static func notes(pid: String, annee: int) -> Dictionary:
	var info := info_produit(pid)
	var n: Dictionary = info.get("notes", {}).duplicate()
	if info.has("notes_%d" % annee):   # notes datées d'une année précise (ex. notes_1984)
		n.merge(info["notes_%d" % annee], true)
	return n


## Taux du moment d'un produit à taux (celui du joueur s'il le détient) ; -1 pour un produit sans taux.
static func taux_actuel(e: EtatPartie, pid: String) -> float:
	var a := e.ab_courant()
	var w := e.joueur
	match pid:
		"cc":
			return 0.0
		"livret":
			return Marche.taux_livret(a)
		"pel":
			return float(w.pel["taux"]) if not w.pel.is_empty() else float(Produits.taux_pel(a)[0])
		"emprunt":
			return float(w.emprunts[0]["taux"]) if not w.emprunts.is_empty() else Produits.taux_emprunt(Dates.annee(a))
		"av":
			return Produits.taux_av(Dates.annee(a) - 1)
	return -1.0


static func comparatif(e: EtatPartie, id: String) -> Dictionary:
	var pr: Dictionary = _pres(id)
	var pid: String = pr["produits"][0]
	var ref := produit_reference(e, pr.get("compare", ["livret"]))
	var y := Dates.annee(e.ab_courant())
	var v := variables(e)
	var np := notes(pid, y)
	var nr := notes(ref, y)
	var mp: Dictionary = info_produit(pid).get("mots", {})
	var mr: Dictionary = info_produit(ref).get("mots", {})
	var lignes := []
	var tp := taux_actuel(e, pid)
	var tr := taux_actuel(e, ref)
	for c in CRITERES:
		var k: String = c[0]
		var a := int(np.get(k, 0))
		var b := int(nr.get(k, 0))
		var sens := "pareil"
		if k == "fisc":
			sens = "moins d'impôt" if a > b else ("plus d'impôt" if a < b else "pareil")
		elif k == "rendement" and tp >= 0.0 and tr >= 0.0:
			# Deux taux connus : on compare les vrais chiffres (le PEL d'août 1984 rapporte moins que le Livret A)
			sens = "plus" if tp > tr + 0.001 else ("moins" if tp < tr - 0.001 else "pareil")
		elif a > b:
			sens = "plus"
		elif a < b:
			sens = "moins"
		lignes.append({"critere": c[1], "cle": k, "note": a, "mot": Format.gabarit(str(mp.get(k, "")), v),
			"note_ref": b, "mot_ref": Format.gabarit(str(mr.get(k, "")), v), "sens": sens})
	return {"produit": pid, "nom": Produits.court(pid, e.ab_courant()), "ref": ref, "ref_nom": Produits.court(ref, e.ab_courant()),
		"ref_detenu": detenu(e, ref) and ref != "cc", "lignes": lignes,
		"frais": str(info_produit(pid).get("frais", "")), "frais_ref": str(info_produit(ref).get("frais", ""))}


## Contenu d'une carte du banquier (présentation D01-D07 ou nouvelle D08), prêt à afficher.
static func contenu(e: EtatPartie, id: String) -> Dictionary:
	var a := e.ab_courant()
	var v := variables(e)
	var c := {"kind": "banquier", "id": id, "source": "banque", "ab": a, "date": Dates.texte(a)}
	if id == "D08":
		var h: Dictionary = donnees()["heritage"]["D08"]
		c["titre"] = Format.gabarit(str(h["titre"]), v)
		c["texte"] = Format.gabarit(h["texte"], v)
		var tk := []
		for t in h["ticket"]:
			tk.append(Format.gabarit(str(t), v))
		c["ticket"] = tk
		c["heritage"] = true
		c["aine"] = str(v.get("aine", ""))
		c["montant"] = heritage_chiffres()["av"]
		c["comparaison_succession"] = bool(heritage_chiffres()["comparaison"])   # faux : ticket sans colonne « succession » (lot 12 D5)
		c["resume"] = Format.gabarit(str(h.get("resume", "")), v)
		c["choix"] = [{"id": "compris", "titre": "COMPRIS"}]
		c["mots"] = nb_mots(c["texte"])
		return c
	var pr: Dictionary = _pres(id)
	var cle_texte := "texte"
	if id == "D02" and e.joueur.livret < 3.0 * float(e.depenses()["total"]) and pr.has("texte_sans_coussin"):
		cle_texte = "texte_sans_coussin"
	if pr.has("texte_deja_vu") and e.banque.get("deja_vu", {}).has(id):
		cle_texte = "texte_deja_vu"
	c["texte"] = _remplir(pr[cle_texte], v, id)
	c["mots"] = nb_mots(c["texte"])
	c["note"] = str(donnees()["phrase_coussin"]) if pr.get("risque", false) and coussin_mois(e) < 3.0 else ""
	var tk2 := []
	for t in pr["ticket"]:
		tk2.append(_remplir(str(t), v, id))
	c["ticket"] = tk2
	c["ticket_succession"] = bool(pr.get("ticket_succession", false))
	if c["ticket_succession"]:
		c["ligne_enfant"] = Format.gabarit(pr["ligne_jumeaux"] if jumeaux(e) else pr["ligne_enfant"], v)
	c["plus"] = _remplir(str(pr.get("plus", "")), v, id)
	c["titre"] = Produits.nom(str(pr["produits"][0]), a).to_upper() if bool(pr.get("titre_auto", false)) else pr["titre"]   # lot 13-F (A3) : nom daté du produit à la date de la carte
	c["bouton"] = pr.get("bouton", "OUVRIR")
	c["produits"] = pr["produits"]
	c["couleur"] = couleur(pr["produits"][0])
	c["comparatif"] = comparatif(e, id)
	# « NOUVEAU PRODUIT · k sur 9 » : rang du produit dans la découverte
	c["rang"] = nb_decouverts(e) + pr["produits"].size()
	c["total"] = maxi(carnet(e).size(), int(c["rang"]))
	c["choix"] = [{"id": "ouvrir", "titre": pr.get("bouton", "OUVRIR")}, {"id": "plus_tard", "titre": "PAS MAINTENANT"}]
	return c


## Résolution d'une carte : la présentation est vue (le produit devient achetable), « Ouvrir » renvoie le produit.
static func resoudre(e: EtatPartie, id: String, choix_id: String) -> Dictionary:
	var b := e.banque
	b["presentes"][id] = e.m
	b["en_file"].erase(id)
	var r := {"choix": choix_id, "kind": "banquier", "id": id}
	if id == "D08":
		return r
	var produits: Array = _pres(id)["produits"]
	var vus: Array = produits_vus(e)
	for pid in produits:
		if not vus.has(pid):
			vus.append(pid)
	for pid in produits:
		if not b["nouveaux"].has(pid):
			b["nouveaux"].append(pid)
	if choix_id == "ouvrir":
		r["ouvrir"] = produits[0]
		# Lot 10d (N2) : PEA et SCPI n'ont pas de cours : pas de formulaire d'ordre prérempli (ouvrir sur la fiche)
		r["montant"] = montant_exemple(e, produits[0]) if a_un_ordre(str(produits[0])) else OUVRIR_FICHE
	return r


## « montant » rendu par une présentation quand la Banque doit s'ouvrir sur la fiche du produit, sans formulaire d'ordre.
const OUVRIR_FICHE := -2.0


## Le produit passe-t-il par le formulaire d'ordre commun (livret, PEL, emprunt, assurance-vie, titres cotés) ?
## PEA, SCPI et PEP ont leur propre bas de fiche (aucun cours : le formulaire commun ne sait pas les afficher).
static func a_un_ordre(pid: String) -> bool:
	return not str(info_produit(pid).get("type", "")) in ["pea", "scpi", "message"]


# =====================================================================
# Messages de la banque (sans pause : 13 §5.1) et héritage scripté
# =====================================================================

static func _message(e: EtatPartie, notifs: Array, titre: String, texte: String, persistant: bool, montant := 0.0) -> void:
	var n := {"type": "message", "source": "banque", "cls": "neutre", "titre": titre, "texte": texte, "persistant": persistant}
	if absf(montant) > 0.004:
		n["montant"] = montant
		n["cls"] = "gain" if montant > 0.0 else "perte"
	notifs.append(n)
	if persistant:
		var liste: Array = e.banque["messages"]
		liste.append({"m": e.m, "titre": titre, "texte": texte})
		while liste.size() > 5:
			liste.pop_front()


static func messages_du_mois(e: EtatPartie, notifs: Array) -> void:
	var a := e.ab_courant()
	var d: Dictionary = donnees()["messages"]
	var v := variables(e)
	var w := e.joueur
	for b in d["baisses_livret"]:
		if Dates.lire(b["d"]) != a:
			continue
		var base := w.livret if w.livret >= Produits.f(1000.0) else Produits.f(10000.0)
		var vals := {"depuis": b["depuis"], "ancien": taux_txt(float(b["ancien"])), "nouveau": taux_txt(float(b["nouveau"])),
			"inflation": v["inflation"], "base": ("vos " if w.livret >= Produits.f(1000.0) else "") + Format.entier(base, a),
			"perte": Format.entier(base * (float(b["ancien"]) - float(b["nouveau"])) / 100.0, a)}
		var t := Format.gabarit(d["baisse_texte"], vals)
		if not w.pel.is_empty() or not w.emprunts.is_empty():
			t += Format.gabarit(d["baisse_fixe"], v)
		_message(e, notifs, d["baisse_titre"], t, false)
	if Dates.lire(d["plafond"]["d"]) == a:
		_message(e, notifs, d["plafond"]["titre"], d["plafond"]["texte"], false)
	_messages_dates(e, notifs, d, v)
	_presentations_message(e, notifs)
	accueil_messages(e, notifs)
	var p04 := int(e.banque["presentes"].get("D04", -1))
	if p04 >= 0 and e.m == p04 + 1:
		_message(e, notifs, d["D04bis"]["titre"], d["D04bis"]["texte"], true)
	# Après le krach (mois suivant un événement « - » majeur), si le joueur a des placements en bourse
	for ev in e.evenements():
		if ev["type"] == "-" and Dates.lire(ev["d"]) + 1 == a and e.valeur_bourse(w) > Produits.EPS:
			var m0 := e.m - 2
			var v0 := 0.0
			for id in w.lignes:
				if Produits.est_or(str(id)):
					continue   # l'or reste hors du message de l'après-krach (lot 12, M3/M4)
				var p0 := e.cours(id, m0)
				v0 += w.qte(id) * (e.cours(id) if is_nan(p0) else p0)
			var x := (e.valeur_bourse(w) / v0 - 1.0) * 100.0 if v0 > 0.0 else 0.0
			var vals2 := v.duplicate()
			vals2["x"] = Format.nombre(absf(x), 0)
			_message(e, notifs, d["L17"]["titre"], Format.gabarit(d["L17"]["texte"], vals2), true)
	# Héritage de tante Odette (11 §1.7.4) : un seul versement, l'assurance-vie ; les témoins vivent la même vie
	var h: Dictionary = donnees().get("heritage", {})
	if h.has("av") and heritage_ab(e) == a:
		e.recevoir_tous(heritage_chiffres()["av"])
		e.journaliser(Format.gabarit(libelle("journal_heritage", "Héritage (assurance-vie)"), {"aine": aine_nom(e)}))
		_proposer(e, "D08", e.m, true)
	# Versements automatiques (11 §8) : proposition VP-A, plafond du Livret A relevé
	Versements.messages_du_mois(e, notifs, v)


## Messages datés du chapitre (banque.json > messages > datees, lot 10a bis) : notification sans pause à leur mois ; « si_parts »
## (alerte de la SCPI) seulement si le joueur détient des parts ; « produit » + « texte_long » = produit en mode message (PEP).
## Variables propres : {prix_revente} (valeur de revente d'une part) et {decote} (en % sous le prix d'achat).
static func _messages_dates(e: EtatPartie, notifs: Array, d: Dictionary, v: Dictionary) -> void:
	var a := e.ab_courant()
	var vals := v.duplicate()
	if Donnees.produit("scpi").has("parametres"):
		vals["prix_revente"] = Format.entier(Enveloppes.prix_revente(a), a)
		vals["decote"] = Format.nombre((1.0 - Enveloppes.prix_revente(a) / Enveloppes.prix_part()) * 100.0, 0)
	for x: Dictionary in d.get("datees", []):
		if Dates.lire(str(x["d"])) != a:
			continue
		if str(x.get("si_parts", "")) == "scpi" and Enveloppes.parts(e.joueur) < 1.0:
			continue
		var n := {"type": "message", "source": str(x.get("source", "banque")), "cls": "neutre", "titre": str(x["titre"]),
			"texte": Format.gabarit(str(x["texte"]), vals), "persistant": false}
		if x.has("produit"):
			n["produit"] = str(x["produit"])
		if x.has("texte_long"):
			n["long"] = str(x["texte_long"])
			n["texte_long"] = str(x["texte_long"])
		notifs.append(n)


## Présentations en mode « message » (BNP, docs/47 §5) : à leur mois (quand, relatif au début du chapitre), le produit entre dans
## les produits vus (donc achetable) par une notification sans pause ; jamais une fiche à boutons.
static func _presentations_message(e: EtatPartie, notifs: Array) -> void:
	var d := donnees()
	if d.has("declencheurs"):
		return
	var rel := e.m - debut_chapitre(e)
	for id in d["presentations"]:
		var p: Dictionary = d["presentations"][id]
		if str(p.get("mode", "")) != "message" or not p.has("quand") or e.banque["presentes"].has(id) or rel < int(p["quand"]):
			continue
		var vus := produits_vus(e)   # avant de marquer la présentation (produits_vus la relit depuis « presentes »)
		var nouveaux := false
		for pid in p["produits"]:
			if not vus.has(pid):
				nouveaux = true
		e.banque["presentes"][id] = e.m
		for pid in p["produits"]:
			if not vus.has(pid):
				vus.append(pid)
				e.banque["nouveaux"].append(pid)
		if nouveaux:
			notifs.append({"type": "message", "source": "banque", "cls": "neutre", "titre": str(p["titre"]), "texte": str(p["texte"]), "persistant": false,
				"produit": str(p["produits"][0]), "long": str(p.get("plus", "")), "texte_long": str(p.get("plus", ""))})

## Notification des dividendes du mois (lot 03, D4) : lignes = [{id, nom, net}] du joueur ; le détail nomme
## les 2 plus gros titres (« Elf 840 F, L'Oréal 120 F et 1 autre »). Quand tous les titres sont nommés, le
## total écrit est la somme des montants écrits (arrondis au franc, D6).
## nuls (03-R, D1) : titres détenus sans dividende cette année (ids) ; le texte se termine alors par
## dividendes_nul_ajout (« Peugeot : rien cette année. ») et le champ « nuls » les liste (toujours présent).
static func notif_dividendes(e: EtatPartie, lignes: Array, brut: float, impot: float, premier: bool, nuls: Array = []) -> Dictionary:
	var a := e.ab_courant()
	var d: Dictionary = donnees()["messages"]
	var tri := lignes.duplicate(true)
	tri.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return float(x["net"]) > float(z["net"]))
	var noms := []
	var total_ecrit := 0.0
	for i in mini(2, tri.size()):
		noms.append("%s %s" % [tri[i]["nom"], Format.entier(float(tri[i]["net"]), a)])
		total_ecrit += roundf(Format.en_devise(float(tri[i]["net"]), Format.devise(a)))
	var detail := " et ".join(PackedStringArray(noms)) if tri.size() <= 2 else ", ".join(PackedStringArray(noms))
	if tri.size() == 3:
		detail += str(d["dividendes_et_autre"])
	elif tri.size() > 3:
		detail += Format.gabarit(str(d["dividendes_et_autres"]), {"n": str(tri.size() - 2)})
	var net := brut - impot
	var montant_ecrit := Format.entier(net, a)
	if tri.size() <= 2:
		montant_ecrit = Format.entier(Format.vers_euros(total_ecrit, Format.devise(a)), a)
	var vals := {"montant": montant_ecrit, "detail": detail, "taux": taux_txt(float(Marche.impot(a)["cto"])),
		"mois": Dates.MOIS[Dates.mois(a) - 1]}
	var texte := Format.gabarit(str(d["dividendes_premier" if premier else "dividendes"]), vals)
	var liste_nuls := []
	for id in nuls:
		liste_nuls.append({"id": str(id), "nom": e.nom_ligne(str(id))})
	if not liste_nuls.is_empty():
		texte += Format.gabarit(str(d["dividendes_nul_ajout"]), {"noms": _noms_joints(e, nuls)})
	var sortie := []
	for l: Dictionary in lignes:
		sortie.append({"id": l["id"], "nom": l["nom"], "net": float(l["net"])})
	return {"type": "dividende", "source": "banque", "cls": "gain", "montant": net, "brut": brut, "impot": impot,
		"premier": premier, "lignes": sortie, "titre": str(d["dividendes_titre"]), "texte": texte, "nuls": liste_nuls}


## Ligne « dividende » de la fiche d'une action (03-R, D4, docs/22 §1 ; affichée en 03-I2) : "" si ce n'est pas
## une action ; « Dividendes reçus : 1 240 F » s'il en a déjà versé au joueur ; sinon la règle (mois de
## détachement, « si l'entreprise en distribue »), sans variante par titre (ne pas révéler l'avenir d'un titre).
static func texte_fiche_dividende(e: EtatPartie, id: String) -> String:
	var mo := e.mois_dividende(id)
	if mo <= 0:
		return ""
	var d: Dictionary = donnees()["messages"]
	var recus := e.dividendes_recus(id)
	if recus > 0.0:
		return Format.gabarit(str(d["fiche_dividendes_recus"]), {"montant": Format.entier(recus, e.ab_courant())})
	return Format.gabarit(str(d["fiche_dividende"]), {"mois": Dates.MOIS[mo - 1]})


## Noms courts joints par « et » (« Peugeot », « Peugeot et Elf »).
static func _noms_joints(e: EtatPartie, ids: Array) -> String:
	var noms := []
	for id in ids:
		noms.append(e.nom_ligne(str(id)))
	return " et ".join(PackedStringArray(noms))


## Titre détenu qui ne verse rien cette année (divNul), quand aucun autre titre ne verse : notification neutre,
## sans montant. autres (03-R, D1) : autres titres sans dividende le même mois, nommés avec le premier.
static func notif_dividende_nul(e: EtatPartie, id: String, autres: Array = []) -> Dictionary:
	var d: Dictionary = donnees()["messages"]
	return {"type": "dividende_nul", "source": "banque", "cls": "neutre", "id": id, "titre": str(d["dividendes_nul_titre"]),
		"texte": Format.gabarit(str(d["dividendes_nul"]), {"nom": _noms_joints(e, [id] + autres)})}


## Relevé de décembre (L21 et F02 fusionnés, 13 §3.4) : intérêts de l'année, frais de l'année, et depuis
## le début les frais payés plus les gains qu'ils auraient produits (jumeau sans frais, 11 §5.2 formule 7).
static func releve(e: EtatPartie) -> Dictionary:
	var a := e.ab_courant()
	var d: Dictionary = donnees()["messages"]
	var b := e.banque
	var interets := float(b.get("interets_annee", 0.0))
	var frais_annee := float(b.get("frais_annee", 0.0))
	var t := ""
	# 03-R (D2) : quatre cas, une phrase par cas (docs/22 §2) ; dividendes nets de l'année (lot 03)
	var dividendes := float(b.get("dividendes_annee", 0.0))
	var vals_div := {"dividendes": Format.entier(dividendes, a)}
	if interets > Produits.EPS:
		t = Format.gabarit(d["releve_interets"], {"interets": Format.entier(interets, a)})
		if dividendes > Produits.EPS:
			t += Format.gabarit(d["releve_dividendes"], vals_div)
	elif dividendes > Produits.EPS:
		t = Format.gabarit(d["releve_dividendes_sans_interets"], vals_div)
	else:
		t = d["releve_sans_interets"]
	# La 1re année avec dividendes, la phrase sur l'avoir fiscal (docs/21 K1)
	if dividendes > Produits.EPS:
		if not bool(b.get("avoir_fiscal_vu", false)):
			b["avoir_fiscal_vu"] = true
			t += Format.gabarit(d["releve_avoir_fiscal"], {"taux": taux_txt(float(Marche.impot(a)["cto"]))})
	if frais_annee > Produits.EPS:
		t += Format.gabarit(d["releve_frais"], {"frais_annee": Format.entier(frais_annee, a),
			"frais_total": Format.entier(e.frais_payes(), a), "manque": Format.entier(e.manque_a_gagner(), a)})
	elif e.frais_payes() <= Produits.EPS:
		t += d["releve_sans_frais"]
	var vers: Dictionary = b.get("versements_annee", {})
	t += Versements.texte_releve(e, vers)
	var n := {"type": "releve", "source": "banque", "cls": "gain" if interets > Produits.EPS or dividendes > Produits.EPS else "neutre",
		"titre": Format.gabarit(d["releve_titre"], {"annee": str(Dates.annee(a))}), "texte": t,
		"interets": interets, "frais_annee": frais_annee, "frais_total": e.frais_payes(), "manque": e.manque_a_gagner(),
		"versements_annee": vers.duplicate(true), "dividendes": dividendes}
	if interets > Produits.EPS:
		n["montant"] = interets
	b["interets_annee"] = 0.0
	b["dividendes_annee"] = 0.0
	b["frais_annee"] = 0.0
	b["versements_annee"] = {}
	return n


# =====================================================================
# Historique des pop-ups : titre et résumé d'une ligne d'une carte du banquier
# =====================================================================

static func titre_historique(c: Dictionary) -> String:
	if c.get("heritage", false):
		var an := str(c.get("aine", ""))
		if an != "":
			return an.substr(0, 1).to_upper() + an.substr(1) + " : l'assurance-vie"   # lot 13 : aîné tiré (jeton {aine})
		return libelle("titre_heritage", "L'héritage")
	var pids: Array = c.get("produits", [])
	var noms := []
	for pid in pids:
		noms.append(Produits.court(str(pid), int(c.get("ab", 0))))
	return libelle("presente", "Le banquier présente : ", int(c.get("ab", -1))) +", ".join(PackedStringArray(noms))


static func resume_historique(c: Dictionary) -> String:
	if c.get("heritage", false):
		return str(c.get("resume", ""))
	var tk: Array = c.get("ticket", [])
	if c.get("ticket_succession", false) and tk.size() >= 5:
		return "%s %s par succession, %s par assurance-vie" % [str(tk[0]).trim_suffix(" :"), tk[2], tk[4]]
	return joindre_ticket(tk)


## Ticket d'une ligne, sans flèche (F1-L) : « 12 600 F : + 945 F par an », mais « 300 F par mois pendant
## 4 ans : 19 400 F » (pas de second « : » quand le morceau suivant en porte déjà un).
static func joindre_ticket(tk: Array) -> String:
	var t := ""
	for x in tk:
		var s := str(x).strip_edges()
		if s == "":
			continue
		if t == "":
			t = s
		elif s.contains(":") or t.ends_with(":"):
			t += " " + s
		else:
			t += " : " + s
	return t


## Anciennes sauvegardes (avant F1-L) : « a → b » devient « a : b » dans le résumé et le contenu d'une entrée.
static func sans_fleche(s: String) -> String:
	return s.replace(" → ", " : ").replace("→", ":")


# =====================================================================
# Pédagogie des frais : les 3 piles sur 20 ans (13 §3.3, 11 §5.2-5.3)
# =====================================================================

## type : sicav | av | action. montant : somme investie (euros, frais compris). frais_achat : frais réellement
## payés à l'achat (courtage d'une action). a : date (devise et courtage). Renvoie les 3 valeurs à 20 ans.
static func piles(type: String, montant: float, a: int, frais_achat := -1.0) -> Dictionary:
	var fp: Dictionary = donnees()["frais_pedagogie"]
	var r := float(fp["r"])
	var n := int(fp["annees"])
	var p: Dictionary = fp.get(type, fp["sicav"])
	var sans := montant * pow(1.0 + r, n)
	var produit := 0.0
	var charge := 0.0
	var tout_de_suite := 0.0
	if type == "action":
		var fa := frais_achat if frais_achat >= 0.0 else Marche.frais_courtage(a, montant)
		tout_de_suite = fa
		var v2 := (montant - fa) * pow(1.0 + r, n)
		produit = v2 - Marche.frais_courtage(a, v2)
		var v3 := (montant - fa) * pow(1.0 + r - float(p["f3"]), n)
		charge = v3 - Marche.frais_courtage(a, v3)
	else:
		tout_de_suite = montant * float(p["e"])
		produit = montant * (1.0 - float(p["e"])) * pow(1.0 + r - float(p["f"]), n)
		charge = montant * (1.0 - float(p["e3"])) * pow(1.0 + r - float(p["f3"]), n)
	return {"type": type, "montant": montant, "sans": sans, "produit": produit, "charge": charge, "tout_de_suite": tout_de_suite,
		"cout_produit": sans - produit, "cout_charge": sans - charge, "nom3": p.get("nom3", "PLUS CHARGÉ"), "detail3": p.get("detail3", ""),
		"annees": n, "r": r}
