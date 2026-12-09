extends SceneTree
## Lot 11, S5 : contrat de chapitre v1 (lot_11.md §4, règles C1 à C8).
## - chaque chapitre de l'index (ouvert ou non) respecte le contrat, à ses exemptions documentées près (EXEMPTIONS) ;
## - 8 chapitres d'essai cassés exprès (tests/donnees/contrat/C1.json … C8.json : une correction par règle, appliquée
##   à une copie de 1989) sont refusés avec un message qui nomme la règle ;
## - 1989 est l'exemple normatif (D7) : tout champ que portent 1984 ou 1989 est permis ; un champ inconnu est refusé
##   (les clés commençant par « _ » sont des notes, les identifiants de cartes, de produits, d'années… ne sont pas des champs).
## Toujours lancé, même en niveau branche (tests/niveaux.txt, tests.ps1).

const RACINE := "res://data/chapitres"
const DOSSIER_CAS := "res://tests/donnees/contrat"
const REFERENCES := ["1984", "1989"]   # chapitres qui définissent les champs permis
const OBLIGATOIRES := ["chapitre", "banque", "foyer", "evenements_vie", "projets", "rue", "temoins", "titres", "intro", "vitrine"]
const FACULTATIFS := ["krach", "marche", "catalogue", "profils"]
const CHAMPS_MARCHE := ["segment", "depuis", "jusqua", "graine", "produits", "evenements", "contexte", "ancragesIndice", "moisCrise", "nomsIndice"]
## Date de convention « jamais » (temoins.json : plan sans échéance) : jamais comptée comme une date de chapitre.
const DATE_JAMAIS := "2099-12"
## Dates qui racontent un fait ANTÉRIEUR au chapitre (début du remboursement d'une dette de Jean-Mi) : permises avant le début.
const DATES_PASSEES := ["/jeanmi/plan/remboursement/debut"]
const TYPES_PRODUITS := ["cc", "livret", "pel", "emprunt", "av", "sicav", "action", "pea", "scpi", "message", "canal"]
## Exemptions documentées : « règle » non vérifiée pour ce chapitre (le re-gel de 1984 et le neutre de 1989 les lèvent).
##  1984 : chapitre figé (test_reference_1984) : pas de vitrine.json (C1v : le krach est dans krach.json), prénoms de Gérard et de Sylvie
##  en dur dans les textes, certitudes non portées ;
##  1989 : certitude des présentations de la banque et des événements non portée (cartes et options de projets, oui).
const EXEMPTIONS := {"1984": ["C1v", "C5", "C6"], "1989": ["C6p"]}
## Jetons remplis par Gabarits (genre, prénoms) et par le moteur (Format.gabarit) : toute autre accolade serait une faute de frappe.
const JETONS := ["prenom", "prenoms", "proche", "conjoint", "de_proche", "de_conjoint", "e", "il", "elle", "civilite", "le", "la", "e_p", "il_p", "le_p", "civilite_p",
	"Prenom", "Proche", "Conjoint", "Le", "La", "Il", "Elle", "Civilite", "De_proche", "De_conjoint",
	"prix_a", "prix_b", "montant", "vf", "taux", "annee", "x", "echeance", "court", "mois", "disponible", "manque", "dans", "replique",
	"nom", "net", "ecart", "produit", "frais", "impot", "courtage", "promesse", "rendu", "prete", "indice", "indice_avant", "variation", "levier",
	"couverture", "position", "baisse", "perte", "dette", "m", "courtage_m", "pct_courtage", "av_montant", "droits", "succ_net", "prix_revente",
	"decote", "salaire", "depart", "date", "DATE", "taux_av", "taux_livret", "interets_cc", "cc", "inflation", "plafond", "taux_pel", "v", "fv_pel",
	"taux_emprunt", "coupon", "coupon_net", "annee10", "enfants", "produit_fixe", "taux_fixe", "detail", "noms", "n", "e_pct", "frais_v", "frais_an",
	"total", "debut", "recu", "base", "ancien", "nouveau", "depuis", "interets", "frais_annee", "frais_total", "dividendes", "annees", "cout", "titre",
	"pct_a", "pct_brut", "pct_conge", "poste", "formation", "mise", "m_action", "m_sicav", "frais_m", "nb_sg", "m_sg", "taux_pel_detail", "m_emprunt",
	"annee_d04", "v12", "pct", "duree", "prix_F", "jusqua", "fin", "scpi", "prix", "loyer", "parts", "rebond", "ecart_pct", "euros"]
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
	_cas_casses()
	_cas_internes()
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
	# C1 fichiers, JSON, champs inconnus
	var requis: Array = OBLIGATOIRES.duplicate()
	if debut > Dates.ab(1993, 12):
		requis.append("marche")
	if exemptions.has("C1v"):
		requis.erase("vitrine")
	for nom: String in requis:
		if not fichiers.has(nom):
			msgs.append("C1 : fichier obligatoire absent : %s.json" % nom)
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
	# C8 ouvert
	if not d.has("chapitre") or not (d["chapitre"] as Dictionary).has("ouvert") or not ((d["chapitre"] as Dictionary)["ouvert"] is bool):
		msgs.append("C8 : chapitre.json doit porter « ouvert » (booléen)")
	# C2 dates
	for nom: String in d:
		if nom == "marche":
			continue   # segment et ancrages : voir ci-dessous et C3
		var hors: Array = []
		_dates(d[nom], debut, fin, nom, "", hors)
		for h: String in hors:
			msgs.append("C2 : date hors du chapitre : " + h)
	if d.has("marche"):
		var seg: Dictionary = (d["marche"] as Dictionary).get("segment", {})
		if seg.is_empty():
			msgs.append("C2 : marche.json sans « segment »")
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
	msgs.append_array(_ids(meta, d, debut))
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
	for pid: String in marche.get("produits", {}):
		for a: Array in (marche["produits"][pid] as Dictionary).get("ancrages", []):
			if Dates.lire(str(a[0])) < depuis:
				msgs.append("C3 : raccord : l'ancrage %s de %s précède le segment (%s)" % [str(a[0]), pid, str(seg["depuis"])])
	for a: Array in marche.get("ancragesIndice", []):
		if Dates.lire(str(a[0])) < depuis:
			msgs.append("C3 : raccord : l'ancrage d'indice %s précède le segment (%s)" % [str(a[0]), str(seg["depuis"])])
	if not msgs.is_empty():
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


