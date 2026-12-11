extends SceneTree
## Lot 13, instance A' : chapitre 1977-1983 « Les années inflation » (data/chapitres/1977/, ouvert pour le test seulement).
## A. Données : fichiers, dates dans la tranche, longueurs, mots interdits, rue (8 passages de Jean-Mi, 5 ★), titres, vie, continuité vers 1984.
## B. Gabarits : tous les textes rendus pour 2 profils (Gérard avec Sylvie, joueuse d'essai).
## C. Marché et vitrine : décembres = clôtures de series.json, signes de {variation}, « un an après » positif (calculés sur les ancrages du chapitre) ;
##    avec le moteur du lot 13 (PHASE2) : mêmes contrôles sur la série du jeu, or, vitrine de l'or.
## D. Parties (Gérard 1977 -> 1983 puis 1984) : pauses, cartes, titres, Jean-Mi, toit, R-MIROIR (PHASE2 seulement).
## PHASE2 = false : ce qui dépend du moteur du lot 13 (période P0, série de l'or, plan.titre « or », rampe de salaire, accroche, titre.qui)
## est imprimé « ECART PHASE 2 » et ne fait pas échouer le test ; la phase 2 le passe à true.

const DEBUT := "1977-01"
const FIN := "1983-12"
const PHASE2 := true
const FICHIERS := ["chapitre", "banque", "foyer", "projets", "rue", "krach", "vitrine", "temoins", "titres", "intro", "evenements_vie"]
const NOMS := ["Sylvie", "Gérard"]
const INTERDITS := ["privatis", "porsche"]
const JETONS_GABARIT := ["prenom", "prenoms", "proche", "conjoint", "de_proche", "de_conjoint", "e", "il", "elle", "civilite", "le", "la", "e_p", "il_p", "le_p", "civilite_p", "age"]
const JETONS_MOTEUR := ["prix_a", "prix_b", "montant", "pct", "duree", "vf", "taux", "annee", "x", "echeance", "court", "mois", "disponible", "manque", "dans", "replique",
	"nom", "net", "ecart", "produit", "frais", "impot", "courtage", "promesse", "rendu", "prete", "indice", "indice_avant", "variation", "levier",
	"couverture", "position", "baisse", "perte", "dette", "m", "courtage_m", "pct_courtage", "av_montant", "droits", "succ_net", "prix_revente",
	"decote", "salaire", "depart", "date", "taux_av", "taux_livret", "interets_cc", "cc", "inflation", "plafond", "taux_pel", "v", "fv_pel",
	"taux_emprunt", "coupon", "coupon_net", "annee10", "enfants", "produit_fixe", "taux_fixe", "detail", "noms", "n", "e_pct", "frais_v", "frais_an",
	"total", "debut", "recu", "base", "ancien", "nouveau", "depuis", "interets", "frais_annee", "frais_total", "dividendes", "annees", "cout", "titre",
	"pct_a", "pct_brut", "pct_conge", "poste", "formation", "mise", "m_action", "m_sicav", "frais_m", "nb_sg", "m_sg", "taux_pel_detail", "m_emprunt", "annee_d04", "v12", "indemnite"]

var _ok := 0
var _ko := 0
var _nb_ecarts := 0


func _initialize() -> void:
	Donnees.restreindre_pour_test(["1977", "1984"])
	Donnees.regler_chapitre("1977")
	_donnees()
	_gabarits()
	_marche_donnees()
	if PHASE2:
		_marche()
		_parties()
		_miroir()
	else:
		_nb_ecarts += 1
		print("    ECART PHASE 2 : marché du jeu, parties et R-MIROIR non joués (moteur du lot 13 non fusionné)")
	Donnees.regler_chapitre("")
	Donnees.fermer_pour_test()
	print("")
	print("=== test_chapitre_1977 : %d OK, %d KO (%d écarts signalés) ===" % [_ok, _ko, _nb_ecarts])
	quit(1 if _ko > 0 else 0)


func _lire(nom: String) -> Dictionary:
	return Donnees.charger_dans("1977", nom)


func _dans(s: String) -> bool:
	var a := Dates.lire(s)
	return a >= Dates.lire(DEBUT) and a <= Dates.lire(FIN)


func _textes(v: Variant, chemin := "", out: Array = []) -> Array:
	if v is Dictionary:
		for k in v:
			if str(k).begins_with("_") or str(k) in ["config", "conjointe", "prenom", "prenoms"]:
				continue
			_textes(v[k], chemin + "." + str(k), out)
	elif v is Array:
		for i in (v as Array).size():
			_textes(v[i], chemin + "[%d]" % i, out)
	elif v is String:
		out.append([chemin, v])
	return out


## Deux listes de nombres égales (JSON donne des flottants).
func _sont(a: Variant, b: Array) -> bool:
	if not (a is Array) or (a as Array).size() != b.size():
		return false
	for i in b.size():
		if not is_equal_approx(float(a[i]), float(b[i])):
			return false
	return true


func _mots(t: String) -> int:
	var n := 0
	for mot in t.replace(Format.ESPACE, " ").split(" ", false):
		n += 1
	return n


## Vérification dont dépend la phase 2 : bloquante seulement quand PHASE2 est vrai.
func _p2(nom: String, cond: bool, detail := "") -> void:
	if PHASE2:
		verifier(nom, cond, detail)
	elif not cond:
		_nb_ecarts += 1
		print("    ECART PHASE 2 : %s %s" % [nom, detail])
	else:
		_ok += 1
		print("OK  %s" % nom)


# =====================================================================
# A. Données
# =====================================================================

