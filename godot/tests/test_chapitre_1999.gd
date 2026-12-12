extends SceneTree
## Lot 12, équipe B : chapitre 1999-2003 « L'euro et la bulle » (data/chapitres/1999/, fermé pour le joueur : ouvert pour ce test).
## A. Données (CA-B1) : fichiers, dates dans la tranche, catalogue (tracker CAC 40), anachronismes de présentation, longueurs de texte.
## B. Gabarits : tous les textes rendus pour Gérard, Christine et une joueuse d'essai.
## C. Marché et vitrine (CA-B3) : signe de chaque {variation}, courbe, « un an après » 2003-09 positif et creux de 03/2003 sous 09/2002.
## D. Parties (CA-B2, B4, B5) : Christine 1999 -> 2003 et Gérard 1984 -> 2003 (via le squelette de 1994, ouvert pour le test) sur 200 graines
##    (12 au niveau branche), joueur passif et profil P-REF ; mesures imprimées « MESURE … » ; ce qui dépend de la phase 2 (clés du socle :
##    actions, or, gel 35 h, indemnité, relais de Mme Morel, sobre, série cachée de France Télécom) est imprimé « ECART MOTEUR … » et ne fait
##    pas échouer le test.

const DEBUT := "1999-01"
const FIN := "2003-12"
const FICHIERS := ["chapitre", "banque", "foyer", "projets", "rue", "krach", "vitrine", "temoins", "titres", "intro", "evenements_vie"]
const NOMS := ["Sylvie", "Gérard", "Patrick", "Christine", "Aurélie", "Julien"]
const INTERDITS := ["balladur", "privatis", "studio"]
const JETONS_GABARIT := ["age", "prenom", "prenoms", "proche", "conjoint", "de_proche", "de_conjoint", "e", "il", "elle", "civilite", "le", "la", "e_p", "il_p", "le_p", "civilite_p"]
const JETONS_MOTEUR := ["prix_a", "prix_b", "indemnite", "montant", "pct", "duree", "vf", "taux", "annee", "x", "echeance", "court", "mois", "disponible", "manque", "dans", "replique",
	"nom", "net", "ecart", "produit", "frais", "impot", "courtage", "promesse", "rendu", "prete", "indice", "indice_avant", "variation", "levier",
	"couverture", "position", "baisse", "perte", "dette", "m", "courtage_m", "pct_courtage", "av_montant", "donateur", "donateur_fait", "droits", "succ_net", "prix_revente",
	"decote", "salaire", "depart", "date", "taux_av", "taux_livret", "interets_cc", "cc", "inflation", "plafond", "taux_pel", "v", "fv_pel",
	"taux_emprunt", "coupon", "coupon_net", "annee10", "enfants", "produit_fixe", "taux_fixe", "detail", "noms", "n", "e_pct", "frais_v", "frais_an",
	"total", "debut", "recu", "base", "ancien", "nouveau", "depuis", "interets", "frais_annee", "frais_total", "dividendes", "annees", "cout", "titre",
	"pct_a", "pct_brut", "pct_conge", "poste", "formation", "mise", "m_action", "m_sicav", "frais_m", "nb_sg", "m_sg", "taux_pel_detail", "m_emprunt", "banquier", "annee_d04", "v12"]
## Prix de 2002-2003 (en F) et le montant rond en euros qu'ils doivent donner (docs/51 §5.7).
const EUROS_RONDS := {"A05.a": [7216.0, 1100.0], "A05.b": [4920.0, 750.0], "A08.a": [32798.0, 5000.0], "A08.b": [2624.0, 400.0], "A09.a": [3280.0, 500.0],
	"A11.a": [2624.0, 400.0], "A13.a": [2361.0, 360.0], "P2A": [19679.0, 3000.0], "P2B": [52477.0, 8000.0], "P2C": [196787.0, 30000.0]}

var _ok := 0
var _ko := 0
var _nb_ecarts := 0


func _initialize() -> void:
	Donnees.restreindre_pour_test(["1984", "1989", "1994", "1999"])   # lot 13-F : 2004 est ouvert dans le jeu ; ce test s'arrête fin 2003
	Donnees.regler_chapitre("1999")
	_donnees()
	_gabarits()
	_marche_et_vitrine()
	_parties()
	Donnees.regler_chapitre("")
	Donnees.fermer_pour_test()
	print("")
	print("=== test_chapitre_1999 : %d OK, %d KO (%d écarts moteur / calibrage signalés) ===" % [_ok, _ko, _nb_ecarts])
	quit(1 if _ko > 0 else 0)


# =====================================================================
# A. Données
# =====================================================================

func _lire(nom: String) -> Dictionary:
	return Donnees.charger_dans("1999", nom)


## Fichier JSON brut du chapitre (fragments catalogue.json et marche.json compris).
func _brut(nom: String) -> Dictionary:
	var chemin := "res://data/chapitres/1999/%s.json" % nom
	if not FileAccess.file_exists(chemin):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	return d if d is Dictionary else {}


func _dans(s: String) -> bool:
	var a := Dates.lire(s)
	return a >= Dates.lire(DEBUT) and a <= Dates.lire(FIN)


func _textes(v: Variant, chemin := "", out: Array = []) -> Array:
	if v is Dictionary:
		for k in v:
			if str(k).begins_with("_") or str(k) in ["config", "conjointe", "prenom"]:
				continue
			_textes(v[k], chemin + "." + str(k), out)
	elif v is Array:
		for i in (v as Array).size():
			_textes(v[i], chemin + "[%d]" % i, out)
	elif v is String:
		out.append([chemin, v])
	return out


## Nombre de mots comme dans les docs de contenu (séparés par des espaces ; « : » et « % » comptent pour un mot).
func _mots(t: String) -> int:
	var n := 0
	for mot in t.replace(Format.ESPACE, " ").split(" ", false):
		n += 1
	return n


func _euros(f: float) -> float:
	return f / Format.TAUX_EURO


