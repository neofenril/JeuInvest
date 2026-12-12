extends SceneTree
## Lot 11 J3 : canaux de frais (réseau / en ligne), docs/49 §2. Le canal en ligne n'existe qu'après la présentation du produit
## courtage_en_ligne ; sans lui, 1984 et 1989 sont inchangés (20 parties de Christine : patrimoine et frais à leur valeur après J1-J2).

var _ok := 0
var _ko := 0

## Référence (graines 1 à 20, Christine 1989-1993, P-REF + produits de 1989) mesurée sur le code du commit J1-J2, avant tout changement de frais.
## Lot 12 accueil : recalée une dernière fois après la fusion de main (file d'accueil + marché 1990-1993 corrigé).
## Lot 12 objectif (O3) : 14 parties sur 20 recalculées le 2026-12-09 (correction du marché 1990-1993, docs/50 §7 ; les 6 autres ne détiennent rien en Bourse).
## Lot 14 (2026-12-12) : 14 parties recalées (actions avant la SICAV : Christine achète dans un autre ordre), voir docs/lots/reference_1984.md.
## RE-GEL n° 2 du 2026-12-11 (lot 13 vie) : héritage tiré (1990-11 -> 1992-01), types de vie du monde, décès éventuel : patrimoines et frais de Christine changés, voir docs/lots/reference_1984.md.
const REF_20 := "1:34122.0906:173.0353;2:30212.3344:200.8195;3:33259.0358:162.9310;4:20511.8007:921.6127;5:18694.4717:418.3769;6:23593.1517:961.7097;7:18836.4444:0.0000;8:25522.5818:94.8894;9:25987.6579:464.9328;10:18379.5453:264.7285;11:20977.1862:0.0000;12:23419.7843:215.4244;13:31866.5651:1026.1764;14:19755.0164:0.0000;15:22133.4186:0.0000;16:18701.4066:64.9543;17:15338.2120:0.0000;18:19288.8819:0.0000;19:29950.9811:101.7586;20:20444.2022:437.8812"