func _donnees() -> void:
	var manquants := []
	for f in FICHIERS + ["marche"]:
		if not FileAccess.file_exists("res://data/chapitres/1977/%s.json" % f):
			manquants.append(f)
	verifier("CA-A'1 : les 12 fichiers du chapitre 1977 existent, ni catalogue.json (LEP et CODEVI = messages) ni profils.json",
		manquants.is_empty() and not FileAccess.file_exists("res://data/chapitres/1977/catalogue.json") and not FileAccess.file_exists("res://data/chapitres/1977/profils.json"), str(manquants))
	var inf := _lire("chapitre")
	verifier("chapitre.json : id 1977, début 1977-01, fin 1983-12, technicien de 19 ans, aucun bloc naissance ni passage ni continuité (premier chapitre), pas de mariage",
		str(inf["id"]) == "1977" and inf["config"]["debut"] == DEBUT and inf["config"]["fin"] == FIN and int(inf["config"]["age"]) == 19 and str(inf["config"]["profil"]) == "technicien"
		and not inf.has("naissance") and not inf.has("passage") and not inf.has("continuite") and not inf["config"].has("marie") and inf["config"]["naissances_aleatoires"] == false)
	verifier("chapitre.json : 8 moments, départ 3 000 F (≈ 1,5 M) / Livret A 0 (R-DÉPART), budgets 21 / 14 / 6 / 1",
		(inf["moments"] as Array).size() == 8 and float(inf["depart_F"]["cc"]) == 3000.0 and float(inf["depart_F"]["livret"]) == 0.0
		and int(inf["cadence"]["budgets"]["classiques"]) == 21 and int(inf["cadence"]["budgets"]["cartes"]) == 14)
	verifier("chapitre.json : accroche « Ma rue, de 1977 à aujourd'hui », sous-titre « Les années inflation »",
		str(inf["titre"]["accroche"]) == "Ma rue, de 1977 à aujourd'hui" and str(inf["titre"]["sous_titre"]).begins_with("Les années inflation"))
	var b := Banquier.donnees()
	var hors := []
	for id in b["presentations"]:
		var p: Dictionary = b["presentations"][id]
		for k in ["quand", "echeance"]:
			if p.has(k):
				hors.append("%s.%s (texte seul attendu)" % [id, k])
	for m: Dictionary in b["messages"]["datees"]:
		if not _dans(str(m["d"])):
			hors.append("datee " + str(m["d"]))
	for bl: Dictionary in b["messages"]["baisses_livret"]:
		if not _dans(str(bl["d"])):
			hors.append("baisse " + str(bl["d"]))
	if not _dans(str(b["messages"]["plafond"]["d"])):
		hors.append("plafond")
	var r := _lire("rue")
	for p: Dictionary in r["passages"]:
		if not _dans(str(p["mois"])):
			hors.append(str(p["id"]))
	for k: Dictionary in r["kiosque"]:
		if not _dans(str(k["mois"])):
			hors.append(str(k["id"]))
	var fo := _lire("foyer")
	for cr: Dictionary in fo["creneaux"]:
		for d in [cr["fenetre"][0], cr["fenetre"][1], cr["prefere"]]:
			if not _dans(str(d)):
				hors.append(str(cr["id"]))
	var pr := _lire("projets")
	for p: Dictionary in pr["projets"]:
		for d in [p["fenetre"][0], p["fenetre"][1], p["prefere"]]:
			if not _dans(str(d)):
				hors.append(str(p["id"]))
		for o: Dictionary in p["options"]:
			if not _dans(str(o["echeance"])):
				hors.append(str(o["id"]))
	var vi := _lire("vitrine")
	for et: Dictionary in vi["etapes"]:
		for d in [et["mois"]] + et.get("courbe", []):
			if not _dans(str(d)):
				hors.append("vitrine " + str(d))
	var kr := _lire("krach")
	for d in [kr["mois_krach"], kr["mois_un_an_apres"]]:
		if not _dans(str(d)):
			hors.append(str(d))
	verifier("CA-A'1 : toute date du chapitre est dans 1977-01 -> 1983-12 (présentations sans « quand » : texte seul)", hors.is_empty(), str(hors))
	# Présentations
	var cat := Donnees.charger("produits")
	var catok := true
	var detail := ""
	for id in b["presentations"]:
		var p: Dictionary = b["presentations"][id]
		for prod: String in p["produits"]:
			if not cat.has(prod) or Dates.lire(str(cat[prod].get("naissance", "9999-12"))) > Dates.lire(DEBUT):
				catok = false
				detail += "%s/%s " % [id, prod]
	verifier("CA-A'1 : présentations : produits du catalogue nés avant 1977-01", catok, detail)
	var ids := (b["presentations"] as Dictionary).keys()
	var ordre := b["ordre_carnet"] as Array
	verifier("Banque : EB1 (or, jouable) et EB4 (PEL, droit au prêt) ; ni LEP ni CODEVI au carnet ni en présentation ; ni héritage ni rattrapage",
		ids.has("EB1") and ids.has("EB4") and ids.size() == 2 and (b["presentations"]["EB1"]["produits"] as Array) == ["or"] and (b["presentations"]["EB4"]["produits"] as Array) == ["pel"]
		and not ordre.has("lep") and not ordre.has("codevi") and not cat.has("lep") and not cat.has("codevi") and not b.has("heritage") and not b.has("rattrapage"))
	verifier("Banque : PEL vendu pour son droit au prêt, pas pour son taux (EB4 dit « moins que le Livret A » et « prêt immobilier »)",
		str(b["presentations"]["EB4"]["texte"]).contains("moins que le Livret A") and str(b["presentations"]["EB4"]["texte"]).contains("prêt immobilier"))
	# Messages datés
	var par_mois := {}
	for m: Dictionary in b["messages"]["datees"]:
		par_mois[str(m["d"])] = m
	verifier("CA-A'3 : Monory (1978-07, notion), nationalisations (1982-02), contrôle des changes (1983-03) en messages datés",
		par_mois.has("1978-07") and str(par_mois["1978-07"]["titre"]).contains("Monory") and par_mois.has("1982-02") and str(par_mois["1982-02"]["titre"]).contains("nationalisations")
		and par_mois.has("1983-03") and str(par_mois["1983-03"]["titre"]).contains("changes"))
	var lep_ok := false
	var codevi_ok := false
	for m: Dictionary in b["messages"]["datees"]:
		if str(m["titre"]).contains("LEP"):
			lep_ok = Dates.lire(str(m["d"])) >= Dates.lire("1982-05")
		if str(m["titre"]).contains("CODEVI"):
			codevi_ok = Dates.lire(str(m["d"])) >= Dates.lire("1983-10")
	verifier("CA-A'3 : LEP annoncé après sa naissance (>= 1982-05, loi du 27/04/1982) et CODEVI après la sienne (>= 1983-10), en messages", lep_ok and codevi_ok)
	var lecons := []
	for k in ["1982-02", "1983-03"]:
		var bas := str(par_mois[k]["texte"]).to_lower()
		for mot in ["leçon", "erreur", "auriez", "achetez", "vendez", "c'est le moment"]:
			if bas.contains(mot):
				lecons.append(k + ":" + mot)
	for kk: Dictionary in r["kiosque"]:
		if str(kk["id"]) == "EK08" and (str(kk["texte"]).to_lower().contains("leçon") or str(kk["texte"]).to_lower().contains("erreur")):
			lecons.append("EK08")
	verifier("CA-A'3 : nationalisations et contrôle des changes sans leçon (notification), la baisse de 1983-08 passe par baisses_livret", lecons.is_empty()
		and (b["messages"]["baisses_livret"] as Array).size() == 1 and str(b["messages"]["baisses_livret"][0]["d"]) == "1983-08", str(lecons))
	# Mots interdits et longueurs
	var interdit := []
	var longs := []
	for f in FICHIERS:
		for tx: Array in _textes(_lire(f)):
			var bas := str(tx[1]).to_lower()
			for mot in INTERDITS:
				if bas.contains(mot):
					interdit.append("%s%s:%s" % [f, tx[0], mot])
	for p: Dictionary in r["passages"]:
		if _mots(str(p["texte"])) > 15 or _mots(str(p.get("texte_long", ""))) > 60:
			longs.append(str(p["id"]))
	for k: Dictionary in r["kiosque"]:
		if _mots(str(k["texte"])) > 15:
			longs.append(str(k["id"]))
	for id in b["presentations"]:
		if _mots(str(b["presentations"][id]["texte"])) > 60:
			longs.append(str(id))
	for m: Dictionary in b["messages"]["datees"]:
		if _mots(str(m["texte"])) > 60:
			longs.append(str(m["d"]) + str(m["titre"]))
	for id in fo["cartes"]:
		var c: Dictionary = fo["cartes"][id]
		for k in ["texte", "texte_jumeaux", "pourquoi"]:
			if c.has(k) and _mots(str(c[k])) > 30:
				longs.append("%s.%s" % [id, k])
		if _mots(str(c["titre"])) > 5:
			longs.append(str(id) + ".titre")
	for et: Dictionary in vi["etapes"]:
		if _mots(str(et["texte"])) > 30:
			longs.append("vitrine " + str(et["mois"]))
	for t: Dictionary in _lire("titres")["titres"]:
		if _mots(str(t["pourquoi"])) > 15:
			longs.append(str(t["id"]))
	if _mots(str(kr["un_an_apres"]["texte"])) > 30:
		longs.append("un an après")
	verifier("CA-A'1 : aucune « privatisation » ni « Porsche » (pas de leçon sur les privatisations, pas de voiture pour Jean-Mi)", interdit.is_empty(), str(interdit))
	verifier("CA-A'1 : cartes et vitrine ≤ 30 mots, messages et présentations ≤ 60, passages et kiosque ≤ 15, titres de carte ≤ 5, « pourquoi » des titres ≤ 15", longs.is_empty(), str(longs))
	var jm: Array = r["passages"].filter(func(p: Dictionary) -> bool: return p["qui"] == "jeanmi")
	var etoiles: Array = jm.filter(func(p: Dictionary) -> bool: return bool(p.get("cle", false)))
	var ids_etoiles := etoiles.map(func(p: Dictionary) -> String: return str(p["id"]))
	verifier("Rue : Jean-Mi 8 passages dont 5 ★ persistants (EP04, EP06, EP10, EP11, EP13) ; EP11 avec texte long ; aucun passage en 1981-05 ; EK06 (élection) au kiosque 1981-05 ; rang dès 1980-02",
		jm.size() == 8 and ids_etoiles == ["EP04", "EP06", "EP10", "EP11", "EP13"] and etoiles.all(func(p: Dictionary) -> bool: return bool(p.get("persistant", false)))
		and bool(r["passages"][10].get("long", false)) and not r["passages"].any(func(p: Dictionary) -> bool: return str(p["mois"]) == "1981-05")
		and r["kiosque"].any(func(k: Dictionary) -> bool: return str(k["id"]) == "EK06" and str(k["mois"]) == "1981-05") and str(r["budgets"]["rang_premier_mois"]) == "1980-02")
	var t77 := _lire("titres")
	verifier("Titres : 9 titres avec forme féminine ; fenetre_vente_krach [1981-05, 1981-11] ; ordre de titres.gd",
		(t77["titres"] as Array).size() == 9 and (t77["titres"] as Array).all(func(t: Dictionary) -> bool: return t.has("nom_f")) and t77["parametres"]["fenetre_vente_krach"] == ["1981-05", "1981-11"]
		and (t77["titres"] as Array).map(func(t: Dictionary) -> String: return str(t["id"])) == ["bon_pere", "golden_boy", "escargots", "fourmi", "cigale", "marin", "neveu_matelas", "ecureuil", "apprenti"])
	var ev := _lire("evenements_vie")
	var sm: Dictionary = ev["types"]["service_militaire"]
	verifier("Vie : service militaire -40 % pendant 12 mois sur 1977-04 -> 1979-02 (50 %/an), « La quille ! » ; chômage partiel -20 à -15 % ; licenciement -30 % sur 4 à 8 mois, indemnité 1 à 2 mois ; prime 20 %",
		int(sm["revenu"][0]["pct"]) == -40 and _sont(sm["revenu"][0]["duree"], [12, 12]) and sm["periode"] == ["1977-04", "1979-02"] and is_equal_approx(float(sm["freq"]), 0.5) and str(sm["titre_fin"]) == "La quille !"
		and _sont(ev["types"]["chomage_partiel"]["revenu"][0]["pct"], [-20, -15]) and _sont(ev["types"]["licenciement"]["revenu"][0]["duree"], [4, 8]) and _sont(ev["types"]["licenciement"]["revenu"][0]["indemnite_mois"], [1, 2])
		and is_equal_approx(float(ev["types"]["prime"]["freq"]), 0.2))
	verifier("Continuité vers 1984 (R2, R3, R5) : ni mariage, ni naissance (freq 0), aucun revenu permanent (ni augmentation ni baisse de salaires), aucun effet de salaire dans les cartes",
		not ev.has("mariage") and is_equal_approx(float(ev["naissance"]["freq"]), 0.0) and not ev["types"].has("augmentation") and not ev["types"].has("baisse_salaires")
		and not (fo["cartes"] as Dictionary).values().any(func(c: Dictionary) -> bool: return c["a"].has("salaire") or c["b"].has("salaire"))
		and not (ev["types"] as Dictionary).values().any(func(t: Dictionary) -> bool: return t.has("revenu") and bool(t["revenu"][0].get("permanent", false))))
	var cartes := (fo["cartes"] as Dictionary).keys()
	var creneaux_ok := (fo["creneaux"] as Array).all(func(cr: Dictionary) -> bool: return (cr["candidates"] as Array).all(func(x: Variant) -> bool: return cartes.has(x)))
	var fixes := (fo["creneaux"] as Array).filter(func(cr: Dictionary) -> bool: return bool(cr.get("fixe", false))).map(func(cr: Dictionary) -> String: return str(cr["id"]))
	verifier("Foyer : 16 cartes E00-E15, 12 créneaux ET1-ET12, fixes ET4 (E07) ET5 (E05) ET9 (E08) ET11 (E14), escargots = E05 (rendu 10 % de la mise), c00 = E00",
		cartes.size() == 16 and (fo["creneaux"] as Array).size() == 12 and creneaux_ok and fixes == ["ET4", "ET5", "ET9", "ET11"] and fo["escargots"]["carte"] == "E05"
		and float(fo["escargots"]["rendu_F"]) == 0.1 * float(fo["cartes"]["E05"]["a"]["prix_F"]) and fo["c00"]["carte"] == "E00" and int(fo["escargots"]["delai"]) == 12)
	var tt := 0
	for p: Dictionary in pr["projets"]:
		for o: Dictionary in p["options"]:
			if str(o.get("objectif", "")) == "toit":
				tt += 1
				verifier("Projets : P2C = apport du studio (30 400 F = 8 M), 1983-12, objectif « toit », non reportable", str(o["id"]) == "P2C" and int(o["montant_F"]) == 30400 and o["echeance"] == "1983-12" and o["reportable"] == false)
	verifier("Projets : exactement une option « toit » ; P1 en 1977-04 -> 07 (échéance 1979-06), P2 en 1980-09 -> 11", tt == 1 and pr["projets"][0]["fenetre"] == ["1977-04", "1977-07"] and pr["projets"][1]["fenetre"] == ["1980-09", "1980-11"]
		and (pr["projets"][0]["options"] as Array).all(func(o: Dictionary) -> bool: return o["echeance"] == "1979-06"))
	var et_krach: Dictionary = vi["etapes"][1]
	verifier("Vitrine (phase 1) : 1978-03 (hausse, sans pause), 1981-05 (pause, sobre, courbe de 3 fins de mois), 1982-06 (sans pause) ; krach 1981-05, un an après 1982-05",
		(vi["etapes"] as Array).size() >= 3 and vi["etapes"][0]["mois"] == "1978-03" and vi["etapes"][0]["pause"] == false and et_krach["mois"] == "1981-05" and et_krach["pause"] == true and et_krach["sobre"] == true
		and (et_krach["courbe"] as Array).size() == 3 and kr["mois_krach"] == "1981-05" and kr["mois_un_an_apres"] == "1982-05")
	var jmi: Dictionary = _lire("temoins")["jeanmi"]
	_p2("Jean-Mi : plan en or (plan.titre « or », ouverture 1980-01, comptant) et vitrine de l'or (étapes 1980-01 et 1980-03 sur la série « or »)",
		str(jmi["plan"].get("titre", "")) == "or" and str(jmi["plan"]["ouverture"]) == "1980-01" and vi["etapes"].any(func(e: Dictionary) -> bool: return str(e.get("serie", "")) == "or" and e["mois"] == "1980-03"))
	_p2("chapitre.json : titre.qui rempli (docs/59)", (inf["titre"] as Dictionary).has("qui"))


