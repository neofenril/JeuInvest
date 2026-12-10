extends SceneTree
## Lot 13, équipe B' : chapitre 2004-2008 « Le crédit roi » (data/chapitres/2004/, fermé pour le joueur : ouvert pour ce test).
## A. Données (CA-B'1) : fichiers, dates dans la tranche, ordre du carnet, longueurs de texte, titres, vie, foyer, projets, vitrine, krach sans « un an après ».
## B. Gabarits : tous les textes rendus pour Gérard, Christine et une joueuse d'essai.
## C. Marché et vitrine (CA-B'3) : signe de chaque {variation}, courbe, série cachée de Jean-Mi (jamais nommée), fin de partie en 12/2008.
## D. Parties (CA-B'2, B'4) : Christine 2004 -> 2008 et Gérard 1984 -> 2008 (chemin 1984 -> 1989 -> 1994 -> 1999 -> 2004) sur 200 graines (12 au niveau
##    branche), joueur passif et profil P-REF ; mesures imprimées « MESURE … » ; ce qui dépend du moteur de lot_13 §9.2 (a_charge, sans_suite, récession
##    2008, or mensuel, titre.qui) est imprimé « ECART MOTEUR … » et ne fait pas échouer le test.
## Tant que l'index des chapitres (data/chapitres/index.json, propriété du socle) ne déclare pas « 2004 », le test installe une COPIE de l'index et des
## chapitres dans user://essai_2004 (rien n'est écrit dans res://) ; les parties (C et D) ne sont jouées que si le moteur couvre 2004-2008.

const DEBUT := "2004-01"
const FIN := "2008-12"
const FICHIERS := ["chapitre", "banque", "foyer", "projets", "rue", "krach", "vitrine", "temoins", "titres", "intro", "evenements_vie"]
const NOMS := ["Sylvie", "Gérard", "Patrick", "Christine", "Aurélie", "Julien"]
## « natixis » : la banque de Jean-Mi n'est JAMAIS nommée (lot_13 §9.5, Q-GD5) ; les autres mots sont des anachronismes ou des leçons exclues.
const INTERDITS := ["balladur", "privatis", "studio", "natixis", "société générale"]
const JETONS_GABARIT := ["prenom", "prenoms", "proche", "conjoint", "de_proche", "de_conjoint", "e", "il", "elle", "civilite", "le", "la", "e_p", "il_p", "le_p", "civilite_p"]
const JETONS_MOTEUR := ["prix_a", "prix_b", "indemnite", "montant", "pct", "duree", "vf", "taux", "annee", "x", "echeance", "court", "mois", "disponible", "manque", "dans", "replique",
	"nom", "net", "ecart", "produit", "frais", "impot", "courtage", "promesse", "rendu", "prete", "indice", "indice_avant", "variation", "levier",
	"couverture", "position", "baisse", "perte", "dette", "m", "courtage_m", "pct_courtage", "av_montant", "droits", "succ_net", "prix_revente",
	"decote", "salaire", "depart", "date", "taux_av", "taux_livret", "interets_cc", "cc", "inflation", "plafond", "taux_pel", "v", "fv_pel",
	"taux_emprunt", "coupon", "coupon_net", "annee10", "enfants", "produit_fixe", "taux_fixe", "detail", "noms", "n", "e_pct", "frais_v", "frais_an",
	"total", "debut", "recu", "base", "ancien", "nouveau", "depuis", "interets", "frais_annee", "frais_total", "dividendes", "annees", "cout", "titre",
	"pct_a", "pct_brut", "pct_conge", "poste", "formation", "mise", "m_action", "m_sicav", "frais_m", "nb_sg", "m_sg", "taux_pel_detail", "m_emprunt", "annee_d04", "v12"]
## Prix en francs des cartes et projets (euros ronds × 6,55957) : l'écran affiche des euros ; le montant en euros doit être un multiple de 10 à 0,1 près.
const ID_ETOILES := ["UP04", "UP06", "UP08", "UP10", "UP11"]

var _ok := 0
var _ko := 0
var _nb_ecarts := 0
var _moteur_pret := false
var _shim := false


func _initialize() -> void:
	_installer_index()
	Donnees.ouvrir_pour_test(["2004"])
	Donnees.regler_chapitre("2004")
	_donnees()
	_gabarits()
	_moteur_pret = _sonder_moteur()
	if _moteur_pret:
		_marche_et_vitrine()
		_parties()
	else:
		print("--- C et D : le moteur ne couvre pas encore 2004-2008 (socle et moteur du lot 13 : phase 2) : non joués ---")
	Donnees.regler_chapitre("")
	Donnees.fermer_pour_test()
	Donnees.racine_chapitres = "res://data/chapitres"
	Donnees.vider_cache()
	print("")
	print("=== test_chapitre_2004 : %d OK, %d KO (%d écarts moteur / calibrage signalés) ===" % [_ok, _ko, _nb_ecarts])
	quit(1 if _ko > 0 else 0)


# =====================================================================
# Index d'essai (tant que le socle du lot 13 ne déclare pas « 2004 »)
# =====================================================================

