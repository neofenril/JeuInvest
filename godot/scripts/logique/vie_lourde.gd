class_name VieLourde
extends RefCounted
## Événements de vie « lourds » du monde (lot 13, vie complète ; docs/58 §5.4, M8) : le décès d'un parent (deux temps, trois cas de
## succession, note de transmission) et les signes visibles dans la rue (deuil, voiture cabossée). Logique pure, sans nœud.
## Données : data/evenements_vie.json (monde) > lourds > deces_parent, fusionné avec le fragment du chapitre (Donnees.vie).
## La SÉPARATION (docs/58 §5.4) n'est pas livrée dans ce lot (repli prévu par lot_13.md §9.2) : `signes_rue` renvoie toujours `separation` faux.
##
## Un décès est tiré par chapitre au plus, dans un flux propre (graine de vie), jamais dans deux chapitres de suite ni à moins de
## « ecart_vitrine_mois » mois d'une étape de marché à pause. Il entre au calendrier comme un coût (effet « cout », obsèques) marqué
## « lourd » : la mécanique de coût, de modale (Payer) et de témoins (R-MIROIR) est celle des autres événements de vie.


## Paramètres du décès d'un parent ({} si le monde n'en définit pas : le moteur ne tire rien).
static func params(e: EtatPartie) -> Dictionary:
	return (e.vie.get("lourds", {}) as Dictionary).get("deces_parent", {})


## Parents du profil : [{qui: "père"|"mère", an: année de naissance}], [] si le profil n'en a pas dans la donnée.
static func parents(e: EtatPartie) -> Array:
	return (params(e).get("parents", {}) as Dictionary).get(e.profil, [])


## État des parents : vivants (indices), mois du décès ; créé au premier besoin et sauvegardé (e.foyer).
static func etat(e: EtatPartie) -> Dictionary:
	if not e.foyer.has("parents"):
		var n := parents(e).size()
		e.foyer["parents"] = {"vivants": range(n), "deces": []}
	return e.foyer["parents"]


static func _mortalite(p: Dictionary, age: int) -> float:
	for t: Array in p.get("mortalite", []):
		if age < int(t[0]):
			return float(t[1])
	return 0.0


## Événements du chapitre (mois absolus m0 à m1, id du chapitre) : au plus un décès. Flux propre : aucun tirage existant ne bouge.
static func tirer(e: EtatPartie, m0: int, m1: int, chap: String) -> Array:
	var p := params(e)
	var liste := parents(e)
	if p.is_empty() or liste.is_empty() or m1 <= m0:
		return []
	var ids: Array = []
	for c: Dictionary in Donnees.chapitres(true):
		ids.append(str(c["id"]))
	var i := ids.find(chap)
	if i > 0 and str(e.foyer.get("lourd_chap", "")) == str(ids[i - 1]):
		return []   # jamais deux chapitres de suite
	var rng := Hasard.new(e.graine_vie * 37 + 9001 + int(chap))
	var st := etat(e)
	var vivants: Array = (st["vivants"] as Array).duplicate()
	if vivants.is_empty():
		return []
	var annee0 := Dates.annee(e.ab_de(m0))
	var annee1 := Dates.annee(e.ab_de(m1))
	for an in range(annee0, annee1 + 1):
		for k in vivants:
			var age := an - int((liste[int(k)] as Dictionary)["an"])
			var u := rng.u()
			var u_mois := rng.u()
			var u_cas := rng.u()
			if u >= _mortalite(p, age):
				continue
			var mois := (an - Dates.annee(e.ab_de(0))) * 12 + int(u_mois * 12.0) - (Dates.mois(e.ab_de(0)) - 1)
			mois = _eviter_vitrine(e, clampi(mois, m0, m1), m1, int(p.get("ecart_vitrine_mois", 6)))
			if mois < m0 + int(p.get("apres_depart_mois", 3)) or mois > m1:
				return []
			var premier := vivants.size() > 1
			var cas := "premier"
			if not premier:
				var cum := 0.0
				cas = "c"
				for c in ["a", "b", "c"]:
					cum += float((p["cas"] as Dictionary)[c])
					if u_cas < cum:
						cas = c
						break
			e.foyer["lourd_chap"] = chap
			return [{"m": mois, "type": "deces_parent", "M": float(p["obseques_M"]), "lourd": true, "parent": int(k), "age": age, "cas": cas, "force": true}]
	return []


## Décale le mois d'au plus « m1 » pour rester à plus de « ecart » mois de toute étape de marché à pause (type « - »).
static func _eviter_vitrine(e: EtatPartie, mois: int, m1: int, ecart: int) -> int:
	for essai in 24:
		var gene := false
		for ev in e.evenements():
			if str(ev["type"]) == "-" and absi(Dates.lire(str(ev["d"])) - e.mk.ab_debut - mois) < ecart:
				gene = true
		if not gene:
			return mois
		mois += 1
	return m1 + 1


## Texte, titre d'un décès (cas : premier | a | b | c) ; jetons {Parent}, {parent_survivant}, {age}.
static func _jetons(e: EtatPartie, ev: Dictionary) -> Dictionary:
	var liste := parents(e)
	var mort: Dictionary = liste[int(ev["parent"])]
	var autre := ""
	for i in liste.size():
		if i != int(ev["parent"]):
			autre = str((liste[i] as Dictionary)["qui"])
	return {"Parent": "Votre " + str(mort["qui"]), "parent": "votre " + str(mort["qui"]), "Parent_survivant": "Votre " + autre if autre != "" else "",
		"parent_survivant": "votre " + autre if autre != "" else "", "age": str(ev.get("age", ""))}


