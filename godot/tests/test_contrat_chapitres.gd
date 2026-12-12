extends SceneTree
## Lot 11, S5 : contrat de chapitre v1 (lot_11.md §4, règles C1 à C8).
## - chaque chapitre de l'index (ouvert ou non) respecte le contrat, à ses exemptions documentées près (EXEMPTIONS) ;
## - 8 chapitres d'essai cassés exprès (tests/donnees/contrat/C1.json … C8.json : une correction par règle, appliquée
##   à une copie de 1989) sont refusés avec un message qui nomme la règle ;
## - 1989 est l'exemple normatif (D7) : tout champ que portent 1984 ou 1989 est permis ; un champ inconnu est refusé
##   (les clés commençant par « _ » sont des notes, les identifiants de cartes, de produits, d'années… ne sont pas des champs).
## Contrat v2 (lot 12, lot_12.md §4.1) : clés neuves relais, prix_dates, periode, indemnite_mois, sobre, plan.titre, cache (règle C9 : forme ;
## C4 : un produit dont « fin » est passée ou « cache » n'est ni présenté, ni au carnet, ni en rattrapage) ; chapitres d'essai cassés en mémoire (_cas_v2).
## Toujours lancé, même en niveau branche (tests/niveaux.txt, tests.ps1).

const RACINE := "res://data/chapitres"
const DOSSIER_CAS := "res://tests/donnees/contrat"
const REFERENCES := ["1984", "1989"]   # chapitres qui définissent les champs permis
const OBLIGATOIRES := ["chapitre", "banque", "foyer", "evenements_vie", "projets", "rue", "temoins", "titres", "intro", "vitrine"]
const FACULTATIFS := ["krach", "marche", "catalogue", "profils"]
const CHAMPS_MARCHE := ["segment", "avant", "depuis", "jusqua", "graine", "produits", "evenements", "contexte", "ancragesIndice", "moisCrise", "nomsIndice"]
## Date de convention « jamais » (temoins.json : plan sans échéance) : jamais comptée comme une date de chapitre.
const DATE_JAMAIS := "2099-12"
## Clés ajoutées par le contrat v2 (lot 12), par fichier : permises même si 1984 et 1989 ne les portent pas.
## Contrat v3 (lot 13) : titre.qui, rampe_salaire {depart, fin}, enfants_initiaux[i].a_charge, evenements_vie.<type>.une_fois, banque.presentations.<id>.rejouer_si_vu / texte_deja_vu,
## vitrine.etapes[i].serie, krach.sans_suite {titre, texte}.
const EXTRAS_V2 := {"chapitre": ["relais", "d", "nom", "portrait", "prix_dates", "qui", "rampe_salaire", "depart", "a_charge"], "evenements_vie": ["periode", "indemnite_mois", "gel_35h", "une_fois", "service_militaire"], "titres": ["bon_pere_humeur", "marin_ecart_min", "golden_boy_eteint"], "rue": ["sobre"],
	"vitrine": ["sobre", "serie"], "temoins": ["titre", "rearmer"], "catalogue": ["gestion", "courtage", "noms", "courts", "entree", "pea"], "marche": ["cache", "flux_propre"], "banque": ["heritage", "comparaison_succession", "accueil", "sauf", "fenetre", "sans_pause", "apres", "donateur", "rejouer_si_vu", "texte_deja_vu"], "krach": ["sans_suite", "titre", "texte"]}
## Dates qui racontent un fait ANTÉRIEUR au chapitre (début du remboursement d'une dette de Jean-Mi) : permises avant le début.
const DATES_PASSEES := ["/jeanmi/plan/remboursement/debut"]
const TYPES_PRODUITS := ["cc", "livret", "pel", "emprunt", "av", "sicav", "action", "pea", "scpi", "message", "canal"]
## Exemptions documentées : « règle » non vérifiée pour ce chapitre (le re-gel de 1984 et le neutre de 1989 les lèvent).
##  1984 : chapitre figé (test_reference_1984) : pas de vitrine.json (C1v : le krach est dans krach.json), prénoms de Gérard et de Sylvie
##  en dur dans les textes, certitudes non portées ;
##  1989 : certitude des présentations de la banque et des événements non portée (cartes et options de projets, oui).
## C4fin (lot 12) : 1994 et 1999 sont encore des squelettes copiés de 1989, qui présentent des titres nommés après leur « fin » : levé par les équipes A et B.
const EXEMPTIONS := {"1984": ["C1v", "C5", "C6"], "1989": ["C6p"], "1994": ["C4fin", "C9rat"], "1999": ["C4fin", "C9rat"],
	"1977": ["C1v", "C5", "C6"]}   # lot 13 : 1977 est un squelette copié de 1984 (sans vitrine, prénoms de Gérard et de Sylvie en dur, certitudes non portées)
## Jetons remplis par Gabarits (genre, prénoms) et par le moteur (Format.gabarit) : toute autre accolade serait une faute de frappe.
const JETONS := ["banquier", "donateur", "donateur_fait", "prenom", "prenoms", "proche", "conjoint", "de_proche", "de_conjoint", "e", "il", "elle", "civilite", "le", "la", "e_p", "il_p", "le_p", "civilite_p",
	"Prenom", "Proche", "Conjoint", "Le", "La", "Il", "Elle", "Civilite", "De_proche", "De_conjoint",
	"prix_a", "prix_b", "montant", "vf", "taux", "annee", "x", "echeance", "court", "mois", "disponible", "manque", "dans", "replique",
	"nom", "net", "ecart", "produit", "frais", "impot", "courtage", "promesse", "rendu", "prete", "indice", "indice_avant", "variation", "levier",
	"couverture", "position", "baisse", "perte", "dette", "m", "courtage_m", "pct_courtage", "av_montant", "droits", "succ_net", "prix_revente",
	"decote", "salaire", "depart", "date", "DATE", "taux_av", "taux_livret", "interets_cc", "cc", "inflation", "plafond", "taux_pel", "v", "fv_pel",
	"taux_emprunt", "coupon", "coupon_net", "annee10", "enfants", "produit_fixe", "taux_fixe", "detail", "noms", "n", "e_pct", "frais_v", "frais_an",
	"total", "debut", "recu", "base", "ancien", "nouveau", "depuis", "interets", "frais_annee", "frais_total", "dividendes", "annees", "cout", "titre",
	"pct_a", "pct_brut", "pct_conge", "poste", "formation", "mise", "m_action", "m_sicav", "frais_m", "nb_sg", "m_sg", "taux_pel_detail", "m_emprunt",
	"annee_d04", "age", "v12", "pct", "duree", "indemnite", "prix_F", "jusqua", "fin", "scpi", "prix", "loyer", "parts", "rebond", "ecart_pct", "euros"]
const ID_DE_CLE := "^[A-Za-z]{0,3}[0-9]+[a-z]?$|^R_|^(19|20)[0-9]{2}$|^[a-z]+_[0-9]+$"

var _ok := 0
var _ko := 0
var _champs_permis: Dictionary = {}     # fichier -> { clé: true }
var _ids_permis: Dictionary = {}        # produits, profils : clés qui sont des identifiants
var _prenoms: Array = []
var _re_id := RegEx.new()
var _re_mois := RegEx.new()
var _re_jeton := RegEx.new()
var _re_montant := RegEx.new()
var _index: Dictionary = {}
var _graines_monde: Array = []