func _installer_index() -> void:
	for c: Dictionary in Donnees.chapitres(true):
		if str(c["id"]) == "2004":
			return
	var src := "res://data/chapitres"
	var dst := "user://essai_2004"
	DirAccess.make_dir_recursive_absolute(dst)
	for d in DirAccess.get_directories_at(src):
		DirAccess.make_dir_recursive_absolute("%s/%s" % [dst, d])
		for f in DirAccess.get_files_at("%s/%s" % [src, d]):
			if f.ends_with(".json"):
				var fa := FileAccess.open("%s/%s/%s" % [dst, d, f], FileAccess.WRITE)
				fa.store_string(FileAccess.get_file_as_string("%s/%s/%s" % [src, d, f]))
				fa.close()
	var idx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/index.json" % src))
	(idx["chapitres"] as Array).append({"id": "2004", "nom": "Le crédit roi", "debut": DEBUT, "fin": FIN, "marche": "P1"})
	var fi := FileAccess.open("%s/index.json" % dst, FileAccess.WRITE)
	fi.store_string(JSON.stringify(idx))
	fi.close()
	# Tant que le moteur ne lit pas krach.json > sans_suite (demande M5), la copie d'essai de krach.json reçoit un « un an après » factice (09/2009, hors du
	# chapitre : jamais atteint) pour que les parties se jouent ; res://data n'est pas touché. Mesure d'aide seulement.
	if not FileAccess.get_file_as_string("res://scripts/logique/etat_partie.gd").contains("sans_suite"):
		var kr: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/chapitres/2004/krach.json"))
		var k99: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/chapitres/1999/krach.json"))
		kr["mois_un_an_apres"] = "2009-10"
		kr["un_an_apres"] = k99["un_an_apres"]
		var fk := FileAccess.open("%s/2004/krach.json" % dst, FileAccess.WRITE)
		fk.store_string(JSON.stringify(kr))
		fk.close()
		_shim = true
		print("SHIM : krach.json de la copie d'essai porte un « un an après » factice (2009-10) : le moteur ne lit pas encore sans_suite")
	Donnees.racine_chapitres = dst
	Donnees.vider_cache()
	print("INFO : index d'essai installé dans user://essai_2004 (le socle du lot 13 n'a pas encore déclaré le chapitre 2004)")


## Le moteur sait-il démarrer 2004 et couvrir 2008-12 ? (sinon C et D attendent la phase 2)
func _sonder_moteur() -> bool:
	var cfg := Donnees.config_chapitre("2004", 3)
	if cfg.is_empty() or str(cfg.get("fin", "")) != FIN:
		return false
	var e := EtatPartie.new()
	e.demarrer(cfg)
	if e.mk == null:
		return false
	var k := Dates.lire(FIN) - e.mk.ab_debut
	var v := e.mk.valeur_indice(k)
	return not is_nan(v) and v > 0.0 and absf(v - 3218.0) < 40.0


# =====================================================================
# A. Données
# =====================================================================

func _lire(nom: String) -> Dictionary:
	return Donnees.charger_dans("2004", nom)


