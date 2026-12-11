class_name Donnees
extends RefCounted
## Chargement (avec cache) des fichiers de données éditables de res://data/*.json.
## Attention : JSON lit tous les nombres en float ; convertir avec int() quand il faut un entier.

## Chapitres (lot 09) : une tranche de 5 ans de contenu = un dossier <racine_chapitres>/<id>/. Un fichier de chapitre
## REMPLACE le fichier de res://data/ du même nom (jamais de fusion). Le « monde » (series, regles, salaires, rythme,
## periode_*) reste dans res://data/. Les tests déplacent racine_chapitres vers un jeu d'essai.
static var racine_chapitres := "res://data/chapitres"
## Chapitre actif ; "" = index.chapitre_defaut (les tests qui lisent titres, foyer… sans partie lancée continuent de marcher).
static var chapitre := ""
static var _cache: Dictionary = {}


## Change le chapitre actif (le cache est indexé par chapitre : rien à vider).
static func regler_chapitre(id: String) -> void:
	chapitre = id


## Chapitre réellement lu : l'actif, sinon celui par défaut de l'index.
static func chapitre_actif() -> String:
	if chapitre != "":
		return chapitre
	return str(index().get("chapitre_defaut", ""))


## data/<nom>.json du chapitre actif, sinon du monde. « demo » = « chapitre » (alias permanent).
static func charger(nom: String) -> Dictionary:
	return _charger_dans(chapitre_actif(), nom)


static func _charger_dans(id: String, nom: String) -> Dictionary:
	if nom == "demo":
		nom = "chapitre"
	var cle := "%s|%s|%s" % [racine_chapitres, id, nom]
	if _cache.has(cle):
		return _cache[cle]
	var chemin := "%s/%s/%s.json" % [racine_chapitres, id, nom]
	if id == "" or not FileAccess.file_exists(chemin):
		chemin = "res://data/%s.json" % nom
	var d := _lire(chemin)
	if not d.is_empty():
		d = _avec_fragments(nom, d)
		_cache[cle] = d
	return d


# ---------- Fragments de chapitre (lot 11, S4) ----------
# catalogue.json (produits nés dans le chapitre) -> « produits » ; profils.json -> « salaires > profils » ;
# marche.json (segment de marché) -> « periode_<marche> ». Transparent pour les appelants de charger().

## Chapitres dont l'ouverture est forcée par les tests (ouvrir_pour_test) ; vide dans le jeu.
static var _ouverts_test: Array = []
## Chapitres ouverts EXCLUSIVEMENT (restreindre_pour_test) ; vide dans le jeu.
static var _seuls_test: Array = []


## Lit un fragment facultatif d'un chapitre (data/chapitres/<id>/<nom>.json) ; {} s'il n'existe pas.
static func _fragment(id: String, nom: String) -> Dictionary:
	var chemin := "%s/%s/%s.json" % [racine_chapitres, id, nom]
	if not FileAccess.file_exists(chemin):
		return {}
	var cle := "%s|%s|fragment|%s" % [racine_chapitres, id, nom]
	if _cache.has(cle):
		return _cache[cle]
	var d := _lire(chemin)
	if not d.is_empty():
		_cache[cle] = d
	return d


## Fusionne des fragments d'objets « clé -> entrée » dans base (les clés commençant par « _ » sont des notes).
## fragments : [{ source, donnees }]. Renvoie { dict, doublons : [« clé (source) »] } ; un doublon n'est jamais écrasé.
static func fusionner_ajouts(base: Dictionary, fragments: Array) -> Dictionary:
	var out := base.duplicate(true)
	var doublons: Array = []
	for f: Dictionary in fragments:
		for k: String in (f["donnees"] as Dictionary):
			if k.begins_with("_"):
				continue
			if out.has(k):
				doublons.append("%s (%s)" % [k, str(f.get("source", "?"))])
			else:
				out[k] = (f["donnees"] as Dictionary)[k]
	return {"dict": out, "doublons": doublons}