func _initialize() -> void:
	Produits.nommes_achetables_pour_test = true   # lot 13 : les titres nommés ne sont plus achetables dans le jeu ; ce test vérifie leur mécanique
	Donnees.restreindre_pour_test(["1984", "1989"])   # lot 12-F : ce test mesure le chemin 1984 -> 1993 ; 1994 et 1999 sont ouverts dans le jeu
	Donnees.regler_chapitre("")
	_chiffres()
	_ordres()
	_sauvegarde()
	_reference()
	print("")
	print("=== test_canaux : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _neuf(g := 3) -> EtatPartie:
	var c := Donnees.config_chapitre("1989", g)
	c["banquier"] = true
	c["cartes"] = true
	var e := EtatPartie.new()
	e.demarrer(c)
	e.modale = {}
	e.file = []
	return e


func _chiffres() -> void:
	var a := Dates.lire("1999-06")
	var brut := Produits.f(20000.0)
	var reseau_f := Frais.courtage(a, brut, Frais.RESEAU) * Format.TAUX_EURO
	var ligne_f := Frais.courtage(a, brut, Frais.EN_LIGNE) * Format.TAUX_EURO
	verifier("CA-J3 : achat de 20 000 F en 06/1999 : réseau = 1,3 %% (260 F), en ligne = 0,70 %% (140 F) : %.2f F et %.2f F" % [reseau_f, ligne_f],
		absf(reseau_f - 260.0) < 0.01 and absf(ligne_f - 140.0) < 0.01)
	verifier("CA-J3 : réseau = valeur de regles.json > frais, en ligne = valeur de frais_en_ligne (même formule max(minimum, taux × montant))",
		is_equal_approx(Frais.courtage(a, brut, Frais.RESEAU), Marche.frais_courtage(a, brut))
		and is_equal_approx(Frais.courtage(a, brut, Frais.EN_LIGNE), maxf(3.81, 0.007 * brut)))
	var petit := Frais.courtage(a, 100.0, Frais.EN_LIGNE)
	verifier("CA-J3 : le minimum du barème s'applique aux petits ordres (en ligne 1998-03 : 3,81 €)", is_equal_approx(petit, 3.81), str(petit))
	var a2 := Dates.lire("2000-06")
	verifier("CA-J3 : 06/2000, 3 000 € : réseau 24 €, en ligne 15 € (docs/49)",
		is_equal_approx(Frais.courtage(a2, 3000.0, Frais.RESEAU), 24.0) and is_equal_approx(Frais.courtage(a2, 3000.0, Frais.EN_LIGNE), 15.0))


func _ordres() -> void:
	var e := _neuf()
	verifier("CA-J3 : sans courtage_en_ligne présenté, canaux_ouverts() == [reseau] et canal_defaut() == reseau", e.canaux_ouverts() == ["reseau"] and e.canal_defaut() == "reseau")
	e.joueur.cc = 20000.0
	var avant := e.joueur.cc
	var r := e.acheter(e.joueur, "elf", 3000.0, "", "en_ligne")
	verifier("CA-J3 : un ordre « en_ligne » avant la présentation est refusé, avec un message, sans toucher au compte",
		not bool(r.get("ok", true)) and str(r.get("msg", "")) != "" and e.joueur.cc == avant and e.stats["ordres"] == 0, str(r))
	var rv := e.vendre(e.joueur, "elf", 100.0, false, false, "", "en_ligne")
	verifier("CA-J3 : une vente « en_ligne » avant la présentation est refusée", not bool(rv.get("ok", true)) and str(rv.get("msg", "")) != "")
	var dv := e.devis_frais("elf", 3000.0, "")
	verifier("CA-J3 : devis_frais par défaut = courtage réseau", is_equal_approx(dv, Marche.frais_courtage(e.ab_courant(), 3000.0)), str(dv))
	# canal réseau (défaut) : frais comme avant, rangés au réseau
	var d0 := e.acheter(e.joueur, "elf", 3000.0)
	verifier("CA-J3 : achat par défaut : frais du réseau, rangés dans frais_par_canal[reseau]",
		bool(d0["ok"]) and is_equal_approx(float(d0["frais"]), Marche.frais_courtage(e.ab_courant(), float(d0["brut"]))) and is_equal_approx(float(e.frais_par_canal["reseau"]), float(d0["frais"]))
		and float(e.frais_par_canal["en_ligne"]) == 0.0)
	# présentation du produit : le canal s'ouvre
	Banquier.produits_vus(e).append("courtage_en_ligne")
	verifier("CA-J3 : après la présentation de courtage_en_ligne, canaux_ouverts() == [reseau, en_ligne]", e.canaux_ouverts() == ["reseau", "en_ligne"])
	var d1 := e.acheter(e.joueur, "elf", 3000.0, "", "en_ligne")
	var attendu := Frais.courtage(e.ab_courant(), float(d1["brut"]), "en_ligne")
	verifier("CA-J3 : achat en ligne : frais = courtage en ligne du barème (moins cher que le réseau), canal indiqué",
		bool(d1["ok"]) and is_equal_approx(float(d1["frais"]), attendu) and float(d1["frais"]) < Marche.frais_courtage(e.ab_courant(), float(d1["brut"])) and str(d1["canal"]) == "en_ligne", str(d1))
	verifier("CA-J3 : frais_par_canal[en_ligne] = frais de l'ordre en ligne ; la somme des canaux = frais payés (stats)",
		is_equal_approx(float(e.frais_par_canal["en_ligne"]), float(d1["frais"])) and is_equal_approx(float(e.frais_par_canal["reseau"]) + float(e.frais_par_canal["en_ligne"]), float(e.stats["frais"])))
	var dev := e.devis_frais("elf", 3000.0, "en_ligne")
	verifier("CA-J3 : devis_frais(en_ligne) = courtage en ligne", is_equal_approx(dev, Frais.courtage(e.ab_courant(), 3000.0, "en_ligne")))
	var v := e.vendre(e.joueur, "elf", 0.0, true, false, "", "en_ligne")
	verifier("CA-J3 : vente en ligne : frais du canal en ligne", bool(v["ok"]) and is_equal_approx(float(v["frais"]), Frais.courtage(e.ab_courant(), float(v["brut"]), "en_ligne")))
	var x := e.acheter(e.joueur, "elf", 3000.0, "", "inconnu")
	verifier("CA-J3 : un canal inconnu est refusé", not bool(x.get("ok", true)))


func _sauvegarde() -> void:
	var e := _neuf(5)
	e.joueur.cc = 20000.0
	Banquier.produits_vus(e).append("courtage_en_ligne")
	e.acheter(e.joueur, "elf", 2000.0, "", "en_ligne")
	e.acheter(e.joueur, "elf", 2000.0)
	var f := EtatPartie.depuis_dict(e.vers_dict())
	verifier("CA-J3 : frais_par_canal sauvegardé et relu à l'identique", f != null and f.frais_par_canal == e.frais_par_canal and float(f.frais_par_canal["en_ligne"]) > 0.0, str(f.frais_par_canal if f != null else {}))
	var d := e.vers_dict()
	d.erase("frais_par_canal")
	var g := EtatPartie.depuis_dict(d)
	verifier("CA-J3 : migration d'une sauvegarde sans frais_par_canal : tout au réseau (somme = frais payés)",
		g != null and is_equal_approx(float(g.frais_par_canal["reseau"]), float(g.stats["frais"])) and float(g.frais_par_canal["en_ligne"]) == 0.0)


## 20 parties de Christine (aucun canal en ligne présenté) : patrimoine final et frais identiques à la référence.
func _reference() -> void:
	Produits.nommes_achetables_pour_test = false   # lot 13 : Christine achète désormais « actions » (B3), plus les titres nommés
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"
	StrategieTest.politique_echeance = "auto"
	StrategieTest.strategie = ""
	var ecarts := []
	var lignes := REF_20.split(";")
	for l in lignes:
		var p := l.split(":")
		var g := int(p[0])
		var c := Donnees.config_chapitre("1989", g)
		c["banquier"] = true
		c["cartes"] = true
		c["projets"] = true
		c["rue"] = true
		var e := EtatPartie.new()
		e.demarrer(c)
		var prof := _profil(g)
		var garde := 0
		while e.fin == "" and garde < 400:
			garde += 1
			StrategieTest.jouer_mois_profil(e, prof)
			e.avancer()
		var pat := e.patrimoine(e.joueur)
		var fr := float(e.stats["frais"])
		if absf(pat - float(p[1])) > 0.0001 or absf(fr - float(p[2])) > 0.0001:
			ecarts.append("g%d %.4f/%.4f au lieu de %s/%s" % [g, pat, fr, p[1], p[2]])
		if e.canaux_ouverts() != ["reseau"] or float(e.frais_par_canal["en_ligne"]) != 0.0:
			ecarts.append("g%d canal en ligne ouvert" % g)
	verifier("CA-J3 : 20 parties de Christine (1989-1993) : patrimoine et frais identiques à leur valeur avant J3, aucun canal en ligne", ecarts.is_empty() and lignes.size() == 20, str(ecarts))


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


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