## Fichier JSON brut du chapitre (marche.json compris).
func _brut(nom: String) -> Dictionary:
	var chemin := "res://data/chapitres/2004/%s.json" % nom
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
	for f in FICHIERS + ["marche"]:
		if not FileAccess.file_exists("res://data/chapitres/2004/%s.json" % f):
			manquants.append(f)
	verifier("CA-B'1 : les 12 fichiers du chapitre 2004 existent (11 du contrat + marche ; aucun produit neuf : pas de catalogue.json)", manquants.is_empty(), str(manquants))
	var inf := _lire("chapitre")
	var c04: Dictionary = {}
	for c: Dictionary in Donnees.chapitres(true):
		if str(c["id"]) == "2004":
			c04 = c
	verifier("Index : chapitre 2004 (2004-01 -> 2008-12), fermé pour le joueur (chapitre.json > ouvert faux), ouvert par le test",
		not c04.is_empty() and c04["debut"] == DEBUT and c04["fin"] == FIN and not bool(_brut("chapitre")["ouvert"]))
	var e0: Array = inf["config"]["enfants_initiaux"]
	verifier("Chapitre : version_contenu 1 ; passage ; Christine 49 ans, mariée, Patrick (25 ans ensemble), Aurélie 23 ans (a_charge faux) et Julien 20 ans ; banquier MME MOREL (portrait morel) ; journal à 1,20 € ; moments de §4.1",
		int(inf["version_contenu"]) == 1 and inf["passage"] is Dictionary and str(inf["config"]["profil"]) == "christine" and int(inf["config"]["age"]) == 49
		and bool(inf["config"]["marie"]) and str(inf["config"]["proche"]["prenom"]) == "Patrick" and int(inf["config"]["proche"]["annees_ensemble"]) == 25
		and int(e0[0]["age"]) == 23 and not bool(e0[0].get("a_charge", true)) and int(e0[1]["age"]) == 20
		and str(inf["banquier"]["nom"]) == "MME MOREL" and str(inf["banquier"]["portrait"]) == "morel" and str(inf["journal"]["prix"]) == "1,20 €"
		and inf["moments"] == ["2005-05", "2006-07", "2007-08", "2008-01", "2008-09", "2008-10", "2008-12"]
		and str(inf["titre"]["accroche"]) == "Ma rue, de 1977 à aujourd'hui")
	var cfg := Donnees.config_chapitre("2004", 3)
	if not cfg.is_empty() and cfg.has("cc_depart"):
		verifier("config_chapitre(« 2004 ») : début 2004-01, fin 2008-12, départ de Christine (≈ 12 200 F = 1 860 € de compte, ≈ 61 200 F = 9 330 € de Livret A)",
			str(cfg["debut"]) == DEBUT and str(cfg["fin"]) == FIN and absf(float(cfg["cc_depart"]) * Format.TAUX_EURO - 12200.0) < 2.0 and absf(float(cfg["livret_depart"]) * Format.TAUX_EURO - 61200.0) < 2.0,
			str(cfg.get("cc_depart", "")))
	# Dates dans la tranche
	var b := Banquier.donnees()
	var hors := []
	for m: Dictionary in b["messages"]["datees"]:
		if not _dans(str(m["d"])):
			hors.append("datee " + str(m["d"]))
	for m: Dictionary in b["messages"]["baisses_livret"]:
		if not _dans(str(m["d"])):
			hors.append("baisse " + str(m["d"]))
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
	var kr := _brut("krach")   # le fichier de res:// (la copie d'essai porte un « un an après » factice)
	if not _dans(str(kr["mois_krach"])):
		hors.append(str(kr["mois_krach"]))
	verifier("CA-B'1 : toute date du chapitre (messages, passages, kiosque, créneaux, projets, vitrine, krach) est dans 2004-01 -> 2008-12", hors.is_empty(), str(hors))
	# Banque : aucune présentation propre, aucun héritage, LDD daté
	var ldd_avant := false
	var codevi_apres := false
	for m: Dictionary in b["messages"]["datees"]:
		var t := str(m["texte"]) + " " + str(m["titre"])
		if Dates.lire(str(m["d"])) < Dates.lire("2007-01") and t.contains("LDD"):
			ldd_avant = true
		if Dates.lire(str(m["d"])) > Dates.lire("2007-01") and t.contains("CODEVI"):
			codevi_apres = true
	var dates_msg: Array = (b["messages"]["datees"] as Array).map(func(m: Dictionary) -> String: return str(m["d"]))
	verifier("CA-B'3 : LDD en 2007 (le CODEVI change de nom en 2007-01, « LDD » jamais avant, « CODEVI » jamais après) ; PERP en message 2004-03 ; garantie des dépôts 2008-10 ; Livret A partout 2008-12",
		dates_msg.has("2007-01") and dates_msg.has("2004-03") and dates_msg.has("2008-10") and dates_msg.has("2008-12") and not ldd_avant and not codevi_apres)
	verifier("Accueil (lot 12 §0.6) : aucune présentation propre, aucun « rattrapage » ni « declencheurs », aucun « heritage » (docs/58 §4.3)",
		(b["presentations"] as Dictionary).is_empty() and not b.has("rattrapage") and not b.has("declencheurs") and not b.has("heritage"))
	var sources_livret: Array = []
	for m: Dictionary in b["messages"]["datees"]:
		if str(m["titre"]) == "Le Livret A remonte":
			sources_livret.append(str(m["d"]))
	verifier("Livret A : une baisse (2005-08, baisses_livret) et cinq hausses en messages datés (2006-02, 2006-08, 2007-08, 2008-02, 2008-08), comme series.json > taux_livret_a (docs/56 §2.1)",
		(b["messages"]["baisses_livret"] as Array).size() == 1 and str(b["messages"]["baisses_livret"][0]["d"]) == "2005-08" and sources_livret == ["2006-02", "2006-08", "2007-08", "2008-02", "2008-08"])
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
	for m: Dictionary in b["messages"]["datees"]:
		if _mots(str(m["texte"])) > 30:
			longs.append(str(m["d"]) + str(m["titre"]))
	for id in fo["cartes"]:
		var c: Dictionary = fo["cartes"][id]
		for k in ["texte", "texte_jumeaux", "pourquoi"]:
			if c.has(k) and _mots(str(c[k])) > (30 if k != "pourquoi" else 15):
				longs.append("%s.%s" % [id, k])
		if _mots(str(c["titre"])) > 5:
			longs.append(str(id) + ".titre")
	for et: Dictionary in vi["etapes"]:
		if _mots(str(et["texte"])) > 30:
			longs.append("vitrine " + str(et["mois"]))
	var t04 := _lire("titres")
	for t: Dictionary in t04["titres"]:
		if _mots(str(t["pourquoi"])) > 15:
			longs.append(str(t["id"]))
	if _mots(str(inf["passage"]["texte_attente"])) > 15:
		longs.append("passage")
	if _mots(str(kr["sans_suite"]["texte"])) > 40:
		longs.append("sans_suite")
	verifier("CA-B'1 : aucun « Natixis », « Société Générale », « Balladur », « privatis… » ni « studio » dans les textes (la banque de Jean-Mi n'est jamais nommée)", interdit.is_empty(), str(interdit))
	verifier("CA-B'1 : textes ≤ 30 mots (cartes, messages, vitrine), passages et kiosque ≤ 15, titres de carte ≤ 5, « pourquoi » des cartes et des titres ≤ 15", longs.is_empty(), str(longs))
	# Certitude : chaque carte, projet, événement
	var sans_cert := []
	for id in fo["cartes"]:
		if not (fo["cartes"][id] as Dictionary).has("_certitude"):
			sans_cert.append(str(id))
	for p: Dictionary in pr["projets"]:
		for o: Dictionary in p["options"]:
			if not o.has("_certitude"):
				sans_cert.append(str(o["id"]))
	for m: Dictionary in b["messages"]["datees"]:
		if not m.has("_certitude"):
			sans_cert.append("msg " + str(m["d"]))
	var ev := _lire("evenements_vie")
	for t in ev["types"]:
		if not (ev["types"][t] as Dictionary).has("_certitude"):
			sans_cert.append(str(t))
	verifier("CA-B'1 : _certitude partout (cartes, options de projet, messages datés, événements de vie)", sans_cert.is_empty(), str(sans_cert))
	# Rue : Jean-Mi, série cachée jamais nommée
	var ids_u := true
	for c in [r["passages"], r["kiosque"], r["reactives"]]:
		var vus_i := {}
		for x: Dictionary in c:
			ids_u = ids_u and not vus_i.has(str(x["id"]))
			vus_i[str(x["id"])] = true
	var jm: Array = r["passages"].filter(func(p: Dictionary) -> bool: return p["qui"] == "jeanmi")
	var etoiles: Array = jm.filter(func(p: Dictionary) -> bool: return bool(p.get("cle", false)))
	var persist: Array = jm.filter(func(p: Dictionary) -> bool: return bool(p.get("persistant", false)))
	verifier("Rue : ids uniques ; Jean-Mi 8 passages dont 5 ★ (UP04, 06, 08, 10, 11), persistants UP04, 06, 10, 11 ; UP01 et UP11 portent un texte long ; UK01 à UK10 ; rang dès 2007-01",
		ids_u and jm.size() == 8 and etoiles.map(func(p: Dictionary) -> String: return str(p["id"])) == ID_ETOILES
		and persist.map(func(p: Dictionary) -> String: return str(p["id"])) == ["UP04", "UP06", "UP10", "UP11"]
		and str(r["passages"][0].get("texte_long", "")) != "" and str(r["passages"][10].get("texte_long", "")) != ""
		and (r["kiosque"] as Array).size() == 10 and str(r["budgets"]["rang_premier_mois"]) == "2007-01")
	var tm := _lire("temoins")
	verifier("Jean-Mi : plan sur la série cachée « banque_cachee » (jamais nommée), ouverture 2006-12, liquidation 2008-11, comptant (levier 1), rearmer ; devant / derrière sans nom de banque",
		str(tm["jeanmi"]["plan"]["titre"]) == "banque_cachee" and str(tm["jeanmi"]["plan"]["ouverture"]) == "2006-12" and str(tm["jeanmi"]["plan"]["liquidation"]) == "2008-11"
		and is_equal_approx(float(tm["jeanmi"]["plan"]["levier"]), 1.0) and bool(tm["jeanmi"]["rearmer"]) and str(tm["jeanmi"]["devant"]).contains("l'action de ma banque"))
	# Titres : fin au creux de 2008 (garde-fous de lot_13 §9.1)
	verifier("Titres : 9 titres avec forme féminine ; golden_boy éteint (vente_apres_krach 0) ; marin « Le flegmatique de 2008 » avec marin_ecart_min négatif (jamais plus de 10 points derrière Tata) ; fenêtre [2008-10, 2008-12] ; produits_surs [livret, pel]",
		(t04["titres"] as Array).size() == 9 and (t04["titres"] as Array).all(func(t: Dictionary) -> bool: return t.has("nom_f"))
		and float(t04["parametres"]["vente_apres_krach"]) == 0.0 and t04["parametres"]["fenetre_vente_krach"] == ["2008-10", "2008-12"]
		and str(t04["titres"][5]["nom"]) == "Le flegmatique de 2008" and float(t04["parametres"]["marin_ecart_min"]) < 0.0 and float(t04["parametres"]["marin_ecart_min"]) >= -0.10
		and t04["parametres"]["produits_surs"] == ["livret", "pel"])
	# Vie
	var lic: Dictionary = ev["types"]["licenciement"]
	var cp: Dictionary = ev["types"]["chomage_partiel"]
	var nai: Dictionary = ev.get("naissance", ev["types"].get("naissance", {}))
	var mari: Dictionary = ev.get("mariage", ev["types"].get("mariage", {}))
	var ko_vie := []
	var conds := {
		"lic pct": float(lic["revenu"][0]["pct"]) == -30.0, "lic duree": float(lic["revenu"][0]["duree"][0]) == 5.0 and float(lic["revenu"][0]["duree"][1]) == 12.0,
		"lic indemnite": float(lic["revenu"][0]["indemnite_mois"][0]) == 1.0 and float(lic["revenu"][0]["indemnite_mois"][1]) == 3.0, "lic freq": is_equal_approx(float(lic["freq"]), 0.012) and is_equal_approx(float(lic["freq_recession"]), 0.04),
		"chp": float(cp["revenu"][0]["pct"][0]) == -20.0 and float(cp["revenu"][0]["pct"][1]) == -15.0 and float(cp["revenu"][0]["duree"][0]) == 2.0 and float(cp["revenu"][0]["duree"][1]) == 6.0,
		"aug": is_equal_approx(float(ev["types"]["augmentation"]["freq"]), 0.14), "prime": is_equal_approx(float(ev["types"]["prime"]["freq"]), 0.15) and float(ev["types"]["prime"]["gainM"][0]) == 0.5,
		"pas de gel_35h": not (ev["types"] as Dictionary).has("gel_35h"),
		"jumeaux": is_equal_approx(float(nai.get("jumeaux_proba", 0.0)), 0.1667),
		"mariage": float(mari["table"][2]["proba"]) == 0.4 and int(mari["fenetre"][0]) == 9 and int(mari["fenetre"][1]) == 42}
	for k in conds:
		if not conds[k]:
			ko_vie.append(k)
	verifier("Vie : licenciement −30 % sur 5 à 12 mois avec 1 à 3 mois d'indemnité (1,2 % / 4 % en récession) ; chômage partiel −20 à −15 % ; augmentation 14 % ; prime 15 % ; aucun gel_35h ; jumeaux 1 sur 6 ; mariage 40 % de 40 à 49 ans", ko_vie.is_empty(), str(ko_vie))
	# Foyer
	var cartes := (fo["cartes"] as Dictionary).keys()
	var creneaux_ok := (fo["creneaux"] as Array).all(func(cr: Dictionary) -> bool: return (cr["candidates"] as Array).all(func(x: Variant) -> bool: return cartes.has(x)))
	var fixes: Array = (fo["creneaux"] as Array).filter(func(cr: Dictionary) -> bool: return bool(cr.get("fixe", false))).map(func(cr: Dictionary) -> String: return str(cr["id"]))
	verifier("Foyer : 14 cartes (U00 à U13), 10 créneaux UT1 à UT10 (UT5 et UT6 fixes), candidates existantes, escargots (site miracle) = U05 à 10 mois sans rien rendre, c00 = U00, aucune carte de carrière ni de formation",
		cartes.size() == 14 and cartes.has("U00") and cartes.has("U13") and (fo["creneaux"] as Array).size() == 10 and creneaux_ok and fixes == ["UT5", "UT6"]
		and fo["escargots"]["carte"] == "U05" and int(fo["escargots"]["delai"]) == 10 and float(fo["escargots"]["rendu_F"]) == 0.0 and fo["c00"]["carte"] == "U00")
	var euros_ko := []
	for id in fo["cartes"]:
		for o in ["a", "b"]:
			var f := float(fo["cartes"][id][o]["prix_F"])
			var e_ := _euros(f)
			if absf(e_ - 10.0 * roundf(e_ / 10.0)) > 0.1 and f != 0.0:
				euros_ko.append("%s.%s=%.2f €" % [id, o, e_])
	for p: Dictionary in pr["projets"]:
		for o: Dictionary in p["options"]:
			var e_ := _euros(float(o["montant_F"]))
			if absf(e_ - 100.0 * roundf(e_ / 100.0)) > 0.1:
				euros_ko.append("%s=%.2f €" % [str(o["id"]), e_])
	verifier("CA-B'1 : montants ronds en euros (cartes à 10 € près, projets à 100 € près : croisière 3 700, New York 5 600, voiture 7 500, Italie 3 900, coup de pouce 7 800, apport 23 500)", euros_ko.is_empty(), str(euros_ko))
	# Projets
	var toit := 0
	for p: Dictionary in pr["projets"]:
		for o: Dictionary in p["options"]:
			if str(o.get("objectif", "")) == "toit":
				toit += 1
	verifier("Projets : P1 (croisière, New York, voiture neuve, 04/2006) ; P2 (Italie 07/2007, coup de pouce 03/2008, apport 23 500 € 12/2008) ; une seule option « toit » (P2C, non reportable, dans le patrimoine) ; P2B transmet (donation)",
		str(pr["projets"][0]["options"][2]["id"]) == "P1C" and str(pr["projets"][0]["options"][0]["echeance"]) == "2006-04" and str(pr["projets"][1]["options"][2]["id"]) == "P2C" and toit == 1
		and not bool(pr["projets"][1]["options"][2]["reportable"]) and bool(pr["projets"][1]["options"][2]["dans_patrimoine"]) and str(pr["projets"][1]["options"][0]["echeance"]) == "2007-07"
		and str(pr["projets"][1]["options"][1]["echeance"]) == "2008-03" and str(pr["projets"][1]["options"][2]["echeance"]) == "2008-12"
		and str(pr["projets"][1]["options"][1]["detail"]).contains("donation"))
	# Vitrine et krach (structure)
	var pauses_v: Array = (vi["etapes"] as Array).filter(func(x: Dictionary) -> bool: return bool(x["pause"]))
	verifier("Vitrine « crise » (§4.6) : 4 étapes ; une seule à pause, 10/2008 (courbe 05/2007, 09/2008, 10/2008, mention fixe) ; fonds gelés 08/2007, janvier noir 01/2008, Lehman 09/2008 sans pause ; krach.json : mois_krach 2008-10, AUCUN mois_un_an_apres, bloc sans_suite",
		(vi["etapes"] as Array).size() == 4 and pauses_v.size() == 1 and str(pauses_v[0]["mois"]) == "2008-10" and pauses_v[0]["courbe"] == ["2007-05", "2008-09", "2008-10"]
		and str(pauses_v[0]["mention"]).begins_with("Fins de mois seulement") and str(pauses_v[0]["lecon"]).begins_with("Une crise partie d'un recoin du crédit")
		and vi["etapes"][0]["mois"] == "2007-08" and vi["etapes"][1]["mois"] == "2008-01" and vi["etapes"][2]["mois"] == "2008-09" and not bool(vi["etapes"][2]["pause"])
		and kr["mois_krach"] == "2008-10" and not kr.has("mois_un_an_apres") and not kr.has("un_an_apres") and str(kr["sans_suite"]["titre"]) == "LA CRISE, ET APRÈS ?")
	var mar := _brut("marche")
	var bc: Dictionary = mar["produits"]["banque_cachee"]
	var ok_anc := true
	for a: Array in bc["ancrages"]:
		ok_anc = ok_anc and _dans(str(a[0]))
	verifier("Marché : segment 2004-01 -> 2008-12 (graine 20040101), 60 ancrages d'indice sans 2003-12 ; série cachée « banque_cachee » (cache, jamais nommée : « L'action de sa banque »), 20 ancrages trimestriels de 2004-03 à 2008-12",
		str(mar["segment"]["depuis"]) == DEBUT and str(mar["segment"]["jusqua"]) == FIN and int(mar["segment"]["graine"]) == 20040101 and (mar["ancragesIndice"] as Array).size() == 60
		and str(mar["ancragesIndice"][0][0]) == "2004-01" and bool(bc["cache"]) and (bc["ancrages"] as Array).size() == 20 and ok_anc and str(bc["nom"]) == "L'action de sa banque")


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
# C. Marché, vitrine, série cachée
# =====================================================================

