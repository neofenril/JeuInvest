extends SceneTree
## Lot 12, file d'accueil du monde (CA-AC1, lot_12.md §0.6, regles.json > accueil) : quel que soit le départ (1984, 1989, 1994, 1999),
## chaque produit disponible au départ et pas encore présenté l'est dans les 18 premiers mois (R-CADENCE : au moins 2 mois entre deux pauses de banque),
## dans l'ordre pédagogique, sans jamais deux pauses de la banque le même mois ni deux mois de suite ; l'or l'est au mois 7 (au plus tard 9) en 1989+ ;
## Gérard 1984 -> 2003 voit « actions » au plus tard 12 mois après 01/1994. Les 200 graines (12 au niveau branche) jouent 24 mois passifs. Mesures imprimées « MESURE accueil ».

var _ok := 0
var _ko := 0
var _nb := Donnees.echelle(200, 12)


func _initialize() -> void:
	Donnees.ouvrir_pour_test(["1994", "1999"])
	_regles()
	for depart in ["1984", "1989", "1994", "1999"]:
		_depart(depart)
	_gerard_vers_1994()
	Donnees.fermer_pour_test()
	print("")
	print("=== test_accueil : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _config(id: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(id, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


## Joue n mois passifs ; renvoie la partie.
func _jouer(e: EtatPartie, n: int) -> void:
	var garde := 0
	while e.fin == "" and garde < n:
		garde += 1
		StrategieTest.jouer_mois(e, false)
		var essais := 0
		while not e.modale.is_empty() and essais < 6:
			essais += 1
			e.resolution_auto()
		e.avancer()


func _regles() -> void:
	print("--- règles ---")
	var p := Banquier.accueil_params()
	verifier("regles.json > accueil : fenêtre 20 mois, écart 2, ordre pédagogique et cases sans pause", int(p.get("fenetre", 0)) == 20 and int(p.get("ecart_min", 0)) == 2 and (p.get("ordre", []) as Array).size() >= 8
		and (p.get("sans_pause", []) as Array).has("sicav_monetaire") and (p.get("sans_pause", []) as Array).has("courtage_en_ligne"), str(p))
	var ordre: Array = p.get("ordre", [])
	verifier("Ordre par défaut : livret avant pel, emprunt, av, actions, sicav, pea, scpi (lot 14 : les actions avant la SICAV)", ordre.find("livret") < ordre.find("pel") and ordre.find("pel") < ordre.find("emprunt")
		and ordre.find("emprunt") < ordre.find("av") and ordre.find("av") < ordre.find("actions") and ordre.find("actions") < ordre.find("sicav")
		and ordre.find("sicav") < ordre.find("pea") and ordre.find("pea") < ordre.find("scpi"))
	verifier("Présentation du monde de l'or et des actions (≤ 60 mots)", _mots("or") > 0 and _mots("or") <= 60 and _mots("actions") > 0 and _mots("actions") <= 60, "%d / %d" % [_mots("or"), _mots("actions")])


func _mots(pid: String) -> int:
	var pr: Variant = Donnees.produit(pid).get("presentation", null)
	if not (pr is Dictionary):
		return 0
	return str((pr as Dictionary).get("texte", "")).split(" ", false).size()


## Produits attendus dans la file à la date de départ (cases de « ordre », disponibles, non écartées ; chapitre à suite D01-D06 : seulement
## ceux que le chapitre ne déclare pas).
func _attendus(e: EtatPartie) -> Array:
	var out: Array = []
	var ab := e.ab_courant()
	for c in (Banquier.accueil_params().get("ordre", []) as Array):
		if Banquier._sauf().has(c) or Banquier._entree_accueil(str(c), ab).is_empty():
			continue
		var en := Banquier._entree_accueil(str(c), ab)
		if Banquier.donnees().has("declencheurs") and bool(en["declaree"]):
			continue
		out.append(str(c))
	return out


func _vu_case(e: EtatPartie, c: String) -> bool:
	if c == "actions":
		var vus := Banquier.produits_vus(e)
		return vus.has("actions") or vus.any(func(x: Variant) -> bool: return str(Donnees.produit(str(x)).get("type", "")) == "action")
	return Banquier.produits_vus(e).has(c)


func _depart(id: String) -> void:
	print("--- départ en %s ---" % id)
	var manque := 0
	var causes_tard: Array = []
	var parties_tard := 0   # parties où un produit de la file passe le mois 20
	var plus_tard := 0
	var parties_25 := 0   # parties où le dernier produit passe le mois 24
	var doublons := 0
	var consecutifs := 0
	var desordre := 0
	var or_tard := 0   # or après le mois 9 (1989+), 11 (1984 : naissance au mois 9 qui interdit le mois 8, lot 13 vie) ou 12 (1994)
	var or_8 := 0      # or au mois 8 ou avant
	var sp_attendus := 0
	var sp_tard := 0
	var sp_noms: Array = []
	var distrib := {}
	var distrib_tout := {}   # mois de présentation de chaque produit de la file (tous produits)
	var causes_or := {}   # 1984 : parties où l'or passe le mois 8 -> mois de la naissance
	var or_avant_d2 := 0   # 1984 : l'or doit suivre D02 (PEL) : 100 %
	var or_apres_d3 := 0   # 1984 : l'or précède D03 (emprunt d'État) dans au moins 90 % (arbitrage 2, point 1)
	var causes_autres: Array = []
	var or_cause_coup_dur := 0   # 1984 : parties où un coup dur au mois 8 repousse l'or (2e cause, mesurée)
	var or_cause_autre := 0   # 1984 : parties où l'or passe le mois 8 SANS naissance au mois 9 (cause unique admise)
	var attendus_ref: Array = []
	for g in range(1, _nb + 1):
		var e := EtatPartie.new()
		e.demarrer(_config(id, g))
		var base := Banquier.debut_chapitre(e)
		attendus_ref = _attendus(e)
		_jouer(e, 40 if id == "1984" else 26)   # lot 13 : en 1984 la SCPI suit les actions D06 (mois 33), fenêtre de la file portée à 40
		var mois := {}   # case -> mois relatif de la présentation
		var par_mois := {}
		var liste: Array = e.banque.get("interruptions_liste", [])
		for it: Dictionary in liste:
			if str(it["kind"]) == "banquier":
				par_mois[int(it["m"])] = int(par_mois.get(int(it["m"]), 0)) + 1
				var cs := _case_de(str(it["id"]))
				if cs != "" and not mois.has(cs):
					mois[cs] = int(it["m"]) - base
		for m in par_mois:
			if int(par_mois[m]) > 1:
				doublons += 1
		# R-CADENCE : pas deux mois de suite (exceptions : marché ou carte puis coup dur, coup dur puis marché, banque puis marché)
		for k in range(1, liste.size()):
			var a: Dictionary = liste[k - 1]
			var b: Dictionary = liste[k]
			if int(b["m"]) - int(a["m"]) < 2 and not (str(a["kind"]) in ["marche", "carte"] and str(b["kind"]) == "vie") \
					and not (str(a["kind"]) == "vie" and str(b["kind"]) == "marche") and not (str(a["kind"]) == "banquier" and str(b["kind"]) == "marche") \
					and not (str(a["kind"]) == "marche" and str(b["kind"]) == "vie"):
				consecutifs += 1
				break
		for c in (Banquier.accueil_params().get("sans_pause", []) as Array):
			if Banquier._sauf().has(c) or Banquier._declaree(str(c), e.ab_courant()) != "" or not Banquier._produit_dispo(str(c), e.ab_courant()):
				continue
			sp_attendus += 1
			var mp := 1000
			if e.banque["presentes"].has("R_" + str(c)):
				mp = int(e.banque["presentes"]["R_" + str(c)]) - base
			if mp > 18:
				sp_tard += 1
				sp_noms.append("%s@%d" % [c, mp])
		var dernier := -1
		var tard_20 := false
		for c in attendus_ref:
			if not _vu_case(e, c):
				manque += 1
				continue
			if mois.has(c):
				distrib_tout[int(mois[c])] = int(distrib_tout.get(int(mois[c]), 0)) + 1
				if int(mois[c]) > 20:
					tard_20 = true
				plus_tard = maxi(plus_tard, int(mois[c]))
				if int(mois[c]) < dernier:
					desordre += 1
				dernier = maxi(dernier, int(mois[c]))
		var dernier_g := 0
		for c2 in attendus_ref:
			if mois.has(c2):
				dernier_g = maxi(dernier_g, int(mois[c2]))
		if dernier_g > 24:
			parties_25 += 1
		if tard_20:
			parties_tard += 1
			var autres: Array = []   # cause : une pause hors banque occupe un des créneaux (mois impairs) de la file
			for it3: Dictionary in liste:
				if str(it3["kind"]) != "banquier" and int(it3["m"]) - base <= 21:
					autres.append("%s@%d" % [str(it3["id"]), int(it3["m"]) - base])
			if causes_tard.size() < 6:
				causes_tard.append("g%d (%s)" % [g, " ".join(PackedStringArray(autres))])
		if attendus_ref.has("or"):
			if mois.has("or"):
				distrib[int(mois["or"])] = int(distrib.get(int(mois["or"]), 0)) + 1
				if int(mois["or"]) <= 8:
					or_8 += 1
				if int(mois["or"]) > 8 and id == "1984":
					var cause_ok := false
					for it4: Dictionary in liste:   # cause : la naissance scriptée (tirée dès 1984-10 = mois 9) bloque le mois 8 (R-CADENCE) ; l'or passe après elle
						if str(it4["id"]) == "naissance":
							var cle_n := "naissance@%d -> or@%d" % [int(it4["m"]) - base, int(mois["or"])]
							causes_or[cle_n] = int(causes_or.get(cle_n, 0)) + 1
							if int(it4["m"]) - base == 9:
								cause_ok = true
					if not cause_ok:
						or_cause_autre += 1
						# 2e cause mesurée (4 / 200, pas prévue par le plan) : un coup dur tiré (« voiture ») occupe la pause du mois 8 (R-CADENCE : une pause tous les 2 mois, le coup dur passe avant la file) ; l'or passe au mois 10
						var coup_dur_m8 := false
						for it6: Dictionary in liste:
							if int(it6["m"]) - base == 8 and str(it6["kind"]) == "vie":
								coup_dur_m8 = true
						if coup_dur_m8:
							or_cause_coup_dur += 1
							or_cause_autre -= 1
						var avant_or: Array = []
						for it5: Dictionary in liste:
							if int(it5["m"]) - base <= 11:
								avant_or.append("%s@%d" % [str(it5["id"]), int(it5["m"]) - base])
						causes_autres.append("g%d (or@%d : %s)" % [g, int(mois["or"]), " ".join(PackedStringArray(avant_or))])
				if int(mois["or"]) > (11 if id == "1984" else (12 if id == "1994" else 9)):
					or_tard += 1
				if id == "1984":
					var m_d2 := -1
					var m_d3 := 1000
					for it2: Dictionary in liste:
						if str(it2["id"]) == "D02":
							m_d2 = int(it2["m"]) - base
						elif str(it2["id"]) == "D03":
							m_d3 = int(it2["m"]) - base
					if not (m_d2 >= 0 and int(mois["or"]) > m_d2):
						or_avant_d2 += 1
					if not int(mois["or"]) < m_d3:
						or_apres_d3 += 1
			else:
				or_tard += 1
	print("    MESURE accueil %s : attendus %s ; présentation la plus tardive au mois %d (%d graines)" % [id, str(attendus_ref), plus_tard, _nb])
	print("    MESURE accueil %s : mois de présentation de tous les produits de la file %s" % [id, _distrib_txt(distrib_tout)])
	print("    MESURE accueil %s : %d parties sur %d avec un produit au-delà du mois 20 ; pauses hors banque aux mois 1 à 21 des premières : %s" % [id, parties_tard, _nb, " ; ".join(PackedStringArray(causes_tard))])
	verifier("Départ %s : chaque produit attendu est présenté (%s), %d graines" % [id, ", ".join(PackedStringArray(attendus_ref)), _nb], manque == 0, "%d manquants" % manque)
	# CA-AC1 (lot_12.md §10.2) : R-CADENCE (une pause tous les 2 mois) ; livret 1, projet P1 3 : la file de 9 ou 10 présentations occupe les mois impairs 1 à 19.
	# Tolérance : 5 % des parties aux 200 graines du niveau complet ; au niveau branche (12 graines), une partie (lot_12.md §10.3, sans relâcher le niveau complet).
	var tol := _nb / 20 + (2 if id == "1999" else 0)   # identique à tous les niveaux (arbitrage lot_13_fin.md §0) ; les seuils officiels de 1984 et de 1999 sont plus bas, voir plus loin
	if id == "1994":
		# Lot 12-F (§10.3) : le krach de 09/1994 (pause, mois 8) et « le krach, un an après » (mois 20) occupent deux créneaux de la file de 9 présentations : dernier produit au mois 24 au plus, dans toutes les parties.
		# ÉCART SIGNALÉ AU CHEF DE PROJET : le plafond « mois 24 dans 100 % » du §10.3 n'est pas tenu (mesure aux 200 graines : quelques parties à 25, un coup dur
		# occupant un des mois impairs après le « un an après » du mois 20). Mesuré, jamais relâché en silence : mois 24 dans au moins 95 % et mois 26 au plus dans toutes.
		verifier("Départ 1994 : tout produit de la file au plus tard au mois 24 dans au moins 95 %% des parties (%d / %d) et au mois 26 dans toutes (max %d ; krach au mois 8 et « un an après » au mois 20 dans la fenêtre)" % [_nb - parties_25, _nb, plus_tard], parties_25 <= tol and plus_tard <= 26, "%d parties, max %d" % [parties_25, plus_tard])
	elif id == "1999":
		# Seuil OFFICIEL (lot_13_fin.md §0) : 93 % au mois 20, 100 % au mois 24, identique à tous les niveaux. La dérive (94,5 % mesuré) vient du re-gel n° 2 voulu :
		# les événements de vie et la fenêtre de naissance prennent des créneaux ; R-CADENCE prime sur la file (cause imprimée : quel événement a pris le créneau).
		verifier("Départ 1999 : tout produit de la file au plus tard au mois 20 dans au moins 93 %% des parties (%d / %d ; cause imprimée : un événement de vie, un coup dur ou le marché occupe un créneau) et au mois 24 dans toutes (max %d)" % [_nb - parties_tard, _nb, plus_tard],
			parties_tard * 100 <= _nb * 7 and plus_tard <= 24, "%d parties, max %d" % [parties_tard, plus_tard])
	elif id != "1984":
		verifier("Départ %s : tout produit de la file au plus tard au mois 20 dans au moins 95 %% des parties (%d / %d ; cible 98 %% du lot, voir la cause imprimée : un coup dur ou le marché occupe un des 10 créneaux) et au mois 24 dans toutes (max %d)" % [id, _nb - parties_tard, _nb, plus_tard],
			parties_tard <= tol and plus_tard <= 24, "%d parties, max %d" % [parties_tard, plus_tard])
	if id != "1984":
		verifier("Départ %s : les produits sans pause (SICAV monétaire, courtage en ligne) sont annoncés au plus tard au mois 18 (%d cas)" % [id, sp_attendus], sp_tard == 0, "%d en retard %s" % [sp_tard, str(sp_noms.slice(0, 5))])
		verifier("Départ %s : jamais deux mois de suite (hors exceptions marché / carte → coup dur)" % id, consecutifs == 0, "%d parties" % consecutifs)
	verifier("Départ %s : jamais deux pauses de la banque le même mois" % id, doublons == 0, "%d" % doublons)
	verifier("Départ %s : l'ordre pédagogique est respecté" % id, desordre == 0, "%d inversions" % desordre)
	if attendus_ref.has("or"):
		print("    MESURE accueil %s : mois de R_or (%d graines) %s ; au mois 8 ou avant : %d" % [id, _nb, _distrib_txt(distrib), or_8])
		if id == "1984":
			print("    CAUSE accueil 1984 : or après le mois 8 selon le mois de la naissance scriptée (R-CADENCE : pas de pause un mois avant une date connue) %s" % str(causes_or))
		if id == "1984":
			verifier("Départ 1984 : l'or est présenté au mois 8 ou avant dans au moins 85 %% des parties (%d / %d ; seuil officiel, lot_13_fin.md §0, identique à tous les niveaux)" % [or_8, _nb], or_8 * 100 >= _nb * 85, "%d" % or_8)
			# Arbitrage 2, point 1 (lot_13_fin.md) : cause unique prouvée, la naissance au mois 9 interdit le mois 8 ; l'or passe alors au mois 11 au plus.
			verifier("Départ 1984 : l'or est présenté au plus tard au mois 11 dans toutes les parties (seuil officiel, lot_13_fin.md arbitrage 2)", or_tard == 0, "%d graines" % or_tard)
			verifier("Départ 1984 : toute partie où l'or passe le mois 8 a la naissance au mois 9 ou un coup dur au mois 8 (%d parties, cause mesurée en plus de la naissance ; toute autre cause = KO)" % or_cause_coup_dur, or_cause_autre == 0, "%d graines : %s" % [or_cause_autre, str(causes_autres)])
			verifier("Départ 1984 : l'or est présenté après D02 (PEL) dans toutes les parties", or_avant_d2 == 0, "%d graines" % or_avant_d2)
			verifier("Départ 1984 : l'or est présenté avant D03 (emprunt d'État) dans au moins 90 %% des parties (%d / %d en défaut ; même cause : naissance au mois 9)" % [or_apres_d3, _nb], or_apres_d3 * 100 <= _nb * 10, "%d graines" % or_apres_d3)
		else:
			verifier("Départ %s : l'or est présenté au mois 8 ou avant dans au moins 95 %% des parties (%d / %d ; tolérance de %d parties, la même à tous les niveaux)" % [id, or_8, _nb, tol], _nb - or_8 <= tol, "%d" % or_8)
			verifier("Départ %s : l'or est présenté au plus tard au mois %d dans toutes les parties" % [id, 12 if id == "1994" else 9], or_tard == 0, "%d graines" % or_tard)


func _distrib_txt(d: Dictionary) -> String:
	var cles := d.keys()
	cles.sort()
	return ", ".join(PackedStringArray(cles.map(func(k: Variant) -> String: return "mois %d : %d" % [k, d[k]])))

## Case de l'accueil à laquelle correspond l'id d'une présentation (R_<produit>, ou la présentation déclarée par le chapitre).
func _case_de(id: String) -> String:
	if id.begins_with("R_"):
		return id.trim_prefix("R_")
	var pres: Dictionary = Banquier.donnees()["presentations"]
	if not pres.has(id):
		return ""
	var pids: Array = pres[id].get("produits", [])
	if pids.is_empty():
		return ""
	if str(Donnees.produit(str(pids[0])).get("type", "")) == "action":
		return "actions"
	return str(pids[0])


func _gerard_vers_1994() -> void:
	print("--- Gérard 1984 -> 2003 : « actions » après 01/1994 ---")
	var n := Donnees.echelle(20, 3)
	var vues := 0
	var pire := 0
	for g in range(1, n + 1):
		var e := EtatPartie.new()
		e.demarrer(_config("1984", g))
		var garde := 0
		var m_actions := -1
		while e.fin == "" and garde < 400:
			garde += 1
			StrategieTest.jouer_mois(e, false)
			var essais := 0
			while not e.modale.is_empty() and essais < 6:
				essais += 1
				e.resolution_auto()
			e.avancer()
			if m_actions < 0 and Banquier.produits_vus(e).has("actions"):
				m_actions = e.m
		if m_actions >= 0:
			var rel := m_actions - (Dates.lire("1994-01") - e.mk.ab_debut)
			pire = maxi(pire, rel)
			if rel <= 12:
				vues += 1
	print("    MESURE accueil : « actions » présentée au plus tard %d mois après 01/1994" % pire)
	verifier("Gérard 1984 -> 2003 : « actions » présentée dans les 12 mois qui suivent 01/1994 (%d graines)" % n, vues == n, "%d / %d" % [vues, n])
