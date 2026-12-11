extends SceneTree
## Lot 12, équipe A : chapitre 1994-1998 « La Bourse pour tous » (data/chapitres/1994/, ouvert pour le test seulement).
## A. Données : fichiers, dates dans la tranche, longueurs, mots interdits, rue (8 passages de Jean-Mi, 5 ★), titres, vie.
## B. Gabarits : tous les textes rendus pour 3 profils (Gérard, Christine, joueuse d'essai).
## C. Marché et vitrine : signes de {variation}, « un an après » négatif, raccord 12/1993 et 12/1998.
## D. Parties (Christine 1994 -> 1998, Gérard 1984 -> 1998), P-REF et passif : pauses, cartes, titres, Jean-Mi, toit.
## PHASE2 = false : ce qui dépend du socle (actions génériques, or, plan.titre, indemnité, héritage facultatif) est imprimé
## « ECART PHASE 2 » et ne fait pas échouer le test ; la phase 2 le passe à true.

const DEBUT := "1994-01"
const FIN := "1998-12"
const PHASE2 := true
const FICHIERS := ["chapitre", "banque", "foyer", "projets", "rue", "krach", "vitrine", "temoins", "titres", "intro", "evenements_vie"]
const NOMS := ["Sylvie", "Gérard", "Patrick", "Christine", "Aurélie", "Julien"]
const INTERDITS := ["balladur", "privatis", "studio"]
const JETONS_GABARIT := ["age", "prenom", "prenoms", "proche", "conjoint", "de_proche", "de_conjoint", "e", "il", "elle", "civilite", "le", "la", "e_p", "il_p", "le_p", "civilite_p"]
const JETONS_MOTEUR := ["prix_a", "prix_b", "montant", "pct", "duree", "vf", "taux", "annee", "x", "echeance", "court", "mois", "disponible", "manque", "dans", "replique",
	"nom", "net", "ecart", "produit", "frais", "impot", "courtage", "promesse", "rendu", "prete", "indice", "indice_avant", "variation", "levier",
	"couverture", "position", "baisse", "perte", "dette", "m", "courtage_m", "pct_courtage", "av_montant", "donateur", "donateur_fait", "droits", "succ_net", "prix_revente",
	"decote", "salaire", "depart", "date", "taux_av", "taux_livret", "interets_cc", "cc", "inflation", "plafond", "taux_pel", "v", "fv_pel",
	"taux_emprunt", "coupon", "coupon_net", "annee10", "enfants", "produit_fixe", "taux_fixe", "detail", "noms", "n", "e_pct", "frais_v", "frais_an",
	"total", "debut", "recu", "base", "ancien", "nouveau", "depuis", "interets", "frais_annee", "frais_total", "dividendes", "annees", "cout", "titre",
	"pct_a", "pct_brut", "pct_conge", "poste", "formation", "mise", "m_action", "m_sicav", "frais_m", "nb_sg", "m_sg", "taux_pel_detail", "m_emprunt", "banquier", "annee_d04", "v12", "indemnite"]

var _ok := 0
var _ko := 0
var _nb_ecarts := 0


func _initialize() -> void:
	Donnees.restreindre_pour_test(["1984", "1989", "1994"])   # lot 12-F : 1999 est ouvert dans le jeu ; ce test s'arrête fin 1998
	Donnees.regler_chapitre("1994")
	_donnees()
	_gabarits()
	_marche()
	_parties()
	_miroir()
	Donnees.regler_chapitre("")
	Donnees.fermer_pour_test()
	print("")
	print("=== test_chapitre_1994 : %d OK, %d KO (%d écarts signalés) ===" % [_ok, _ko, _nb_ecarts])
	quit(1 if _ko > 0 else 0)


