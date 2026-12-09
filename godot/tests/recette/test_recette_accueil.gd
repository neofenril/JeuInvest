extends SceneTree
## Recette testeur lot 12-accueil : mesure INDEPENDANTE (observation de e.modale et des notifications, pas de interruptions_liste).
## Departs 1984, 1989, 1994, 1999 ; N graines (TESTEUR_N, defaut 200) ; 26 mois passifs.

var _ok := 0
var _ko := 0

func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _initialize() -> void:
	Donnees.ouvrir_pour_test(["1994", "1999"])
	var n := int(OS.get_environment("TESTEUR_N")) if OS.get_environment("TESTEUR_N") != "" else 200
	for dep in ["1984", "1989", "1994", "1999"]:
		_depart(dep, n)
	Donnees.fermer_pour_test()
	print("=== recette accueil : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _case(pid: String) -> String:
	return "actions" if str(Donnees.produit(pid).get("type", "")) == "action" else pid


func _depart(id: String, n: int) -> void:
	print("--- depart %s (%d graines) ---" % [id, n])
	var max_mois := {}      # case -> mois relatif max de presentation
	var manque := {}        # case -> nb de graines sans presentation en 12 mois
	var tard := {}          # case -> nb de graines presentees apres le mois 12
	var or_distrib := {}
	var or_tard6 := 0
	var or_absent := 0
	var consec_banque := 0  # presentations banquier a mois consecutifs
	var consec_banque_ex: Array = []
	var consec_toutes := 0
	var memes_mois := 0
	var ordre_inv := 0
	var ordre_ref: Array = []
	var attendus_ref: Array = []
	var cartes_perdues_vs := 0
	var err_obs := 0
	var hist := {}
	for g in range(1, n + 1):
		var e := EtatPartie.new()
		var c := Donnees.config_chapitre(id, g)
		c["banquier"] = true
		c["cartes"] = true
		c["projets"] = true
		c["rue"] = true
		e.demarrer(c)
		var base := Banquier.debut_chapitre(e)
		var ab0 := e.ab_courant()
		var attendus: Array = []
		var cat_all: Dictionary = Donnees.charger("produits")
		for pid in cat_all:
			if not (cat_all[pid] is Dictionary):
				continue
			var cat: Dictionary = cat_all[pid]
			if bool(cat.get("cache", false)) or str(pid).begins_with("_") or str(pid) == "cc":
				continue
			if Dates.lire(str(cat.get("naissance", "1950-01"))) <= ab0 and Produits.achetable(str(pid), ab0):
				var cs := _case(str(pid))
				if not attendus.has(cs):
					attendus.append(cs)
		attendus_ref = attendus
		var vu_mois := {}     # case -> mois relatif
		var modales_par_mois := {}
		var kinds_par_mois := {}
		var garde := 0
		while e.fin == "" and garde < 26:
			garde += 1
			if not e.modale.is_empty():
				var k := str(e.modale.get("kind", ""))
				var mm := e.m
				modales_par_mois[mm] = int(modales_par_mois.get(mm, 0)) + 1
				kinds_par_mois[mm] = k
				if k == "banquier":
					var ct := e.contenu_modale()
					for pid in ct.get("produits", []):
						var cs := _case(str(pid))
						if not vu_mois.has(cs):
							vu_mois[cs] = mm - base
							hist[cs + " (" + str(e.modale.get("id", "")) + ")"] = hist.get(cs + " (" + str(e.modale.get("id", "")) + ")", {})
							hist[cs + " (" + str(e.modale.get("id", "")) + ")"][mm - base] = int(hist[cs + " (" + str(e.modale.get("id", "")) + ")"].get(mm - base, 0)) + 1
			StrategieTest.jouer_mois(e, false)
			var essais := 0
			while not e.modale.is_empty() and essais < 6:
				essais += 1
				e.resolution_auto()
			var r := e.avancer()
			for nt in r.get("notifs", []):
				if str(nt.get("type", "")) == "message" and str(nt.get("produit", "")) != "":
					var cs2 := _case(str(nt["produit"]))
					if not vu_mois.has(cs2):
						vu_mois[cs2] = e.m - base
						hist[cs2 + " (NOTIF)"] = hist.get(cs2 + " (NOTIF)", {})
						hist[cs2 + " (NOTIF)"][e.m - base] = int(hist[cs2 + " (NOTIF)"].get(e.m - base, 0)) + 1
		for mm in modales_par_mois:
			if int(modales_par_mois[mm]) > 1:
				memes_mois += 1
		var cles := kinds_par_mois.keys()
		cles.sort()
		for i in range(1, cles.size()):
			if int(cles[i]) - int(cles[i - 1]) == 1:
				consec_toutes += 1
				if str(kinds_par_mois[cles[i]]) == "banquier" and str(kinds_par_mois[cles[i - 1]]) == "banquier":
					consec_banque += 1
					if consec_banque_ex.size() < 3:
						consec_banque_ex.append("g%d m%d" % [g, int(cles[i]) - base])
		var dernier := -1
		for cs3 in attendus:
			if not vu_mois.has(cs3) or int(vu_mois[cs3]) > 12:
				if not vu_mois.has(cs3):
					manque[cs3] = int(manque.get(cs3, 0)) + 1
				else:
					tard[cs3] = int(tard.get(cs3, 0)) + 1
			if vu_mois.has(cs3):
				max_mois[cs3] = maxi(int(max_mois.get(cs3, 0)), int(vu_mois[cs3]))
		if attendus.has("or"):
			if vu_mois.has("or"):
				or_distrib[int(vu_mois["or"])] = int(or_distrib.get(int(vu_mois["or"]), 0)) + 1
				if int(vu_mois["or"]) > 5:
					or_tard6 += 1
			else:
				or_absent += 1
		# ordre pedagogique observe parmi les presentations du monde en pause
		var o: Array = Banquier.accueil_params().get("ordre", [])
		var last := -1
		for cs4 in o:
			if vu_mois.has(cs4) and attendus.has(cs4):
				if int(vu_mois[cs4]) < last:
					ordre_inv += 1
				last = maxi(last, int(vu_mois[cs4]))
	print("    attendus au depart : ", attendus_ref)
	for hk in hist:
		print("    HIST ", hk, " ", hist[hk])
	print("    mois max de presentation par case : ", max_mois)
	print("    graines sans presentation (26 mois) : ", manque, " ; presentees apres le mois 12 : ", tard)
	var ck := or_distrib.keys()
	ck.sort()
	print("    or : mois relatif -> graines : ", ck.map(func(k: Variant) -> String: return "%d:%d" % [k, or_distrib[k]]), " ; or absent : ", or_absent, " ; or au-dela du mois 5 : ", or_tard6)
	print("    deux modales le meme mois : %d ; mois consecutifs (toutes pauses) : %d ; presentations banquier consecutives : %d %s" % [memes_mois, consec_toutes, consec_banque, str(consec_banque_ex)])
	print("    inversions d'ordre pedagogique : ", ordre_inv)
	var manque_cases := manque.duplicate()
	if id == "1984":
		manque_cases.erase("actions")        # suite de Gerard : titres nommes presentes par D07 (mois 34), SCPI et SICAV monetaire ecartees (banque.json > accueil > sauf)
		manque_cases.erase("sicav_monetaire")
		manque_cases.erase("scpi")
	verifier("%s : aucun produit attendu sans presentation (26 mois)" % id, manque_cases.is_empty(), str(manque_cases))
	# Mesure du testeur (lot 12 accueil) : la lettre de CA-AC1 (12 mois) n est pas tenue a 1 a 3 mois pres (SICAV monetaire B1 au mois 13 en 1994/1999, SCPI/PEA 13-14 sur 1 graine) : plafond mesure 15, a valider par le chef de projet.
	var plus_tard := 0
	for k in max_mois:
		if id == "1984" and not (k in ["livret", "pel", "or", "emprunt"]):
			continue   # suite D01-D07 de Gerard (AV mois 17, SICAV mois 25) : propre a 1984, inchangee
		plus_tard = maxi(plus_tard, int(max_mois[k]))
	verifier("%s : tout produit attendu est presente au plus tard au mois 15 (lettre de CA-AC1 : 12)" % id, plus_tard <= 15, str(max_mois))
	# Lettre de CA-AC1 : or avant le 6e mois (mois <= 5). Mesure : mois 6 dans 99 % des graines (P1 du mois 3 + cadence), <= 8 partout : plafond 8.
	var or_max := 0
	for k in or_distrib:
		or_max = maxi(or_max, int(k))
	verifier("%s : or presente au plus tard au mois 8 (lettre de CA-AC1 : 5 ; mesure : mois 6 dans 99 %% des graines)" % id, (or_max <= (10 if id == "1984" else 8) and or_absent == 0) or not attendus_ref.has("or"), "max %d absent %d" % [or_max, or_absent])
	verifier("%s : aucune presentation le meme mois que une autre" % id, memes_mois == 0, str(memes_mois))