## Fusionne les segments de marché (marche.json des chapitres) dans la période p : voir marche.gd (« segments »).
## Sans fragment, renvoie p tel quel.
static func fusionner_periode(p: Dictionary, fragments: Array) -> Dictionary:
	if fragments.is_empty():
		return p
	var out := p.duplicate(true)
	var segments: Array = out.get("segments", [])   # lot 13 : une période dérivée (P0) garde les segments de sa base
	var produits: Array = out.get("produits", [])
	for f: Dictionary in fragments:
		var m: Dictionary = f["donnees"]
		var seg: Dictionary = (m.get("segment", {}) as Dictionary).duplicate(true)
		seg["source"] = str(f.get("source", ""))
		segments.append(seg)
		if bool(seg.get("avant", false)):   # lot 13 (S2) : segment placé avant la période de base (période P0) : la fenêtre recule, la base reste identique
			out["debut_base"] = int(out.get("debut_base", out["debut"]))
			out["debut"] = mini(int(out["debut"]), Dates.annee(Dates.lire(str(seg.get("depuis", "1900-01")))))
		out["fin"] = maxi(int(out.get("fin", 0)), Dates.annee(Dates.lire(str(seg.get("jusqua", "1900-01")))))
		for cle in ["ancragesIndice", "moisCrise", "nomsIndice", "evenements", "contexte"]:
			if m.has(cle):
				var liste: Array = out.get(cle, [])
				liste.append_array((m[cle] as Array).duplicate(true))
				out[cle] = liste
		for pid: String in (m.get("produits", {}) as Dictionary):
			if pid.begins_with("_"):
				continue
			var entree: Dictionary = (m["produits"] as Dictionary)[pid]
			var present := -1
			for i in produits.size():
				if str((produits[i] as Dictionary)["id"]) == pid:
					present = i
			if present >= 0:
				var anc: Array = (produits[present] as Dictionary).get("ancrages", [])
				anc.append_array((entree.get("ancrages", []) as Array).duplicate(true))
				(produits[present] as Dictionary)["ancrages"] = anc
			else:
				var neuf := entree.duplicate(true)
				neuf["id"] = pid
				produits.append(neuf)
	out["produits"] = produits
	out["segments"] = segments
	return out


## Applique les fragments des chapitres à un fichier du monde.
static func _avec_fragments(nom: String, d: Dictionary) -> Dictionary:
	if nom.begins_with("periode_") and d.has("base"):   # lot 13 : période dérivée (P0 = P1 + segment « avant » du chapitre 1977)
		var base_p: Dictionary = charger("periode_" + str(d["base"]).to_lower()).duplicate(true)
		base_p["id"] = str(d.get("id", base_p.get("id", "")))
		d = base_p
	if nom == "produits" or nom == "salaires" or nom.begins_with("periode_"):
		var chapitres_index: Array = index().get("chapitres", [])
		if nom == "produits" or nom == "salaires":
			var frs: Array = []
			var fichier := "catalogue" if nom == "produits" else "profils"
			for c: Dictionary in chapitres_index:
				var fr := _fragment(str(c["id"]), fichier)
				if not fr.is_empty():
					frs.append({"source": "%s/%s.json" % [str(c["id"]), fichier], "donnees": fr})
			if frs.is_empty():
				return d
			if nom == "produits":
				var r := fusionner_ajouts(d, frs)
				for dbl: String in r["doublons"]:
					push_error("Catalogue : id de produit en double : %s" % dbl)
				return r["dict"]
			var r2 := fusionner_ajouts(d.get("profils", {}), frs)
			for dbl: String in r2["doublons"]:
				push_error("Profils : id de profil en double : %s" % dbl)
			var out := d.duplicate(true)
			out["profils"] = r2["dict"]
			return out
		var frs_m: Array = []
		for c: Dictionary in chapitres(true):
			if not bool(c.get("ouvert", false)) or "periode_" + str(c.get("marche", "")).to_lower() != nom:
				continue
			var fr := _fragment(str(c["id"]), "marche")
			if not fr.is_empty():
				frs_m.append({"source": "%s/marche.json" % str(c["id"]), "donnees": fr})
		return fusionner_periode(d, frs_m)
	return d


## Un chapitre est ouvert si chapitre.json le dit (sinon l'ancienne ligne « ouvert » de l'index) ; les tests peuvent
## en ouvrir d'autres (ouvrir_pour_test).
static func _est_ouvert(c: Dictionary) -> bool:
	var id := str(c["id"])
	if not _seuls_test.is_empty():
		return _seuls_test.has(id)
	if _ouverts_test.has(id):
		return true
	if FileAccess.file_exists("%s/%s/chapitre.json" % [racine_chapitres, id]):
		var ch := _charger_dans(id, "chapitre")
		if ch.has("ouvert"):
			return bool(ch["ouvert"])
	return bool(c.get("ouvert", false))


## Ouvre des chapitres fermés POUR LES TESTS seulement (refusé si Reglages.raccourcis_test() est faux ; jamais appelé
## par le jeu). Vide les caches des données et du marché.
static func ouvrir_pour_test(ids: Array) -> void:
	if not Reglages.raccourcis_test():
		push_error("Donnees.ouvrir_pour_test refusé : version du joueur")
		return
	_ouverts_test = ids.duplicate()
	vider_cache()
	Marche.vider_cache()


## Lot 12-F (1994 et 1999 ouverts) : un test qui mesure un chemin « 1984 -> 1993 » fixe EXACTEMENT les chapitres ouverts
## (ex. ["1984", "1989"]) pour que la partie s'arrête fin 1993 ; même garde que ouvrir_pour_test.
static func restreindre_pour_test(ids: Array) -> void:
	if not Reglages.raccourcis_test():
		push_error("Donnees.restreindre_pour_test refusé : version du joueur")
		return
	_seuls_test = ids.duplicate()
	vider_cache()
	Marche.vider_cache()