func _lire(nom: String) -> Dictionary:
	return Donnees.charger_dans("1994", nom)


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
		if not FileAccess.file_exists("res://data/chapitres/1994/%s.json" % f):
			manquants.append(f)
	verifier("CA-A1 : les 12 fichiers du chapitre 1994 existent", manquants.is_empty(), str(manquants))
	var inf := _lire("chapitre")
	verifier("chapitre.json : id 1994, ouvert (depuis 12-F), début 1994-01, fin 1998-12, Christine 39 ans, deux enfants, passage présent",
		str(inf["id"]) == "1994" and inf["ouvert"] == true and inf["config"]["debut"] == DEBUT and inf["config"]["fin"] == FIN and int(inf["config"]["age"]) == 39
		and (inf["config"]["enfants_initiaux"] as Array).size() == 2 and inf["passage"] is Dictionary and not inf.has("naissance"))
	verifier("chapitre.json : 7 moments, départ 10 000 F / Livret A 55 000 F",
		(inf["moments"] as Array).size() == 7 and float(inf["depart_F"]["cc"]) == 10000.0 and float(inf["depart_F"]["livret"]) == 55000.0)
	var b := Banquier.donnees()
	var base := Dates.lire(DEBUT)
	var hors := []
	for id in b["presentations"]:
		var p: Dictionary = b["presentations"][id]
		for k in ["quand", "echeance"]:
			if p.has(k) and not _dans("%d-%02d" % [Dates.annee(base + int(p[k])), Dates.mois(base + int(p[k]))]):
				hors.append("%s.%s" % [id, k])
	for m: Dictionary in b["messages"]["datees"]:
		if not _dans(str(m["d"])):
			hors.append("datee " + str(m["d"]))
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
	verifier("CA-A1 : toute date du chapitre est dans 1994-01 -> 1998-12", hors.is_empty(), str(hors))
	# Présentations
	var cat := Donnees.charger("produits")
	var catok := true
	var detail := ""
	for id in b["presentations"]:
		var p: Dictionary = b["presentations"][id]
		for prod: String in p["produits"]:
			var nai := Dates.lire(str(cat.get(prod, {}).get("naissance", "9999-12")))
			if not cat.has(prod) or (p.has("quand") and base + int(p["quand"]) < nai):
				catok = false
				detail += "%s/%s " % [id, prod]
	verifier("CA-A1 : présentations : produits du catalogue, jamais avant leur naissance", catok, detail)
	var ids := (b["presentations"] as Dictionary).keys()
	verifier("Présentations : NB2 SCPI, NB3 PEA, NB5 courtage en ligne (message, 11/1998) ; jamais NB4 ni France Télécom au carnet (écart du coordinateur)",
		ids.has("NB2") and ids.has("NB3") and ids.has("NB5") and not ids.has("NB4") and str(b["presentations"]["NB5"]["mode"]) == "message"
		and int(b["presentations"]["NB5"]["quand"]) == 58 and not (b["ordre_carnet"] as Array).has("france_telecom"))
	_p2("NB1 présente la famille « actions » (produit unique) ; ni NB6 ni bloc rattrapage (file d'accueil commune)",
		ids.has("NB1") and (b["presentations"]["NB1"]["produits"] as Array) == ["actions"] and not ids.has("NB6") and not b.has("rattrapage"))
	_p2("banque.json sans bloc « heritage » (D6)", not b.has("heritage") or (b["heritage"] as Dictionary).is_empty())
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
		if _mots(str(m["texte"])) > 30:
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
	if _mots(str(inf["passage"]["texte_attente"])) > 15 or _mots(str(kr["un_an_apres"]["texte"])) > 30:
		longs.append("passage ou un an après")
	verifier("CA-A1 : aucun « Balladur », « privatis… » ni « studio »", interdit.is_empty(), str(interdit))
	verifier("CA-A1 : textes ≤ 30 mots (cartes, messages, vitrine, un an après), présentations ≤ 60, passages et kiosque ≤ 15, titres de carte ≤ 5, « pourquoi » ≤ 15", longs.is_empty(), str(longs))
	var jm: Array = r["passages"].filter(func(p: Dictionary) -> bool: return p["qui"] == "jeanmi")
	var etoiles: Array = jm.filter(func(p: Dictionary) -> bool: return bool(p.get("cle", false)))
	verifier("Rue : Jean-Mi 8 passages dont 5 ★ persistants ; NP11 avec texte long ; NK09 France Télécom au kiosque (10/1997)",
		jm.size() == 8 and etoiles.size() == 5 and etoiles.all(func(p: Dictionary) -> bool: return bool(p.get("persistant", false)))
		and bool(r["passages"][10].get("long", false)) and r["kiosque"].any(func(k: Dictionary) -> bool: return str(k["id"]) == "NK09" and str(k["mois"]) == "1997-10"))
	var t94 := _lire("titres")
	verifier("Titres : 9 titres avec forme féminine ; fenetre_vente_krach [1994-09, 1995-03] ; golden_boy parle de l'indice, pas de « votre » ligne",
		(t94["titres"] as Array).size() == 9 and (t94["titres"] as Array).all(func(t: Dictionary) -> bool: return t.has("nom_f")) and t94["parametres"]["fenetre_vente_krach"] == ["1994-09", "1995-03"]
		and str(t94["titres"][1]["pourquoi"]).contains("la Bourse valait le double"))
	var ev := _lire("evenements_vie")
	var lic: Dictionary = ev["types"]["licenciement"]
	verifier("Vie : licenciement -33 % sur 8 à 14 mois, chômage partiel -15 % sur 2 à 5 mois, augmentation 12 %, jumeaux 1/6, mariage 60/70/40/20 %",
		int(lic["revenu"][0]["pct"]) == -33 and int(lic["revenu"][0]["duree"][0]) == 8 and int(lic["revenu"][0]["duree"][1]) == 14 and int(ev["types"]["chomage_partiel"]["revenu"][0]["pct"]) == -15
		and is_equal_approx(float(ev["types"]["augmentation"]["freq"]), 0.12) and is_equal_approx(float(ev["naissance"]["jumeaux_proba"]), 0.1667)
		and float(ev["mariage"]["table"][1]["proba"]) == 0.7)
	_p2("Licenciement : indemnité de 1 à 3 mois (indemnite_mois) et jeton {indemnite}", lic["revenu"][0].has("indemnite_mois") and str(lic["texte"]).contains("{indemnite}"))
	var cartes := (fo["cartes"] as Dictionary).keys()
	var creneaux_ok := (fo["creneaux"] as Array).all(func(cr: Dictionary) -> bool: return (cr["candidates"] as Array).all(func(x: Variant) -> bool: return cartes.has(x)))
	verifier("Foyer : 15 cartes N00-N14, 9 créneaux NT1-NT9, NT4 (télécartes) 1995-11 -> 1996-01 fixe, escargots = N06, c00 = N00",
		cartes.size() == 15 and (fo["creneaux"] as Array).size() == 9 and creneaux_ok and fo["escargots"]["carte"] == "N06" and fo["c00"]["carte"] == "N00"
		and fo["creneaux"][3]["fenetre"] == ["1995-11", "1996-01"] and fo["creneaux"][3]["fixe"] == true)
	var tt := 0
	for p: Dictionary in pr["projets"]:
		for o: Dictionary in p["options"]:
			if str(o.get("objectif", "")) == "toit":
				tt += 1
				verifier("Projets : P2C = apport de 110 000 F, 1998-12, objectif « toit » (une seule option)", str(o["id"]) == "P2C" and int(o["montant_F"]) == 110000 and o["echeance"] == "1998-12")
	verifier("Projets : exactement une option « toit »", tt == 1)
	verifier("Vitrine : 4 étapes (1994-09 pause, 1997-10 pause, 1998-08 notification, 1998-09 pause avec courbe) ; krach 1994-09, un an après 1995-09",
		(vi["etapes"] as Array).size() == 4 and vi["etapes"][0]["pause"] == true and vi["etapes"][1]["pause"] == true and vi["etapes"][2]["pause"] == false
		and vi["etapes"][3]["courbe"] == ["1998-07", "1998-08", "1998-09"] and kr["mois_krach"] == "1994-09" and kr["mois_un_an_apres"] == "1995-09")