# =====================================================================
# B. Gabarits
# =====================================================================

func _gabarits() -> void:
	var profils := {
		"gerard": Gabarits.profil({"prenom": "Gérard", "sexe": "h"}, {"prenom": "Sylvie", "sexe": "f", "lien": "conjoint"}, []),
		"joueuse": Gabarits.profil({"prenom": "Sylvie", "sexe": "f"}, {"prenom": "Gérard", "sexe": "h", "lien": "conjoint"}, [])}
	var propres := {"gerard": ["Gérard", "Sylvie"], "joueuse": ["Sylvie", "Gérard"]}
	var inconnus := []
	var residuels := []
	var autres := []
	var en_dur := []
	var total := 0
	var rx := RegEx.create_from_string("\\{([A-Za-zÀ-ÿ_0-9]+)\\}")
	for f in FICHIERS:
		for tx: Array in _textes(_lire(f)):
			var brut := str(tx[1])
			total += 1
			for nom in NOMS:
				if brut.contains(nom) and f != "temoins":
					en_dur.append("%s%s:%s" % [f, tx[0], nom])
			for m in rx.search_all(brut):
				var j := m.get_string(1).to_lower()
				if not JETONS_GABARIT.has(j) and not JETONS_MOTEUR.has(m.get_string(1)) and not JETONS_MOTEUR.has(j):
					inconnus.append("%s%s:{%s}" % [f, tx[0], m.get_string(1)])
			for qui in profils:
				var rendu := Gabarits.rendre(brut, profils[qui])
				for jeton: String in Gabarits.residuels(rendu):
					var nu := jeton.trim_prefix("{").trim_suffix("}")
					if JETONS_GABARIT.has(nu.to_lower()) and nu != "e" and nu != "prix_a":
						residuels.append("%s%s[%s]%s" % [f, tx[0], qui, jeton])
				for nom in NOMS:
					if rendu.contains(nom) and not (propres[qui] as Array).has(nom):
						autres.append("%s%s[%s]:%s" % [f, tx[0], qui, nom])
	verifier("CA-A'1 : %d textes rendus pour 2 profils : aucun jeton de genre ni de prénom résiduel" % total, residuels.is_empty(), str(residuels.slice(0, 6)))
	verifier("CA-A'1 : aucun prénom du joueur ou du conjoint écrit en dur (hors témoins)", en_dur.is_empty(), str(en_dur.slice(0, 6)))
	verifier("CA-A'1 : aucun prénom de l'autre profil dans un texte rendu", autres.is_empty(), str(autres.slice(0, 6)))
	verifier("CA-A'1 : tout jeton à accolades est un jeton de Gabarits ou du moteur", inconnus.is_empty(), str(inconnus.slice(0, 6)))
	var intro := _lire("intro")
	var qui_vous := Gabarits.rendre(str(intro["blocs"][0]["texte"]), profils["gerard"])
	verifier("Intro : « 19 ans », « emménager avec Sylvie, sans être mariés » ; bloc VOTRE OBJECTIF de 1994 (docs/48 §1) ; sept ans de 1977 à 1983",
		qui_vous.contains("19 ans") and qui_vous.contains("emménager avec Sylvie, sans être mariés") and str(intro["blocs"][2]["texte"]).begins_with("Vous le choisissez à l'écran suivant")
		and str(intro["blocs"][1]["texte"]).contains("de 1977 à 1983"), qui_vous)