func _ids(meta: Dictionary, d: Dictionary, debut: int) -> Array:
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
					var fiche: Dictionary = {}
					if d.has("catalogue") and (d["catalogue"] as Dictionary).has(pid):
						fiche = d["catalogue"][pid]
					else:
						fiche = _json("res://data/produits.json").get(pid, {})
						if fiche.is_empty():
							for c: Dictionary in _index.get("chapitres", []):
								fiche = _json("%s/%s/catalogue.json" % [RACINE, str(c["id"])]).get(pid, {})
								if not fiche.is_empty():
									break
					if fiche.has("naissance") and p.has("quand") and debut + int(p["quand"]) < Dates.lire(str(fiche["naissance"])):
						msgs.append("C4 : présentation %s : « %s » présenté avant sa naissance (%s)" % [str(p.get("id", "?")), pid, str(fiche["naissance"])])
	# Créneaux : cartes existantes
	if d.has("foyer"):
		var cartes: Dictionary = (d["foyer"] as Dictionary).get("cartes", {})
		for c: Dictionary in (d["foyer"] as Dictionary).get("creneaux", []):
			for cand: String in c.get("candidates", []):
				if not cartes.has(cand):
					msgs.append("C4 : créneau %s : carte « %s » inconnue" % [str(c.get("id", "?")), cand])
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