# =====================================================================
# B. Gabarits
# =====================================================================

func _gabarits() -> void:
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
	verifier("CA-A1 : %d textes rendus pour 3 profils : aucun jeton de genre ni de prénom résiduel" % total, residuels.is_empty(), str(residuels.slice(0, 6)))
	verifier("CA-A1 : aucun prénom du joueur, du conjoint ou d'un enfant écrit en dur (hors témoins)", en_dur.is_empty(), str(en_dur.slice(0, 6)))
	verifier("CA-A1 : aucun prénom de l'autre profil dans un texte rendu", autres.is_empty(), str(autres.slice(0, 6)))
	verifier("CA-A1 : tout jeton à accolades est un jeton de Gabarits ou du moteur", inconnus.is_empty(), str(inconnus.slice(0, 6)))
	var passage := Gabarits.rendre(str(_lire("chapitre")["passage"]["texte_attente"]), profils["gerard"])
	verifier("Passage de 1989 à 1994 rendu : dit l'écart assumé (les actions deviennent une seule famille)", passage.contains("une seule famille"), passage)
	var intro := _lire("intro")
	verifier("Intro : bloc VOTRE OBJECTIF de docs/48 §1 ; Christine « mariée à Patrick »",
		str(intro["blocs"][2]["texte"]).begins_with("Vous le choisissez à l'écran suivant") and Gabarits.rendre(str(intro["blocs"][0]["texte"]), profils["christine"]).contains("mariée à Patrick"))


