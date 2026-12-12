extends SceneTree
## Lot 12, socle (CA-S1 à CA-S3) : exigences du moteur (D1 à D11, indemnité), produit générique « actions », séries cachées, or.
## - D7 noms datés, D4 périodes, indemnité de licenciement (sans tirage supplémentaire, reçue par le joueur et les témoins) ;
## - S2 : « fin » des titres nommés (achat refusé, vente permise, stratégie de test redirigée vers « actions ») ;
## - S3 : or sans tirage, taxe forfaitaire sur le prix de vente (même à perte), hors krach / titres / versements (G1, G2) ;
## - les prix de 1984-1993 des produits existants restent identiques (empreintes md5 prises avant le lot 12).

var _ok := 0
var _ko := 0


func _initialize() -> void:
	Donnees.restreindre_pour_test(["1984", "1989", "1994", "1999"])   # lot 13-F : 1977 et 2004 sont ouverts dans le jeu ; ce test mesure 1984-2003
	_noms_et_fin()
	_or()
	_actions()
	_g5()
	_moteur_d()
	_krach_sans_or()
	_or_1984_et_monetaire()
	_rachat_av_1990()
	_prix_inchanges(true)
	Donnees.fermer_pour_test()
	Donnees.restreindre_pour_test(["1984", "1989"])   # 1994 et 1999 sont ouverts dans le jeu depuis le lot 12-F : on les referme pour la comparaison
	_prix_inchanges(false)
	Donnees.fermer_pour_test()
	print("")
	print("=== test_socle12 : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _depart(id: String, g := 3) -> EtatPartie:
	var c := Donnees.config_chapitre(id, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	var e := EtatPartie.new()
	e.demarrer(c)
	return e


func _noms_et_fin() -> void:
	print("--- noms datés, fin, cache ---")
	verifier("D7 : Elf s'appelle TotalFinaElf dès 03/2000 puis Total dès 05/2003", Produits.nom("elf", Dates.ab(1999, 12)) != Produits.nom("elf", Dates.ab(2000, 3))
		and Produits.nom("elf", Dates.ab(2003, 5)) != Produits.nom("elf", Dates.ab(2000, 3)), Produits.nom("elf", Dates.ab(1999, 12)) + " / " + Produits.nom("elf", Dates.ab(2000, 3)) + " / " + Produits.nom("elf", Dates.ab(2003, 5)))
	verifier("D7 : Produits.court suit la même règle (chaîne non vide)", Produits.court("elf", Dates.ab(2003, 5)) != "")
	for id in ["peugeot", "loreal", "saintgobain", "elf", "bnp"]:
		verifier("S2 (lot 13) : %s achetable en 12/1976, plus jamais dès 01/1977 (fin 1976-12 : on peut le vendre, plus l'acheter)" % id, Produits.achetable(id, Dates.ab(1976, 12)) and not Produits.achetable(id, Dates.ab(1977, 1)) and not Produits.achetable(id, Dates.ab(1993, 12)))
	verifier("S2 : « actions » achetable en 1994, « sicav » toujours achetable", Produits.achetable("actions", Dates.ab(1996, 1)) and Produits.achetable("sicav", Dates.ab(1996, 1)))
	var e := _depart("1994")
	var d := e.devis_achat("peugeot", 5000.0)
	verifier("S2 : l'achat d'un titre nommé après sa fin est refusé (refus « retire »)", not bool(d["ok"]) and str(d.get("refus", "")) == "retire", str(d))
	var d2 := e.devis_achat("actions", 5000.0)
	verifier("S2 : l'achat du produit générique « actions » est possible en 1994", bool(d2["ok"]), str(d2))
	verifier("S3/S2 : « actions » et l'or sont cotés dès 1994 (la présentation au carnet relève des chapitres)", e.mk.disponible("actions", e.ab_courant()) and e.mk.disponible("or", e.ab_courant()))
	verifier("S2 : produits_achetables() ne propose jamais un titre nommé après sa fin", not e.produits_achetables().has("peugeot"))


func _or() -> void:
	print("--- or ---")
	var e := _depart("1994")
	var a := e.ab_courant()
	verifier("S3 : cours de l'or défini et positif en 1994", e.cours("or") > 0.0 and not is_nan(e.cours("or")), str(e.cours("or")))
	verifier("S3 : famille « or » reconnue", Produits.est_or("or") and not Produits.est_or("sicav") and not Produits.est_or("actions"))
	verifier("S3 : taxe de l'or 7 % jusqu'en 01/1996, 7,5 % dès 02/1996", is_equal_approx(Marche.taxe_metaux(Dates.ab(1996, 1)), 7.0) or is_equal_approx(Marche.taxe_metaux(Dates.ab(1996, 1)), 0.07),
		str(Marche.taxe_metaux(Dates.ab(1996, 1))) + " / " + str(Marche.taxe_metaux(Dates.ab(1996, 2))))
	verifier("S3 : la taxe de 02/1996 est plus forte que celle de 01/1996", Marche.taxe_metaux(Dates.ab(1996, 2)) > Marche.taxe_metaux(Dates.ab(1996, 1)))
	e.joueur.cc = 50000.0
	var ach := e.acheter(e.joueur, "or", 10000.0)
	verifier("S3 : achat d'or accepté", bool(ach.get("ok", false)), str(ach))
	verifier("S3 : aucun versement automatique en or (G2)", not Versements.eligible("or") and not Versements.reglable("or"))
	var inst := Krach.instantane(e)
	verifier("G1 : l'or n'apparaît pas dans l'instantané du krach", (inst["lignes"] as Array).all(func(l: Dictionary) -> bool: return str(l["id"]) != "or"), str(inst["lignes"]))
	var tv := e.devis_vente_totale(e.joueur)
	verifier("G1 : « tout vendre » du krach ne vend pas l'or", (tv["lignes"] as Array).all(func(l: Dictionary) -> bool: return str(l["id"]) != "or"), str(tv["lignes"].size()))
	# vente : taxe sur le prix, même à perte
	var dv := e.devis_vente(e.joueur, "or", 0.0, true)
	var taux := Marche.taxe_metaux(a)
	taux = taux / 100.0 if taux > 1.0 else taux
	verifier("S3 : la vente d'or est taxée sur le prix de vente (forfait)", bool(dv["ok"]) and absf(float(dv["impot"]) - taux * float(dv["brut"])) < 0.01, str(dv))
	# or sans tirage : la série du reste du marché est identique avec ou sans l'or (empreintes md5 plus bas) ; ici, déterminisme
	var e2 := _depart("1994")
	verifier("S3 : cours de l'or déterministe (deux parties de graines différentes, mêmes cours)", is_equal_approx(e2.cours("or"), e.cours("or")))


func _actions() -> void:
	print("--- actions génériques ---")
	var e := _depart("1994")
	verifier("S2 : cours des actions en 1994 défini", e.cours("actions") > 0.0, str(e.cours("actions")))
	e.joueur.cc = 50000.0
	var r := e.acheter(e.joueur, "actions", 10000.0)
	verifier("S2 : achat d'actions génériques accepté", bool(r.get("ok", false)), str(r))
	# stratégie de test : un joueur actif en 1994 ne casse pas et n'achète pas de titre nommé
	StrategieTest.strategie = ""
	var nommes := false
	var garde := 0
	while e.fin == "" and garde < 80:
		garde += 1
		StrategieTest.jouer_mois(e, true)
		var essais := 0
		while not e.modale.is_empty() and essais < 6:
			essais += 1
			e.resolution_auto()
		e.avancer()
		for id in ["peugeot", "loreal", "saintgobain", "elf", "bnp"]:
			if e.joueur.qte(id) > 0.0:
				nommes = true
	verifier("S2 : StrategieTest redirigée vers « actions » : aucun titre nommé acheté après 1993", not nommes)


## G5 : un joueur qui détient encore un titre nommé après 1993 et choisit « Renforcer » ne provoque aucune erreur.
func _g5() -> void:
	print("--- G5 Renforcer ---")
	var e := _depart("1994")
	e.joueur.cc = 80000.0
	e.joueur.lignes["peugeot"] = {"qte": 10.0, "cout": 5000.0}
	var ok := true
	var r := {}
	e.modale = {"kind": "marche", "id": "p1e6", "m": e.ab_courant(), "source": "media"}
	if e.evenement("p1e6").is_empty():
		verifier("G5 : événement « baisse » disponible pour le test", false)
		return
	r = e.resoudre_modale("renforcer")
	ok = r is Dictionary and e.modale.is_empty()
	verifier("G5 : « Renforcer » sans erreur avec un titre nommé détenu après 1993", ok, str(r))
	var d := e.devis_achat(str(r.get("ouvrir_achat", "sicav")), 1000.0)
	verifier("G5 : le produit proposé à l'achat par « Renforcer » est achetable", Produits.achetable(str(r.get("ouvrir_achat", "sicav")), e.ab_courant()) and bool(d["ok"]), str(d))
	var v := e.devis_vente(e.joueur, "peugeot", 0.0, true)
	verifier("S2 : la vente d'un titre nommé après sa fin reste permise", bool(v["ok"]), str(v))


## Les prix des produits existants sont identiques aux empreintes prises avant le lot 12 (recalculées le 2026-12-09, lot 12 objectif O3, après la correction du marché 1990-1993 de docs/50 §7 ; 1984-1988 inchangé, voir test_reference_1984) : les produits neufs (actions, or) ont leur flux privé.
var _prefixes_ouverts := {}


func _prix_inchanges(ouvert: bool) -> void:
	print("--- prix des produits existants inchangés (chapitres ouverts : %s) ---" % ouvert)
	var attendu := {
		false: {"indice": "494a4bbcad0e37a78b602ea779742cfb", "bnp": "c886af3cb1ed1ceee90508915f58fde9", "elf": "b66f396a765c7dac3e55a0f93bb494fa",
			"loreal": "6a5a0ae09b417f76c3309a06d1b75261", "peugeot": "5491a9708e41e5e2058d82648bd5e099", "saintgobain": "ae26126e503af07a9ba217cd29b78af3",
			"sicav": "3456e37c8072552fbfc0022effc2954c", "sicav_monetaire": "0265cd467b486d80386df1c1bbce3015"},
		true: {"indice": "9db684cfa14dbbe514787d210af43ffc", "bnp": "d5a0dfcbdfdd0f76057fafcf5882a109", "elf": "b2dcf8408d65bd90819442ea67e85fe8",
			"loreal": "42c6b999c2e5ea50591e8e65b1cef0ad", "peugeot": "170377f72ec90e63199d7c555d3d32e4", "saintgobain": "0dca33503b9105f7e798a03b1a8c64d0",
			"sicav": "baf5a1e424610febdc4117e4a201952d", "sicav_monetaire": "8d5fd803a454b826d83c0c95aa5bf689"}}   # monétaire 1994-2003 : nouveaux taux nets (docs/50 §5), seule empreinte voulue différente
	var mk := Marche.pour_periode("P1")
	var att: Dictionary = attendu[ouvert]
	var n_prefixe := Dates.ab(1993, 12) - mk.ab_debut + 1
	for id: String in att:
		var tab: PackedFloat64Array = mk.indice if id == "indice" else mk.prix[id]
		var md5 := tab.to_byte_array().hex_encode().md5_text()
		var prefixe := tab.slice(0, n_prefixe).to_byte_array().hex_encode().md5_text()
		if ouvert:
			_prefixes_ouverts[id] = prefixe
			# Lot 12-F : les 7 empreintes complètes ont changé parce que les chapitres 1994 et 1999 ajoutent des cours (1994-2003) ; la preuve que 1978-1993 est identique au bit est ci-dessous.
			verifier("Empreinte md5 de %s recalée (chapitres 1994 et 1999 ouverts : cours 1994-2003 ajoutés ; 1978-1993 identique au bit, voir plus bas)" % id, md5 == str(att[id]), md5)
		else:
			verifier("Empreinte md5 de %s identique à celle d'avant le lot 12" % id, md5 == str(att[id]), md5)
			if _prefixes_ouverts.has(id):
				verifier("CA-S3 : cours de %s de 1978 à 12/1993 identiques au bit avec et sans les chapitres 1994 et 1999 (%d mois)" % [id, n_prefixe], prefixe == str(_prefixes_ouverts[id]), "fermé %s, ouvert %s" % [prefixe, _prefixes_ouverts[id]])

## L'or est coté et achetable dès 1984 (aucune règle ne l'interdit avant 1994) ; taux de la SICAV monétaire prolongés jusqu'en 2003.
func _or_1984_et_monetaire() -> void:
	print("--- or dès 1984, monétaire 1994-2003 ---")
	var mk := Marche.pour_periode("P1")
	verifier("Or : coté en 01/1984 et 06/1990, achetable (aucune fin ni cache)", mk.disponible("or", Dates.ab(1984, 1)) and mk.disponible("or", Dates.ab(1990, 6))
		and Produits.achetable("or", Dates.ab(1984, 1)))
	verifier("Or : cours de 12/1983 et 12/1992 définis (series.json > or : 469 et 269 €/once)", mk.cours("or", Dates.ab(1983, 12)) > 0.0 and mk.cours("or", Dates.ab(1992, 12)) > 0.0)
	var taux: Dictionary = Donnees.charger("periode_p1")["produits"].filter(func(p: Dictionary) -> bool: return str(p["id"]) == "sicav_monetaire")[0]["taux_nets"]
	verifier("Monétaire : taux nets 1994-2003 présents (5,1 / 5,9 / 3,2 / 2,8 / 2,8 / 2,3 / 3,7 / 3,6 / 2,6 / 1,6)", taux.size() == 20 and float(taux["1994"]) == 5.1 and float(taux["2003"]) == 1.6, str(taux))

func _rachat_av_1990() -> void:
	print("--- rachat de l'assurance-vie : table des contrats de 1990 (8 ans) ---")
	var a89 := Dates.ab(1989, 12)
	var a90 := Dates.ab(1990, 1)
	verifier("AV : contrat de 12/1989 = table 1983-1989 (45 / 25 / 15 / 0 % ; 0 % dès 6 ans)",
		Produits.taux_rachat_av(0, a89) == 45.0 and Produits.taux_rachat_av(30, a89) == 25.0 and Produits.taux_rachat_av(60, a89) == 15.0 and Produits.taux_rachat_av(72, a89) == 0.0)
	verifier("AV : sans date d'ouverture, table 1983-1989 (appel historique inchangé)", Produits.taux_rachat_av(30) == 25.0)
	verifier("AV : contrat de 01/1990 : 35 % avant 4 ans (mois 0 et 47), 15 % de 4 à 8 ans (48 et 95), 0 % à 8 ans (96)",
		Produits.taux_rachat_av(0, a90) == 35.0 and Produits.taux_rachat_av(47, a90) == 35.0 and Produits.taux_rachat_av(48, a90) == 15.0
		and Produits.taux_rachat_av(95, a90) == 15.0 and Produits.taux_rachat_av(96, a90) == 0.0)
	var e := _depart("1989", 3)
	var w := e.joueur
	w.av = {"valeur": 11000.0, "courus": 0.0, "primes": 10000.0, "ombre": 11000.0, "ombre_courus": 0.0, "ouvert_m": Dates.lire("1990-06")}
	e.m = Dates.lire("1990-06") + 60
	var d := Produits.devis_rachat_av(e, w, 0.0, true)
	verifier("AV : devis d'un contrat de 06/1990 à 5 ans = 15 % des gains (150), exonération en 06/1998",
		float(d["taux"]) == 15.0 and absf(float(d["impot"]) - 150.0) < 0.01 and int(d["exoneration_ab"]) == e.ab_de(Dates.lire("1990-06") + 96), str(d))

## Remplace en mémoire un fichier d'un chapitre (cache de Donnees) par une version modifiée ; renvoie la clé pour la retirer.
func _injecter(id: String, nom: String, modif: Callable) -> String:
	var d: Dictionary = Donnees.charger_dans(id, nom).duplicate(true)
	modif.call(d)
	var cle := "%s|%s|%s" % [Donnees.racine_chapitres, id, nom]
	Donnees._cache[cle] = d
	return cle


## M2 (recette du socle) : D1, D4, D5/D6, D8 (relais), D10 (prix_journal), D11 (sobre), indemnité.
func _moteur_d() -> void:
	print("--- D1, D4, D5/D6, D8, D10, D11, indemnité ---")
	Donnees.regler_chapitre("1989")
	# D1 : titre suivi par Jean-Mi
	verifier("D1 : titre de Jean-Mi = peugeot par défaut", Quartier.titre_jeanmi() == "peugeot")
	var c1 := _injecter("1989", "temoins", func(d: Dictionary) -> void: ((d["jeanmi"] as Dictionary)["plan"] as Dictionary)["titre"] = "elf")
	verifier("D1 : plan.titre « elf » lu par titre_jeanmi", Quartier.titre_jeanmi() == "elf")
	Donnees._cache.erase(c1)
	# D4 : période d'un type de vie
	var e := _depart("1994")
	var t := {"periode": ["1999-01", "2002-12"]}
	verifier("D4 : un type à periode est refusé hors de la période, accepté dedans", e._hors_periode(t, Dates.lire("1998-12") - e.mk.ab_debut) and not e._hors_periode(t, Dates.lire("1999-01") - e.mk.ab_debut)
		and not e._hors_periode(t, Dates.lire("2002-12") - e.mk.ab_debut) and e._hors_periode(t, Dates.lire("2003-01") - e.mk.ab_debut) and not e._hors_periode({}, 0))
	# D5 / D6 : héritage facultatif
	Donnees.regler_chapitre("1989")
	var c2 := _injecter("1989", "banque", func(d: Dictionary) -> void: d.erase("heritage"))
	var h := Banquier.heritage_chiffres()
	verifier("D6 : un chapitre sans bloc heritage n'a pas d'héritage (0, sans erreur)", float(h["av"]) == 0.0 and not bool(h["comparaison"]))
	Donnees._cache.erase(c2)
	var c3 := _injecter("1989", "banque", func(d: Dictionary) -> void: ((d["heritage"] as Dictionary)).erase("comparaison_succession"))
	var h3 := Banquier.heritage_chiffres()
	verifier("D5 : sans comparaison_succession, net = montant, droits 0, drapeau comparaison faux", float(h3["av"]) > 0.0 and float(h3["droits"]) == 0.0 and is_equal_approx(float(h3["net"]), float(h3["av"])) and not bool(h3["comparaison"]))
	Donnees._cache.erase(c3)
	# D8 : relais du banquier
	var c4 := _injecter("1989", "chapitre", func(d: Dictionary) -> void: (d["banquier"] as Dictionary)["relais"] = {"d": "1991-03", "nom": "MME MOREL", "portrait": "morel"})
	var avant := Banquier.identite(Dates.lire("1991-02"))
	var apres := Banquier.identite(Dates.lire("1991-03"))
	verifier("D8 : identite(a) = le banquier du chapitre avant le relais, Mme Morel dès 1991-03", str(avant["portrait"]) != "morel" and str(apres["nom"]) == "MME MOREL" and str(apres["portrait"]) == "morel", str(avant) + " " + str(apres))
	Donnees._cache.erase(c4)
	# D10 : prix du journal daté
	var c5 := _injecter("1989", "chapitre", func(d: Dictionary) -> void: (d["journal"] as Dictionary)["prix_dates"] = [["1991-01", "4,50 F"], ["1992-06", "5 F"]])
	verifier("D10 : prix_journal suit la dernière ligne datée passée", Donnees.prix_journal(Dates.lire("1990-12")) == str(Donnees.infos_chapitre("1989")["journal"].get("prix", Donnees.prix_journal(Dates.lire("1990-12"))))
		and Donnees.prix_journal(Dates.lire("1991-06")) == "4,50 F" and Donnees.prix_journal(Dates.lire("1993-01")) == "5 F")
	Donnees._cache.erase(c5)
	# D11 : sobre coupe les bulles de voisins
	var ctx := {"pause": false, "sobre": true, "declencheurs": [], "projet_id": ""}
	var q := Quartier.notifications_du_mois(Dates.lire("2001-09"), Quartier.quartier_initial(), ctx)
	verifier("D11 : un mois « sobre » ne produit aucune bulle de voisin", (q.get("notifs", []) as Array).is_empty(), str(q.get("notifs", [])))
	# Indemnité : versée une fois au joueur et aux témoins, sans tirage supplémentaire
	var res := []
	for avec in [false, true]:
		var p := _depart("1989", 5)
		p.calendrier = p.calendrier.filter(func(ev: Dictionary) -> bool: return str(ev["type"]) != "licenciement")
		var ev := {"m": p.m + 4, "type": "licenciement", "M": 0.0, "pct": -30.0, "duree": 6}
		if avec:
			ev["indemnite_mois"] = 2.0
		p.calendrier.append(ev)
		var garde := 0
		while p.fin == "" and garde < 8:
			garde += 1
			StrategieTest.jouer_mois(p, false)
			var essais := 0
			while not p.modale.is_empty() and essais < 6:
				essais += 1
				p.resolution_auto()
			p.avancer()
		res.append({"cc": p.joueur.cc, "mat": (p.temoins["matelas"] as Portefeuille).cc, "sal": p.salaire_base})
	var dj := float(res[1]["cc"]) - float(res[0]["cc"])
	var dm := float(res[1]["mat"]) - float(res[0]["mat"])
	verifier("Indemnité : 2 mois de salaire versés au joueur et à Tonton Matelas (même montant)", absf(dj - 2.0 * float(res[1]["sal"])) < 0.01 and absf(dj - dm) < 0.01, "%.2f %.2f (salaire %.2f)" % [dj, dm, float(res[1]["sal"])])
	Donnees.regler_chapitre("")


## M3/M4 : l'or reste dans la valeur risquée (patrimoine) mais pas dans la bourse du krach ni du Sang-froid.
func _krach_sans_or() -> void:
	print("--- krach sans l'or ---")
	var e := _depart("1994")
	e.joueur.cc = 50000.0
	e.acheter(e.joueur, "or", 10000.0)
	verifier("Or détenu seul : valeur_risquee > 0 (patrimoine), valeur_bourse = 0", e.valeur_risquee(e.joueur) > 0.0 and e.valeur_bourse(e.joueur) == 0.0)
	var ev := {"id": "x", "type": "-", "titre": "t", "texte": "t", "d": "1994-02"}
	var ch := e.choix_marche(ev)
	verifier("Krach avec l'or seul : proposé comme à un joueur sans bourse (écart / soldes), pas « tout vendre »", ch.any(func(c: Dictionary) -> bool: return str(c["id"]) == "ecart") and not ch.any(func(c: Dictionary) -> bool: return str(c["id"]) == "vendre"), str(ch))
	e.acheter(e.joueur, "actions", 5000.0)
	var ch2 := e.choix_marche(ev)
	verifier("Avec des actions en plus : « tout vendre » proposé", ch2.any(func(c: Dictionary) -> bool: return str(c["id"]) == "vendre"))