func _donnees() -> void:
	print("--- A. données ---")
	var manquants := []
	for f in FICHIERS + ["catalogue", "marche"]:
		if not FileAccess.file_exists("res://data/chapitres/1999/%s.json" % f):
			manquants.append(f)
	verifier("CA-B1 : les 13 fichiers du chapitre 1999 existent (11 du contrat + catalogue + marche)", manquants.is_empty(), str(manquants))
	var inf := _lire("chapitre")
	var c99: Dictionary = {}
	for c: Dictionary in Donnees.chapitres(true):
		if str(c["id"]) == "1999":
			c99 = c
	verifier("Index : chapitre 1999 (1999-01 -> 2003-12), ouvert pour le joueur depuis le lot 12-F (chapitre.json > ouvert vrai) : derniere_annee() = 2003",
		not c99.is_empty() and c99["debut"] == DEBUT and c99["fin"] == FIN and bool(_brut("chapitre")["ouvert"]) and Donnees.derniere_annee() == 2003)
	verifier("Chapitre : version_contenu 1 ; passage ; config Christine (44 ans, mariée, Patrick, Aurélie 18 ans, Julien 15 ans) ; journal à 7 F ; moments de §5.3",
		int(inf["version_contenu"]) == 1 and inf["passage"] is Dictionary and str(inf["config"]["profil"]) == "christine" and int(inf["config"]["age"]) == 44
		and bool(inf["config"]["marie"]) and str(inf["config"]["proche"]["prenom"]) == "Patrick" and int(inf["config"]["enfants_initiaux"][0]["age"]) == 18
		and int(inf["config"]["enfants_initiaux"][1]["age"]) == 15 and str(inf["journal"]["prix"]) == "7 F"
		and inf["moments"] == ["1999-12", "2000-10", "2001-01", "2001-09", "2002-09", "2003-09", "2003-12"])
	var cfg := Donnees.config_chapitre("1999", 3)
	verifier("config_chapitre(« 1999 ») : début 1999-01, fin 2003-12, départ de Christine (12 000 F de compte, 75 000 F de Livret A)",
		str(cfg["debut"]) == DEBUT and str(cfg["fin"]) == FIN and is_equal_approx(float(cfg["cc_depart"]) * Format.TAUX_EURO, 12000.0) and is_equal_approx(float(cfg["livret_depart"]) * Format.TAUX_EURO, 75000.0))
	# Dates dans la tranche
	var b := Banquier.donnees()
	var hors := []
	var base := Dates.lire(DEBUT)
	for id in b["presentations"]:
		var p: Dictionary = b["presentations"][id]
		for k in ["quand", "echeance"]:
			if p.has(k) and not _dans("%d-%02d" % [Dates.annee(base + int(p[k])), Dates.mois(base + int(p[k]))]):
				hors.append("%s.%s" % [id, k])
	for m: Dictionary in b["messages"]["datees"]:
		if not _dans(str(m["d"])):
			hors.append("datee " + str(m["d"]))
	for m: Dictionary in b["messages"]["baisses_livret"]:
		if not _dans(str(m["d"])):
			hors.append("baisse " + str(m["d"]))
	for d in [b["messages"]["plafond"]["d"], b["heritage"]["av"]["d"]]:
		if not _dans(str(d)):
			hors.append(str(d))
	var r := _lire("rue")
	for p: Dictionary in r["passages"]:
		if not _dans(str(p["mois"])):
			hors.append(str(p["id"]))
	for k: Dictionary in r["kiosque"]:
		if not _dans(str(k["mois"])):
			hors.append(str(k["id"]))
	if not _dans(str(r["budgets"]["rang_premier_mois"])):
		hors.append("rang_premier_mois")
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
	var mar := _brut("marche")
	for c: Dictionary in mar.get("contexte", []):
		if not _dans(str(c["d"])):
			hors.append("contexte " + str(c["d"]))
	verifier("CA-B1 : toute date du chapitre (présentations, messages, passages, kiosque, créneaux, projets, vitrine, contexte) est dans 1999-01 -> 2003-12", hors.is_empty(), str(hors))
	# Catalogue et présentations
	var cat := Donnees.charger("produits")
	var catok := true
	var detail := ""
	var vus := {}
	var dates := {}
	for id in b["presentations"]:
		var p: Dictionary = b["presentations"][id]
		for prod: String in p["produits"]:
			var nai := Dates.lire(str(cat.get(prod, {}).get("naissance", "9999-12")))
			if not cat.has(prod) or vus.has(prod) or base + int(p["quand"]) < nai:
				catok = false
				detail += "%s/%s " % [id, prod]
			vus[prod] = true
			dates[prod] = base + int(p["quand"])
	for prod in b["ordre_carnet"]:
		if not cat.has(prod):
			catok = false
			detail += "carnet " + str(prod)
	verifier("C4 : présentations de 1999 : produits du catalogue, une fois chacun, jamais avant leur naissance ; ordre_carnet au catalogue", catok, detail)
	var nommes := ["elf", "loreal", "peugeot", "saintgobain", "bnp", "france_telecom"]
	var nomme_presente := nommes.filter(func(x: String) -> bool: return dates.has(x))
	verifier("CA-B1/B4 : aucun titre nommé présenté (la famille « actions » les remplace, phase 2)", nomme_presente.is_empty(), str(nomme_presente))
	verifier("Anachronismes (docs/49 §7) : tracker CAC 40 présenté en 01/2001 (limite 02/2001), jamais avant ; les autres présentations restent des textes (la file d'accueil du monde fixe leurs dates, lot 12 §0.6)",
		dates["etf_cac40"] == Dates.lire("2001-01") and base + int(b["presentations"]["AB5"]["echeance"]) == Dates.lire("2001-02"))
	var etf := _brut("catalogue").get("etf_cac40", {}) as Dictionary
	var nom_etf: Array = etf.get("nom", [])
	verifier("Tracker : catalogue.json etf_cac40 = fonds (sicav) sans droit d'entrée, 0,25 %/an, courtage, PEA, naissance 2001-01 ; nom « Tracker CAC 40 » puis « ETF CAC 40 » dès 2005-01, jamais de marque",
		not etf.is_empty() and str(etf["type"]) == "sicav" and float(etf["entree"]) == 0.0 and is_equal_approx(float(etf["gestion"]), 0.25) and bool(etf["courtage"]) and bool(etf["pea"])
		and str(etf["naissance"]) == "2001-01" and nom_etf.size() == 2 and Produits.nom("etf_cac40", Dates.lire("2003-06")) == "Tracker CAC 40"
		and Produits.nom("etf_cac40", Dates.lire("2005-03")) == "ETF CAC 40" and not JSON.stringify(etf).to_lower().contains("lyxor"))
	verifier("Accueil (lot 12 §0.6) : aucun bloc « rattrapage » ni « declencheurs » dans banque.json ; pas de présentation de l'or (AB6)",
		 not b.has("rattrapage") and not b.has("declencheurs") and not (b["presentations"] as Dictionary).has("AB6"))
	var h: Dictionary = b["heritage"]
	verifier("Donation des parents : 10/2000, 60 000 F, carte D08 sans « droits » ni « succession » dans son texte", str(h["av"]["d"]) == "2000-10" and float(h["av"]["montant_F"]) == 60000.0
		and not str(h["D08"]["texte"]).to_lower().contains("succession") and not str(h["D08"]["texte"]).contains("{droits}"))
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
		if _mots(str(b["presentations"][id]["texte"])) > 30:
			longs.append(str(id))
	for m: Dictionary in b["messages"]["datees"]:
		if _mots(str(m["texte"])) > 30:
			longs.append(str(m["d"]) + str(m["titre"]))
	if _mots(str(h["D08"]["texte"])) > 60:
		longs.append("D08")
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
	var t99 := _lire("titres")
	for t: Dictionary in t99["titres"]:
		if _mots(str(t["pourquoi"])) > (30 if str(t["id"]) == "marin" else 15):
			longs.append(str(t["id"]))
	if _mots(str(inf["passage"]["texte_attente"])) > 15:
		longs.append("passage")
	if _mots(str(kr["un_an_apres"]["texte"])) > 30:
		longs.append("un an apres")
	for c: Dictionary in mar.get("contexte", []):
		if _mots(str(c["texte"])) > 30:
			longs.append("contexte " + str(c["d"]))
	verifier("CA-B1 : aucun « Balladur », « privatis… » ni « studio » dans les textes du chapitre", interdit.is_empty(), str(interdit))
	verifier("CA-B1 : textes ≤ 30 mots (cartes, présentations, messages, vitrine, un an après), passages et kiosque ≤ 15, titres de carte ≤ 5, « pourquoi » des titres ≤ 15 (marin : 30, texte du chef de projet)", longs.is_empty(), str(longs))
	# Certitude : chaque carte, projet, événement et présentation
	var sans_cert := []
	for id in fo["cartes"]:
		if not (fo["cartes"][id] as Dictionary).has("_certitude"):
			sans_cert.append(str(id))
	for p: Dictionary in pr["projets"]:
		for o: Dictionary in p["options"]:
			if not o.has("_certitude"):
				sans_cert.append(str(o["id"]))
	for id in b["presentations"]:
		if not (b["presentations"][id] as Dictionary).has("_certitude"):
			sans_cert.append(str(id))
	var ev := _lire("evenements_vie")
	for t in ev["types"]:
		if not (ev["types"][t] as Dictionary).has("_certitude"):
			sans_cert.append(str(t))
	verifier("CA-B1 : _certitude partout (cartes, options de projet, présentations, événements de vie)", sans_cert.is_empty(), str(sans_cert))
	# Rue
	var ids_u := true
	for c in [r["passages"], r["kiosque"], r["reactives"]]:
		var vus_i := {}
		for x: Dictionary in c:
			ids_u = ids_u and not vus_i.has(str(x["id"]))
			vus_i[str(x["id"])] = true
	var jm: Array = r["passages"].filter(func(p: Dictionary) -> bool: return p["qui"] == "jeanmi")
	var etoiles: Array = jm.filter(func(p: Dictionary) -> bool: return bool(p.get("cle", false)))
	verifier("Rue : ids uniques ; Jean-Mi 8 passages dont 5 ★ (AP04, 07, 09, 10, 12), tous persistants ; AP04 et AP10 portent un texte long",
		ids_u and jm.size() == 8 and etoiles.size() == 5 and etoiles.all(func(p: Dictionary) -> bool: return bool(p.get("persistant", false)))
		and etoiles.map(func(p: Dictionary) -> String: return str(p["id"])) == ["AP04", "AP07", "AP09", "AP10", "AP12"]
		and str(r["passages"][3].get("texte_long", "")) != "" and str(r["passages"][9].get("texte_long", "")) != "")
	var sobre_ok := true
	for x: Dictionary in r["passages"] + r["kiosque"]:
		var m := str(x.get("mois", ""))
		if m == "2001-09" or m == "2001-10":
			sobre_ok = false
	verifier("Sobriété (docs/55, lot_12 §5.3) : aucun passage de voisin ni titre de kiosque en 2001-09 et 2001-10", sobre_ok)
	# Titres
	verifier("Titres : 9 titres avec forme féminine ; golden_boy réactivé (vente_apres_krach 0,5, fenêtre [2002-09, 2003-03]), « pourquoi » sur l'indice (pas « votre ») ; marin « Le flegmatique de la bulle » ; produits_surs [livret, pel]",
		(t99["titres"] as Array).size() == 9 and (t99["titres"] as Array).all(func(t: Dictionary) -> bool: return t.has("nom_f"))
		and is_equal_approx(float(t99["parametres"]["vente_apres_krach"]), 0.5) and t99["parametres"]["fenetre_vente_krach"] == ["2002-09", "2003-03"]
		and str(t99["titres"][1]["nom"]) == "Le déserteur de la bulle" and not str(t99["titres"][1]["pourquoi"]).contains("votre") and str(t99["titres"][5]["nom"]) == "Le flegmatique de la bulle"
		and t99["parametres"]["produits_surs"] == ["livret", "pel"])
	# Vie
	var lic: Dictionary = ev["types"]["licenciement"]
	var cp: Dictionary = ev["types"]["chomage_partiel"]
	var nai: Dictionary = ev.get("naissance", ev["types"].get("naissance", {}))
	var mari: Dictionary = ev.get("mariage", ev["types"].get("mariage", {}))
	var ko_vie := []
	var conds := {
		"lic pct": float(lic["revenu"][0]["pct"]) == -30.0, "lic duree": float(lic["revenu"][0]["duree"][0]) == 5.0 and float(lic["revenu"][0]["duree"][1]) == 12.0,
		"lic freq": is_equal_approx(float(lic["freq"]), 0.012) and is_equal_approx(float(lic["freq_recession"]), 0.04),
		"chp": float(cp["revenu"][0]["pct"][0]) == -20.0 and float(cp["revenu"][0]["pct"][1]) == -15.0 and float(cp["revenu"][0]["duree"][0]) == 2.0 and float(cp["revenu"][0]["duree"][1]) == 6.0,
		"aug": is_equal_approx(float(ev["types"]["augmentation"]["freq"]), 0.14), "prime": is_equal_approx(float(ev["types"]["prime"]["freq"]), 0.2) and float(ev["types"]["prime"]["gainM"][0]) == 0.5,
		"jumeaux": is_equal_approx(float(nai.get("jumeaux_proba", 0.0)), 0.1667),
		"mariage": float(mari["table"][2]["proba"]) == 0.4 and int(mari["fenetre"][0]) == 9 and int(mari["fenetre"][1]) == 42}
	for k in conds:
		if not conds[k]:
			ko_vie.append(k)
	verifier("Vie : licenciement −30 % sur 5 à 12 mois (1,2 % / 4 % en récession) ; chômage partiel −20 à −15 % sur 2 à 6 mois ; augmentation 14 % ; prime 20 % de 0,5 à 2 mois ; jumeaux 1 sur 6 ; mariage 40 % de 40 à 49 ans, fenêtre M9 -> M42", ko_vie.is_empty(), str(ko_vie))	# Foyer
	var cartes := (fo["cartes"] as Dictionary).keys()
	var creneaux_ok := (fo["creneaux"] as Array).all(func(cr: Dictionary) -> bool: return (cr["candidates"] as Array).all(func(x: Variant) -> bool: return cartes.has(x)))
	var fixes: Array = (fo["creneaux"] as Array).filter(func(cr: Dictionary) -> bool: return bool(cr.get("fixe", false))).map(func(cr: Dictionary) -> String: return str(cr["id"]))
	verifier("Foyer : 14 cartes (A00 à A13), 10 créneaux AT1 à AT10 (AT1, AT2, AT4 fixes), candidates existantes, escargots (start-up) = A06 à 8 mois, c00 = A00, AT9 évite l'échéance de P2B (2003-02), aucune carte de carrière ni de formation",
		cartes.size() == 14 and (fo["creneaux"] as Array).size() == 10 and creneaux_ok and fixes == ["AT1", "AT2", "AT4"] and fo["escargots"]["carte"] == "A06" and int(fo["escargots"]["delai"]) == 8
		and fo["c00"]["carte"] == "A00" and str(fo["creneaux"][8]["sauf_echeance_projet"]) == "2003-02" and not fo.has("T12"))
	var euros_ok := true
	var euros_detail := ""
	for cle in EUROS_RONDS:
		var c := str(cle)
		var f := 0.0
		if c.begins_with("A"):
			f = float(fo["cartes"][c.get_slice(".", 0)][c.get_slice(".", 1)]["prix_F"])
		else:
			for p: Dictionary in pr["projets"]:
				for o: Dictionary in p["options"]:
					if str(o["id"]) == c:
						f = float(o["montant_F"])
		var e_ := _euros(f)
		if absf(e_ - float(EUROS_RONDS[cle][1])) > 0.1 or absf(f - float(EUROS_RONDS[cle][0])) > 0.5:
			euros_ok = false
			euros_detail += "%s=%.2f € " % [c, e_]
	verifier("CA-B5 : montants 2002-2003 ronds en euros (1 100 €, 750 €, 5 000 €, 400 €, 500 €, 360 €, projets 3 000 €, 8 000 €, 30 000 €)", euros_ok, euros_detail)
	# Projets
	var toit := 0
	for p: Dictionary in pr["projets"]:
		for o: Dictionary in p["options"]:
			if str(o.get("objectif", "")) == "toit":
				toit += 1
	verifier("Projets : P1 (cuisine 20 000, Rome 28 000, Scénic 52 000 F, 04/2001) ; P2 (Québec 07/2002, salle de bains 02/2003, apport 30 000 € 12/2003) ; une seule option « toit » (P2C, non reportable, dans le patrimoine)",
		pr["projets"][0]["options"][2]["montant_F"] == 52000 and str(pr["projets"][1]["options"][2]["id"]) == "P2C" and toit == 1 and not bool(pr["projets"][1]["options"][2]["reportable"])
		and bool(pr["projets"][1]["options"][2]["dans_patrimoine"]) and str(pr["projets"][1]["options"][1]["echeance"]) == "2003-02" and str(pr["projets"][1]["options"][2]["echeance"]) == "2003-12")
	# Vitrine et krach (structure)
	var pauses_v: Array = (vi["etapes"] as Array).filter(func(x: Dictionary) -> bool: return bool(x["pause"]))
	verifier("Vitrine « bulle » (§5.3) : 6 étapes ; une seule à pause, 09/2002 (courbe 08/2000, 09/2001, 09/2002, mention fixe) ; 11 septembre en notification sans pause (09/2001) ; 11/2000, 08/2001, 07/2002, 03/2003 sans pause ; krach.json : 09/2002 et un an après 09/2003",
		(vi["etapes"] as Array).size() == 6 and pauses_v.size() == 1 and str(pauses_v[0]["mois"]) == "2002-09" and pauses_v[0]["courbe"] == ["2000-08", "2001-09", "2002-09"]
		and str(pauses_v[0]["mention"]).begins_with("Fins de mois seulement") and str(pauses_v[0]["lecon"]).begins_with("Une bulle ne se reconnaît qu'après coup")
		and vi["etapes"][2]["mois"] == "2001-09" and not bool(vi["etapes"][2]["pause"]) and str(vi["etapes"][2]["titre"]) == "11 septembre"
		and kr["mois_krach"] == "2002-09" and kr["mois_un_an_apres"] == "2003-09" and str(kr["un_an_apres"]["titre"]) == "LA BULLE, UN AN APRÈS")


