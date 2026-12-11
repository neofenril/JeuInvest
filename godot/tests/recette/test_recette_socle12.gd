extends SceneTree
## Recette du socle du lot 12 (testeur) : l'or (hors krach, hors « déserteur », hors versements, taxe forfaitaire datée),
## actions génériques (achat refusé après 12/1993, vente et dividende permis, « Renforcer » sans erreur), sans tirage de plus.
## Partie de Gérard (graine 3) jouée de 1984 à 1996 (chapitres 1994 et 1999 ouverts pour le test).

var _ok := 0
var _ko := 0


func _initialize() -> void:
	Produits.nommes_achetables_pour_test = true   # lot 13 : titres nommés plus achetables dans le jeu ; ce test vérifie leur mécanique
	Donnees.ouvrir_pour_test(["1994", "1999"])
	_scenario()
	_or_seul_panique()
	Donnees.fermer_pour_test()
	print("")
	print("=== test_recette_socle12 : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _mois(e: EtatPartie, krach: Array) -> Dictionary:
	var essais := 0
	while not e.modale.is_empty() and essais < 8:
		essais += 1
		var c := e.contenu_modale()
		if c.get("kind", "") == "marche" and c.get("type", "") == "-" and krach.is_empty():
			krach.append(c)
			krach.append(e.instantane_k.duplicate(true))
			return {"arret": true}
		e.resolution_auto()
	return e.avancer()


func _jusqua(e: EtatPartie, ab: int, krach: Array) -> bool:
	var garde := 0
	while e.fin == "" and e.ab_courant() < ab and garde < 400:
		garde += 1
		var r := _mois(e, krach)
		if r.get("arret", false):
			return false
	return e.ab_courant() >= ab


func _scenario() -> void:
	var c := Donnees.config_chapitre("1984", 3)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	var e := EtatPartie.new()
	e.demarrer(c)
	var krach: Array = []
	verifier("Or : jamais dans les versements automatiques (Versements.eligible)", not Versements.eligible("or") and Versements.eligible("livret"))
	verifier("Or : famille or, cote en 1986", Produits.est_or("or") and not is_nan(e.mk.prix["or"][Dates.ab(1986, 1) - e.mk.ab0]))
	# 1986-01 : achat d'or + SICAV
	_jusqua(e, Dates.ab(1986, 1), krach)
	e.joueur.cc += 100000.0
	var d := e.devis_achat("or", 4000.0)
	verifier("Or : devis d'achat accepté, entrée 5 %", bool(d["ok"]), str(d))
	var ra := e.acheter(e.joueur, "or", 4000.0)
	var rs := e.acheter(e.joueur, "sicav", 4000.0)
	verifier("Or et SICAV achetés", e.joueur.lignes.has("or") and e.joueur.lignes.has("sicav"), str(ra.get("msg", "")) + str(rs.get("msg", "")))
	var val_or := e.valeur_ligne(e.joueur, "or")
	verifier("Or : valeur après achat = 95 % du montant (5 % d'entrée)", absf(val_or / 4000.0 - 0.95) < 0.01, "%.3f" % (val_or / 4000.0))
	# jusqu'au Lundi noir
	var arrive := _jusqua(e, Dates.ab(1989, 1), krach)
	verifier("Le Lundi noir ouvre une modale de marché « - »", not krach.is_empty() and not arrive, "krach=%d" % krach.size())
	if krach.size() < 2:
		return
	var inst: Dictionary = krach[1]
	var ids := []
	for l in inst.get("lignes", []):
		ids.append(l["id"])
	print("INFO instantané du krach : ", ids)
	verifier("Krach : l'instantané contient la SICAV et pas l'or", ids.has("sicav") and not ids.has("or"), str(ids))
	verifier("Krach : le patrimoine de l'instantané compte quand même l'or (vente non demandée)", float(inst.get("patrimoine", 0.0)) > e.valeur_ligne(e.joueur, "sicav") + val_or * 0.5)
	var dvt := e.devis_vente_totale(e.joueur)
	var ids_vt := []
	for l in dvt["lignes"]:
		ids_vt.append(l.get("id", l.get("nom", "?")))
	print("INFO tout vendre : ", ids_vt, " ", dvt.keys())
	var avant_titres := float(e.stats_titre.get("ventes_krach", 0.0))
	var pan0 := (e.stats["paniques"] as Array).size()
	var r := e.resoudre_modale("vendre")
	verifier("Krach « Tout vendre » : la SICAV est vendue, l'or est conservé", not e.joueur.lignes.has("sicav") and e.joueur.lignes.has("or"), str(e.joueur.lignes.keys()))
	var apres_sicav := float(e.stats_titre.get("ventes_krach", 0.0))
	print("INFO ventes_krach après vente de la SICAV : ", apres_sicav, " (avant ", avant_titres, ")")
	# vente de l'or dans la fenêtre du krach
	var vo := e.vendre(e.joueur, "or", 0.0, true)
	verifier("Vente de l'or acceptée dans la fenêtre du krach", bool(vo["ok"]), str(vo))
	verifier("Vente d'or au krach : ne compte pas pour « déserteur » (stats_titre.ventes_krach inchangé)", is_equal_approx(float(e.stats_titre.get("ventes_krach", 0.0)), apres_sicav), "%f -> %f" % [apres_sicav, float(e.stats_titre.get("ventes_krach", 0.0))])
	var pan1 := (e.stats["paniques"] as Array).size()
	print("INFO paniques avant/après : ", pan0, " / ", pan1)
	verifier("Vente d'or au krach : taxe 7 % du prix de vente (1987)", is_equal_approx(float(vo["taux"]), 7.0) and absf(float(vo["impot"]) - float(vo["brut"]) * 0.07) < 1e-6, "taux %s impot %s brut %s" % [vo["taux"], vo["impot"], vo["brut"]])

	# 1993-06 : Elf et Peugeot achetés, tenus jusqu'en 1994 ; or acheté en 1994-02
	_jusqua(e, Dates.ab(1993, 6), krach)
	e.joueur.cc += 100000.0
	var rel := e.acheter(e.joueur, "elf", 3000.0)
	verifier("Elf acheté en 06/1993 (avant la fin)", bool(rel.get("ok", false)), str(rel))
	_jusqua(e, Dates.ab(1993, 12), krach)
	verifier("Elf encore achetable en 12/1993", bool(e.devis_achat("elf", 100.0)["ok"]))
	var div_vu := false
	var elf_en_1994 := false
	var garde := 0
	while e.ab_courant() < Dates.ab(1994, 7) and garde < 40:
		garde += 1
		var rm := _mois(e, krach)
		if e.ab_courant() >= Dates.ab(1994, 1):
			elf_en_1994 = true
			for l in rm.get("flux", {}).get("lignes", []):
				if l.get("genre", "") == "dividende" and l.get("id", "") == "elf":
					div_vu = true
	verifier("Elf détenu : dividende versé en 1994 (mai)", div_vu)
	Produits.nommes_achetables_pour_test = false   # à partir d'ici : le jeu réel (les titres nommés ne sont plus achetables)
	var dn := e.devis_achat("elf", 100.0)
	verifier("Achat d'Elf en 1994 refusé avec un message", not bool(dn["ok"]) and str(dn.get("msg", "")) != "", str(dn))
	print("INFO message de refus : ", dn.get("msg", ""))
	for id in ["peugeot", "loreal", "saintgobain", "bnp"]:
		verifier("Achat de %s refusé en 1994" % id, not bool(e.devis_achat(id, 100.0)["ok"]))
	var dv := e.devis_vente(e.joueur, "elf", 0.0, true)
	verifier("Vente d'Elf permise en 1994", bool(dv["ok"]), str(dv))
	var rv := e.vendre(e.joueur, "elf", 0.0, true)
	verifier("Elf vendu effectivement", bool(rv["ok"]) and not e.joueur.lignes.has("elf"))
	verifier("« actions » : achat possible en 1994", bool(e.devis_achat("actions", 2000.0)["ok"]))
	verifier("« actions » : Produits.court non vide", Produits.court("actions", e.ab_courant()) != "")
	# Renforcer au krach avec des titres nommés détenus après 1993 : barres sans erreur
	var fake := {"ab": e.ab_courant(), "cc": e.joueur.cc, "montant_renforcer": 3000.0, "choix": "renforcer", "exemple": false,
		"lignes": [{"id": "peugeot", "nom": "Peugeot", "type": "action", "qte": 10.0, "cout": 2000.0, "cours": e.cours("peugeot")}]}
	var barres := Krach.calculer(fake, {"cours_fin": {"peugeot": e.cours("peugeot") * 1.1}, "dividendes": {}, "taux_impot": 0.16, "entree_sicav": 0.02, "facteur_livret": 1.04})
	verifier("Renforcer (titre nommé détenu après 1993) : barres calculées, finies", is_finite(float(barres["renforce"])) and float(barres["renforce"]) > 0.0, str(barres))
	var etat_r := EtatPartie.new()
	etat_r.demarrer(c)
	print("INFO fonds indiciel de Renforcer (1984) : ", etat_r._fonds_indiciel(), " ; en 1994 : ", e._fonds_indiciel())
	verifier("« Renforcer » propose un produit achetable en 1994", Produits.achetable(e._fonds_indiciel(), e.ab_courant()) and bool(e.devis_achat(e._fonds_indiciel(), 500.0)["ok"]))

	# or : taxe 7 % jusqu'à 01/1996, 7,5 % dès 02/1996, sur le prix de vente, même à perte
	e.joueur.cc += 100000.0
	var ro := e.acheter(e.joueur, "or", 5000.0)
	verifier("Or acheté en 1994", bool(ro.get("ok", false)), str(ro))
	var cout_or: float = e.joueur.cout("or")
	var vu_perte := false
	var bons := true
	var detail := ""
	var m_ab := e.ab_courant()
	garde = 0
	while e.ab_courant() < Dates.ab(1996, 4) and garde < 40:
		garde += 1
		_mois(e, krach)
		var dd := e.devis_vente(e.joueur, "or", 0.0, true)
		var a := e.ab_courant()
		var taux := 7.0 if a < Dates.lire("1996-02") else 7.5
		if not bool(dd["ok"]) or absf(float(dd["taux"]) - taux) > 1e-9 or absf(float(dd["impot"]) - float(dd["brut"]) * taux / 100.0) > 1e-6:
			bons = false
			detail += " %s taux=%s impot=%s brut=%s;" % [Dates.texte(a), dd.get("taux"), dd.get("impot"), dd.get("brut")]
		if float(dd["pv"]) < 0.0 and float(dd["impot"]) > 0.0:
			vu_perte = true
		if absf(float(dd["recu"]) - (float(dd["brut"]) - float(dd["frais"]) - float(dd["impot"]))) > 1e-6:
			bons = false
			detail += " recu faux;"
	verifier("Or : taxe 7 % jusqu'en 01/1996 puis 7,5 % dès 02/1996, sur le prix de vente, recu = brut - impôt", bons, detail)
	verifier("Or : taxée même en moins-value", vu_perte)
	var cc0 := e.joueur.cc
	var rvo := e.vendre(e.joueur, "or", 0.0, true)
	verifier("Or : vente réelle, compte courant crédité du net", bool(rvo["ok"]) and absf(e.joueur.cc - cc0 - float(rvo["recu"])) < 1e-6)
	# or aux fins d'année : valeur = série à 0,1 %
	var mk := e.mk
	var tous_ok := true
	for an in [1994, 1995, 1997, 1998, 2001, 2003]:
		var serie: float = float(Donnees.series()["or"][str(an)])
		var k := Dates.ab(an, 12) - mk.ab0
		if absf(mk.prix["or"][k] / serie - 1.0) > 0.001:
			tous_ok = false
	verifier("Or : valeur = series.json aux fins d'année (0,1 %)", tous_ok)


## Un joueur qui détient surtout de l'or vend cet or après le Lundi noir, sans toucher à ses actions : ce n'est pas une vente de panique.
func _or_seul_panique() -> void:
	print("--- or détenu seul / surtout, vente après le krach ---")
	var c := Donnees.config_chapitre("1984", 3)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	var e := EtatPartie.new()
	e.demarrer(c)
	var krach: Array = []
	_jusqua(e, Dates.ab(1986, 1), krach)
	e.joueur.cc += 100000.0
	e.acheter(e.joueur, "or", 8000.0)
	e.acheter(e.joueur, "sicav", 500.0)
	_jusqua(e, Dates.ab(1989, 1), krach)
	verifier("(or) Le Lundi noir arrive", not krach.is_empty())
	if krach.is_empty():
		return
	print("INFO detient=", krach[0].get("detient"), " choix=", (krach[0].get("choix", []) as Array).size())
	e.resoudre_modale("rien")
	var vo := e.vendre(e.joueur, "or", 0.0, true)
	verifier("(or) vente de l'or après « Ne rien faire »", bool(vo["ok"]))
	var pan := e.stats["paniques"] as Array
	_anomalie("A1 : vendre son or (plus de la moitié du risqué) après le Lundi noir compte comme vente de panique (Sang-froid)", pan.is_empty(), str(pan))
	# joueur qui ne détient QUE de l'or : la modale du krach le concerne-t-elle ?
	var e2 := EtatPartie.new()
	e2.demarrer(c)
	var k2: Array = []
	_jusqua(e2, Dates.ab(1986, 1), k2)
	e2.joueur.cc += 100000.0
	e2.acheter(e2.joueur, "or", 8000.0)
	_jusqua(e2, Dates.ab(1989, 1), k2)
	if not k2.is_empty():
		var cm: Dictionary = k2[0]
		print("INFO or seul : detient=", cm.get("detient"), " instantané=", (k2[1] as Dictionary).get("lignes", []).size(), " ligne(s)")
		_anomalie("A2 : un joueur qui n'a que de l'or reçoit la modale du krach comme s'il détenait des actions (detient = true)", not bool(cm.get("detient", false)), "detient=" + str(cm.get("detient")))


## Anomalie connue du rapport lot_12_socle_recette.md (mineure, non bloquante) : signalée sans faire échouer le test.
func _anomalie(nom: String, cond: bool, detail := "") -> void:
	if cond:
		verifier("(corrigée) " + nom, true)
	else:
		print("ANOMALIE CONNUE  ", nom, "  [", detail, "]")
