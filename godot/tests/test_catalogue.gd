extends SceneTree
## Lot 10a-moteur, CA-M3 / C8 : catalogue des produits du monde (data/produits.json).
## - le catalogue reproduit champ pour champ les fiches et paramètres de l'ancien banque.json de 1984 (copie de main :
##   tests/donnees/banque_1984_avant_catalogue.json) ;
## - ids uniques, type connu, naissance valide, produits des présentations et du carnet présents au catalogue,
##   présentation datée jamais avant la naissance du produit, un produit au plus une fois par présentation.

const TYPES := ["cc", "livret", "pel", "emprunt", "av", "sicav", "action", "pea", "scpi", "message", "canal"]
const MODES := ["jouable", "message", "silhouette"]

var _ok := 0
var _ko := 0


func _initialize() -> void:
	var cat := Donnees.charger("produits")
	var ids := []
	for id in cat:
		if not str(id).begins_with("_"):
			ids.append(id)
	# Lot 12-F : 19 produits = 18 du monde (cc, livret, pel, emprunt, av, sicav, elf, loreal, peugeot, saintgobain, bnp, sicav_monetaire, pea, scpi, pep, courtage_en_ligne, actions, or) + etf_cac40 (né en 2001, catalogue.json de 1999).
	var attendus := ["cc", "livret", "pel", "emprunt", "av", "sicav", "elf", "loreal", "peugeot", "saintgobain", "bnp", "sicav_monetaire", "pea", "scpi", "pep", "courtage_en_ligne", "actions", "or", "etf_cac40"]
	var manquants := attendus.filter(func(x: Variant) -> bool: return not ids.has(x))
	var en_trop := ids.filter(func(x: Variant) -> bool: return not attendus.has(x))
	verifier("Catalogue : %d produits (cc, livret, pel, emprunt, av, sicav, 4 actions, BNP, SICAV monétaire, PEA, SCPI, PEP, courtage en ligne, actions génériques, or, ETF CAC 40 ; lot 12)" % ids.size(), ids.size() == 19 and manquants.is_empty() and en_trop.is_empty(), "manquants %s, en trop %s" % [str(manquants), str(en_trop)])
	var champs_ok := true
	var detail := ""
	for id: String in ids:
		var p: Dictionary = cat[id]
		var ok_p := TYPES.has(str(p.get("type", ""))) and MODES.has(str(p.get("mode_defaut", ""))) and p.has("nom") and p.has("court") and p.has("famille") \
			and p.has("notes") and p.has("mots") and Dates.lire(str(p.get("naissance", "0000-00"))) > 0 and ["A", "B", "C"].has(str(p.get("certitude", "")))
		if p.has("fin"):
			ok_p = ok_p and (Dates.lire(str(p["fin"])) >= Dates.lire(str(p["naissance"])) or Produits.TITRES_NOMMES.has(id))   # lot 13 : « fin » 1976-12 = jamais achetable
		if not ok_p:
			champs_ok = false
			detail += id + " "
	verifier("C8 : chaque produit a un type connu, un mode, des notes, des mots, une naissance valide et une certitude", champs_ok, detail)

	# Comparaison champ à champ avec l'ancien banque.json
	var f := FileAccess.open("res://tests/donnees/banque_1984_avant_catalogue.json", FileAccess.READ)
	var ancien: Dictionary = JSON.parse_string(f.get_as_text())
	var egal := true
	var diff := ""
	for id: String in ancien["produits"]:
		var a: Dictionary = ancien["produits"][id]
		var n: Dictionary = cat.get(id, {})
		for k in a:
			if id == "sicav" and k == "presentation":   # lot 14 : la SICAV a sa propre présentation du monde (elle suit désormais les actions), plus le renvoi "D05"
				continue
			if not n.has(k) or JSON.stringify(n[k]) != JSON.stringify(a[k]):
				egal = false
				diff += "%s.%s " % [id, k]
	verifier("CA-M3 : le catalogue reproduit champ pour champ les 10 fiches de 1984 (texte, notes, mots, frais)", egal, diff)
	var par_ok := true
	for k in ancien["parametres"]:
		var actuel: Variant = Produits.params().get(k, null)
		if k == "av" and actuel is Dictionary:   # lot 12-F : la table de rachat des contrats de 1990 s'AJOUTE aux paramètres de 1983-1989, qui restent identiques
			actuel = (actuel as Dictionary).duplicate()
			for extra in ["_rachat_1990", "rachat_1990", "rachat_1990_depuis"]:
				(actuel as Dictionary).erase(extra)
		if k == "av" and actuel is Dictionary:   # lot 13 : les lignes 1977-1982 et la règle de rachat d'avant 1983 s'AJOUTENT, 1983 et après restent identiques
			actuel = (actuel as Dictionary).duplicate(true)
			for extra in ["_taux_avant_1983", "_rachat_avant_1983", "rachat_avant_1983", "rachat_avant_1983_depuis"]:
				(actuel as Dictionary).erase(extra)
			for an in ["1977", "1978", "1979", "1980", "1981", "1982"]:
				((actuel as Dictionary)["taux"] as Dictionary).erase(an)
		if k == "pel" and actuel is Dictionary:   # lot 13 : les 4 lignes de taux antérieures à 1984 s'AJOUTENT
			actuel = (actuel as Dictionary).duplicate(true)
			actuel["taux"] = ((actuel["taux"] as Array).filter(func(r: Array) -> bool: return str(r[0]) >= "1984-01"))
		if JSON.stringify(actuel) != JSON.stringify(ancien["parametres"][k]):
			par_ok = false
			diff += "param " + k
	verifier("CA-M3 : Produits.params() = anciens parametres (pel, av, emprunt, succession)", par_ok, diff)
	verifier("Produits.params() renvoie le même dictionnaire à chaque appel", Produits.params() == Produits.params() and is_same(Produits.params(), Produits.params()))
	verifier("Banquier.info_produit lit le catalogue", Banquier.info_produit("pel")["court"] == "PEL" and Banquier.info_produit("n_importe_quoi").is_empty())

	# Présentations et carnet du chapitre 1984
	var b := Banquier.donnees()
	var pres_ok := true
	var detail_p := ""
	for pid: String in b["presentations"]:
		var pr: Dictionary = b["presentations"][pid]
		var vus := {}
		for prod: String in pr["produits"]:
			if not cat.has(prod) or vus.has(prod):
				pres_ok = false
				detail_p += "%s/%s " % [pid, prod]
			vus[prod] = true
			var h := str(pr.get("historique", ""))
			if h != "" and cat.has(prod) and Dates.lire(h) < Dates.lire(str(cat[prod]["naissance"])):
				pres_ok = false
				detail_p += "date %s/%s " % [pid, prod]
	verifier("C8 : chaque présentation de 1984 cite des produits du catalogue, une seule fois, jamais avant leur naissance", pres_ok, detail_p)
	var carnet_ok := true
	for prod in b["ordre_carnet"]:
		if not cat.has(prod):
			carnet_ok = false
	verifier("C8 : tout produit de l'ordre_carnet existe au catalogue", carnet_ok)
	var tout_present := true
	var vus_globaux := {}
	for pid: String in b["presentations"]:
		for prod: String in b["presentations"][pid]["produits"]:
			if vus_globaux.has(prod):
				tout_present = false
			vus_globaux[prod] = true
	verifier("C8 : un produit est présenté au plus une fois par chapitre", tout_present)
	# Types connus du moteur pour les nouveaux produits
	verifier("PEA, SCPI et PEP : types « pea », « scpi », « message » ; PEA né le 1992-07, PEP le 1990-01 (docs/46)",
		cat["pea"]["type"] == "pea" and cat["pea"]["naissance"] == "1992-07" and cat["scpi"]["type"] == "scpi" and cat["pep"]["type"] == "message" and cat["pep"]["naissance"] == "1990-01")
	verifier("BNP : action née en 10/1993 ; SCPI : paramètres de docs/47 §3.1 en données (part 1 000 F, frais 10 %, délai 3 mois)",
		cat["bnp"]["type"] == "action" and cat["bnp"]["naissance"] == "1993-10" and float(Produits.params()["scpi"]["part_F"]) == 1000.0
		and float(Produits.params()["scpi"]["frais_entree_pct"]) == 10.0 and int(Produits.params()["scpi"]["delai_vente_mois"]) == 3)
	# Lot 12-F (recette A3) : aucun identifiant technique « (xxx_yyy) » dans un texte de produit (les clés commençant par « _ » sont des notes de développeur)
	var regex := RegEx.new()
	regex.compile("\\([a-z0-9]+(_[a-z0-9]+)+\\)")
	var fautes: Array = []
	_balayer("produits", Donnees.charger("produits"), regex, fautes)
	verifier("A3 : aucun texte de produit ne contient un identifiant entre parenthèses de la forme (frais_en_ligne)", fautes.is_empty(), str(fautes))
	print("")
	print("=== test_catalogue : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _balayer(chemin: String, v: Variant, regex: RegEx, fautes: Array) -> void:
	if v is Dictionary:
		for k in v:
			if not str(k).begins_with("_"):
				_balayer(chemin + "." + str(k), v[k], regex, fautes)
	elif v is Array:
		for i in range((v as Array).size()):
			_balayer("%s[%d]" % [chemin, i], v[i], regex, fautes)
	elif v is String and regex.search(v) != null:
		fautes.append("%s = %s" % [chemin, v])


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