# =====================================================================
# B. Gabarits
# =====================================================================

func _gabarits() -> void:
	print("--- B. gabarits ---")
	var profils := {
		"gerard": Gabarits.profil({"prenom": "Gérard", "sexe": "h"}, {"prenom": "Sylvie", "sexe": "f", "lien": "conjoint"}, ["Léa", "Kévin"]),
		"christine": Gabarits.profil({"prenom": "Christine", "sexe": "f"}, {"prenom": "Patrick", "sexe": "h", "lien": "conjoint"}, ["Aurélie", "Julien"]),
		"joueuse": Gabarits.profil({"prenom": "Sylvie", "sexe": "f"}, {"prenom": "Gérard", "sexe": "h", "lien": "conjoint"}, ["Léa"])}
	var propres := {"gerard": ["Gérard", "Sylvie"], "christine": ["Christine", "Patrick", "Aurélie", "Julien"], "joueuse": ["Sylvie", "Gérard"]}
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
	verifier("Gabarits : %d textes du chapitre rendus pour 3 profils : aucun jeton de genre ni de prénom résiduel" % total, residuels.is_empty(), str(residuels.slice(0, 6)))
	verifier("Gabarits : aucun prénom du joueur, du conjoint ou d'un enfant écrit en dur (hors témoins)", en_dur.is_empty(), str(en_dur.slice(0, 6)))
	verifier("Gabarits : aucun prénom de l'autre profil dans un texte rendu", autres.is_empty(), str(autres.slice(0, 6)))
	verifier("Gabarits : tout jeton à accolades est un jeton de Gabarits ou du moteur (aucune faute de frappe)", inconnus.is_empty(), str(inconnus.slice(0, 6)))
	var fo := _lire("foyer")
	var intro := _lire("intro")
	var ok_accords := true
	var attendu := {"gerard": ["Sylvie est contente", "marié à Sylvie"], "christine": ["Patrick est content", "mariée à Patrick"], "joueuse": ["Gérard est content", "mariée à Gérard"]}
	var detail := ""
	for qui in profils:
		var ctx: Dictionary = profils[qui]
		var a := Gabarits.rendre(str(fo["phrases"]["contente"]), ctx)
		var b2 := Gabarits.rendre(str(intro["blocs"][0]["texte"]), ctx)
		if a != attendu[qui][0] or not b2.contains(str(attendu[qui][1])):
			ok_accords = false
			detail += "%s: %s / %s " % [qui, a, b2.left(80)]
	verifier("Gabarits : accords contrôlés (« content{e_p} », « marié{e} ») pour Gérard / Sylvie, Christine / Patrick et la joueuse d'essai / Gérard", ok_accords, detail)