static func fermer_pour_test() -> void:
	_ouverts_test = []
	_seuls_test = []
	vider_cache()
	Marche.vider_cache()


## Chapitres à parcourir par un test lourd : « --chapitre=<id>[,<id>] » (tests.ps1 -Chapitre) ou tous les chapitres ouverts.
## Niveau branche (« tests.ps1 -Niveau branche » passe « --niveau=branche ») : les tests lourds réduisent leurs échantillons
## (graines, parties) et gardent la mesure complète au niveau complet.
static func niveau_branche() -> bool:
	return "--niveau=branche" in OS.get_cmdline_user_args()


## Taille d'échantillon d'un test lourd : `complet` au niveau complet, `branche` au niveau branche.
static func echelle(complet: int, branche: int) -> int:
	return branche if niveau_branche() else complet


static func echelle_reelle(complet: float, branche: float) -> float:
	return branche if niveau_branche() else complet


static func chapitres_de_test() -> Array:
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("--chapitre="):
			var ids: Array = []
			for s in str(a).substr(11).split(",", false):
				ids.append(s.strip_edges())
			return ids
	var out: Array = []
	for c: Dictionary in chapitres():
		out.append(str(c["id"]))
	return out


## Le fichier data/<nom>.json existe-t-il pour le chapitre actif (sinon pour le monde) ? Sans message d'erreur.
static var _existe: Dictionary = {}


static func existe(nom: String) -> bool:
	var cle := "%s|%s|%s" % [racine_chapitres, chapitre_actif(), nom]
	if not _existe.has(cle):
		_existe[cle] = FileAccess.file_exists("%s/%s/%s.json" % [racine_chapitres, chapitre_actif(), nom]) or FileAccess.file_exists("res://data/%s.json" % nom)
	return _existe[cle]


## Fichier de données d'un chapitre précis (sans changer le chapitre actif) : un projet commencé dans un chapitre se termine avec ses données.
static func charger_dans(id: String, nom: String) -> Dictionary:
	return _charger_dans(id, nom)


## Lit et analyse un fichier JSON ; erreur seulement si le fichier manque ou est invalide.
static func _lire(chemin: String) -> Dictionary:
	var f := FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		push_error("Données introuvables : %s" % chemin)
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		push_error("JSON invalide dans %s, ligne %d : %s" % [chemin, json.get_error_line(), json.get_error_message()])
		return {}
	var d: Dictionary = json.data
	return d


static func vider_cache() -> void:
	_cache.clear()


## Index des chapitres (<racine_chapitres>/index.json).
static func index() -> Dictionary:
	var cle := "%s|index" % racine_chapitres
	if _cache.has(cle):
		return _cache[cle]
	var d := _lire("%s/index.json" % racine_chapitres)
	if not d.is_empty():
		_cache[cle] = d
	return d


## Chapitres déclarés [{id, nom, debut, fin, marche, ouvert}] ; seuls les ouverts par défaut.
## « ouvert » est lu dans chapitre.json de chaque chapitre (lot 11) ; la liste rendue porte la valeur lue.
static func chapitres(tous := false) -> Array:
	var out := []
	for c: Dictionary in index().get("chapitres", []):
		var ouvert := _est_ouvert(c)
		if tous or ouvert:
			var x: Dictionary = c.duplicate()
			x["ouvert"] = ouvert
			out.append(x)
	return out


## Chapitre ouvert qui contient le mois absolu ab ("" si aucun).
static func chapitre_de(ab: int) -> String:
	for c: Dictionary in chapitres():
		if Dates.lire(str(c["debut"])) <= ab and ab <= Dates.lire(str(c["fin"])):
			return str(c["id"])
	return ""


static func premiere_annee() -> int:
	return int(index().get("premiere_annee", 0))


## Fin du dernier chapitre ouvert (1988 aujourd'hui) ; calculée, jamais écrite.
static func derniere_annee() -> int:
	var a := 0
	for c: Dictionary in chapitres():
		a = maxi(a, Dates.annee(Dates.lire(str(c["fin"]))))
	return a


## Décor de la rue à la date ab : dernière ligne de index.themes dont « de » est atteint (la première avant).
static func theme_a(ab: int) -> String:
	var themes: Array = index().get("themes", [])
	if themes.is_empty():
		return ""
	var t := str(themes[0]["theme"])
	for x: Dictionary in themes:
		if Dates.lire(str(x["de"])) <= ab:
			t = str(x["theme"])
	return t


static func series() -> Dictionary:
	return charger("series")