# =====================================================================
# C. Marché : contrôles sur les ancrages du chapitre (sans moteur)
# =====================================================================

func _marche_donnees() -> void:
	var m := _lire("marche")
	var anc := {}
	for p: Array in m["ancragesIndice"]:
		anc[str(p[0])] = float(p[1])
	verifier("Marché : 84 ancrages mensuels 1977-01 -> 1983-12, segment 1977-01 -> 1983-12, graine 19770101 (propre)",
		anc.size() == 84 and m["segment"]["depuis"] == DEBUT and m["segment"]["jusqua"] == FIN and int(m["segment"]["graine"]) == 19770101, str(anc.size()))
	var annuel: Dictionary = Donnees.series()["annuel"]
	var ecarts := []
	for an in range(1977, 1984):
		var d := "%d-12" % an
		if absf(float(anc[d]) - float(annuel[str(an)][0])) > 0.15:
			ecarts.append("%s %.1f / %.1f" % [d, anc[d], annuel[str(an)][0]])
	verifier("Marché : chaque décembre = clôture annuelle de series.json (A) ; raccord 1983-12 = 552,9 sans saut avec 1984", ecarts.is_empty() and absf(float(anc["1983-12"]) - 552.9) < 0.05, str(ecarts))
	var var_mois := func(mois: String, avant: String) -> float:
		return (float(anc[mois]) / float(anc[avant]) - 1.0) * 100.0
	var v78: float = var_mois.call("1978-03", "1978-02")
	var v81: float = var_mois.call("1981-05", "1981-04")
	var v82: float = var_mois.call("1982-06", "1982-05")
	verifier("CA-A'3 : {variation} conforme et de signe voulu : 1978-03 hausse (+10,4), 1981-05 baisse (-32,8), 1982-06 baisse (-4,2)",
		absf(v78 - 10.4) < 0.3 and absf(v81 + 32.8) < 0.3 and absf(v82 + 4.2) < 0.3, "%.1f %.1f %.1f" % [v78, v81, v82])
	var rebond: float = (float(anc["1982-05"]) / float(anc["1981-05"]) - 1.0) * 100.0
	print("    MESURE un an après (05/1982) : %+.1f %% face à mai 1981" % rebond)
	verifier("CA-A'3 : « un an après » 1982-05 positif (la Bourse est repassée au-dessus de mai 1981), texte de krach.json cohérent",
		rebond > 0.0 and str(_lire("krach")["un_an_apres"]["texte"]).contains("repassée au-dessus"), "%.1f" % rebond)
	verifier("CA-A'3 : fenêtre de vente (1981-05 -> 1981-11) : tous les cours sont sous l'indice de 1983-12, vente_apres_krach 0,5 légitime",
		["1981-05", "1981-06", "1981-07", "1981-08", "1981-09", "1981-10", "1981-11"].all(func(k: String) -> bool: return float(anc[k]) < float(anc["1983-12"])) and float(_lire("titres")["parametres"]["vente_apres_krach"]) == 0.5)
	var vm_ok := true
	for k in ["1977-05", "1981-05"]:
		if not (_lire("marche")["moisCrise"] as Array).has(k):
			vm_ok = false
	verifier("Marché : moisCrise de docs/57 (1977-03, 1977-05, 1980-03, 1981-05…)", vm_ok and (_lire("marche")["moisCrise"] as Array).size() == 8)


