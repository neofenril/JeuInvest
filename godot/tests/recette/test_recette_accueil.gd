extends SceneTree
## Recette testeur lot 12 accueil, passage 2 : mesure INDEPENDANTE (observation de e.modale et des notifications).
## Departs 1984, 1989, 1994, 1999 ; TESTEUR_N graines (defaut 200) ; 30 mois passifs. Criteres amendes (lot_12.md 10.2).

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
	print("=== recette accueil p2 : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _case(pid: String) -> String:
	return "actions" if str(Donnees.produit(pid).get("type", "")) == "action" else pid


func _depart(id: String, n: int) -> void:
	print("--- depart %s (%d graines) ---" % [id, n])
	var hist := {}
	var s20 := 0       # graines dont tous les produits attendus sont presentes au mois <= 20
	var s24 := 0
	var manque := {}
	var or_dist := {}
	var memes := 0
	var conseq_banque := 0
	var conseq_ex: Array = []
	var inversions := 0
	var attendus_ref: Array = []
	var lignes_ex := {}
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
				# Lot 12-F : seuls les produits de la file d'accueil sont attendus (le PEP, au catalogue depuis 1990, n'y figure pas : message de 1989 seulement)
				if not attendus.has(cs) and (Banquier.accueil_params().get("ordre", []) as Array).has(cs):
					attendus.append(cs)
		attendus_ref = attendus
		var vu := {}
		var kinds := {}
		var cnt := {}
		var ligne: Array = []
		var garde := 0
		while e.fin == "" and garde < 30:
			garde += 1
			if not e.modale.is_empty():
				var k := str(e.modale.get("kind", ""))
				cnt[e.m] = int(cnt.get(e.m, 0)) + 1
				kinds[e.m] = k
				ligne.append("%d:%s:%s" % [e.m - base, k, str(e.modale.get("id", ""))])
				if k == "banquier":
					for pid in e.contenu_modale().get("produits", []):
						var cs := _case(str(pid))
						if not vu.has(cs):
							vu[cs] = e.m - base
			StrategieTest.jouer_mois(e, false)
			var essais := 0
			while not e.modale.is_empty() and essais < 6:
				essais += 1
				e.resolution_auto()
			var r := e.avancer()
			for nt in r.get("notifs", []):
				if str(nt.get("type", "")) == "message" and str(nt.get("produit", "")) != "":
					var cs2 := _case(str(nt["produit"]))
					if not vu.has(cs2):
						vu[cs2] = e.m - base
						ligne.append("%d:NOTIF:%s" % [e.m - base, cs2])
		if g <= 2 or g == 50:
			lignes_ex["%s g%d" % [id, g]] = " ".join(PackedStringArray(ligne))
		for m in cnt:
			if int(cnt[m]) > 1:
				memes += 1
		var ks := kinds.keys()
		ks.sort()
		for i in range(1, ks.size()):
			if int(ks[i]) - int(ks[i - 1]) == 1:
				var a := str(kinds[ks[i - 1]])
				var b := str(kinds[ks[i]])
				if a == "banquier" and b == "banquier":
					conseq_banque += 1
					if conseq_ex.size() < 4:
						conseq_ex.append("g%d m%d" % [g, int(ks[i]) - base])
		var max_m := 0
		var absent := false
		for cs3 in attendus:
			if not vu.has(cs3):
				absent = true
				manque[cs3] = int(manque.get(cs3, 0)) + 1
			else:
				max_m = maxi(max_m, int(vu[cs3]))
				var key := "%s m%d" % [cs3, int(vu[cs3])]
				hist[key] = int(hist.get(key, 0)) + 1
		if not absent and max_m <= 20:
			s20 += 1
		if not absent and max_m <= 24:
			s24 += 1
		if attendus.has("or") and vu.has("or"):
			or_dist[int(vu["or"])] = int(or_dist.get(int(vu["or"]), 0)) + 1
		var last := -1
		for cs4 in Banquier.accueil_params().get("ordre", []):
			if vu.has(cs4) and attendus.has(cs4):
				if int(vu[cs4]) < last:
					inversions += 1
				last = maxi(last, int(vu[cs4]))
	print("    attendus : ", attendus_ref)
	var ck := or_dist.keys()
	ck.sort()
	print("    or : ", ck.map(func(k: Variant) -> String: return "m%d:%d" % [k, or_dist[k]]))
	var hk := hist.keys()
	hk.sort()
	print("    HIST ", hk.map(func(k: Variant) -> String: return "%s=%d" % [k, hist[k]]))
	print("    produits tous presentes <= m20 : %d / %d ; <= m24 : %d / %d ; absents : %s" % [s20, n, s24, n, str(manque)])
	print("    deux modales le meme mois : %d ; presentations banquier consecutives : %d %s ; inversions d'ordre : %d" % [memes, conseq_banque, str(conseq_ex), inversions])
	for k in lignes_ex:
		print("    LIGNE ", k, " : ", lignes_ex[k])
	var or_tot := 0
	var or_le8 := 0
	var or_le9 := 0
	var or_le10 := 0
	for k in or_dist:
		or_tot += int(or_dist[k])
		if int(k) <= 8:
			or_le8 += int(or_dist[k])
		if int(k) <= 9:
			or_le9 += int(or_dist[k])
		if int(k) <= 10:
			or_le10 += int(or_dist[k])
	verifier("%s : aucune presentation banquier a mois consecutifs" % id, conseq_banque == 0, str(conseq_banque))
	verifier("%s : jamais deux pauses le meme mois" % id, memes == 0, str(memes))
	if id == "1984":
		# Arbitrage 2 (lot_13_fin.md) : ordre respecté dans au moins 90 % des parties ; mêmes exceptions que l'or tardif (naissance au mois 9 : l'assurance-vie D04 passe avant l'emprunt D03)
		verifier("1984 : ordre pedagogique dans >= 90 %% des parties (%d inversions sur %d parties)" % [inversions, n], inversions * 100 <= n * 10, str(inversions))
	else:
		verifier("%s : ordre pedagogique" % id, inversions == 0, str(inversions))
	if id == "1984":
		# Seuils OFFICIELS (lot_13_fin.md, arbitrage 2) : 85 % au mois 8, 100 % au mois 11 (toute partie au-delà du mois 8 a la naissance au mois 9, cause vérifiée par test_accueil)
		verifier("1984 : or presente dans 100 %% des parties, <= mois 8 dans >= 85 %% (%d/%d), <= mois 11 toujours (%d)" % [or_le8, n, or_tot - or_dist.keys().filter(func(k: Variant) -> bool: return int(k) > 11).map(func(k: Variant) -> int: return int(or_dist[k])).reduce(func(a: int, b: int) -> int: return a + b, 0)], or_tot == n and or_le8 * 100 >= n * 85 and or_dist.keys().all(func(k: Variant) -> bool: return int(k) <= 11), str(or_dist))
	else:
		# Critères de lot_12.md §10.3 : 1994 (krach au mois 8 et « un an après » au mois 20 dans la fenêtre) = tout produit au mois 24 dans 95 % et au mois 26 dans toutes ;
		# 1989 et 1999 = mois 20 dans 95 % et mois 24 dans toutes ; l'or au mois 8 dans 95 % (toujours au mois 9 ; 1994 : au mois 12).
		var or_max := 12 if id == "1994" else 9
		var or_le_max := or_le9
		if id == "1994":
			or_le_max = or_dist.keys().filter(func(k: Variant) -> bool: return int(k) <= 12).map(func(k: Variant) -> int: return int(or_dist[k])).reduce(func(a: int, b: int) -> int: return a + b, 0)
		if id == "1994":
			verifier("1994 : tout produit <= mois 24 dans >= 95 %% (%d/%d) et <= mois 26 dans toutes" % [s24, n], s24 * 100 >= n * 95 and manque.is_empty(), str(manque))
		else:
			# Seuil OFFICIEL de 1999 (lot_13_fin.md §0) : 93 % au mois 20, 100 % au mois 24 ; 1989 : 95 %
			var seuil20 := 93 if id == "1999" else 95
			verifier("%s : tout produit <= mois 20 dans >= %d %% (%d/%d) et 100 %% au mois 24 (%d)" % [id, seuil20, s20, n, s24], s20 * 100 >= n * seuil20 and s24 == n, str(manque))
		verifier("%s : or <= mois 8 dans >= 95 %% (%d/%d), <= mois %d toujours (%d)" % [id, or_le8, n, or_max, or_le_max], or_tot == n and or_le8 * 100 >= n * 95 and or_le_max == n, str(or_dist))