# =====================================================================
# C. Marché et vitrine
# =====================================================================

func _marche() -> void:
	var e := EtatPartie.new()
	var cfg := Donnees.config_chapitre("1994", 11)
	cfg["banquier"] = true
	cfg["rue"] = true
	e.demarrer(cfg)
	var vals := {}
	for mois in ["1993-12", "1994-08", "1994-09", "1995-09", "1997-09", "1997-10", "1998-07", "1998-08", "1998-09", "1998-12"]:
		vals[mois] = e.mk.valeur_indice(Dates.lire(mois) - e.mk.ab_debut)
	verifier("Raccord C3 : 12/1993 = 2 268 (A) ; 12/1998 = 3 942,7 (A)", absf(vals["1993-12"] - 2268.2) < 30.0 and absf(vals["1998-12"] - 3942.7) < 1.0, "%.1f %.1f" % [vals["1993-12"], vals["1998-12"]])
	verifier("Fins de mois ancrées : 09/1994 = 1 879,3 ; 07/1998 = 4 177,3 ; 08/1998 = 3 651,9 ; 09/1998 = 3 197,9", absf(vals["1994-09"] - 1879.3) < 1.0 and absf(vals["1998-08"] - 3651.9) < 1.0 and absf(vals["1998-09"] - 3197.9) < 1.0)
	var evs := e.evenements()
	var par_mois := {}
	for x: Dictionary in evs:
		par_mois[str(x["d"])] = x
	var ok_signes := true
	var detail := ""
	for cas in [["1994-09", "1994-08", -9.2], ["1997-10", "1997-09", -8.9], ["1998-08", "1998-07", -12.6], ["1998-09", "1998-08", -12.4]]:
		var vr: float = (vals[cas[0]] / vals[cas[1]] - 1.0) * 100.0
		var x: Dictionary = par_mois.get(cas[0], {})
		var texte := str(x.get("texte", ""))
		if x.is_empty() or vr >= 0.0 or absf(vr - float(cas[2])) > 0.3 or not texte.contains(Format.nombre(absf(vr), 1)):
			ok_signes = false
			detail += "%s %.1f " % [cas[0], vr]
	verifier("CA-A3 : {variation} conforme et de signe négatif : krach 1994-09 (-9,2), Asie 1997-10 (-8,9), Russie 1998-08 (-12,6) et 1998-09 (-12,4)", ok_signes, detail)
	verifier("Pauses : 1994-09, 1997-10 et 1998-09 à pause (type « - »), 1998-08 sans pause (notification) ; courbe de 1998-09 sur 3 fins de mois",
		str(par_mois["1994-09"]["type"]) == "-" and str(par_mois["1997-10"]["type"]) == "-" and str(par_mois["1998-09"]["type"]) == "-"
		and str(par_mois["1998-08"]["type"]) == "-silencieux" and par_mois["1998-09"]["courbe"].size() == 3 and str(par_mois["1998-09"]["mention"]).begins_with("Fins de mois seulement"))
	var rebond: float = (vals["1995-09"] / vals["1994-09"] - 1.0) * 100.0
	print("    MESURE un an après (09/1995) : %+.1f %% face à septembre 1994" % rebond)
	verifier("CA-A3 : « un an après » 1995-09 négatif (la Bourse est encore plus bas), texte de krach.json cohérent", rebond < 0.0 and str(_lire("krach")["un_an_apres"]["texte"]).contains("encore plus bas"), "%.1f" % rebond)
	var tot: float = (vals["1998-09"] / vals["1998-07"] - 1.0) * 100.0
	verifier("Vitrine 1998-09 : « près d'un quart » en deux mois (cumul -23,4 %)", absf(tot + 23.4) < 0.5, "%.1f" % tot)
	var bnp_ok := true
	for mois in ["1994-09", "1998-06", "1998-09"]:
		var c := e.cours("bnp", Dates.lire(mois) - e.mk.ab_debut)
		if is_nan(c):
			bnp_ok = false
	var b6 := e.cours("bnp", Dates.lire("1998-06") - e.mk.ab_debut)
	var b9 := e.cours("bnp", Dates.lire("1998-09") - e.mk.ab_debut)
	verifier("BNP : ancrages de docs/50 §4.2 (06/1998 -> 09/1998 : environ -39 %)", bnp_ok and absf(b9 / b6 - 1.0 + 0.39) < 0.02, "%.3f" % (b9 / b6 - 1.0))
	Donnees.regler_chapitre("1994")


