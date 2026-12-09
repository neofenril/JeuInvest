extends SceneTree
## Lot 11 J4 : fonds paramétrables (ETF = produit de type « sicav » avec entree, gestion, courtage, pea) et noms datés (Produits.nom).
## Le produit d'essai est ajouté aux caches de Donnees (catalogue + période de marché), jamais aux fichiers.

var _ok := 0
var _ko := 0
const ID := "etf_essai"


func _initialize() -> void:
	_noms()
	_fonds()
	_valeur()
	_retirer()
	print("")
	print("=== test_fonds : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _ajouter(extra: Dictionary) -> void:
	Donnees.regler_chapitre("1989")   # le cache est par chapitre : le même que celui de la partie de Christine
	var cat: Dictionary = Donnees.charger("produits")
	var fiche := {"nom": [["1990-01", "ETF Essai A"], ["1992-01", "ETF Essai B"]], "type": "sicav", "entree": 0, "courtage": true, "gestion": 0.3, "pea": true}
	fiche.merge(extra, true)
	cat[ID] = fiche
	var per: Dictionary = Donnees.charger("periode_p1")
	var pr := {"id": ID, "type": "sicav", "nom": "ETF Essai", "court": "ETF Essai", "vl0": 1000, "devise": "F"}
	var liste: Array = per["produits"]
	for i in range(liste.size() - 1, -1, -1):
		if str(liste[i]["id"]) == ID:
			liste.remove_at(i)
	liste.append(pr)


func _retirer() -> void:
	Donnees.regler_chapitre("1989")
	(Donnees.charger("produits") as Dictionary).erase(ID)
	var liste: Array = Donnees.charger("periode_p1")["produits"]
	for i in range(liste.size() - 1, -1, -1):
		if str(liste[i]["id"]) == ID:
			liste.remove_at(i)


func _neuf(g := 3) -> EtatPartie:
	var c := Donnees.config_chapitre("1989", g)
	c["banquier"] = true
	c["cartes"] = true
	var e := EtatPartie.new()
	e.demarrer(c)
	e.modale = {}
	e.file = []
	e.joueur.cc = 30000.0
	return e


func _noms() -> void:
	_ajouter({})
	verifier("CA-J4 : Produits.nom(elf, a) : le nom simple pour un produit sans nom daté", Produits.nom("elf", Dates.lire("1990-06")) == "Elf Aquitaine")
	verifier("CA-J4 : nom daté : le nom de la date (1991-06 : A ; 1992-06 : B ; avant la première date : A)",
		Produits.nom(ID, Dates.lire("1991-06")) == "ETF Essai A" and Produits.nom(ID, Dates.lire("1992-06")) == "ETF Essai B" and Produits.nom(ID, Dates.lire("1985-01")) == "ETF Essai A")
	verifier("CA-J4 : produit inconnu : son id", Produits.nom("inconnu_x", Dates.lire("1990-06")) == "inconnu_x")


func _fonds() -> void:
	_ajouter({})
	var e := _neuf()
	var a := e.ab_courant()
	var d := e.devis_achat(ID, 3000.0)
	var attendu_frais := Frais.courtage(a, float(d["brut"]), "reseau")
	verifier("CA-J4 : ETF (courtage, entree 0) : l'achat paie le courtage du canal et aucun droit d'entrée (frais %.2f €, courtage attendu %.2f €)" % [float(d["frais"]), attendu_frais],
		bool(d["ok"]) and is_equal_approx(float(d["frais"]), attendu_frais) and float(d["frais"]) < 3000.0 * 0.02 and is_equal_approx(float(d["brut"]) + float(d["frais"]), 3000.0), str(d))
	var r := e.acheter(e.joueur, ID, 3000.0)
	var v := e.vendre(e.joueur, ID, 0.0, true)
	verifier("CA-J4 : achat puis vente de l'ETF : courtage aux deux ordres",
		bool(r["ok"]) and bool(v["ok"]) and float(v["frais"]) > 0.0 and is_equal_approx(float(v["frais"]), Frais.courtage(a, float(v["brut"]), "reseau")))
	_ajouter({"courtage": false, "entree": 1.0})
	var e1 := _neuf()
	var d1 := e1.devis_achat(ID, 3000.0)
	verifier("CA-J4 : fonds à droits d'entrée paramétrés (entree 1 %, sans courtage) : 1 % de frais", is_equal_approx(float(d1["frais"]), 30.0), str(d1))
	# SICAV existante : inchangée (2 % d'entrée, 1,5 % de gestion)
	var s := e1.devis_achat("sicav", 3000.0)
	verifier("CA-J4 : la SICAV existante est inchangée (2 % d'entrée, 1,5 % de gestion)", is_equal_approx(float(s["frais"]), 60.0) and is_equal_approx(e1.gestion_de("sicav"), 1.5) and is_equal_approx(e1.gestion_de(ID), 0.3))
	# PEA
	_ajouter({})
	var e2 := _neuf()
	e2.joueur.pea = {"ouvert_m": e2.m, "verse": 5000.0, "cc": 5000.0, "lignes": {}}   # PEA ouvert d'office (le plan n'existe qu'à partir de 07/1992)
	var p := e2.acheter(e2.joueur, ID, 3000.0, "pea")
	verifier("CA-J4 : l'ETF (pea vrai) se loge en PEA, avec son courtage", Enveloppes.eligible_pea(e2, ID) and bool(p["ok"]) and float(p["frais"]) > 0.0 and (e2.joueur.pea["lignes"] as Dictionary).has(ID), str(p))
	_ajouter({"pea": false})
	var e3 := _neuf()
	verifier("CA-J4 : un fonds « pea: false » n'est pas éligible ; la SICAV existante l'est toujours", not Enveloppes.eligible_pea(e3, ID) and Enveloppes.eligible_pea(e3, "sicav"))


## Valeur : la SICAV suit l'indice moins les frais de gestion du produit (0,3 % par an pour l'ETF d'essai, 1,5 % pour la SICAV).
## Cette partie dépend de la lecture de « gestion » par Marche (lot 11 S4, socle) : vérifiée seulement quand marche.gd la lit.
func _valeur() -> void:
	_ajouter({})
	var e := _neuf()
	var m0 := e.mk.ab_debut
	var i0 := Dates.lire("1988-01") - m0
	var i1 := Dates.lire("1993-01") - m0
	var vl0 := e.cours(ID, i0)
	var vl1 := e.cours(ID, i1)
	var s0 := e.cours("sicav", i0)
	var s1 := e.cours("sicav", i1)
	var ans := float(i1 - i0) / 12.0
	var etf_an := (pow(vl1 / vl0, 1.0 / ans) - 1.0) * 100.0
	var sic_an := (pow(s1 / s0, 1.0 / ans) - 1.0) * 100.0
	# Les frais de gestion se composent avec le rendement : c'est le RAPPORT (1 + ETF) / (1 + SICAV) qui vaut 1,2 % par an
	# (((1 - 0,3 %/12) / (1 - 1,5 %/12))^12 = 1,0121), pas la différence des rendements en points (1,39 point à 15 % de rendement).
	var ecart_gestion := ((1.0 + etf_an / 100.0) / (1.0 + sic_an / 100.0) - 1.0) * 100.0
	print("MESURE fonds : sur 5 ans, ETF %.2f %%/an, SICAV %.2f %%/an, rapport des VL %.3f %% par an (attendu 1,21 %%)" % [etf_an, sic_an, ecart_gestion])
	var lit := FileAccess.get_file_as_string("res://scripts/logique/marche.gd").contains("\"gestion\"") and FileAccess.get_file_as_string("res://scripts/logique/marche.gd").contains("pr.get(\"gestion\"")
	if lit:
		verifier("CA-J4 : la valeur de l'ETF suit l'indice moins 0,3 %/an (rapport ETF / SICAV de 1,2 %/an à 0,05 près : 1,5 - 0,3)", absf(ecart_gestion - 1.2) <= 0.05, "%.3f" % ecart_gestion)
	else:
		print("NON VÉRIFIÉ  CA-J4 valeur : marche.gd (socle, S4) ne lit pas encore « gestion » sur le produit ; à vérifier sur la fusion groupée")


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