func _indice(e: EtatPartie, mois: String) -> float:
	return e.mk.valeur_indice(Dates.lire(mois) - e.mk.ab_debut)


func _marche_et_vitrine() -> void:
	print("--- C. marché et vitrine ---")
	var e := EtatPartie.new()
	var cfg := Donnees.config_chapitre("2004", 11)
	cfg["banquier"] = true
	cfg["rue"] = true
	e.demarrer(cfg)
	var evs := {}
	for x: Dictionary in e.evenements():
		evs[str(x["d"])] = x
	var signes_ok := true
	var detail := ""
	var pas: Array = [["2007-08", "recule"], ["2008-01", "perd"], ["2008-09", "recule"]]
	for pp in pas:
		var m: String = pp[0]
		var prec := "%d-%02d" % [Dates.annee(Dates.lire(m) - 1), Dates.mois(Dates.lire(m) - 1)]
		var var_ := (_indice(e, m) / _indice(e, prec) - 1.0) * 100.0
		var ev: Dictionary = evs.get(m, {})
		var verbe_ok := not ev.is_empty() and str(ev["texte"]).contains(str(pp[1]))
		var attendu := Format.nombre(absf(var_), 1)
		if not (var_ < 0.0 and verbe_ok and str(ev["type"]) == "-silencieux" and str(ev["texte"]).contains(attendu)):
			signes_ok = false
			detail += "%s: %.1f %% / %s " % [m, var_, str(ev.get("texte", ""))]
		print("    MESURE %s : %+.1f %% (texte : « %s »)" % [m, var_, str(ev.get("texte", "")).left(90)])
	verifier("CA-B'3 : signe de {variation} conforme au verbe sur la série (08/2007 −1,5 %, 01/2008 −13,3 %, 09/2008 −10,1 % : « recule », « perd »), notifications sans pause", signes_ok, detail)
	var v10: Dictionary = evs.get("2008-10", {})
	var i_pic := _indice(e, "2007-05")
	var i_sep := _indice(e, "2008-09")
	var i_oct := _indice(e, "2008-10")
	verifier("CA-B'3 : vitrine 2008-10 = modale « marche » à pause avec courbe de 3 fins de mois (6 104 / 4 032 / 3 487), {indice} calculé, loin sous le sommet de 2007",
		not v10.is_empty() and str(v10["type"]) == "-" and v10["courbe"].size() == 3 and is_equal_approx(float(v10["courbe"][0]["valeur"]), i_pic) and is_equal_approx(float(v10["courbe"][2]["valeur"]), i_oct)
		and str(v10["texte"]).contains(Format.nombre(roundf(i_oct), 0)) and i_oct < 0.6 * i_pic and absf(i_pic - 6104.0) < 20.0 and absf(i_sep - 4032.1) < 20.0 and absf(i_oct - 3487.1) < 20.0,
		"%.0f %.0f %.0f" % [i_pic, i_sep, i_oct])
	var i_raccord := _indice(e, "2004-01") / _indice(e, "2003-12") - 1.0
	var i_fin := _indice(e, "2008-12")
	print("    MESURE indice : 12/2003 %.1f ; 12/2004 %.1f ; 12/2007 %.1f ; 12/2008 %.1f (%+.1f %% sur 2008) ; janvier 2004 %+.1f %%" % [_indice(e, "2003-12"), _indice(e, "2004-12"), _indice(e, "2007-12"), i_fin, 100.0 * (i_fin / _indice(e, "2007-12") - 1.0), 100.0 * i_raccord])
	verifier("Raccord de marché : 12/2003 = 3 557,9 (A) ; 2008 = −42,7 % ; séries finies et continues sur 2004-2008", absf(_indice(e, "2003-12") - 3557.9) < 2.0 and absf(100.0 * (i_fin / _indice(e, "2007-12") - 1.0) + 42.7) < 0.5 and _series_saines(e))
	# Série cachée de Jean-Mi
	var serie: PackedFloat64Array = e.mk.prix.get("banque_cachee", PackedFloat64Array())
	var k06 := Dates.lire("2006-12") - e.mk.ab_debut + 1   # case de la série = date - ab0 (ab0 = ab_debut - 1)
	var k08 := Dates.lire("2008-12") - e.mk.ab_debut + 1
	var cachee_ok := serie.size() > k08 and absf(serie[k06] - 113.77) < 1.0 and absf(serie[k08] - 31.23) < 1.0
	var au_carnet: bool = (_lire("banque")["ordre_carnet"] as Array).has("banque_cachee")

	if cachee_ok:
		print("    MESURE banque_cachee : 12/2006 %.2f ; 12/2007 %.2f ; 12/2008 %.2f (%+.0f %% depuis 12/2006)" % [serie[k06], serie[Dates.lire("2007-12") - e.mk.ab_debut + 1], serie[k08], 100.0 * (serie[k08] / serie[k06] - 1.0)])
	verifier("Jean-Mi : série cachée « banque_cachee » 113,77 € en 12/2006 -> 31,23 € en 12/2008 (−72 %), jamais au carnet ni présentée", cachee_ok and not au_carnet and not Banquier.presente(e, "banque_cachee"), "taille %d k06=%d (%.2f) k08=%d (%.2f) carnet=%s" % [serie.size(), k06, serie[k06] if serie.size() > k06 else -1.0, k08, serie[k08] if serie.size() > k08 else -1.0, str(au_carnet)])
	# Titres nommés encore cotés
	var cotes := true
	for id in ["bnp", "loreal", "saintgobain", "elf", "peugeot"]:
		for m in ["2004-01", "2006-06", "2008-12"]:
			var p := e.cours(id, Dates.lire(m) - e.mk.ab_debut)
			if is_nan(p) or p <= 0.0:
				cotes = false
	verifier("Titres nommés détenus : BNP, L'Oréal, Saint-Gobain, Elf et Peugeot restent cotés de 2004 à 2008", cotes)
	var etf_ok := not is_nan(e.cours("etf_cac40", Dates.lire("2004-01") - e.mk.ab_debut)) and not is_nan(e.cours("etf_cac40", Dates.lire("2008-12") - e.mk.ab_debut))
	verifier("Tracker : l'ETF CAC 40 suit l'indice sur 2004-2008 (nom « ETF CAC 40 » dès 2005-01)", etf_ok and Produits.nom("etf_cac40", Dates.lire("2005-03")) == "ETF CAC 40")
	Donnees.regler_chapitre("2004")