# =====================================================================
# C bis. Marché du jeu (PHASE2)
# =====================================================================

func _marche() -> void:
	var e := EtatPartie.new()
	var cfg := Donnees.config_chapitre("1977", 11)
	cfg["banquier"] = true
	cfg["rue"] = true
	e.demarrer(cfg)
	var vals := {}
	for mois in ["1976-12", "1977-12", "1978-02", "1978-03", "1981-04", "1981-05", "1981-06", "1982-05", "1982-06", "1983-12"]:
		vals[mois] = e.mk.valeur_indice(Dates.lire(mois) - e.mk.ab_debut)
	verifier("Raccord C3 : 12/1976 = 244,5 ; 12/1977 = 229,0 ; 12/1983 = 552,9 (A)", absf(vals["1976-12"] - 244.5) < 1.0 and absf(vals["1977-12"] - 229.0) < 1.0 and absf(vals["1983-12"] - 552.9) < 1.0,
		"%.1f %.1f %.1f" % [vals["1976-12"], vals["1977-12"], vals["1983-12"]])
	verifier("Fins de mois du chapitre prioritaires sur P1 : 1981-05 = 275,6 ; 1981-06 = 285,0 ; 1982-06 = 345,0", absf(vals["1981-05"] - 275.6) < 1.0 and absf(vals["1981-06"] - 285.0) < 1.0 and absf(vals["1982-06"] - 345.0) < 1.0)
	var par_mois := {}
	for x: Dictionary in e.evenements():
		par_mois[str(x["d"])] = x
	var ok_signes := true
	var detail := ""
	for cas in [["1978-03", "1978-02", 10.4], ["1981-05", "1981-04", -32.8], ["1982-06", "1982-05", -4.2]]:
		var vr: float = (vals[cas[0]] / vals[cas[1]] - 1.0) * 100.0
		var x: Dictionary = par_mois.get(cas[0], {})
		if x.is_empty() or absf(vr - float(cas[2])) > 0.3 or not str(x.get("texte", "")).contains(Format.nombre(absf(vr), 1)):
			ok_signes = false
			detail += "%s %.1f " % [cas[0], vr]
	verifier("CA-A'3 : {variation} conforme sur la série du jeu : 1978-03 (+10,4), 1981-05 (-32,8), 1982-06 (-4,2)", ok_signes, detail)
	verifier("Pauses : 1981-05 à pause (type « - »), sobre ; 1978-03 et 1982-06 sans pause (notifications)",
		str(par_mois["1981-05"]["type"]) == "-" and bool(par_mois["1981-05"].get("sobre", false)) and str(par_mois["1978-03"]["type"]) == "-silencieux" and str(par_mois["1982-06"]["type"]) == "-silencieux")
	Donnees.regler_chapitre("1977")