static func regles() -> Dictionary:
	return charger("regles")


static func salaires() -> Dictionary:
	return charger("salaires")


## Événements de vie : fichier du monde (data/evenements_vie.json, facultatif) fusionné avec celui du chapitre (lot 13, M10) : les « types »
## du chapitre remplacent ceux du monde du même id et s'y ajoutent ; toute autre clé du chapitre l'emporte. Sans fichier du monde : le
## fichier du chapitre tel quel (comportement d'avant le lot 13).
static func vie() -> Dictionary:
	var ch := charger("evenements_vie")
	if not FileAccess.file_exists("res://data/evenements_vie.json"):
		return ch
	var cle := "vie|fusion|%s|%s" % [racine_chapitres, chapitre_actif()]
	if _cache.has(cle):
		return _cache[cle]
	var out := fusionner_vie(_lire("res://data/evenements_vie.json"), ch)
	_cache[cle] = out
	return out


static func fusionner_vie(monde: Dictionary, ch: Dictionary) -> Dictionary:
	var out := monde.duplicate(true)
	for k: String in ch:
		if k == "types":
			var types: Dictionary = out.get("types", {})
			for id: String in (ch["types"] as Dictionary):
				types[id] = (ch["types"] as Dictionary)[id]
			out["types"] = types
		else:
			out[k] = ch[k]
	return out


static func temoins() -> Dictionary:
	return charger("temoins")


static func periode(id: String) -> Dictionary:
	return charger("periode_" + id.to_lower())


## chapitre.json du chapitre id (défaut : l'actif) : banquier, journal, titre, moments, vitesse_depart…
static func infos_chapitre(id := "") -> Dictionary:
	return _charger_dans(id if id != "" else chapitre_actif(), "chapitre")


## Chapitre dont lire les réglages à la date a : le chapitre ouvert qui la contient, sinon l'actif (partie qui n'y est pas encore, tests).
static func chapitre_a(a: int) -> String:
	var id := chapitre_de(a)
	return id if id != "" else chapitre_actif()


## Prix affiché du journal à la date a (lot 12 D10) : chapitre.json > journal.prix, ou la dernière ligne de journal.prix_dates
## [[AAAA-MM, texte]] dont la date est passée (« 7 F » puis « 1,10 € » à partir de 01/2002).
static func prix_journal(a: int) -> String:
	var j: Dictionary = infos_chapitre(chapitre_a(a)).get("journal", {})
	var prix := str(j.get("prix", ""))
	for x in j.get("prix_dates", []):
		if Dates.lire(str(x[0])) <= a:
			prix = str(x[1])
	return prix


## Configuration d'un chapitre (chapitre.json) prête pour EtatPartie.demarrer ; « chapitre » = chapitre de départ.
## fin : "" = décembre de derniere_annee() (partie qui traverse les chapitres ouverts) ; sinon borne explicite
## « AAAA-MM » (config_demo : 1988-12). graine < 0 : graine de test.
static func config_chapitre(id: String, graine := -1, fin := "") -> Dictionary:
	var demo := infos_chapitre(id)
	var c: Dictionary = demo["config"].duplicate(true)
	c["chapitre"] = id
	c["graine_vie"] = graine if graine >= 0 else int(demo.get("graine_test", 1))
	c["naissance"] = demo.get("naissance", {}).duplicate(true)
	c["cc_depart"] = float(demo["depart_F"]["cc"]) / Format.TAUX_EURO
	c["livret_depart"] = float(demo["depart_F"]["livret"]) / Format.TAUX_EURO
	if fin != "":
		c["fin"] = fin
	elif derniere_annee() > 0:
		c["fin"] = "%d-12" % derniere_annee()
	return c


## Alias permanent : la démo 1984-1988 (fin figée en 1988-12 : tests et captures, même quand d'autres chapitres s'ouvrent).
static func config_demo(graine := -1) -> Dictionary:
	return config_chapitre("1984", graine, "1988-12")


## Entrée du catalogue des produits du monde (data/produits.json) ; {} si absent.
static func produit(id: String) -> Dictionary:
	return charger("produits").get(id, {})


## Élément en vigueur à la date a dans une liste triée [["AAAA-MM", valeur, ...], ...] (null si aucun).
static func en_vigueur(liste: Array, a: int) -> Variant:
	var v: Variant = null
	for x in liste:
		if Dates.lire(x[0]) <= a:
			v = x
		else:
			break
	return v


## Dernière règle dont le champ "de" (année entière ou "AAAA-MM") est atteint à la date a.
static func regle_datee(liste: Array, a: int) -> Dictionary:
	var r: Dictionary = liste[0]
	for x in liste:
		var de: Variant = x["de"]
		var debut: int = Dates.lire(de) if de is String else Dates.ab(int(de), 1)
		if debut <= a:
			r = x
	return r