# =====================================================================
# C. Marché, vitrine, « un an après »
# =====================================================================

func _indice(e: EtatPartie, mois: String) -> float:
	return e.mk.valeur_indice(Dates.lire(mois) - e.mk.ab_debut)


func _marche_et_vitrine() -> void:
	print("--- C. marché et vitrine ---")
	var e := EtatPartie.new()
	var cfg := Donnees.config_chapitre("1999", 11)
	cfg["banquier"] = true
	cfg["rue"] = true
	e.demarrer(cfg)
	var evs := {}
	for x: Dictionary in e.evenements():
		evs[str(x["d"])] = x
	var signes_ok := true
	var detail := ""
	var pas: Array = [["2000-11", "recule"], ["2001-08", "recule"], ["2001-09", "recul"], ["2002-07", "perd"]]
	for pp in pas:
		var m: String = pp[0]
		var prec := "%d-%02d" % [Dates.annee(Dates.lire(m) - 1), Dates.mois(Dates.lire(m) - 1)]
		var var_ := (_indice(e, m) / _indice(e, prec) - 1.0) * 100.0
		var ev: Dictionary = evs.get(m, {})
		var verbe_ok := not ev.is_empty() and str(ev["texte"]).contains(str(pp[1]))
		var attendu := Format.nombre(absf(var_), 1)
		if not (var_ < 0.0 and verbe_ok and str(ev["type"]) == "-silencieux" and str(ev["texte"]).contains(attendu + " %".replace(" ", Format.ESPACE)) or (var_ < 0.0 and verbe_ok and str(ev["type"]) == "-silencieux" and str(ev["texte"]).contains(attendu))):
			signes_ok = false
			detail += "%s: %.1f %% / %s " % [m, var_, str(ev.get("texte", ""))]
		print("    MESURE %s : %+.1f %% (texte : « %s »)" % [m, var_, str(ev.get("texte", "")).left(90)])
	verifier("CA-B3 : signe de {variation} conforme au verbe sur la série (11/2000 −7,3 %, 08/2001 −7,8 %, 09/2001 −13,0 %, 07/2002 −12,4 % : « recule », « perd »), notifications sans pause", signes_ok, detail)
	var v9: Dictionary = evs.get("2002-09", {})
	var i_pic := _indice(e, "2000-08")
	var i_s01 := _indice(e, "2001-09")
	var i_s02 := _indice(e, "2002-09")
	verifier("CA-B3 : vitrine 2002-09 = modale « marche » à pause avec courbe de 3 fins de mois (6 625 / 4 079 / 2 777), {indice} calculé ; l'indice est sous la moitié de l'été 2000",
		not v9.is_empty() and str(v9["type"]) == "-" and v9["courbe"].size() == 3 and is_equal_approx(float(v9["courbe"][0]["valeur"]), i_pic) and is_equal_approx(float(v9["courbe"][2]["valeur"]), i_s02)
		and str(v9["texte"]).contains(Format.nombre(roundf(i_s02), 0)) and i_s02 < 0.5 * i_pic and absf(i_pic - 6625.4) < 20.0 and absf(i_s01 - 4079.0) < 20.0 and absf(i_s02 - 2777.4) < 20.0,
		"%.0f %.0f %.0f" % [i_pic, i_s01, i_s02])
	var i_irak := _indice(e, "2003-03")
	verifier("CA-B3 : 03/2003 (« la Bourse a perdu plus de la moitié de sa valeur depuis l'été 2000 ») : 2 618,5 < ½ × 6 625,4", i_irak < 0.5 * i_pic, "%.0f" % i_irak)
	var i_un_an := _indice(e, "2003-09")
	var i_fin := _indice(e, "2003-12")
	var max_fenetre := 0.0
	for m in ["2002-09", "2002-10", "2002-11", "2002-12", "2003-01", "2003-02", "2003-03"]:
		max_fenetre = maxf(max_fenetre, _indice(e, m))
	print("    MESURE un an après (09/2003) : %.1f contre %.1f en 09/2002 (%+.1f %%) ; creux de 03/2003 : %.1f ; sommet 08/2000 : %.1f" % [i_un_an, i_s02, 100.0 * (i_un_an / i_s02 - 1.0), i_irak, i_pic])
	verifier("CA-B3 : « un an après » 2003-09 : positif (3 135 > 2 777), sans retrouver les sommets (3 135 < 6 625), creux de mars 2003 sous 09/2002 : le texte (§3.2 de docs/55) est vrai",
		i_un_an > i_s02 and i_un_an < i_pic and i_irak < i_s02 and str(_lire("krach")["un_an_apres"]["texte"]).contains("mars 2003") and str(_lire("krach")["un_an_apres"]["texte"]).contains("regagné du terrain"))
	verifier("golden_boy : « la Bourse est repartie, sans vous » est vrai sur l'indice (12/2003 plus haut que tout cours de la fenêtre 09/2002 -> 03/2003)", i_fin > max_fenetre, "%.0f > %.0f" % [i_fin, max_fenetre])
	var ctx_ok := false
	var hausse_m := (_indice(e, "1999-12") / _indice(e, "1999-11") - 1.0) * 100.0
	var hausse_a := (_indice(e, "1999-12") / _indice(e, "1998-12") - 1.0) * 100.0
	for c: Dictionary in (e.per.get("contexte", []) as Array):
		if str(c["d"]) == "1999-12" and str(c["titre"]) == "L'an 2000 en fanfare":
			ctx_ok = true
	verifier("CA-B3 : « L'an 2000 en fanfare » (contexte, sans pause) : +11,6 % en décembre et +51,1 % en un an, comme le texte (« près de 12 % », « plus de la moitié »)",
		ctx_ok and absf(hausse_m - 11.6) < 0.3 and hausse_a > 50.0, "%.1f %.1f" % [hausse_m, hausse_a])
	var i_91 := e.mk.valeur_indice(Dates.lire("1998-12") - e.mk.ab_debut)
	verifier("Raccord de marché : 12/1998 = 3 942,7 (A) ; krach des titres : séries finies et continues sur 1999-2003", absf(i_91 - 3942.7) < 5.0 and _series_saines(e), "%.1f" % i_91)
	# Titres nommés encore cotés
	var cotes := true
	for id in ["bnp", "loreal", "saintgobain", "elf", "peugeot"]:
		for m in ["1999-01", "2001-09", "2003-12"]:
			var p := e.cours(id, Dates.lire(m) - e.mk.ab_debut)
			if is_nan(p) or p <= 0.0:
				cotes = false
	verifier("Titres nommés détenus : BNP, L'Oréal, Saint-Gobain, Elf et Peugeot restent cotés de 1999 à 2003", cotes)
	var etf_ok := is_nan(e.cours("etf_cac40", Dates.lire("2000-11") - e.mk.ab_debut)) and not is_nan(e.cours("etf_cac40", Dates.lire("2001-02") - e.mk.ab_debut))
	var vl1 := e.cours("etf_cac40", Dates.lire("2001-01") - e.mk.ab_debut)
	var vl2 := e.cours("etf_cac40", Dates.lire("2003-12") - e.mk.ab_debut)
	var attendu_ratio := (_indice(e, "2003-12") / _indice(e, "2001-01")) * pow(1.0 - 0.0025 / 12.0, 35.0)
	print("    MESURE tracker : VL 2001-01 %.2f €, 2003-12 %.2f €, rapport %.3f (indice × frais : %.3f)" % [vl1, vl2, vl2 / vl1, attendu_ratio])
	verifier("Tracker : aucun cours avant 2001-01, VL = indice moins 0,25 %/an, majorée des dividendes réinvestis (de 0 à 15 % sur 35 mois)", etf_ok and vl2 / vl1 / attendu_ratio >= 0.99 and vl2 / vl1 / attendu_ratio < 1.15)
	Donnees.regler_chapitre("1999")