static func texte(e: EtatPartie, ev: Dictionary) -> String:
	var t := str((params(e).get("textes", {}) as Dictionary).get(str(ev["cas"]), ""))
	return Gabarits.rendre(Format.gabarit(t, _jetons(e, ev)), Gabarits.contexte(e))


static func titre(e: EtatPartie, ev: Dictionary) -> String:
	return str(params(e).get("titre", "Un deuil"))


## À l'entrée du mois du décès (appelé par EtatPartie._declencher_vie) : état des parents, rentrées à venir (tous les portefeuilles : R-MIROIR).
static func apres_declenchement(e: EtatPartie, ev: Dictionary) -> void:
	var st := etat(e)
	(st["vivants"] as Array).erase(int(ev["parent"]))
	(st["deces"] as Array).append(e.m)
	var p := params(e)
	var sal := e.salaire_base
	var rentrees: Array = e.foyer.get("rentrees", [])
	var cas := str(ev["cas"])
	if cas == "premier":
		pass
	elif cas == "a":
		rentrees.append(_rentree(e, p, "a", e.m + 1))
	elif cas == "b":
		rentrees.append(_rentree(e, p, "b", e.m + int(p["cas_b_mois"])))
	else:
		var rng := Hasard.new(e.graine_vie * 41 + 9007 + e.m)
		var d: Array = p["cas_c_mois"]
		rentrees.append(_rentree(e, p, "c", e.m + int(d[0]) + int(rng.u() * float(int(d[1]) - int(d[0]) + 1))))
	e.foyer["rentrees"] = rentrees
	ev["note"] = note_transmission(e, ev)
	ev["salaire"] = sal


static func _rentree(e: EtatPartie, p: Dictionary, cas: String, mois: int) -> Dictionary:
	var rng := Hasard.new(e.graine_vie * 43 + 9011 + mois)
	var bornes: Array = (p["gain_M"] as Dictionary)[cas]
	return {"m": mois, "M": lerpf(float(bornes[0]), float(bornes[1]), rng.u()), "cas": cas}


## Rentrées différées (assurance-vie du parent, succession, vente de la maison) : une notification sans pause, versée à tous.
static func rentrees_du_mois(e: EtatPartie, notifs: Array) -> void:
	var rentrees: Array = e.foyer.get("rentrees", [])
	if rentrees.is_empty():
		return
	var restantes: Array = []
	for r: Dictionary in rentrees:
		if int(r["m"]) > e.m:
			restantes.append(r)
			continue
		var montant := float(r["M"]) * e.salaire_base
		e.recevoir_tous(montant)
		e.journaliser(str(params(e).get("journal_rentree", "Rentrée d'une succession")))
		var t := str((params(e).get("textes_rentree", {}) as Dictionary).get(str(r["cas"]), ""))
		notifs.append({"type": "vie", "source": "maison", "cls": "gain", "picto": "billet", "montant": montant,
			"titre": str(params(e).get("titre_rentree", "Une succession")), "texte": Gabarits.rendre(Format.gabarit(t, {"montant": Format.entier(montant, e.ab_courant())}), Gabarits.contexte(e))})
	e.foyer["rentrees"] = restantes


## Note de transmission du banquier, en deux temps (docs/58 §5.4) : « ce qui aurait aidé », puis « et chez vous ? » selon la situation.
static func note_transmission(e: EtatPartie, ev: Dictionary) -> String:
	var p := params(e)
	var notes: Dictionary = p.get("notes", {})
	var aide := str(notes.get("aide", ""))
	var marie := bool(e.foyer.get("marie", false)) or bool(e.config_depart.get("marie", false))
	var av := Banquier.detenu(e, "av")
	var cle := ("marie" if marie else "concubin") + ("_av" if av else "_sans_av")
	var chez := str((notes.get("chez_vous", {}) as Dictionary).get(cle, ""))
	var premier := str(ev["cas"]) == "premier"
	var out := (aide + " " if premier else "") + chez
	return Gabarits.rendre(out.strip_edges(), Gabarits.contexte(e))


## Jeton {donateur} (donation de 1999) : « vos parents » / « votre mère » / « votre père » ; "" si les deux sont décédés.
static func donateur(e: EtatPartie) -> String:
	var liste := parents(e)
	if liste.is_empty():
		return "vos parents"
	var vivants: Array = etat(e)["vivants"]
	if vivants.is_empty():
		return ""
	if vivants.size() == liste.size():
		return "vos parents"
	return "votre " + str((liste[int(vivants[0])] as Dictionary)["qui"])


## Signes visibles dans la rue au mois ab (docs/59 §2.3, §3.7) : { deuil, voiture_cabossee, separation }.
## deuil : 12 mois après un décès ; voiture cabossée : 12 mois après l'accrochage ; séparation : non livrée (toujours faux).
static func signes_rue(e: EtatPartie, ab: int) -> Dictionary:
	var out := {"deuil": false, "voiture_cabossee": false, "separation": false}
	for ev: Dictionary in e.calendrier:
		if not bool(ev.get("declenche", false)):
			continue
		var d := ab - e.ab_de(int(ev["m"]))
		if d < 0 or d >= 12:
			continue
		if str(ev["type"]) == "deces_parent":
			out["deuil"] = true
		elif str(ev["type"]) == "accrochage":
			out["voiture_cabossee"] = true
	return out


## Mois « sobre » : aucune bulle de voisin ce mois-ci ni le suivant (décès).
static func sobre(e: EtatPartie, ab: int) -> bool:
	for ev: Dictionary in e.calendrier:
		if str(ev["type"]) == "deces_parent" and bool(ev.get("declenche", false)) and (ab == e.ab_de(int(ev["m"])) or ab == e.ab_de(int(ev["m"])) + 1):
			return true
	return false