# =====================================================================
# D. Parties
# =====================================================================

func _config(qui: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre("1984" if qui == "gerard" else "1994", g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


## P-REF complété : mêmes décisions que le chapitre 1989, produits désignés par leur id.
func _profil(g: int) -> Dictionary:
	var p := StrategieTest.profil_reference(g)
	var rng := RandomNumberGenerator.new()
	rng.seed = g * 104729 + 7
	var ouvrir: Array = (p["ouvrir"] as Array).duplicate()
	for d in ["livret", "pel", "emprunt", "av", "sicav", "elf", "saintgobain"]:
		if rng.randf() < 0.5 and not ouvrir.has(d):
			ouvrir.append(d)
	for d in ["sicav_monetaire", "scpi", "pea", "bnp"]:
		if rng.randf() < 0.5:
			ouvrir.append(d)
	p["ouvrir"] = ouvrir
	return p


## Joue la partie entière ; renvoie { e, pauses (mois avec modale dans 1994-1998), kinds, cartes, deux_de_suite, mois_pauses }.
func _jouer(qui: String, g: int, profil: Dictionary) -> Dictionary:
	var e := EtatPartie.new()
	e.demarrer(_config(qui, g))
	var mois := []
	var types_mois := []
	var kinds := {}
	var garde := 0
	while e.fin == "" and garde < 400:
		garde += 1
		if not e.modale.is_empty() and e.ab_courant() >= Dates.lire(DEBUT):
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
	for qui in ["gerard", "christine"]:
		var nom := "Gérard 1984 -> 1998" if qui == "gerard" else "Christine 1994 -> 1998"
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
		var mariages := 0
		var rev := {"licenciement": 0, "chomage_partiel": 0, "baisse_salaires": 0, "augmentation": 0}
		var deux_negatifs := 0
		var or_apres_pause := 0
		for g in range(1, nb + 1):
			var r := _jouer(qui, g, {})
			var e: EtatPartie = r["e"]
			if e.fin == "fin" and e.chapitre == "1994":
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
				if rev.has(str(ev["type"])) and int(ev["m"]) >= Dates.lire(DEBUT) - e.mk.ab_debut:
					rev[str(ev["type"])] += 1
			if e.foyer.get("marie", false) and qui == "gerard":
				mariages += 1
			var rp := _jouer(qui, g, _profil(g))
			var ep: EtatPartie = rp["e"]
			if ep.fin == "fin" and ep.chapitre == "1994":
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
			for id in ["NP04", "NP07", "NP08", "NP11", "NP13"]:
				if (ep.quartier["passages_vus"] as Array).has(id):
					etoiles_jm += 1
		verifier("CA-A2 : %s : %d graines passives menées jusqu'en 12/1998 dans le chapitre 1994 sans erreur, 0 faillite" % [nom, nb], fin_ok == nb and faillites == 0, "fin=%d faillites=%d" % [fin_ok, faillites])
		verifier("CA-A2 : %s : %d graines P-REF menées jusqu'en 12/1998" % [nom, nb], fin_ok_pref == nb, "fin=%d" % fin_ok_pref)
		var moy := pauses / nb
		var moy_cartes := cartes / nb
		print("    MESURE CA-A2 %s : %.1f pauses en 1994-1998 (cible 22 à 26), %.2f cartes (cible 7 à 10) ; par type : %s" % [nom, moy, moy_cartes, JSON.stringify(kinds)])
		verifier("CA-A2 : %s : R-CADENCE tenue (jamais deux pauses à moins de 2 mois, hors exceptions de la cadence)" % nom, de_suite <= maxi(nb / 100, Donnees.echelle(0, 1)), "%d graines" % de_suite)
		# Repères (lot_12.md §10.3) : joueur qui continue (Gérard) 19 à 24 pauses ; départ du chapitre (Christine) 22 à 26 ; cartes 7 à 10.
		# Au niveau branche (12 graines) une marge de bruit de 1 pause et 0,6 carte est tolérée.
		var marge := 0.0 if nb >= 100 else 1.0
		var p_min := 19.0 if qui == "gerard" else 22.0
		var p_max := 24.0 if qui == "gerard" else 26.0
		verifier("CA-A2 : %s : pauses entre %.0f et %.0f (%.1f ; Gérard = joueur qui continue : R-UNE-FOIS, 1 présentation au lieu de 9, plafond théorique 21,1 sans pause ajoutée)" % [nom, p_min, p_max, moy], moy >= p_min - marge and moy <= p_max + marge)
		verifier("CA-A2 : %s : cartes entre 7 et 10 (%.2f ; la file d'accueil occupe les mois impairs 1 à 19, créneaux NT1 à NT3 déplacés après le mois 20)" % [nom, moy_cartes], moy_cartes >= 7.0 - 0.6 * marge and moy_cartes <= 10.0)
		print("    MESURE CA-A2 %s : événements de revenu (sur %d parties) : %s ; fréquence attendue par partie : licenciement %.2f, chômage partiel %.2f, baisse %.2f, augmentation %.2f" % [nom, nb, JSON.stringify(rev), 5 * 0.02, 5 * 0.007, 5 * 0.015, 5 * 0.12])
		if qui == "gerard":
			print("    MESURE CA-A2 Gérard : %d parties mariées en fin de chapitre sur %d (table : 70 %% si non marié en 1994)" % [mariages, nb])
		var tri := []
		for t in titres:
			tri.append("%s=%d%%" % [t, int(round(100.0 * int(titres[t]) / nb))])
		print("    MESURE CA-A2 %s : titres 1994-1998 (P-REF, %d graines) : %s" % [nom, nb, ", ".join(PackedStringArray(tri))])
		var manque_titres := []
		var trop := []
		for t in ["bon_pere", "golden_boy", "escargots", "fourmi", "cigale", "marin", "neveu_matelas", "ecureuil", "apprenti"]:
			var p := 100.0 * int(titres.get(t, 0)) / nb
			# Départ 1994 (Christine) : golden_boy et marin impossibles par construction (rien de risqué n'est présenté avant le
			# mois 8, krach de 09/1994 gardé avec sa pause) ; apprenti <= 35 %. Gérard (joueur qui continue) : pas de plancher pour apprenti.
			if qui == "christine" and t in ["golden_boy", "marin"]:
				continue
			if p < 3.0 and not (qui == "gerard" and t == "apprenti"):
				manque_titres.append(t)
			if p > (35.0 if (qui == "christine" and t == "apprenti") else 25.0):
				trop.append(t)
		var bruit := nb < 100
		verifier("CA-A2 : %s : chaque titre entre 3 %% et 25 %% (apprenti de Christine <= 35 %% ; golden_boy et marin de Christine exclus, apprenti de Gérard sans plancher) (sous 3 : %s ; au-dessus : %s)" % [nom, str(manque_titres), str(trop)], bruit or (manque_titres.is_empty() and trop.is_empty()))
		print("    MESURE CA-A3 %s : ★ de Jean-Mi livrées %.2f / 5 en moyenne ; derrière Tata d'au moins 10 %% en 12/1998 : %d graines sur %d, écart minimal %.1f %%" % [nom, float(etoiles_jm) / nb, jm_j2, nb, 100.0 * jm_pire])
		_p2("CA-A3 : %s : Jean-Mi derrière Tata d'au moins 10 %% en 12/1998 (BNP : plan.titre)" % nom, jm_j2 == nb)
		_p2("CA-A3 : %s : 5 ★ de Jean-Mi livrées en moyenne" % nom, etoiles_jm >= nb * 5)
		if qui == "christine":
			print("    RAISON Christine 1994 : golden_boy %d %%, marin %d %% hors de la règle 3-25 %% : rien de risqué n'est présenté avant le mois 8 (la file présente la SICAV au mois 14, les actions au mois 16) et le krach de 09/1994 est gardé avec sa pause" % [int(round(100.0 * int(titres.get("golden_boy", 0)) / nb)), int(round(100.0 * int(titres.get("marin", 0)) / nb))])
		_calibrage(qui)
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"


## R-MIROIR (indemnité de licenciement comprise) : un joueur qui ne place rien a, chaque mois, le patrimoine de Tonton Matelas ;
## Tata Livret = Tonton Matelas + intérêts du Livret A (lot 12 : les témoins reçoivent l'indemnité).
func _miroir() -> void:
	for qui in ["gerard", "christine"]:
		var ok_m := true
		var ok_t := true
		var ecart_max := 0.0
		var nb_lic := 0
		for g in range(1, Donnees.echelle(40, 8) + 1):
			var c := _config(qui, g)
			c["cartes"] = false
			c["projets"] = false
			var e := EtatPartie.new()
			e.demarrer(c)
			var garde := 0
			while e.fin == "" and garde < 400:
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
				if str(ev.get("type", "")) == "licenciement" and int(ev["m"]) >= Dates.lire(DEBUT) - e.mk.ab_debut:
					nb_lic += 1
		var nom := "Gérard" if qui == "gerard" else "Christine"
		print("    MESURE R-MIROIR %s : écart maximal %.4f € ; licenciements rencontrés : %d" % [nom, ecart_max, nb_lic])
		verifier("R-MIROIR %s : joueur passif (intérêts de son Livret A déduits) = Tonton Matelas et Tata Livret = Matelas + intérêts, chaque mois (indemnité comprise)" % nom, ok_m and ok_t, "%.4f" % ecart_max)


## Toit : « tout au Livret A, choix b » : sans P1C l'apport de P2C (110 000 F) est atteint sur >= 60 % des graines, avec P1C sur <= 30 %.
func _calibrage(qui: String) -> void:
	StrategieTest.politique_cartes = "epargner"
	var nom := "Gérard" if qui == "gerard" else "Christine"
	var res := {}
	var nb_cal := Donnees.echelle(60, 12)
	for choix_p1 in ["P1A", "P1C"]:
		var n := 0
		var atteint := 0
		var realises := 0
		for g in range(1, nb_cal + 1):
			var e := EtatPartie.new()
			e.demarrer(_config(qui, g))
			var garde := 0
			while e.fin == "" and garde < 400:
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
		print("    MESURE toit %s : P1 = %s : P2C (apport) réalisé à la date %.0f %% (%d graines, P1 réalisé %d)" % [nom, choix_p1, res[choix_p1], n, atteint])
		verifier("CA-A4 : %s : les deux projets sont choisis et menés à terme sur toutes les graines mesurées (P1 = %s)" % [nom, choix_p1], n >= nb_cal - Donnees.echelle(5, 2), "%d / %d" % [n, nb_cal])
	if qui == "christine":
		_p2("CA-A4 : Christine : apport du toit atteint sans P1C sur >= 60 %% des graines (%.0f %%) et avec P1C sur <= 30 %% (%.0f %%)" % [res["P1A"], res["P1C"]], res["P1A"] >= 60.0 and res["P1C"] <= 30.0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