# =====================================================================
# D. Parties (PHASE2)
# =====================================================================

func _config(qui: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre("1977", g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	if qui == "continue":
		c.erase("fin")
	return c


## P-REF complété : mêmes décisions que les chapitres précédents, produits désignés par leur id.
func _profil(g: int) -> Dictionary:
	var p := StrategieTest.profil_reference(g)
	var rng := RandomNumberGenerator.new()
	rng.seed = g * 104729 + 7
	var ouvrir: Array = (p["ouvrir"] as Array).duplicate()
	for d in ["livret", "pel", "emprunt", "av", "sicav", "elf", "peugeot", "or"]:
		if rng.randf() < 0.5 and not ouvrir.has(d):
			ouvrir.append(d)
	p["ouvrir"] = ouvrir
	return p


## Joue la partie entière ; renvoie { e, pauses (mois avec modale dans 1977-1983), kinds, cartes, de_suite, mois_pauses }.
func _jouer(qui: String, g: int, profil: Dictionary) -> Dictionary:
	var e := EtatPartie.new()
	e.demarrer(_config(qui, g))
	var mois := []
	var types_mois := []
	var kinds := {}
	var garde := 0
	while e.fin == "" and garde < 500:
		garde += 1
		if not e.modale.is_empty() and e.ab_courant() >= Dates.lire(DEBUT) and e.ab_courant() <= Dates.lire(FIN):
			mois.append(e.ab_courant())
			var k := str(e.modale.get("kind", ""))
			types_mois.append(k)
			kinds[k] = int(kinds.get(k, 0)) + 1
		if profil.is_empty():
			StrategieTest.jouer_mois(e, false)
			var essais := 0
			while not e.modale.is_empty() and essais < 6:
				essais += 1
				e.resolution_auto()
		else:
			StrategieTest.jouer_mois_profil(e, profil)
		e.avancer()
	var de_suite := false
	for i in range(1, mois.size()):
		if mois[i] - mois[i - 1] < 2 and not (types_mois[i - 1] in ["marche", "carte"] and types_mois[i] == "vie") and not (types_mois[i - 1] == "vie" and types_mois[i] == "marche") and not (types_mois[i - 1] == "passage" and types_mois[i] in ["projet", "vie"]) and not (types_mois[i - 1] == "banquier" and types_mois[i] == "marche"):
			de_suite = true
	return {"e": e, "pauses": mois.size(), "kinds": kinds, "de_suite": de_suite, "mois_pauses": mois}


func _parties() -> void:
	var nb := Donnees.echelle(200, 12)
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"
	StrategieTest.politique_echeance = "auto"
	StrategieTest.strategie = ""
	var fin_ok := 0
	var faillites := 0
	var pauses := 0.0
	var cartes := 0.0
	var de_suite := 0
	var kinds := {}
	var fin_ok_pref := 0
	var titres := {}
	var jm_j2 := 0
	var jm_pire := 999.0
	var etoiles_jm := 0
	var militaires := 0
	var or_vu_tot := 0
	for g in range(1, nb + 1):
		var r := _jouer("depart", g, {})
		var e: EtatPartie = r["e"]
		if e.fin == "fin" and e.chapitre == "1977":
			fin_ok += 1
		if int(e.stats.get("faillite_m", -1)) >= 0:
			faillites += 1
		pauses += float(r["pauses"])
		cartes += float(r["kinds"].get("carte", 0))
		if r["de_suite"]:
			de_suite += 1
		for k in r["kinds"]:
			kinds[k] = int(kinds.get(k, 0)) + int(r["kinds"][k])
		for ev: Dictionary in e.calendrier:
			if str(ev["type"]) == "service_militaire":
				militaires += 1
		var rp := _jouer("depart", g, _profil(g))
		var ep: EtatPartie = rp["e"]
		if ep.fin == "fin" and ep.chapitre == "1977":
			fin_ok_pref += 1
		var t := str(Bilan.calculer(ep)["titre"]["id"])
		titres[t] = int(titres.get(t, 0)) + 1
		var dernier := ep.m_fin
		var tata := float(ep.hist["livret"][dernier])
		var jmi := float(ep.hist["jeanmi"][dernier])
		if tata > 0.0:
			jm_pire = minf(jm_pire, 1.0 - jmi / tata)
			if jmi <= 0.9 * tata:
				jm_j2 += 1
		for id in ["EP04", "EP06", "EP10", "EP11", "EP13"]:
			if (ep.quartier["passages_vus"] as Array).has(id):
				etoiles_jm += 1
		if ep.banque["presentes"].has("EB1") or ep.banque["presentes"].has("R_or"):
			var m_or := int(ep.banque["presentes"].get("EB1", ep.banque["presentes"].get("R_or", 999)))
			if m_or <= Dates.lire("1977-09") - ep.mk.ab_debut:
				or_vu_tot += 1
	verifier("CA-A'2 : %d graines passives menées jusqu'en 12/1983 dans le chapitre 1977 sans erreur, 0 faillite" % nb, fin_ok == nb and faillites == 0, "fin=%d faillites=%d" % [fin_ok, faillites])
	verifier("CA-A'2 : %d graines P-REF menées jusqu'en 12/1983" % nb, fin_ok_pref == nb, "fin=%d" % fin_ok_pref)
	var moy := pauses / nb
	var moy_cartes := cartes / nb
	print("    MESURE CA-A'2 : %.1f pauses en 1977-1983 (cible 29 à 34), %.2f cartes (cible 10 à 13) ; par type : %s" % [moy, moy_cartes, JSON.stringify(kinds)])
	verifier("CA-A'2 : R-CADENCE tenue (jamais deux pauses à moins de 2 mois, hors exceptions de la cadence)", de_suite <= maxi(nb / 100, Donnees.echelle(0, 1)), "%d graines" % de_suite)
	var marge := 0.0 if nb >= 100 else 1.0
	verifier("CA-A'2 : pauses entre 29 et 34 (%.1f)" % moy, moy >= 29.0 - marge and moy <= 34.0 + marge)
	verifier("CA-A'2 : cartes entre 10 et 13 (%.2f)" % moy_cartes, moy_cartes >= 10.0 - 0.6 * marge and moy_cartes <= 13.0)
	print("    MESURE CA-A'2 : service militaire : %d événements sur %d parties (attendu ≈ 0,7 par partie)" % [militaires, nb])
	var tri := []
	for t in titres:
		tri.append("%s=%d%%" % [t, int(round(100.0 * int(titres[t]) / nb))])
	print("    MESURE CA-A'2 : titres 1977-1983 (P-REF, %d graines) : %s" % [nb, ", ".join(PackedStringArray(tri))])
	var manque_titres := []
	var trop := []
	for t in ["bon_pere", "golden_boy", "escargots", "fourmi", "cigale", "marin", "neveu_matelas", "ecureuil", "apprenti"]:
		var p := 100.0 * int(titres.get(t, 0)) / nb
		if p < 3.0:
			manque_titres.append(t)
		if p > (35.0 if t == "apprenti" else 25.0):
			trop.append(t)
	var bruit := nb < 100
	verifier("CA-A'2 : chaque titre entre 3 %% et 25 %% (apprenti <= 35 %%) (sous 3 : %s ; au-dessus : %s)" % [str(manque_titres), str(trop)], bruit or (manque_titres.is_empty() and trop.is_empty()))
	print("    MESURE CA-A'3 : ★ de Jean-Mi livrées %.2f / 5 en moyenne ; derrière Tata d'au moins 10 %% en 12/1983 : %d graines sur %d, écart minimal %.1f %% ; or présenté au plus tard en 1977-09 : %d graines" % [float(etoiles_jm) / nb, jm_j2, nb, 100.0 * jm_pire, or_vu_tot])
	_p2("CA-A'3 : Jean-Mi derrière Tata d'au moins 10 %% en 12/1983 (plan en or)", jm_j2 == nb)
	_p2("CA-A'3 : or présenté au plus tard en 1977-09 sur toutes les graines", or_vu_tot == nb)
	_p2("CA-A'3 : 5 ★ de Jean-Mi livrées en moyenne", etoiles_jm >= nb * 5)
	_calibrage()


## R-MIROIR : un joueur qui ne place rien a, chaque mois, le patrimoine de Tonton Matelas ; Tata Livret = Tonton Matelas + intérêts du Livret A.
func _miroir() -> void:
	var ok_m := true
	var ok_t := true
	var ecart_max := 0.0
	var nb_sm := 0
	for g in range(1, Donnees.echelle(40, 8) + 1):
		var c := _config("depart", g)
		c["cartes"] = false
		c["projets"] = false
		var e := EtatPartie.new()
		e.demarrer(c)
		var garde := 0
		while e.fin == "" and garde < 500:
			garde += 1
			while not e.modale.is_empty():
				e.resolution_auto()
			var mat: Portefeuille = e.temoins["matelas"]
			var tata: Portefeuille = e.temoins["livret"]
			var d1 := absf(e.patrimoine(e.joueur) + e.joueur.agios + e.vie_en_attente() - e.joueur.interets_total - e.patrimoine(mat))
			var d2 := absf(e.patrimoine(tata) - (e.patrimoine(mat) + tata.interets_total))
			ecart_max = maxf(ecart_max, maxf(d1, d2))
			if d1 > 0.01:
				ok_m = false
			if d2 > 0.01:
				ok_t = false
			e.avancer()
		for ev: Dictionary in e.calendrier:
			if str(ev.get("type", "")) == "service_militaire":
				nb_sm += 1
	print("    MESURE R-MIROIR : écart maximal %.4f € ; services militaires rencontrés : %d" % [ecart_max, nb_sm])
	verifier("R-MIROIR : joueur passif (intérêts de son Livret A déduits) = Tonton Matelas et Tata Livret = Matelas + intérêts, chaque mois (solde du service militaire comprise)", ok_m and ok_t, "%.4f" % ecart_max)


## Toit : « tout au Livret A, choix b » : sans P1C l'apport de P2C (30 400 F) est atteint sur >= 60 % des graines, avec P1C sur <= 30 %.
func _calibrage() -> void:
	StrategieTest.politique_cartes = "epargner"
	var res := {}
	var nb_cal := Donnees.echelle(60, 12)
	for choix_p1 in ["P1A", "P1C"]:
		var n := 0
		var atteint := 0
		var realises := 0
		for g in range(1, nb_cal + 1):
			var e := EtatPartie.new()
			e.demarrer(_config("depart", g))
			var garde := 0
			while e.fin == "" and garde < 500:
				garde += 1
				if e.modale.get("kind", "") == "projet" and e.modale.get("etape", "") == "choix":
					e.resoudre_modale(choix_p1 if str(e.modale["id"]) == "P1" else "P2C")
					continue
				StrategieTest.jouer_mois(e, false)
				while not e.modale.is_empty():
					e.resolution_auto()
				e.avancer()
			if e.projets["projets"].has("P1") and e.projets["projets"].has("P2"):
				n += 1
				if str(e.projets["projets"]["P2"]["etat"]) == "realise":
					realises += 1
				if str(e.projets["projets"]["P1"]["etat"]) == "realise":
					atteint += 1
		res[choix_p1] = 100.0 * realises / maxf(n, 1.0)
		print("    MESURE toit : P1 = %s : P2C (apport) réalisé à la date %.0f %% (%d graines, P1 réalisé %d)" % [choix_p1, res[choix_p1], n, atteint])
		verifier("CA-A'4 : les deux projets sont choisis et menés à terme sur toutes les graines mesurées (P1 = %s)" % choix_p1, n >= nb_cal - Donnees.echelle(5, 2), "%d / %d" % [n, nb_cal])
	_p2("CA-A'4 : apport du toit atteint sans P1C sur >= 60 %% des graines (%.0f %%) et avec P1C sur <= 30 %% (%.0f %%)" % [res["P1A"], res["P1C"]], res["P1A"] >= 60.0 and res["P1C"] <= 30.0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