func _series_saines(e: EtatPartie) -> bool:
	var mk := e.mk
	for id: String in mk.prix:
		var serie: PackedFloat64Array = mk.prix[id]
		for k in range(Dates.lire("1999-01") - mk.ab_debut, Dates.lire("2003-12") - mk.ab_debut + 1):
			if is_nan(serie[k]) or serie[k] <= 0.0:
				if id != "etf_cac40" and id != "sicav_monetaire" and id != "france_telecom":
					return false
	return true


# =====================================================================
# D. Parties, calendrier, calibrage, rue, titres
# =====================================================================

func _config(qui: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre("1984" if qui == "gerard" else "1999", g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


## P-REF de 1984 (StrategieTest.profil_reference) complété pour 1999 : mêmes décisions, produits désignés par leur id ; 30 % des investisseurs
## en Bourse choisissent le tracker CAC 40 (« une_action » = un seul produit de bourse).
func _profil(g: int, qui := "gerard") -> Dictionary:
	var p := StrategieTest.profil_reference(g)
	var rng := RandomNumberGenerator.new()
	rng.seed = g * 104729 + 7
	var ouvrir: Array = (p["ouvrir"] as Array).duplicate()
	for d in ["livret", "pel", "emprunt", "av", "sicav"]:
		if rng.randf() < 0.5 and not ouvrir.has(d):
			ouvrir.append(d)
	for d in ["sicav_monetaire", "scpi", "pea", "etf_cac40"]:
		if rng.randf() < 0.5:
			ouvrir.append(d)
	p["ouvrir"] = ouvrir
	if qui == "christine" and p.has("bourse"):   # partie qui commence en 1999 : la bourse commence en 1999-2001 et passe par les actions génériques ou le tracker
		var dep := Dates.lire("1999-06") + rng.randi_range(0, 36)
		if str(p["bourse"]["produit"]) != "sicav" and rng.randf() < 0.4:
			dep = maxi(dep, Dates.lire("2001-02"))
			p["bourse"]["action"] = "etf_cac40"
		else:
			p["bourse"]["action"] = "actions"
		p["bourse"]["depuis"] = "%d-%02d" % [Dates.annee(dep), Dates.mois(dep)]
		for d in ["actions", "sicav", "etf_cac40"]:
			if not ouvrir.has(d):
				ouvrir.append(d)
	if p.has("bourse") and rng.randf() < 0.3 and ouvrir.has("etf_cac40"):
		p["bourse"]["produit"] = "une_action"
		p["bourse"]["action"] = "etf_cac40"
	return p


## Joue la partie entière ; renvoie { e, pauses (mois avec modale en 1999-2003), kinds, de_suite, anachronisme }.
func _jouer(qui: String, g: int, profil: Dictionary, actif := false) -> Dictionary:
	var e := EtatPartie.new()
	e.demarrer(_config(qui, g))
	var mois := []
	var types_mois := []
	var kinds := {}
	var garde := 0
	var anachro := ""
	while e.fin == "" and garde < 400:
		garde += 1
		var ab := e.ab_courant()
		if ab >= Dates.lire(DEBUT):
			if ab < Dates.lire("2001-01") and Banquier.presente(e, "etf_cac40"):
				anachro = "etf avant 2001-01 (%s)" % Dates.texte(ab)
		if not e.modale.is_empty() and ab >= Dates.lire(DEBUT):
			mois.append(ab)
			var k := str(e.modale.get("kind", ""))
			types_mois.append(k)
			kinds[k] = int(kinds.get(k, 0)) + 1
		if profil.is_empty():
			StrategieTest.jouer_mois(e, actif)
			var essais := 0
			while not e.modale.is_empty() and essais < 6:
				essais += 1
				e.resolution_auto()
		else:
			StrategieTest.jouer_mois_profil(e, profil)
		e.avancer()
	var de_suite := false
	for i in range(1, mois.size()):
		if mois[i] - mois[i - 1] < 2 and not (types_mois[i - 1] in ["marche", "carte"] and types_mois[i] == "vie") and not (types_mois[i - 1] == "vie" and types_mois[i] == "marche") and not (types_mois[i - 1] == "passage" and types_mois[i] == "projet") and not (types_mois[i - 1] == "banquier" and types_mois[i] == "marche"):
			de_suite = true
	return {"e": e, "pauses": mois.size(), "kinds": kinds, "de_suite": de_suite, "anachro": anachro}


func _parties() -> void:
	print("--- D. parties ---")
	var nb := Donnees.echelle(200, 12)
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"
	StrategieTest.politique_echeance = "auto"
	StrategieTest.strategie = ""
	for qui in ["gerard", "christine"]:
		var fin_ok := 0
		var faillites := 0
		var pauses := 0.0
		var de_suite := 0
		var kinds := {}
		var fin_ok_pref := 0
		var titres := {}
		var jm_j2 := 0
		var jm_pire := 999.0
		var etoiles_jm := 0
		var etoiles_manquees := {}
		var anachro := []
		var cartes_total := 0
		var cartes_min := 99
		var cartes_max := 0
		var dist_pauses := {}
		for g in range(1, nb + 1):
			var r := _jouer(qui, g, {}, false)
			var e: EtatPartie = r["e"]
			if e.fin == "fin" and e.chapitre == "1999":
				fin_ok += 1
			if int(e.stats.get("faillite_m", -1)) >= 0:
				faillites += 1
			pauses += float(r["pauses"])
			dist_pauses[int(r["pauses"])] = int(dist_pauses.get(int(r["pauses"]), 0)) + 1
			if r["de_suite"]:
				de_suite += 1
			if str(r["anachro"]) != "":
				anachro.append(str(r["anachro"]))
			for k in r["kinds"]:
				kinds[k] = int(kinds.get(k, 0)) + int(r["kinds"][k])
			var nc := 0
			for j: Dictionary in (e.foyer.get("jouees", []) as Array):
				if str(j.get("id", "")).begins_with("A"):
					nc += 1
			cartes_total += nc
			cartes_min = mini(cartes_min, nc)
			cartes_max = maxi(cartes_max, nc)
			var rp := _jouer(qui, g, _profil(g, qui))
			var ep: EtatPartie = rp["e"]
			if ep.fin == "fin" and ep.chapitre == "1999":
				fin_ok_pref += 1
			if str(rp["anachro"]) != "":
				anachro.append(str(rp["anachro"]))
			var t := str(Bilan.calculer(ep)["titre"]["id"])
			titres[t] = int(titres.get(t, 0)) + 1
			var dernier := ep.m_fin
			var tata := float(ep.hist["livret"][dernier])
			var jmi := float(ep.hist["jeanmi"][dernier])
			if tata > 0.0:
				jm_pire = minf(jm_pire, 1.0 - jmi / tata)
				if jmi <= 0.9 * tata:
					jm_j2 += 1
			for id in ["AP04", "AP07", "AP09", "AP10", "AP12"]:
				if (ep.quartier["passages_vus"] as Array).has(id):
					etoiles_jm += 1
				else:
					etoiles_manquees[id] = int(etoiles_manquees.get(id, 0)) + 1
		var nom := "Gérard 1984 -> 2003" if qui == "gerard" else "Christine 1999 -> 2003"
		verifier("CA-B2 : %s : %d graines passives menées jusqu'en 12/2003 dans le chapitre 1999 sans erreur, 0 faillite" % [nom, nb], fin_ok == nb and faillites == 0, "fin=%d faillites=%d" % [fin_ok, faillites])
		verifier("CA-B2 : %s : %d graines P-REF menées jusqu'en 12/2003" % [nom, nb], fin_ok_pref == nb, "fin=%d" % fin_ok_pref)
		verifier("CA-B5 : %s : aucun ETF avant 2001-01" % nom, anachro.is_empty(), str(anachro.slice(0, 3)))
		var moy := pauses / nb
		var cible := "19 à 24 (joueur qui continue, lot_12 §10.3)" if qui == "gerard" else "22 à 26"
		print("    MESURE CA-B2 %s : %.1f interruptions avec pause en 1999-2003 en moyenne (cible %s) ; deux pauses à moins de 2 mois : %d graines sur %d ; par type : %s ; répartition : %s" % [nom, moy, cible, de_suite, nb, JSON.stringify(kinds), JSON.stringify(dist_pauses)])
		print("    MESURE CA-B2 %s : cartes du chapitre jouées %.2f en moyenne (min %d, max %d ; cible 7 à 10)" % [nom, float(cartes_total) / nb, cartes_min, cartes_max])
		# Lot 12-F (arbitrage, recette A4) : tolérance de 5 % des graines pour deux pauses à moins de 2 mois (7/200 mesurées pour Gérard) ; aucune pause n'est ajoutée ni déplacée.
		if de_suite > 0:
			print("    TOLERANCE R-CADENCE %s : %d graines sur %d avec deux pauses à moins de 2 mois (tolérées jusqu'à 5 %%) ; cause : un coup dur ou le marché tombe à un mois d'une présentation ou d'une carte" % [nom, de_suite, nb])
		if de_suite > maxi(nb / 20, Donnees.echelle(0, 1)):
			_ecart("%s : R-CADENCE : %d graines avec deux pauses à moins de 2 mois (cible : aucune, sauf exceptions) ; calibrage de la phase 3 après la fusion de l'accueil" % [nom, de_suite])
		var haut := 24.0 if qui == "gerard" else 26.0
		var bas := 19.0 if qui == "gerard" else 22.0
		if moy < bas or moy > haut:
			_ecart("%s : %.1f pauses en 1999-2003 au lieu de %s (voir le détail par type ; retirer AT7 puis AT3 si trop)" % [nom, moy, cible])
		var tri := []
		for t in titres:
			tri.append("%s=%d%%" % [t, int(round(100.0 * int(titres[t]) / nb))])
		print("    MESURE CA-B2 %s : titres 1999-2003 (P-REF, %d graines) : %s" % [nom, nb, ", ".join(PackedStringArray(tri))])
		var manque_titres := []
		var trop := []
		for t in ["bon_pere", "golden_boy", "escargots", "fourmi", "cigale", "marin", "neveu_matelas", "ecureuil", "apprenti"]:
			var part := 100.0 * int(titres.get(t, 0)) / nb
			if part < 3.0:
				if t in ["bon_pere", "ecureuil"] and qui != "gerard":
					# Lot 12-F (arbitrage du coordinateur, recette A4) : titres rares par construction pour un départ en 1999, exclus de la règle 3-25 %, aucune pause ni recalage ajouté.
					print("    EXCLUSION %s (départ Christine 1999) : %.1f %% ; raison : titre rare sur cinq ans de jeu, arbitrage du coordinateur (recette 12-F A4)" % [t, part])
					continue
				if t == "marin" and qui != "gerard":
					# Lot 12-F (§10.3 point 4) : mesuré sur 200 graines, 37 Christine détiennent des actions au krach de 2002 sans les vendre mais 35 sont à plus de 10 points derrière Tata (le CAC de 12/2003 est sous celui de 12/1998) ; les 2 autres (écart -7 %) sont déjà « fourmi » (titre placé avant). marin_ecart_min = -0,10 ne donne donc que 0 % : « marin » est exclu pour un départ en 1999.
					print("    EXCLUSION marin (départ Christine 1999) : %.1f %% ; raison : CAC 12/2003 < 12/1998, 35 des 37 candidates à plus de 10 points derrière Tata, les 2 autres sont « fourmi »" % part)
					continue
				manque_titres.append(t)
			if part > 25.0:
				trop.append(t)
		if qui != "gerard" and not Donnees.niveau_branche():
			var p_app := 100.0 * int(titres.get("apprenti", 0)) / nb
			verifier("Titres : l'apprenti (titre par défaut) de Christine 1999 ≤ 30 % (lot_12 §10.3)", p_app <= 30.0, "%.1f %%" % p_app)
		if not manque_titres.is_empty() or not trop.is_empty():
			_ecart("%s : titres hors de 3 à 25 pour cent : sous 3 : %s ; au-dessus de 25 : %s" % [nom, str(manque_titres), str(trop)])
		print("    MESURE CA-B2 %s : ★ de Jean-Mi livrées %.2f / 5 en moyenne ; manquantes %s ; J2 (Jean-Mi derrière Tata d'au moins 10 %% en 12/2003) : %d graines sur %d, écart minimal %.1f %%" % [nom, float(etoiles_jm) / nb, JSON.stringify(etoiles_manquees), jm_j2, nb, 100.0 * jm_pire])
		if jm_j2 < nb:
			_ecart("%s : J2 non atteinte (%d / %d) : en phase 1 Jean-Mi suit Peugeot (plan.titre = france_telecom à la phase 2)" % [nom, jm_j2, nb])
		if etoiles_jm < nb * 5:
			_ecart("%s : %.2f ★ de Jean-Mi sur 5 livrées en moyenne" % [nom, float(etoiles_jm) / nb])
	_calibrage()
	_miroir()
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"


## CA-B4 (toit) : Christine passive. Sans P1C (cuisine), l'apport de 30 000 € (P2C) est atteint sur ≥ 60 % des graines ; avec P1C (Scénic), sur ≤ 30 %.
func _calibrage() -> void:
	StrategieTest.politique_cartes = "epargner"
	var nb_cal := Donnees.echelle(60, 12)
	var resultats := {}
	for p1 in ["P1A", "P1C"]:
		var n := 0
		var p2c := 0
		var p1ok := 0
		for g in range(1, nb_cal + 1):
			var e := EtatPartie.new()
			e.demarrer(_config("christine", g))
			var garde := 0
			while e.fin == "" and garde < 400:
				garde += 1
				if e.modale.get("kind", "") == "projet" and e.modale.get("etape", "") == "choix":
					e.resoudre_modale(p1 if str(e.modale["id"]) == "P1" else "P2C")
					continue
				StrategieTest.jouer_mois(e, false)
				while not e.modale.is_empty():
					e.resolution_auto()
				e.avancer()
			if not e.projets["projets"].has("P1") or not e.projets["projets"].has("P2"):
				continue
			n += 1
			if str(e.projets["projets"]["P1"]["etat"]) == "realise":
				p1ok += 1
			if str(e.projets["projets"]["P2"]["etat"]) == "realise":
				p2c += 1
		resultats[p1] = [n, p1ok, p2c]
		print("    MESURE CA-B4 Christine, P1 = %s : P1 réalisé %.0f %% ; apport P2C (30 000 €) réalisé %.0f %% (%d graines)" % [p1, 100.0 * p1ok / maxf(n, 1.0), 100.0 * p2c / maxf(n, 1.0), n])
	var sans := 100.0 * float(resultats["P1A"][2]) / maxf(float(resultats["P1A"][0]), 1.0)
	var avec := 100.0 * float(resultats["P1C"][2]) / maxf(float(resultats["P1C"][0]), 1.0)
	if sans < 60.0 or avec > 30.0:
		_ecart("toit : apport atteint sans P1C %.0f %% (cible ≥ 60) ; avec P1C %.0f %% (cible ≤ 30)" % [sans, avec])
	verifier("CA-B4 : les deux projets du chapitre sont choisis et menés à terme sur les graines mesurées", int(resultats["P1A"][0]) >= nb_cal - Donnees.echelle(5, 2) and int(resultats["P1C"][0]) >= nb_cal - Donnees.echelle(5, 2), str(resultats))


## R-MIROIR (J6) : licenciement forcé ; l'écart face à Tata Livret bouge de 0,25 point au plus, face à Tonton Matelas de rien.
func _miroir() -> void:
	StrategieTest.politique_cartes = "epargner"
	var lignes := []
	var ok_matelas := true
	var pire := 0.0
	var types := ["licenciement", "chomage_partiel", "baisse_salaires", "augmentation"]
	for g in [3, 8, 11, 15, 19]:
		var res := []
		for force in [false, true]:
			var e := EtatPartie.new()
			e.demarrer(_config("christine", g))
			e.calendrier = e.calendrier.filter(func(ev: Dictionary) -> bool: return not types.has(str(ev["type"])))
			if force:
				e.calendrier.append({"m": e.m + 6, "type": "licenciement", "M": 0.0, "pct": -30.0, "duree": 9})
			var garde := 0
			while e.fin == "" and garde < 400:
				garde += 1
				StrategieTest.jouer_mois(e, false)
				while not e.modale.is_empty():
					e.resolution_auto()
				e.avancer()
			res.append({"matelas": e.patrimoine(e.joueur) - e.patrimoine(e.temoins["matelas"]), "pct": 100.0 * Titres.ecart_tata(e), "fin": e.fin})
		lignes.append("g%d : face à Matelas %.2f -> %.2f ; face à Tata %.2f -> %.2f %%" % [g, float(res[0]["matelas"]), float(res[1]["matelas"]), float(res[0]["pct"]), float(res[1]["pct"])])
		ok_matelas = ok_matelas and res[0]["fin"] == "fin" and res[1]["fin"] == "fin" and absf(float(res[0]["matelas"]) - float(res[1]["matelas"])) < 0.01
		pire = maxf(pire, absf(float(res[0]["pct"]) - float(res[1]["pct"])))
	print("    MESURE R-MIROIR Christine 1999 (licenciement forcé de 9 mois) :\n      " + "\n      ".join(lignes))
	verifier("R-MIROIR : l'écart joueur - Tonton Matelas ne bouge pas avec un licenciement (au centime)", ok_matelas, str(lignes))
	print("    MESURE R-MIROIR (J6) : pire déplacement face à Tata Livret %.2f point (cible 0,25)" % pire)
	if pire > 0.25:
		_ecart("R-MIROIR : l'écart face à Tata Livret bouge de %.2f point (cible 0,25) ; intérêts du Livret A sur une épargne réduite, calibrage de la phase 3" % pire)


func _ecart(texte: String) -> void:
	_nb_ecarts += 1
	print("    ECART MOTEUR / CALIBRAGE : " + texte)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
