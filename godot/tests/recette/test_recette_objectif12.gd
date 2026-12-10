extends SceneTree
## Recette lot 12 objectif (testeur) : neutralite de l'objectif sur des parties COMPLETES, correction du marche 1990-1993, taux attendus.
## Lancer : Godot_console --headless --path <copie>\godot --script res://tests/recette/test_recette_objectif12.gd

var ok := 0
var ko := 0


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		ok += 1
		print("OK  ", nom, ("  [" + detail + "]") if detail != "" else "")
	else:
		ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _initialize() -> void:
	_marche()
	_taux()
	for cas in [["1984", 7, true], ["1984", 31, false], ["1989", 11, true]]:
		_neutralite(str(cas[0]), int(cas[1]), bool(cas[2]))
	print("=== recette objectif12 : %d OK, %d KO ===" % [ok, ko])
	quit(1 if ko > 0 else 0)


func _marche() -> void:
	var c := Donnees.config_chapitre("1989", 1)
	var e := EtatPartie.new()
	e.demarrer(c)
	var ancr: Array = []
	var f := FileAccess.open("res://data/periode_p1.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	for k in d:
		if str(k).to_lower().contains("ancragesindice") and d[k] is Array:
			ancr = d[k]
	var n := 0
	var mauvais := 0
	var det := ""
	for a: Array in ancr:
		var m := str(a[0])
		if m < "1990-01" or m > "1993-11":
			continue
		var v := e.mk.valeur_indice(Dates.lire(m) - e.mk.ab_debut)
		n += 1
		if absf(v - float(a[1])) > 0.6:
			mauvais += 1
			det += " %s %.1f/%.1f" % [m, v, float(a[1])]
	verifier("marche : %d ancrages 1990-01..1993-11 restitues par la serie du jeu (ecart <= 0,6)" % n, n > 40 and mauvais == 0, det)
	var i7 := e.mk.valeur_indice(Dates.lire("1990-07") - e.mk.ab_debut)
	var i8 := e.mk.valeur_indice(Dates.lire("1990-08") - e.mk.ab_debut)
	var i9 := e.mk.valeur_indice(Dates.lire("1990-09") - e.mk.ab_debut)
	var s7 := e.mk.valeur_indice(Dates.lire("1991-09") - e.mk.ab_debut)
	print("    Golfe : 08/1990 %+.1f %%, 09/1990 %+.1f %%, 09/1991 vs 07/1990 %+.1f %%" % [(i8 / i7 - 1) * 100, (i9 / i8 - 1) * 100, (s7 / i7 - 1) * 100])
	verifier("Golfe : -14,0 % puis -12,9 %", absf((i8 / i7 - 1) * 100 + 14.0) < 0.1 and absf((i9 / i8 - 1) * 100 + 12.9) < 0.1)


func _taux() -> void:
	var e := EtatPartie.new()
	e.demarrer(Donnees.config_chapitre("1989", 1))
	var a := e.ab_courant()
	var inf := Marche.inflation(Dates.annee(a) - 1)
	var cour := Objectifs.taux_courtage(e)
	var t_or := Objectifs.taux_ligne(e, "or", 0.3)
	var t_or2 := Objectifs.taux_ligne(e, "or", 0.9)
	var t_act1 := Objectifs.taux_ligne(e, "actions", 1.0)
	var t_act2 := Objectifs.taux_ligne(e, "actions", 0.4)
	print("    1989-01 : inf=%.2f courtage=%.2f or=%.3f / %.3f actions(1 ligne)=%.3f actions(40 %%)=%.3f" % [inf, cour, t_or, t_or2, t_act1, t_act2])
	verifier("taux : or = inflation - 1 point, sans pente selon la part (pas de seuil de concentration)", absf(t_or - (inf - 1.0)) < 1e-6 and absf(t_or2 - t_or) < 1e-9)
	verifier("taux : actions une ligne seule = inf + 3,5 - courtage/5 ; moins de 50 % du risque = inf + 5 - courtage/5", absf(t_act1 - (inf + 3.5 - cour / 5.0)) < 1e-6 and absf(t_act2 - (inf + 5.0 - cour / 5.0)) < 1e-6)


## Partie complete ; retourne {sig, ...}
func _jouer(ch: String, graine: int, actif: bool, objectif: String, via_choisir: bool) -> Dictionary:
	StrategieTest.politique_projets = "plus_cher"
	StrategieTest.politique_echeance = "vendre"
	StrategieTest.politique_cartes = "epargner" if graine == 7 else "alterner"
	var c := Donnees.config_chapitre(ch, graine)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	if objectif != "" and not via_choisir:
		c["objectif"] = objectif
	var e := EtatPartie.new()
	e.demarrer(c)
	if objectif != "" and via_choisir:
		Objectifs.choisir(e, objectif)
	var sig: Array = []
	var notifs_obj := 0
	var pos_ok := true
	var zones := {}
	var passages: Array = []
	var sme := ""
	var oui := ""
	var garde := 0
	while e.fin == "" and garde < 400:
		garde += 1
		var essais := 0
		while not e.modale.is_empty() and essais < 8:
			essais += 1
			var k := str(e.modale.get("kind", ""))
			var cm: Dictionary = e.contenu_modale()
			sig.append("%d:%s:%s" % [e.m, k, str(e.modale.get("id", ""))])
			if k == "passage":
				passages.append(str(cm.get("objectif_ligne", "")))
			if k == "marche" and Dates.texte(e.ab_courant()).contains("1992") and str(cm.get("titre", "")).contains("Maastricht"):
				sme = "%s | %s | %s" % [Dates.texte(e.ab_courant()), str(cm.get("titre", "")), str(cm.get("texte", ""))]
			e.resolution_auto()
		StrategieTest.jouer_mois(e, actif)
		essais = 0
		while not e.modale.is_empty() and essais < 8:
			essais += 1
			sig.append("%d:%s:%s" % [e.m, str(e.modale.get("kind", "")), str(e.modale.get("id", ""))])
			e.resolution_auto()
		var r := e.avancer()
		var ns: Array = []
		for x: Dictionary in r.get("notifs", []):
			if str(x.get("type", "")) == "objectif":
				notifs_obj += 1
				if bool(x.get("pause", false)):
					pos_ok = false
			else:
				ns.append("%s/%s" % [str(x.get("type", "")), str(x.get("titre", ""))])
				if str(x.get("titre", "")).begins_with("Le oui l'emporte"):
					oui = "%s | pause=%s | cls=%s | %s" % [Dates.texte(e.ab_courant()), str(x.get("pause", "")), str(x.get("cls", "")), str(x.get("texte", ""))]
		sig.append("%d:n:%s" % [e.m, "|".join(PackedStringArray(ns))])
		var s := Objectifs.etat(e)
		if not s.is_empty():
			var p := float(s["position"])
			pos_ok = pos_ok and p >= 0.0 and p <= 100.0
			zones[str(s["zone"])] = int(zones.get(str(s["zone"]), 0)) + 1
	var b := Bilan.calculer(e)
	return {"e": e, "sig": sig, "pat": e.patrimoine(e.joueur), "ecart": Titres.ecart_tata(e), "titre": str(Titres.calculer(e).get("id", "")),
		"record": [b.get("record_possible", null), b.get("hors_record", null), b.get("ecart_tata_pct", null)], "humeur": str(e.humeur_visible()),
		"notifs_obj": notifs_obj, "pos_ok": pos_ok, "zones": zones, "passages": passages, "sme": sme, "oui": oui, "bilan_obj": b.get("objectif", {}),
		"fin": e.fin, "ordres": e.stats.get("ordres", -1), "frais": e.stats.get("frais", -1)}


func _neutralite(ch: String, graine: int, actif: bool) -> void:
	var t0 := Time.get_ticks_msec()
	var ref := _jouer(ch, graine, actif, "", false)
	print("--- %s g%d actif=%s : ref patrimoine %.4f EUR, ecart %.5f, titre %s, %d signatures, fin=%s (%d ms)" % [ch, graine, str(actif), ref["pat"], ref["ecart"], ref["titre"], (ref["sig"] as Array).size(), ref["fin"], Time.get_ticks_msec() - t0])
	if str(ref["sme"]) != "":
		print("    SME : ", ref["sme"])
	if str(ref["oui"]) != "":
		print("    OUI : ", ref["oui"])
	for obj in ["dormir", "toit", "fructifier"]:
		for via in [false, true]:
			var r := _jouer(ch, graine, actif, obj, via)
			var pareil: bool = is_equal_approx(r["pat"], ref["pat"]) and is_equal_approx(r["ecart"], ref["ecart"]) and r["titre"] == ref["titre"] and r["record"] == ref["record"] \
				and r["humeur"] == ref["humeur"] and r["sig"] == ref["sig"] and r["ordres"] == ref["ordres"] and is_equal_approx(float(r["frais"]), float(ref["frais"])) and r["fin"] == ref["fin"]
			verifier("neutralite %s g%d : objectif %s (%s) : patrimoine, ecart, titre, record, humeur, pauses, notifications hors objectif identiques a la partie sans objectif" % [ch, graine, obj, "choisir()" if via else "config"], pareil,
				"pat %.4f/%.4f sig %d/%d" % [r["pat"], ref["pat"], (r["sig"] as Array).size(), (ref["sig"] as Array).size()])
			if not via:
				var bo: Dictionary = r["bilan_obj"]
				print("    %s : %d notif(s) objectif, position ok=%s, zones=%s, verdict=%s (%s/%s mois) | passage: %s" % [obj, r["notifs_obj"], str(r["pos_ok"]), str(r["zones"]), str(bo.get("verdict", "?")), str(bo.get("mois_vert", "?")), str(bo.get("mois_comptes", "?")), str(r["passages"])])
				print("      phrase : ", str(bo.get("phrase", "")), " | etapes ", str(bo.get("etapes", [])))
				verifier("%s %s g%d : bilan[objectif] present, position dans [0,100], 0 pause d'objectif" % [ch, obj, graine], not bo.is_empty() and r["pos_ok"] and str(bo.get("id", "")) == obj)