func _initialize() -> void:
	_re_id.compile(ID_DE_CLE)
	_re_mois.compile("^[0-9]{4}-[0-9]{2}$")
	_re_jeton.compile("\\{([A-Za-z_0-9]+)\\}")
	_re_montant.compile("[0-9][0-9   ]*[   ]?(F|€|euros?|francs?)([^A-Za-z]|$)")
	_index = _json(RACINE + "/index.json")
	_preparer_references()
	_chapitres_reels()
	_carnets()
	_cas_casses()
	_cas_internes()
	_cas_v2()
	_cas_v3()
	_cas_avant()
	print("")
	print("=== test_contrat_chapitres : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


# =====================================================================
# Lecture
# =====================================================================

func _json(chemin: String) -> Dictionary:
	var f := FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {}
	var j := JSON.new()
	if j.parse(f.get_as_text()) != OK or not (j.data is Dictionary):
		return {}
	return j.data


## Lit les fichiers d'un chapitre : { nom: Dictionary } ; un fichier illisible vaut la chaîne « INVALIDE : … ».
func _lire_chapitre(racine: String, id: String) -> Dictionary:
	var out := {}
	for nom: String in OBLIGATOIRES + FACULTATIFS:
		var chemin := "%s/%s/%s.json" % [racine, id, nom]
		if not FileAccess.file_exists(chemin):
			continue
		var j := JSON.new()
		var err := j.parse(FileAccess.get_file_as_string(chemin))
		if err != OK or not (j.data is Dictionary):
			out[nom] = "INVALIDE : ligne %d, %s" % [j.get_error_line(), j.get_error_message()]
		else:
			out[nom] = j.data
	return out


func _cles(v: Variant, out: Dictionary) -> void:
	if v is Dictionary:
		for k: Variant in v:
			if str(k).begins_with("_"):
				continue
			out[str(k)] = true
			_cles(v[k], out)
	elif v is Array:
		for x: Variant in v:
			_cles(x, out)


func _preparer_references() -> void:
	for nom: String in OBLIGATOIRES + ["krach"]:
		var s := {}
		for r: String in REFERENCES:
			var fich := _lire_chapitre(RACINE, r)
			if fich.has(nom) and fich[nom] is Dictionary:
				_cles(fich[nom], s)
		_champs_permis[nom] = s
	# Champs ajoutés par le contrat v1 (§3.3, §4) : permis même si 1984 et 1989 ne les portent pas encore
	for cle: String in ["ouvert", "objectif", "revenu", "duree", "permanent", "freq_recession", "conditions", "courrier", "texte_fin", "canal"]:
		for nom: String in _champs_permis:
			(_champs_permis[nom] as Dictionary)[cle] = true
	# Fragments : mêmes champs que les fichiers du monde
	var produits := _json("res://data/produits.json")
	var s_cat := {}
	_cles(produits, s_cat)
	_champs_permis["catalogue"] = s_cat
	var salaires := _json("res://data/salaires.json")
	var s_pro := {}
	_cles(salaires.get("profils", {}), s_pro)
	_champs_permis["profils"] = s_pro
	var s_mar := {}
	_cles(_json("res://data/periode_p1.json"), s_mar)
	for c: String in CHAMPS_MARCHE:
		s_mar[c] = true
	_champs_permis["marche"] = s_mar
	for nom: String in EXTRAS_V2:
		if not _champs_permis.has(nom):
			_champs_permis[nom] = {}
		for cle: String in EXTRAS_V2[nom]:
			(_champs_permis[nom] as Dictionary)[cle] = true
	# Identifiants : produits du monde et des fragments, profils, et leurs prénoms
	for k: String in produits:
		_ids_permis[k] = true
	for c: Dictionary in _index.get("chapitres", []):
		var cat := _json("%s/%s/catalogue.json" % [RACINE, str(c["id"])])
		for k: String in cat:
			_ids_permis[k] = true
		var pro := _json("%s/%s/profils.json" % [RACINE, str(c["id"])])
		for k: String in pro:
			_ids_permis[k] = true
	for k: String in salaires.get("profils", {}):
		_ids_permis[k] = true
		var pr: Dictionary = salaires["profils"][k]
		for p: String in pr.get("prenoms", {}).values():
			if not _prenoms.has(p):
				_prenoms.append(p)
		if pr.has("proche") and not _prenoms.has(str(pr["proche"].get("prenom", ""))):
			_prenoms.append(str(pr["proche"]["prenom"]))
	for p: String in ["Sylvie", "Gérard", "Patrick", "Christine", "Aurélie", "Julien"]:
		if not _prenoms.has(p):
			_prenoms.append(p)
	for c: Dictionary in _index.get("chapitres", []):
		var m := _json("%s/%s/marche.json" % [RACINE, str(c["id"])])
		if m.has("segment"):
			_graines_monde.append([str(c["id"]), int(m["segment"].get("graine", 0))])
	var per := _json("res://data/periode_p1.json")
	_graines_monde.append(["monde", int(per.get("graine", 0))])
	_graines_monde.append(["monde (extension)", int(per.get("extension", {}).get("graine", 0))])


# =====================================================================
# Le contrat
# =====================================================================

## Contrôle un chapitre : meta { id, debut, fin } ; fichiers { nom: Dictionary | « INVALIDE … » }.
## Renvoie les messages d'erreur, chacun commençant par la règle (« C2 : … »).
func controler(meta: Dictionary, fichiers: Dictionary, exemptions: Array = []) -> Array:
	var msgs: Array = []
	var debut := Dates.lire(str(meta["debut"]))
	var fin := Dates.lire(str(meta["fin"]))
	if exemptions.has("C9rat") and fichiers.get("banque", null) is Dictionary:   # squelette encore porteur de l'ancien bloc « rattrapage » (remplacé par la file d'accueil du monde)
		fichiers = fichiers.duplicate()
		fichiers["banque"] = (fichiers["banque"] as Dictionary).duplicate()
		(fichiers["banque"] as Dictionary).erase("rattrapage")
	# C1 fichiers, JSON, champs inconnus
	var requis: Array = OBLIGATOIRES.duplicate()
	if debut > Dates.ab(1993, 12):
		requis.append("marche")
	if exemptions.has("C1v"):
		requis.erase("vitrine")
	for nom: String in requis:
		if not fichiers.has(nom):
			msgs.append("C1 : fichier obligatoire absent : %s.json" % nom)
	var ids_marche: Array = []   # ids des produits neufs de marche.json et du catalogue du chapitre : des identifiants, pas des champs
	for nom_f: String in ["marche", "catalogue"]:
		if fichiers.has(nom_f) and fichiers[nom_f] is Dictionary:
			var src: Dictionary = fichiers[nom_f] if nom_f == "catalogue" else (fichiers[nom_f] as Dictionary).get("produits", {})
			for k: String in src:
				if not _ids_permis.has(k):
					_ids_permis[k] = true
					ids_marche.append(k)
	for nom: String in fichiers:
		if fichiers[nom] is String:
			msgs.append("C1 : %s.json : JSON invalide (%s)" % [nom, str(fichiers[nom])])
			continue
		var inconnus := {}
		_champs_inconnus(fichiers[nom], _champs_permis.get(nom, {}), inconnus, "")
		for k: String in inconnus:
			msgs.append("C1 : %s.json : champ inconnu « %s » (%s)" % [nom, k, str(inconnus[k])])
	var d := {}
	for nom: String in fichiers:
		if fichiers[nom] is Dictionary:
			d[nom] = fichiers[nom]
	for k: String in ids_marche:
		_ids_permis.erase(k)
	# C8 ouvert
	if not d.has("chapitre") or not (d["chapitre"] as Dictionary).has("ouvert") or not ((d["chapitre"] as Dictionary)["ouvert"] is bool):
		msgs.append("C8 : chapitre.json doit porter « ouvert » (booléen)")
	# C2 dates
	for nom: String in d:
		if nom == "marche":
			continue   # segment et ancrages : voir ci-dessous et C3
		var hors: Array = []
		var a_dater: Variant = d[nom]
		if nom == "chapitre" and (d[nom] as Dictionary).get("config", {}).has("rampe_salaire"):
			a_dater = (d[nom] as Dictionary).duplicate(true)   # lot 13 : rampe_salaire.fin tombe APRÈS le chapitre (01/1984) : contrôlée par C9
			((a_dater as Dictionary)["config"] as Dictionary).erase("rampe_salaire")
		_dates(a_dater, debut, fin, nom, "", hors)
		for h: String in hors:
			msgs.append("C2 : date hors du chapitre : " + h)
	if d.has("marche"):
		var seg: Dictionary = (d["marche"] as Dictionary).get("segment", {})
		if seg.is_empty():
			msgs.append("C2 : marche.json sans « segment »")
		elif bool(seg.get("avant", false)):
			# Lot 13 (S2, contrat amendé) : un segment « avant » prolonge la période de base VERS L'ARRIÈRE : il commence au début du
			# chapitre et se termine en décembre qui précède la période de base (periode_p1.json : début 1978 -> 1977-12).
			var base_p := _json("res://data/periode_p1.json")
			var fin_avant := "%d-12" % (int(base_p.get("debut", 1978)) - 1)
			if str(seg.get("depuis", "")) != str(meta["debut"]):
				msgs.append("C2 : segment avant : depuis (%s) doit être le début du chapitre (%s)" % [str(seg.get("depuis", "")), str(meta["debut"])])
			if str(seg.get("jusqua", "")) != fin_avant:
				msgs.append("C2 : segment avant : jusqua (%s) doit être le décembre qui précède la période de base (%s)" % [str(seg.get("jusqua", "")), fin_avant])
			for pid: String in (d["marche"] as Dictionary).get("produits", {}):
				for a: Array in (d["marche"]["produits"][pid] as Dictionary).get("ancrages", []):
					if Dates.lire(str(a[0])) > Dates.lire(fin_avant):
						msgs.append("C2 : ancrage de %s hors du segment avant : %s" % [pid, str(a[0])])
			for g: Array in _graines_monde:
				if int(g[1]) == int(seg.get("graine", -1)) and str(g[0]) != str(meta["id"]):
					msgs.append("C2 : graine de segment %d déjà prise (%s)" % [int(seg["graine"]), str(g[0])])
		else:
			if str(seg.get("depuis", "")) != str(meta["debut"]):
				msgs.append("C2 : segment.depuis (%s) doit être le début du chapitre (%s)" % [str(seg.get("depuis", "")), str(meta["debut"])])
			if str(seg.get("jusqua", "")) != str(meta["fin"]):
				msgs.append("C2 : segment.jusqua (%s) doit être la fin du chapitre (%s)" % [str(seg.get("jusqua", "")), str(meta["fin"])])
			for pid: String in (d["marche"] as Dictionary).get("produits", {}):
				for a: Array in (d["marche"]["produits"][pid] as Dictionary).get("ancrages", []):
					if Dates.lire(str(a[0])) > fin:
						msgs.append("C2 : ancrage de %s hors du chapitre : %s" % [pid, str(a[0])])
			for g: Array in _graines_monde:
				if int(g[1]) == int(seg.get("graine", -1)) and str(g[0]) != str(meta["id"]):
					msgs.append("C2 : graine de segment %d déjà prise (%s)" % [int(seg["graine"]), str(g[0])])
		msgs.append_array(_raccord(meta, d["marche"]))
	# C4 ids, produits référencés, types
	msgs.append_array(_ids(meta, d, debut, exemptions))
	# C5 textes
	if not exemptions.has("C5"):
		msgs.append_array(_textes(d))
	# C6 certitudes
	msgs.append_array(_certitudes(d, exemptions))
	# C7 objectif
	_toits = 0
	if d.has("projets"):
		_compter_objectif(d["projets"], "toit")
	if _toits > 1:
		msgs.append("C7 : %d options de projet portent « objectif »: « toit » (au plus une)" % _toits)
	msgs.append_array(_v2(meta, d, debut, fin))
	return msgs


var _toits := 0


func _compter_objectif(v: Variant, valeur: String) -> void:
	if v is Dictionary:
		if str(v.get("objectif", "")) == valeur:
			_toits += 1
		for k: Variant in v:
			_compter_objectif(v[k], valeur)
	elif v is Array:
		for x: Variant in v:
			_compter_objectif(x, valeur)


func _champs_inconnus(v: Variant, permis: Dictionary, out: Dictionary, chemin: String) -> void:
	if v is Dictionary:
		for k: Variant in v:
			var ks := str(k)
			if ks.begins_with("_"):
				continue
			var chemin2 := (chemin + "/" + ks) if chemin != "" else ks
			if not permis.has(ks) and not _ids_permis.has(ks) and _re_id.search(ks) == null:
				if not out.has(ks):
					out[ks] = chemin2
			_champs_inconnus(v[k], permis, out, chemin2)
	elif v is Array:
		for x: Variant in v:
			_champs_inconnus(x, permis, out, chemin)


func _dates(v: Variant, debut: int, fin: int, fichier: String, chemin: String, hors: Array) -> void:
	if v is Dictionary:
		for k: Variant in v:
			if str(k).begins_with("_"):
				continue
			if str(k) in ["noms", "courts"] or (str(k) in ["nom", "court"] and v[k] is Array):
				continue   # noms datés d'un produit (lot 12 D7) : un renommage peut tomber après la fin du chapitre (ex. 2005-01)
			_dates(v[k], debut, fin, fichier, chemin + "/" + str(k), hors)
	elif v is Array:
		for i in (v as Array).size():
			_dates(v[i], debut, fin, fichier, chemin, hors)
	elif v is String and v != DATE_JAMAIS and _re_mois.search(v) != null:
		var m := Dates.lire(v)
		if (m < debut and not DATES_PASSEES.has(chemin)) or m > fin:
			if hors.size() < 6:
				hors.append("%s.json %s = %s" % [fichier, chemin, v])


## C3 : le marché construit avec ce segment ne change aucun cours antérieur au segment (raccord à moins de 0,5 %) ;
## aucun ancrage ne précède le début du segment.
func _raccord(meta: Dictionary, marche: Dictionary) -> Array:
	var msgs: Array = []
	var seg: Dictionary = marche.get("segment", {})
	if seg.is_empty() or not seg.has("depuis"):
		return msgs
	var depuis := Dates.lire(str(seg["depuis"]))
	var est_avant := bool(seg.get("avant", false))
	if est_avant:
		depuis -= 1   # lot 13 : le décembre qui précède le segment « avant » est la case 0 de la période P0 : un ancrage y est permis
	for pid: String in marche.get("produits", {}):
		for a: Array in (marche["produits"][pid] as Dictionary).get("ancrages", []):
			if Dates.lire(str(a[0])) < depuis:
				msgs.append("C3 : raccord : l'ancrage %s de %s précède le segment (%s)" % [str(a[0]), pid, str(seg["depuis"])])
	for a: Array in marche.get("ancragesIndice", []):
		if Dates.lire(str(a[0])) < depuis:
			msgs.append("C3 : raccord : l'ancrage d'indice %s précède le segment (%s)" % [str(a[0]), str(seg["depuis"])])
	if not msgs.is_empty():
		return msgs
	if est_avant:
		# Contrat amendé (lot 13, S2) : tous les cours de la période de base (1978 et après) restent IDENTIQUES AU BIT quand la fenêtre recule.
		var base_a := _json("res://data/periode_p1.json")
		var sans_a := Marche.new(base_a)
		var avec_a := Marche.new(Donnees.fusionner_periode(base_a, [{"source": str(meta["id"]), "donnees": marche}]))
		var dec := sans_a.ab_debut - avec_a.ab_debut
		var diff := ""
		if dec <= 0 or avec_a.n_cases != sans_a.n_cases + dec:
			diff = "la fenêtre n'a pas reculé (décalage %d)" % dec
		else:
			for id3: String in ["indice"] + sans_a.prix.keys():
				var ta: PackedFloat64Array = sans_a.indice if id3 == "indice" else sans_a.prix[id3]
				var tb: PackedFloat64Array = avec_a.indice if id3 == "indice" else avec_a.prix[id3]
				for k in ta.size():
					var u := ta[k]
					var w := tb[k + dec]
					if not ((is_nan(u) and is_nan(w)) or u == w):
						diff = "%s case %d" % [id3, k]
						break
				if diff != "":
					break
		if diff != "":
			msgs.append("C3 : raccord : le segment avant modifie un cours de la période de base (%s)" % diff)
		return msgs
	# Marché des chapitres précédents (réels, début antérieur) avec et sans ce segment
	var base := _json("res://data/periode_p1.json")
	var avant: Array = []
	for c: Dictionary in _index.get("chapitres", []):
		if str(c["id"]) == str(meta["id"]) or Dates.lire(str(c["debut"])) >= depuis:
			continue
		var m := _json("%s/%s/marche.json" % [RACINE, str(c["id"])])
		if not m.is_empty():
			avant.append({"source": str(c["id"]), "donnees": m})
	var sans := Marche.new(Donnees.fusionner_periode(base, avant))
	var avec_frs := avant.duplicate()
	avec_frs.append({"source": str(meta["id"]), "donnees": marche})
	var avec := Marche.new(Donnees.fusionner_periode(base, avec_frs))
	var limite := mini(sans.n_cases, avec.n_cases)
	var pire := 0.0
	var qui := ""
	# Seules les cases d'avant le segment doivent rester identiques (les titres prolongés changent après)
	var avant_seg := depuis - 1 - sans.ab0
	for k in mini(avant_seg + 1, limite):
		for id2: String in sans.prix:
			if not avec.prix.has(id2):
				continue
			var x2: float = (sans.prix[id2] as PackedFloat64Array)[k]
			var y2: float = (avec.prix[id2] as PackedFloat64Array)[k]
			if is_nan(x2) and is_nan(y2):
				continue
			var e3 := absf(y2 / x2 - 1.0) if not is_nan(x2) and not is_nan(y2) else 1.0
			if e3 > pire:
				pire = e3
				qui = "%s case %d" % [id2, k]
		var e4 := absf(avec.indice[k] / sans.indice[k] - 1.0)
		if e4 > pire:
			pire = e4
			qui = "indice case %d" % k
	if pire >= 0.005:
		msgs.append("C3 : raccord : le segment modifie les cours d'avant (%s : écart %.2f %%, limite 0,5 %%)" % [qui, pire * 100.0])
	return msgs


func _produits_connus(d: Dictionary) -> Dictionary:
	var ids := {}
	for k: String in _ids_permis:
		ids[k] = true
	if d.has("catalogue"):
		for k: String in d["catalogue"]:
			if not k.begins_with("_"):
				ids[k] = true
	return ids


func _ids(meta: Dictionary, d: Dictionary, debut: int, exemptions: Array = []) -> Array:
	var msgs: Array = []
	var connus := _produits_connus(d)
	# Listes d'objets portant un « id » : ids uniques dans chaque liste
	for nom: String in d:
		_doublons(d[nom], nom, msgs)
	# Catalogue du chapitre : types connus du moteur
	if d.has("catalogue"):
		for k: String in d["catalogue"]:
			if k.begins_with("_"):
				continue
			var t := str((d["catalogue"][k] as Dictionary).get("type", ""))
			if not TYPES_PRODUITS.has(t):
				msgs.append("C4 : produit « %s » : type « %s » inconnu du moteur" % [k, t])
	# Présentations : produit du catalogue, présentation >= naissance
	if d.has("banque"):
		var pres: Variant = (d["banque"] as Dictionary).get("presentations", [])
		if pres is Array:
			for p: Dictionary in pres:
				var liste: Array = []
				if p.has("produit"):
					liste.append(str(p["produit"]))
				for x: Variant in p.get("produits", []):
					liste.append(str(x))
				for pid: String in liste:
					if not connus.has(pid):
						msgs.append("C4 : présentation %s : produit « %s » absent du catalogue" % [str(p.get("id", "?")), pid])
						continue
					var fiche := _fiche_produit(d, pid)
					if fiche.has("naissance") and p.has("quand") and debut + int(p["quand"]) < Dates.lire(str(fiche["naissance"])):
						msgs.append("C4 : présentation %s : « %s » présenté avant sa naissance (%s)" % [str(p.get("id", "?")), pid, str(fiche["naissance"])])
					if not exemptions.has("C4fin") and fiche.has("fin") and p.has("quand") and debut + int(p["quand"]) > Dates.lire(str(fiche["fin"])):
						msgs.append("C4 : présentation %s : « %s » présenté après sa fin (%s)" % [str(p.get("id", "?")), pid, str(fiche["fin"])])
					if _caches(d).has(pid):
						msgs.append("C4 : présentation %s : « %s » est une série cachée (cache) : jamais présentée" % [str(p.get("id", "?")), pid])
	# Carnet et rattrapage : jamais une série cachée, jamais un produit dont la fin précède le chapitre
	if d.has("banque"):
		for pid: Variant in (d["banque"] as Dictionary).get("ordre_carnet", []):
			if _caches(d).has(str(pid)):
				msgs.append("C4 : ordre_carnet : « %s » est une série cachée (cache) : jamais au carnet" % str(pid))
		for pid: Variant in ((d["banque"] as Dictionary).get("rattrapage", {}) as Dictionary).get("ordre", []):
			var fr := _fiche_produit(d, str(pid))
			if _caches(d).has(str(pid)) or (not exemptions.has("C4fin") and fr.has("fin") and Dates.lire(str(fr["fin"])) < debut):
				msgs.append("C4 : rattrapage : « %s » ne peut pas être présenté (série cachée ou fin passée)" % str(pid))	# Créneaux : cartes existantes
	if d.has("foyer"):
		var cartes: Dictionary = (d["foyer"] as Dictionary).get("cartes", {})
		for c: Dictionary in (d["foyer"] as Dictionary).get("creneaux", []):
			for cand: String in c.get("candidates", []):
				if not cartes.has(cand):
					msgs.append("C4 : créneau %s : carte « %s » inconnue" % [str(c.get("id", "?")), cand])
	return msgs


## Fiche d'un produit : le catalogue du chapitre, sinon celui du monde, sinon celui d'un autre chapitre ; {} si inconnu.
func _fiche_produit(d: Dictionary, pid: String) -> Dictionary:
	if d.has("catalogue") and (d["catalogue"] as Dictionary).has(pid):
		return d["catalogue"][pid]
	var fiche: Dictionary = _json("res://data/produits.json").get(pid, {})
	if fiche.is_empty():
		for c: Dictionary in _index.get("chapitres", []):
			fiche = _json("%s/%s/catalogue.json" % [RACINE, str(c["id"])]).get(pid, {})
			if not fiche.is_empty():
				break
	return fiche


## Séries cachées du chapitre (marche.json > produits.<id>.cache) : { id: true }.
func _caches(d: Dictionary) -> Dictionary:
	var out := {}
	if d.has("marche"):
		var pr: Dictionary = (d["marche"] as Dictionary).get("produits", {})
		for k: String in pr:
			if not k.begins_with("_") and bool((pr[k] as Dictionary).get("cache", false)):
				out[k] = true
	return out


func _mois_ok(v: Variant) -> bool:
	return v is String and _re_mois.search(v) != null


## Contrat v2 (règle C9) : forme des clés neuves du lot 12.
func _v2(meta: Dictionary, d: Dictionary, debut: int, fin: int) -> Array:
	var msgs: Array = []
	if d.has("chapitre"):
		var b: Dictionary = (d["chapitre"] as Dictionary).get("banquier", {})
		if b.has("relais"):
			var r: Variant = b["relais"]
			if not (r is Dictionary) or not _mois_ok((r as Dictionary).get("d", null)) or str((r as Dictionary).get("nom", "")) == "" or str((r as Dictionary).get("portrait", "")) == "":
				msgs.append("C9 : chapitre.json banquier.relais doit être {d: AAAA-MM, nom, portrait} (tous renseignés)")
			elif Dates.lire(str(r["d"])) < debut or Dates.lire(str(r["d"])) > fin:
				msgs.append("C9 : banquier.relais.d (%s) hors du chapitre" % str(r["d"]))
		var j: Dictionary = (d["chapitre"] as Dictionary).get("journal", {})
		if j.has("prix_dates"):
			var pd: Variant = j["prix_dates"]
			var ok := pd is Array and not (pd as Array).is_empty()
			if ok:
				for x: Variant in pd:
					if not (x is Array) or (x as Array).size() != 2 or not _mois_ok(x[0]) or str(x[1]) == "":
						ok = false
			if not ok:
				msgs.append("C9 : chapitre.json journal.prix_dates doit être une liste [[AAAA-MM, texte]]")
	if d.has("evenements_vie"):
		var types: Dictionary = (d["evenements_vie"] as Dictionary).get("types", {})
		for id: String in types:
			var t: Dictionary = types[id]
			if t.has("periode"):
				var p: Variant = t["periode"]
				if not (p is Array) or (p as Array).size() != 2 or not _mois_ok(p[0]) or not _mois_ok(p[1]) or Dates.lire(str(p[0])) > Dates.lire(str(p[1])):
					msgs.append("C9 : événement %s : periode doit être [AAAA-MM, AAAA-MM] dans l'ordre" % id)
			for r2: Variant in t.get("revenu", []):
				if r2 is Dictionary and (r2 as Dictionary).has("indemnite_mois"):
					var im: Variant = r2["indemnite_mois"]
					if str(t.get("effet", "")) != "revenu" or not (im is Array) or (im as Array).size() != 2 or float(im[0]) < 0.0 or float(im[1]) < float(im[0]) or float(im[1]) > 12.0:
						msgs.append("C9 : événement %s : indemnite_mois doit être [min, max] en mois de salaire (0 à 12, min <= max)" % id)
					elif not str(t.get("texte", "")).contains("{indemnite}"):
						msgs.append("C9 : événement %s : indemnite_mois sans {indemnite} dans le texte" % id)
	if d.has("banque") and (d["banque"] as Dictionary).has("rattrapage"):
		msgs.append("C9 : banque.json : le bloc « rattrapage » n'existe plus (file d'accueil du monde : regles.json > accueil)")
	if d.has("banque") and (d["banque"] as Dictionary).has("accueil"):
		var sauf: Variant = ((d["banque"] as Dictionary)["accueil"] as Dictionary).get("sauf", [])
		if not (sauf is Array) or (sauf as Array).any(func(x: Variant) -> bool: return Donnees.produit(str(x)).is_empty()):
			msgs.append("C9 : banque.json accueil.sauf doit être une liste d'ids de produits du catalogue")
		var fen: Variant = ((d["banque"] as Dictionary)["accueil"] as Dictionary).get("fenetre", 12)
		if not (fen is float or fen is int) or int(fen) < 1 or int(fen) > 120:
			msgs.append("C9 : banque.json accueil.fenetre doit être un nombre de mois entre 1 et 120")
	if d.has("vitrine"):
		for et: Variant in (d["vitrine"] as Dictionary).get("etapes", []):
			if et is Dictionary and (et as Dictionary).has("sobre") and not ((et as Dictionary)["sobre"] is bool):
				msgs.append("C9 : vitrine, étape %s : sobre doit être un booléen" % str((et as Dictionary).get("id", "?")))
	if d.has("marche"):
		var pr: Dictionary = (d["marche"] as Dictionary).get("produits", {})
		for k: String in pr:
			if k.begins_with("_"):
				continue
			if (pr[k] as Dictionary).has("cache"):
				if not ((pr[k] as Dictionary)["cache"] is bool):
					msgs.append("C9 : marche.json produit %s : cache doit être un booléen" % k)
				elif not _fiche_produit(d, k).is_empty() or _json("res://data/periode_p1.json").get("produits", []).any(func(x: Dictionary) -> bool: return str(x.get("id", "")) == k):
					msgs.append("C9 : marche.json produit %s : cache n'est permis que pour un produit neuf" % k)
	msgs.append_array(_v3(meta, d, debut, fin))
	if d.has("temoins"):
		var plan: Dictionary = ((d["temoins"] as Dictionary).get("jeanmi", {}) as Dictionary).get("plan", {})
		if plan.has("titre"):
			var titre := str(plan["titre"])
			var connu: bool = not _fiche_produit(d, titre).is_empty() or _caches(d).has(titre) or _json("res://data/periode_p1.json").get("produits", []).any(func(x: Dictionary) -> bool: return str(x.get("id", "")) == titre)
			if titre == "" or not connu:
				msgs.append("C9 : temoins.json jeanmi.plan.titre « %s » : ni un produit du monde ni une série cachée du chapitre" % titre)
	return msgs

## Contrat v3 (règle C9, lot 13) : forme des clés neuves de la vague 2.
func _v3(meta: Dictionary, d: Dictionary, debut: int, fin: int) -> Array:
	var msgs: Array = []
	if d.has("chapitre"):
		var ch: Dictionary = d["chapitre"]
		var conf: Dictionary = ch.get("config", {})
		if ch.get("titre", {}).has("qui") and (not (ch["titre"]["qui"] is String) or str(ch["titre"]["qui"]) == "" or _mots(str(ch["titre"]["qui"])) > 12):
			msgs.append("C9 : chapitre.json titre.qui doit être un texte (gabarit) de 1 à 12 mots")
		if conf.has("rampe_salaire"):
			var r: Variant = conf["rampe_salaire"]
			if not (r is Dictionary) or not (r as Dictionary).has("depart") or not _mois_ok((r as Dictionary).get("fin", null)) or float((r as Dictionary).get("depart", 0.0)) <= 0.0 or float((r as Dictionary).get("depart", 2.0)) >= 1.0:
				msgs.append("C9 : config.rampe_salaire doit être {depart: 0 < x < 1, fin: AAAA-MM}")
			elif Dates.lire(str(r["fin"])) <= debut or Dates.lire(str(r["fin"])) > fin + 1:
				msgs.append("C9 : config.rampe_salaire.fin (%s) doit suivre le début du chapitre et ne pas dépasser le mois qui suit sa fin" % str(r["fin"]))
		for x: Variant in conf.get("enfants_initiaux", []):
			if x is Dictionary and (x as Dictionary).has("a_charge") and not ((x as Dictionary)["a_charge"] is bool):
				msgs.append("C9 : config.enfants_initiaux : a_charge doit être un booléen")
	if d.has("evenements_vie"):
		var types: Dictionary = (d["evenements_vie"] as Dictionary).get("types", {})
		for id: String in types:
			if (types[id] as Dictionary).has("une_fois") and not ((types[id] as Dictionary)["une_fois"] is bool):
				msgs.append("C9 : événement %s : une_fois doit être un booléen" % id)
	if d.has("banque"):
		var pres_v: Variant = (d["banque"] as Dictionary).get("presentations", {})
		var pres: Dictionary = {}
		if pres_v is Dictionary:
			pres = pres_v
		else:
			for x: Variant in pres_v:
				if x is Dictionary and (x as Dictionary).has("id"):
					pres[str((x as Dictionary)["id"])] = x
		for id: String in pres:
			var p: Dictionary = pres[id]
			if p.has("rejouer_si_vu") and not (p["rejouer_si_vu"] is bool):
				msgs.append("C9 : présentation %s : rejouer_si_vu doit être un booléen" % id)
			if p.has("texte_deja_vu") and (not (p["texte_deja_vu"] is String) or str(p["texte_deja_vu"]) == "" or not bool(p.get("rejouer_si_vu", false))):
				msgs.append("C9 : présentation %s : texte_deja_vu exige rejouer_si_vu: true et un texte non vide" % id)
			elif p.has("texte_deja_vu") and _mots(str(p["texte_deja_vu"])) > 80:
				msgs.append("C9 : présentation %s : texte_deja_vu de plus de 80 mots" % id)
	if d.has("vitrine"):
		for et: Variant in (d["vitrine"] as Dictionary).get("etapes", []):
			if et is Dictionary and (et as Dictionary).has("serie"):
				var s := str((et as Dictionary)["serie"])
				var connu: bool = _json("res://data/periode_p1.json").get("produits", []).any(func(x: Dictionary) -> bool: return str(x.get("id", "")) == s)
				if not connu:
					msgs.append("C9 : vitrine, étape %s : serie « %s » n'est pas un produit de marché du monde" % [str((et as Dictionary).get("id", "?")), s])
	if d.has("krach"):
		var k: Dictionary = d["krach"]
		if k.has("sans_suite"):
			var s2: Variant = k["sans_suite"]
			if not (s2 is Dictionary) or str((s2 as Dictionary).get("titre", "")) == "" or str((s2 as Dictionary).get("texte", "")) == "":
				msgs.append("C9 : krach.json sans_suite doit être {titre, texte}")
			if k.has("mois_un_an_apres"):
				msgs.append("C9 : krach.json : sans_suite n'a de sens que sans mois_un_an_apres")
		elif k.has("mois_krach") and not k.has("mois_un_an_apres"):
			msgs.append("C9 : krach.json : sans mois_un_an_apres, le bloc sans_suite {titre, texte} est obligatoire")
	return msgs

func _doublons(v: Variant, chemin: String, msgs: Array) -> void:
	if v is Array:
		var vus := {}
		for x: Variant in v:
			if x is Dictionary and (x as Dictionary).has("id"):
				var id := str(x["id"])
				if vus.has(id):
					msgs.append("C4 : id en double « %s » dans %s" % [id, chemin])
				vus[id] = true
			_doublons(x, chemin, msgs)
	elif v is Dictionary:
		for k: Variant in v:
			if not str(k).begins_with("_"):
				_doublons(v[k], chemin + "/" + str(k), msgs)


func _mots(t: String) -> int:
	var n := 0
	for s in t.split(" ", false):
		if s.strip_edges() != "":
			n += 1
	return n


func _textes(d: Dictionary) -> Array:
	var msgs: Array = []
	var jetons_ok := {}
	for j: String in JETONS:
		jetons_ok[j] = true
	var vus_jetons := {}
	var vus_prenoms := {}
	for nom: String in d:
		_parcourir_textes(d[nom], nom, jetons_ok, vus_jetons, vus_prenoms, "")
	for j: String in vus_jetons:
		msgs.append("C5 : jeton inconnu {%s} (%s)" % [j, str(vus_jetons[j])])
	for p: String in vus_prenoms:
		msgs.append("C5 : prénom en dur « %s » (%s)" % [p, str(vus_prenoms[p])])
	if d.has("foyer"):
		var cartes: Dictionary = (d["foyer"] as Dictionary).get("cartes", {})
		for id: String in cartes:
			var c: Dictionary = cartes[id]
			if _mots(str(c.get("titre", ""))) > 5:
				msgs.append("C5 : carte %s : titre de plus de 5 mots" % id)
			if _mots(str(c.get("texte", ""))) > 30:
				msgs.append("C5 : carte %s : texte de plus de 30 mots (%d)" % [id, _mots(str(c["texte"]))])
			var decision := str(c.get("texte", ""))
			for ch: String in ["a", "b"]:
				if c.has(ch):
					decision += " " + str((c[ch] as Dictionary).get("libelle", ""))
			if _re_montant.search(decision) != null:
				msgs.append("C5 : carte %s : montant chiffré en dur dans un texte de décision (utiliser {prix_a})" % id)
	if d.has("banque"):
		var pres: Variant = (d["banque"] as Dictionary).get("presentations", [])
		if pres is Array:
			for p: Dictionary in pres:
				if _mots(str(p.get("texte", ""))) > 60:
					msgs.append("C5 : présentation %s : texte de plus de 60 mots (%d)" % [str(p.get("id", "?")), _mots(str(p["texte"]))])
	return msgs


func _parcourir_textes(v: Variant, fichier: String, jetons_ok: Dictionary, vus_jetons: Dictionary, vus_prenoms: Dictionary, cle: String) -> void:
	if v is Dictionary:
		var locaux := jetons_ok
		if (v as Dictionary).has("gabarits") and v["gabarits"] is Dictionary:
			locaux = jetons_ok.duplicate()
			for g: String in v["gabarits"]:
				locaux[g] = true
		for k: Variant in v:
			if str(k).begins_with("_"):
				continue
			_parcourir_textes(v[k], fichier, locaux, vus_jetons, vus_prenoms, str(k))
	elif v is Array:
		for x: Variant in v:
			_parcourir_textes(x, fichier, jetons_ok, vus_jetons, vus_prenoms, cle)
	elif v is String and (v as String).length() > 3 and " " in v:
		for m in _re_jeton.search_all(v):
			var j := m.get_string(1)
			if not jetons_ok.has(j) and not vus_jetons.has(j):
				vus_jetons[j] = fichier
		for p: String in _prenoms:
			if p != "" and not vus_prenoms.has(p) and _mot_present(v, p):
				vus_prenoms[p] = "%s.json, %s" % [fichier, cle]


func _mot_present(t: String, mot: String) -> bool:
	var i := t.find(mot)
	while i >= 0:
		var av := t.substr(i - 1, 1) if i > 0 else " "
		var ap := t.substr(i + mot.length(), 1) if i + mot.length() < t.length() else " "
		if not _lettre(av) and not _lettre(ap):
			return true
		i = t.find(mot, i + 1)
	return false


func _lettre(c: String) -> bool:
	return c.to_lower() != c.to_upper() or c == "_" or c == "{" or c == "}"


## C6 : chaque carte, option de projet, et (hors exemption C6p) chaque présentation et événement porte une certitude.
func _certitudes(d: Dictionary, exemptions: Array) -> Array:
	var msgs: Array = []
	if exemptions.has("C6"):
		return msgs
	if d.has("foyer"):
		for id: String in (d["foyer"] as Dictionary).get("cartes", {}):
			if not _a_certitude(d["foyer"]["cartes"][id]):
				msgs.append("C6 : carte %s sans _certitude" % id)
	if d.has("projets"):
		for p: Dictionary in (d["projets"] as Dictionary).get("projets", []):
			for o: Dictionary in p.get("options", []):
				if not _a_certitude(o) and not _a_certitude(p):
					msgs.append("C6 : option de projet %s sans _certitude" % str(o.get("id", "?")))
	if not exemptions.has("C6p"):
		if d.has("banque"):
			var pres: Variant = (d["banque"] as Dictionary).get("presentations", [])
			if pres is Array:
				for p: Dictionary in pres:
					if not _a_certitude(p):
						msgs.append("C6 : présentation %s sans _certitude" % str(p.get("id", "?")))
		if d.has("evenements_vie"):
			for id: String in (d["evenements_vie"] as Dictionary).get("types", {}):
				if not _a_certitude(d["evenements_vie"]["types"][id]):
					msgs.append("C6 : événement %s sans _certitude" % id)
	return msgs


func _a_certitude(o: Variant) -> bool:
	return o is Dictionary and ((o as Dictionary).has("_certitude") or (o as Dictionary).has("certitude") or (o as Dictionary).has("cert"))


# =====================================================================
# Chapitres réels et chapitres cassés
# =====================================================================

func _chapitres_reels() -> void:
	print("--- chapitres de l'index ---")
	for c: Dictionary in _index.get("chapitres", []):
		var id := str(c["id"])
		var fich := _lire_chapitre(RACINE, id)
		var msgs := controler({"id": id, "debut": c["debut"], "fin": c["fin"]}, fich, EXEMPTIONS.get(id, []))
		var uniques: Array = []
		for m in msgs:
			if not uniques.has(m):
				uniques.append(m)
		verifier("Chapitre %s : contrat respecté (C1 à C8)" % id, uniques.is_empty(), "\n      " + "\n      ".join(uniques.slice(0, 12)))
	# C8 : un chapitre fermé n'est ni dans Donnees.chapitres() ni dans derniere_annee
	var ouverts := Donnees.chapitres()
	var tous := Donnees.chapitres(true)
	var ok_c8 := tous.size() == (_index["chapitres"] as Array).size()
	var an_max := 0
	for c: Dictionary in tous:
		var ouvert := bool(Donnees.infos_chapitre(str(c["id"])).get("ouvert", false))
		var present := false
		for o: Dictionary in ouverts:
			if str(o["id"]) == str(c["id"]):
				present = true
		if ouvert != present:
			ok_c8 = false
		if ouvert:
			an_max = maxi(an_max, Dates.annee(Dates.lire(str(c["fin"]))))
	verifier("C8 : un chapitre fermé ne figure ni dans Donnees.chapitres() ni dans derniere_annee (%d)" % Donnees.derniere_annee(), ok_c8 and Donnees.derniere_annee() == an_max)


## C-CARNET (lot 14) : un produit ne quitte pas le carnet d'un chapitre à l'autre. Pour tout chapitre, ordre_carnet contient celui du chapitre
## précédent (hors titres nommés après leur « fin ») et tout produit de la file d'accueil (ordre + sans_pause) disponible pendant le chapitre.
func _carnets() -> void:
	print("--- C-CARNET (lot 14) ---")
	var accueil: Dictionary = _json("res://data/regles.json").get("accueil", {})
	var file: Array = (accueil.get("ordre", []) as Array) + (accueil.get("sans_pause", []) as Array)
	var precedent: Array = []
	var id_precedent := ""
	for c: Dictionary in _index.get("chapitres", []):
		var id := str(c["id"])
		var debut := Dates.lire(str(c["debut"]))
		var fin := Dates.lire(str(c["fin"]))
		var d := _lire_chapitre(RACINE, id)
		var ordre: Array = (d.get("banque", {}) as Dictionary).get("ordre_carnet", [])
		var msgs: Array = []
		for pid: String in precedent:
			var fiche := _fiche_produit(d, pid)
			var retire: bool = fiche.has("fin") and Dates.lire(str(fiche["fin"])) < debut
			if not ordre.has(pid) and not retire:
				msgs.append("C-CARNET : chapitre %s : « %s » (au carnet de %s) manque à l'ordre_carnet" % [id, pid, id_precedent])
		for pid: String in file:
			var fiche := _fiche_produit(d, pid)
			if fiche.is_empty() or _caches(d).has(pid) or Dates.lire(str(fiche.get("naissance", "1950-01"))) > fin:
				continue
			if fiche.has("fin") and Dates.lire(str(fiche["fin"])) < debut:
				continue
			if not ordre.has(pid):
				msgs.append("C-CARNET : chapitre %s : « %s » (file d'accueil, disponible pendant le chapitre) manque à l'ordre_carnet" % [id, pid])
		verifier("Chapitre %s : C-CARNET, aucun produit ne quitte le carnet" % id, msgs.is_empty(), "\n      " + "\n      ".join(msgs))
		precedent = ordre
		id_precedent = id


func _appliquer(fichiers: Dictionary, patch: Dictionary) -> void:
	for nom: String in patch.get("retirer_fichiers", []):
		fichiers.erase(nom)
	for nom: String in patch.get("ajouter", {}):
		var mods: Variant = patch["ajouter"][nom]
		if mods is String:
			fichiers[nom] = mods
			continue
		if not fichiers.has(nom):
			fichiers[nom] = {}
		for chemin: String in mods:
			_poser(fichiers[nom], chemin.split("."), 0, mods[chemin])
	for nom: String in patch.get("retirer", {}):
		for chemin: String in patch["retirer"][nom]:
			var parts := chemin.split(".")
			var cible: Variant = fichiers[nom]
			for i in parts.size() - 1:
				cible = (cible as Array)[int(parts[i])] if cible is Array else (cible as Dictionary)[parts[i]]
			(cible as Dictionary).erase(parts[parts.size() - 1])
	if patch.has("marche"):
		fichiers["marche"] = patch["marche"]


func _poser(cible: Variant, chemin: PackedStringArray, i: int, valeur: Variant) -> void:
	var cle := chemin[i]
	if i == chemin.size() - 1:
		if cible is Array:
			(cible as Array)[int(cle)] = valeur
		else:
			(cible as Dictionary)[cle] = valeur
		return
	var suite: Variant = (cible as Array)[int(cle)] if cible is Array else (cible as Dictionary)[cle]
	_poser(suite, chemin, i + 1, valeur)


func _cas_casses() -> void:
	print("--- chapitres d'essai cassés exprès ---")
	var base := _lire_chapitre(RACINE, "1989")
	for r in range(1, 9):
		var patch := _json("%s/C%d.json" % [DOSSIER_CAS, r])
		if patch.is_empty():
			verifier("Cas cassé C%d : fichier tests/donnees/contrat/C%d.json lisible" % [r, r], false)
			continue
		var copie: Dictionary = {}
		for nom: String in base:
			copie[nom] = (base[nom] as Dictionary).duplicate(true) if base[nom] is Dictionary else base[nom]
		_appliquer(copie, patch)
		var meta := {"id": str(patch.get("id", "essai")), "debut": patch.get("debut", "1989-01"), "fin": patch.get("fin", "1993-12")}
		var msgs := controler(meta, copie, EXEMPTIONS["1989"])
		var cible := "C%d" % r
		var trouve := false
		var autres := 0
		for m: String in msgs:
			if m.begins_with(cible + " :"):
				trouve = true
			else:
				autres += 1
		verifier("Cas cassé %s (%s) : refusé avec un message « %s : … »" % [cible, str(patch.get("titre", "")), cible], trouve, str(msgs.slice(0, 3)))
		verifier("Cas cassé %s : aucune autre règle déclenchée (une correction, une règle)" % cible, autres == 0, str(msgs.slice(0, 4)))


## Autres façons de casser les règles C4 et C5 (même copie de 1989, modifiée en mémoire).
func _cas_internes() -> void:
	print("--- autres cassures (C4, C5) ---")
	var base := _lire_chapitre(RACINE, "1989")
	var meta := {"id": "essai", "debut": "1989-01", "fin": "1993-12"}
	var cas := [
		["C5", "titre de carte de plus de 5 mots", {"foyer": {"cartes.H01.titre": "un deux trois quatre cinq six"}}],
		["C5", "jeton inconnu", {"foyer": {"cartes.H01.texte": "Vous partez avec {inconnu_x} pour la Corse."}}],
		["C5", "texte de plus de 30 mots", {"foyer": {"cartes.H01.texte": " ".join(range(31).map(func(i: int) -> String: return "mot%d" % i))}}],
		["C5", "montant chiffré en dur", {"foyer": {"cartes.H01.texte": "Vous payez 11 500 F de vacances."}}],
		["C4", "id de présentation en double", {"banque": {"presentations.1.id": "B1"}}],
		["C4", "produit absent du catalogue", {"banque": {"presentations.0.produit": "produit_inconnu"}}],
		["C4", "présentation avant la naissance du produit", {"banque": {"presentations.3.quand": 1}}],
	]
	for c: Array in cas:
		var copie: Dictionary = {}
		for nom: String in base:
			copie[nom] = (base[nom] as Dictionary).duplicate(true)
		_appliquer(copie, {"ajouter": c[2]})
		var msgs := controler(meta, copie, EXEMPTIONS["1989"])
		var trouve := false
		for m: String in msgs:
			if m.begins_with(str(c[0]) + " :"):
				trouve = true
		verifier("Cassure %s (%s) : refusée" % [c[0], c[1]], trouve, str(msgs.slice(0, 3)))
	# Un type de produit inconnu du moteur dans un catalogue de chapitre
	var copie2: Dictionary = {}
	for nom: String in base:
		copie2[nom] = (base[nom] as Dictionary).duplicate(true)
	copie2["catalogue"] = {"zz_essai": {"type": "voiture", "nom": "Essai", "naissance": "1990-01"}}
	var msgs2 := controler(meta, copie2, EXEMPTIONS["1989"])
	var ok2 := false
	for m: String in msgs2:
		if m.begins_with("C4 :") and "type" in m:
			ok2 = true
	verifier("Cassure C4 (type de produit inconnu du moteur) : refusée", ok2, str(msgs2.slice(0, 3)))


## Contrat v2 : une clé neuve bien formée passe, mal formée est refusée avec un message clair (copie de 1989 modifiée en mémoire).
func _cas_v2() -> void:
	print("--- contrat v2 (lot 12) ---")
	var base := _lire_chapitre(RACINE, "1989")
	var meta := {"id": "essai", "debut": "1989-01", "fin": "1993-12"}
	var lic := "types.licenciement"
	var fantome := {"fantome": {"type": "action", "nom": "Fantôme", "beta": 1.0, "volSpe": 0.2, "dispo": "1990-01", "cache": true, "ancrages": [["1990-01", 100], ["1993-12", 120]]}}
	var marche_cache := {"segment": {"depuis": "1989-01", "jusqua": "1993-12", "graine": 7}, "produits": fantome}
	var fiche_essai: Dictionary = (_json("res://data/produits.json")["sicav"] as Dictionary).duplicate(true)
	fiche_essai.merge({"gestion": 0.5, "courtage": false, "naissance": "1989-01", "noms": [["1989-01", "Essai"], ["2005-01", "Essai bis"]], "courts": [["1989-01", "Ess."], ["2005-01", "Ess. bis"]]}, true)
	var cas := [
		["OK", "fonds de catalogue avec gestion, courtage et noms datés (dont 2005-01, après le chapitre)", {"ajouter": {"catalogue": {"essai": fiche_essai}}}],
		["OK", "relais, prix_dates, periode bien formés", {"ajouter": {"chapitre": {"banquier": {"nom": "M. LEFRANC", "relais": {"d": "1991-03", "nom": "MME MOREL", "portrait": "morel"}}, "journal.prix_dates": [["1991-01", "4,50 F"]]},
			"evenements_vie": {lic + ".periode": ["1989-02", "1991-12"]}}}],
		["OK", "série cachée neuve suivie par Jean-Mi", {"marche": marche_cache, "ajouter": {"temoins": {"jeanmi.plan.titre": "fantome"}}}],
		["C9", "bloc rattrapage (disparu)", {"ajouter": {"banque": {"rattrapage": {"ordre": ["livret"], "fenetre": 24}}}}],
		["OK", "accueil.sauf bien formé", {"ajouter": {"banque": {"accueil": {"sauf": ["scpi"]}}}}],
		["C9", "accueil.sauf : produit inconnu", {"ajouter": {"banque": {"accueil": {"sauf": ["inconnu"]}}}}],
		["OK", "accueil.fenetre bien formée (lot 13 : 40 mois)", {"ajouter": {"banque": {"accueil": {"sauf": [], "fenetre": 40}}}}],
		["C9", "accueil.fenetre hors bornes", {"ajouter": {"banque": {"accueil": {"sauf": [], "fenetre": 0}}}}],
		["C9", "relais sans portrait", {"ajouter": {"chapitre": {"banquier": {"nom": "M. LEFRANC", "relais": {"d": "1991-03", "nom": "MME MOREL"}}}}}],
		["C9", "relais hors du chapitre", {"ajouter": {"chapitre": {"banquier": {"nom": "M. LEFRANC", "relais": {"d": "1999-03", "nom": "X", "portrait": "x"}}}}}],
		["C9", "prix_dates mal formé", {"ajouter": {"chapitre": {"journal.prix_dates": ["1991-01"]}}}],
		["C9", "periode à l'envers", {"ajouter": {"evenements_vie": {lic + ".periode": ["1991-12", "1989-02"]}}}],
		["C9", "indemnite_mois min > max", {"ajouter": {"evenements_vie": {lic + ".revenu.0.indemnite_mois": [3, 1]}}}],
		["C9", "sobre non booléen", {"ajouter": {"vitrine": {"etapes.0.sobre": "oui"}}}],
		["C9", "cache sur un produit existant", {"marche": {"segment": {"depuis": "1989-01", "jusqua": "1993-12", "graine": 7}, "produits": {"peugeot": {"cache": true}}}}],
		["C9", "plan.titre inconnu", {"ajouter": {"temoins": {"jeanmi.plan.titre": "titre_inconnu"}}}],
		["C4", "série cachée présentée", {"marche": marche_cache, "ajouter": {"banque": {"presentations.0.produit": "fantome"}}}],
	]
	for c: Array in cas:
		var copie: Dictionary = {}
		for nom: String in base:
			copie[nom] = (base[nom] as Dictionary).duplicate(true)
		_appliquer(copie, c[2])
		var msgs := controler(meta, copie, EXEMPTIONS["1989"])
		if c[0] == "OK":
			var hors_c3 := msgs.filter(func(m: String) -> bool: return not m.begins_with("C3 :"))   # le raccord d'un segment posé sur 1989 n'a pas de sens ici
			verifier("Contrat v2 : %s, acceptés" % c[1], hors_c3.is_empty(), str(hors_c3.slice(0, 3)))
			continue
		var trouve := false
		for m: String in msgs:
			if m.begins_with(str(c[0]) + " :"):
				trouve = true
		verifier("Contrat v2 %s (%s) : refusé avec un message clair" % [c[0], c[1]], trouve, str(msgs.slice(0, 3)))


## Contrat amendé (lot 13, S2) : segment « avant » (marche vers l'arrière, période P0). Chapitre 1977 réel, puis cassures en mémoire.
func _cas_avant() -> void:
	print("--- contrat amendé : segment « avant » (lot 13) ---")
	var base := _lire_chapitre(RACINE, "1977")
	var meta := {"id": "1977", "debut": "1977-01", "fin": "1983-12"}
	var cas := [
		["OK", "segment avant bien formé (depuis = début du chapitre, jusqua = 1977-12, ancrage de 12/1976)", {}],
		["C2", "segment avant : jusqua = fin du chapitre", {"jusqua": "1983-12"}],
		["C2", "segment avant : depuis différent du début du chapitre", {"depuis": "1977-03"}],
		["C2", "segment avant : ancrage dans la période de base", {"ancrage": ["1978-02", 100]}],
		["C3", "segment avant : ancrage deux mois avant le segment", {"ancrage": ["1976-11", 100]}],
		["C2", "segment avant : graine déjà prise par un autre chapitre", {"graine": 19940101}],
	]
	for c: Array in cas:
		var copie: Dictionary = {}
		for nom: String in base:
			copie[nom] = (base[nom] as Dictionary).duplicate(true)
		var seg: Dictionary = copie["marche"]["segment"]
		for k: String in (c[2] as Dictionary):
			if k == "ancrage":
				if not (copie["marche"] as Dictionary).has("produits"):
					copie["marche"]["produits"] = {}
				copie["marche"]["produits"]["elf"] = {"ancrages": [c[2][k]]}
			else:
				seg[k] = c[2][k]
		var msgs := controler(meta, copie, EXEMPTIONS["1977"])
		if c[0] == "OK":
			verifier("Contrat amendé : %s, accepté" % c[1], msgs.is_empty(), str(msgs.slice(0, 3)))
			continue
		var trouve := false
		for m: String in msgs:
			if m.begins_with(str(c[0]) + " :"):
				trouve = true
		verifier("Contrat amendé %s (%s) : refusé avec un message clair" % [c[0], c[1]], trouve, str(msgs.slice(0, 3)))


## Contrat v3 (lot 13) : une clé neuve, un cas accepté et un cas refusé (C9) sur le chapitre 1989 réel.
func _cas_v3() -> void:
	print("--- contrat v3 (lot 13) ---")
	var base := _lire_chapitre(RACINE, "1989")
	var meta := {"id": "essai", "debut": "1989-01", "fin": "1993-12"}
	var cas := [
		["OK", "titre.qui bien formé", {"ajouter": {"chapitre": {"titre.qui": "{prenom}, {age} ans, et {proche}"}}}],
		["C9", "titre.qui vide", {"ajouter": {"chapitre": {"titre.qui": ""}}}],
		["C9", "titre.qui de plus de 12 mots", {"ajouter": {"chapitre": {"titre.qui": "un deux trois quatre cinq six sept huit neuf dix onze douze treize"}}}],
		["OK", "rampe_salaire {0,55 ; mois qui suit la fin du chapitre} (la date n'est pas « hors du chapitre »)", {"ajouter": {"chapitre": {"config.rampe_salaire": {"depart": 0.55, "fin": "1994-01"}}}}],
		["C9", "rampe_salaire.depart >= 1", {"ajouter": {"chapitre": {"config.rampe_salaire": {"depart": 1.2, "fin": "1994-01"}}}}],
		["C9", "rampe_salaire.fin avant le début du chapitre", {"ajouter": {"chapitre": {"config.rampe_salaire": {"depart": 0.55, "fin": "1988-01"}}}}],
		["C9", "rampe_salaire.fin deux mois après la fin du chapitre", {"ajouter": {"chapitre": {"config.rampe_salaire": {"depart": 0.55, "fin": "1994-03"}}}}],
		["OK", "a_charge booléen", {"ajouter": {"chapitre": {"config.enfants_initiaux.0.a_charge": false}}}],
		["C9", "a_charge non booléen", {"ajouter": {"chapitre": {"config.enfants_initiaux.0.a_charge": "non"}}}],
		["OK", "rejouer_si_vu + texte_deja_vu", {"ajouter": {"banque": {"presentations.0.rejouer_si_vu": true, "presentations.0.texte_deja_vu": "Déjà vu : on y revient."}}}],
		["C9", "texte_deja_vu sans rejouer_si_vu", {"ajouter": {"banque": {"presentations.0.texte_deja_vu": "Déjà vu : on y revient."}}}],
		["C9", "rejouer_si_vu non booléen", {"ajouter": {"banque": {"presentations.0.rejouer_si_vu": "oui"}}}],
		["OK", "vitrine : serie = produit de marché du monde (or)", {"ajouter": {"vitrine": {"etapes.0.serie": "or"}}}],
		["C9", "vitrine : serie inconnue", {"ajouter": {"vitrine": {"etapes.0.serie": "fantome"}}}],
		["OK", "krach sans mois_un_an_apres, avec sans_suite", {"retirer": {"krach": ["mois_un_an_apres", "un_an_apres"]}, "ajouter": {"krach": {"sans_suite": {"titre": "LA CRISE ?", "texte": "Votre partie s'arrête au creux."}}}}],
		["C9", "krach sans mois_un_an_apres ET sans sans_suite", {"retirer": {"krach": ["mois_un_an_apres", "un_an_apres"]}}],
		["C9", "sans_suite avec un mois_un_an_apres", {"ajouter": {"krach": {"sans_suite": {"titre": "LA CRISE ?", "texte": "Votre partie s'arrête au creux."}}}}],
		["C9", "sans_suite incomplet", {"retirer": {"krach": ["mois_un_an_apres", "un_an_apres"]}, "ajouter": {"krach": {"sans_suite": {"titre": "LA CRISE ?"}}}}],
		["OK", "type de vie une_fois booléen", {"ajouter": {"evenements_vie": {"types.licenciement.une_fois": true}}}],
		["C9", "une_fois non booléen", {"ajouter": {"evenements_vie": {"types.licenciement.une_fois": 1}}}],
		["OK", "titres.golden_boy_eteint et rue kiosque « sobre » permis", {"ajouter": {"titres": {"parametres.golden_boy_eteint": true}, "rue": {"kiosque.0.sobre": true}}}],
	]
	for c: Array in cas:
		var copie: Dictionary = {}
		for nom: String in base:
			copie[nom] = (base[nom] as Dictionary).duplicate(true)
		for nom: String in (c[2].get("retirer", {}) as Dictionary):
			for cle: String in c[2]["retirer"][nom]:
				(copie[nom] as Dictionary).erase(cle)
		_appliquer(copie, c[2])
		var msgs := controler(meta, copie, EXEMPTIONS["1989"])
		var hors_c3 := msgs.filter(func(m: String) -> bool: return not m.begins_with("C3 :"))
		if c[0] == "OK":
			verifier("Contrat v3 : %s, accepté" % c[1], hors_c3.is_empty(), str(hors_c3.slice(0, 3)))
			continue
		var trouve := hors_c3.any(func(m: String) -> bool: return m.begins_with(str(c[0]) + " :"))
		verifier("Contrat v3 %s (%s) : refusé avec un message clair" % [c[0], c[1]], trouve, str(hors_c3.slice(0, 3)))