func _series_saines(e: EtatPartie) -> bool:
	var mk := e.mk
	for id: String in mk.prix:
		var serie: PackedFloat64Array = mk.prix[id]
		for k in range(Dates.lire(DEBUT) - mk.ab_debut + 1, Dates.lire(FIN) - mk.ab_debut + 2):
			if k >= serie.size() or is_nan(serie[k]) or serie[k] <= 0.0:
				if id != "sicav_monetaire" and id != "banque_cachee":
					return false
	return true


# =====================================================================
# D. Parties, calendrier, calibrage, rue, titres
# =====================================================================

func _config(qui: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre("1984" if qui == "gerard" else "2004", g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


## P-REF de 1984 (StrategieTest.profil_reference) complété pour 2004 : mêmes décisions, produits désignés par leur id ; la bourse de Christine commence
## en 2004-2007 (actions génériques ou tracker CAC 40) ; 30 % des investisseurs en Bourse choisissent le tracker.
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
	if qui == "christine" and p.has("bourse"):
		var dep := Dates.lire("2004-06") + rng.randi_range(0, 36)
		if str(p["bourse"]["produit"]) != "sicav" and rng.randf() < 0.4:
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


## Joue la partie entière ; renvoie { e, pauses (mois avec modale en 2004-2008), kinds, de_suite }.
func _jouer(qui: String, g: int, profil: Dictionary, actif := false) -> Dictionary:
	var e := EtatPartie.new()
	e.demarrer(_config(qui, g))
	var mois := []
	var types_mois := []
	var kinds := {}
	var garde := 0
	while e.fin == "" and garde < 400:
		garde += 1
		var ab := e.ab_courant()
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
	return {"e": e, "pauses": mois.size(), "kinds": kinds, "de_suite": de_suite}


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
		var cartes_total := 0
		var cartes_min := 99
		var cartes_max := 0
		var dist_pauses := {}
		var sans_suite_ok := 0
		for g in range(1, nb + 1):
			var r := _jouer(qui, g, {}, false)
			var e: EtatPartie = r["e"]
			if e.fin == "fin" and e.chapitre == "2004":
				fin_ok += 1
			if int(e.stats.get("faillite_m", -1)) >= 0:
				faillites += 1
			pauses += float(r["pauses"])
			dist_pauses[int(r["pauses"])] = int(dist_pauses.get(int(r["pauses"]), 0)) + 1
			if r["de_suite"]:
				de_suite += 1
			for k in r["kinds"]:
				kinds[k] = int(kinds.get(k, 0)) + int(r["kinds"][k])
			var nc := 0
			for j: Dictionary in (e.foyer.get("jouees", []) as Array):
				if str(j.get("id", "")).begins_with("U"):
					nc += 1
			cartes_total += nc
			cartes_min = mini(cartes_min, nc)
			cartes_max = maxi(cartes_max, nc)
			var rp := _jouer(qui, g, _profil(g, qui))
			var ep: EtatPartie = rp["e"]
			if ep.fin == "fin" and ep.chapitre == "2004":
				fin_ok_pref += 1
			var bilan := Bilan.calculer(ep)
			var t := str(bilan["titre"]["id"])
			titres[t] = int(titres.get(t, 0)) + 1
			if bilan.has("sans_suite") or JSON.stringify(bilan).contains("LA CRISE, ET APRÈS"):
				sans_suite_ok += 1
			var dernier := ep.m_fin
			var tata := float(ep.hist["livret"][dernier])
			var jmi := float(ep.hist["jeanmi"][dernier])
			if tata > 0.0:
				jm_pire = minf(jm_pire, 1.0 - jmi / tata)
				if jmi <= 0.9 * tata:
					jm_j2 += 1
			for id in ID_ETOILES:
				if (ep.quartier["passages_vus"] as Array).has(id):
					etoiles_jm += 1
				else:
					etoiles_manquees[id] = int(etoiles_manquees.get(id, 0)) + 1
		var nom := "Gérard 1984 -> 2008" if qui == "gerard" else "Christine 2004 -> 2008"
		verifier("CA-B'2 : %s : %d graines passives menées jusqu'en 12/2008 dans le chapitre 2004 sans erreur, 0 faillite" % [nom, nb], fin_ok == nb and faillites == 0, "fin=%d faillites=%d" % [fin_ok, faillites])
		verifier("CA-B'2 : %s : %d graines P-REF menées jusqu'en 12/2008" % [nom, nb], fin_ok_pref == nb, "fin=%d" % fin_ok_pref)
		var moy := pauses / nb
		var haut := 23.0 if qui == "gerard" else 27.0
		var bas := 18.0 if qui == "gerard" else 22.0
		var cible := "18 à 23 (joueur qui continue : aucun « un an après »)" if qui == "gerard" else "22 à 27 (file de 10 produits)"
		print("    MESURE CA-B'2 %s : %.1f interruptions avec pause en 2004-2008 en moyenne (cible %s) ; deux pauses à moins de 2 mois : %d graines sur %d ; par type : %s ; répartition : %s" % [nom, moy, cible, de_suite, nb, JSON.stringify(kinds), JSON.stringify(dist_pauses)])
		var cmoy := float(cartes_total) / nb
		print("    MESURE CA-B'2 %s : cartes du chapitre jouées %.2f en moyenne (min %d, max %d ; cible %s)" % [nom, cmoy, cartes_min, cartes_max, "7 à 10" if qui == "gerard" else "6,5 à 10"])
		if de_suite > 0:
			print("    TOLERANCE R-CADENCE %s : %d graines sur %d avec deux pauses à moins de 2 mois (tolérées jusqu'à 5 %%)" % [nom, de_suite, nb])
		if de_suite > maxi(nb / 20, Donnees.echelle(0, 1)):
			_ecart("%s : R-CADENCE : %d graines avec deux pauses à moins de 2 mois (cible : aucune, sauf exceptions)" % [nom, de_suite])
		if moy < bas or moy > haut:
			_ecart("%s : %.1f pauses en 2004-2008 au lieu de %s (voir le détail par type ; ordre de retrait UT7 puis UT2, jamais de pause ajoutée)" % [nom, moy, cible])
		if cmoy < (7.0 if qui == "gerard" else 6.5) or cmoy > 10.0:
			_ecart("%s : %.2f cartes en 2004-2008 (cible %s ; allonger UT3-UT4 si Christine < 6,5)" % [nom, cmoy, "7 à 10" if qui == "gerard" else "6,5 à 10"])
		var tri := []
		for t in titres:
			tri.append("%s=%d%%" % [t, int(round(100.0 * int(titres[t]) / nb))])
		print("    MESURE CA-B'2 %s : titres 2004-2008 (P-REF, %d graines) : %s" % [nom, nb, ", ".join(PackedStringArray(tri))])
		var manque_titres := []
		var trop := []
		for t in ["bon_pere", "golden_boy", "escargots", "fourmi", "cigale", "marin", "neveu_matelas", "ecureuil", "apprenti"]:
			var part := 100.0 * int(titres.get(t, 0)) / nb
			if t == "golden_boy":
				if int(titres.get(t, 0)) > 0:
					_ecart("%s : golden_boy attribué %d fois alors qu'il est éteint (vente_apres_krach 0)" % [nom, int(titres.get(t, 0))])
				continue   # éteint par décision (lot_13 §9.1) : exclu de la règle 3-25 %
			if t == "apprenti":
				if not Donnees.niveau_branche() and part > 35.0:
					verifier("Titres : l'apprenti (titre par défaut) de %s ≤ 35 %% (lot_13 §3.2)" % nom, false, "%.1f %%" % part)
				elif not Donnees.niveau_branche():
					verifier("Titres : l'apprenti (titre par défaut) de %s ≤ 35 %% (lot_13 §3.2)" % nom, true)
				continue
			if part < 3.0:
				manque_titres.append(t)
			if part > 25.0:
				trop.append(t)
		if not manque_titres.is_empty() or not trop.is_empty():
			_ecart("%s : titres hors de 3 à 25 pour cent : sous 3 : %s ; au-dessus de 25 : %s" % [nom, str(manque_titres), str(trop)])
		print("    MESURE CA-B'2 %s : ★ de Jean-Mi livrées %.2f / 5 en moyenne ; manquantes %s ; J2 (Jean-Mi derrière Tata d'au moins 10 %% en 12/2008) : %d graines sur %d, écart minimal %.1f %%" % [nom, float(etoiles_jm) / nb, JSON.stringify(etoiles_manquees), jm_j2, nb, 100.0 * jm_pire])
		if jm_j2 < nb:
			_ecart("%s : J2 non atteinte (%d / %d)" % [nom, jm_j2, nb])
		if etoiles_jm < nb * 5:
			_ecart("%s : %.2f ★ de Jean-Mi sur 5 livrées en moyenne" % [nom, float(etoiles_jm) / nb])
		print("    MESURE CA-B'3 %s : bilan final avec épilogue « La crise, et après ? » dans %d graines sur %d" % [nom, sans_suite_ok, nb])
		if sans_suite_ok < nb:
			_ecart("%s : l'épilogue sans_suite n'est pas lu par le bilan final (%d / %d) : demande M5 au moteur" % [nom, sans_suite_ok, nb])
	_calibrage()
	_miroir()
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"


## Repère toit (docs/58 §4.5) : Christine passive. Sans P1C (voiture), l'apport de 23 500 € (P2C) est atteint sur ≥ 60 % des graines ;
## avec P1C, la mesure est imprimée (repère indicatif).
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
		print("    MESURE CA-B'4 Christine, P1 = %s : P1 réalisé %.0f %% ; apport P2C (23 500 €) réalisé %.0f %% (%d graines)" % [p1, 100.0 * p1ok / maxf(n, 1.0), 100.0 * p2c / maxf(n, 1.0), n])
	var sans := 100.0 * float(resultats["P1A"][2]) / maxf(float(resultats["P1A"][0]), 1.0)
	if sans < 60.0:
		_ecart("toit : apport atteint sans P1C %.0f %% (repère ≥ 60)" % sans)
	verifier("CA-B'4 : les deux projets du chapitre sont choisis et menés à terme sur les graines mesurées", int(resultats["P1A"][0]) >= nb_cal - Donnees.echelle(5, 2) and int(resultats["P1C"][0]) >= nb_cal - Donnees.echelle(5, 2), str(resultats))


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
	print("    MESURE R-MIROIR Christine 2004 (licenciement forcé de 9 mois) :\n      " + "\n      ".join(lignes))
	# Phase 1 : le miroir des témoins dépend du moteur du lot 13 (R-MIROIR) ; signalé en écart, deviendra une vérification en phase 2
	if ok_matelas:
		verifier("R-MIROIR : l'écart joueur - Tonton Matelas ne bouge pas avec un licenciement (au centime)", true)
	else:
		_ecart("R-MIROIR : Tonton Matelas suit le licenciement forcé (écart face à lui modifié : %s) ; miroir des témoins attendu du moteur" % str(lignes.slice(0, 2)))
	print("    MESURE R-MIROIR (J6) : pire déplacement face à Tata Livret %.2f point (cible 0,25)" % pire)
	if pire > 0.25:
		_ecart("R-MIROIR : l'écart face à Tata Livret bouge de %.2f point (cible 0,25) ; intérêts du Livret A sur une épargne réduite" % pire)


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
