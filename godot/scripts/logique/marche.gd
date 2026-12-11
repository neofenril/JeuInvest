class_name Marche
extends RefCounted
## Marché d'une période : cours générés de façon déterministe (03 §7.1-7.3), séries datées
## (Livret A, IPC, baguette, impôts, frais, agios). Port de jeu/js/marche.js.
## Tableaux de n_cases cases : case 0 = décembre précédant la période, case m + 1 = cours de fin du mois m.

const ANNEES_PAR_DEFAUT := 15    # fenêtre d'une période sans champ « fin » (periode_*.json)
const SIGMA_NORMAL := 0.045
const SIGMA_CRISE := 0.10

static var _cache: Dictionary = {}
static var _ipc_an: Dictionary = {}

var periode: Dictionary
var n_cases := 181           # cases par série = 12 × nombre d'années + 1 (lu dans la période : champ « fin », sinon 15 ans)
var ab_debut: int        # janvier de la première année
var ab0: int             # décembre précédent (case 0)
var _rng: Hasard              # flux de base de la période
var _flux: Array = []         # [[case de départ, Hasard]] : prolongation (lot 10a) puis segments de chapitre, triés
var _avant: Hasard = null     # lot 13 (P0) : flux du segment « avant » (cases avant le début de la période de base)
var _i_base := 0             # case de décembre précédant la période de base (0 sans segment « avant »)
var indice := PackedFloat64Array()
var prix: Dictionary = {}    # id -> PackedFloat64Array (NAN avant la disponibilité)
var infos: Dictionary = {}   # id -> description du produit


## Marché d'une période, généré une seule fois.
static func pour_periode(id: String) -> Marche:
	if not _cache.has(id):
		_cache[id] = Marche.new(Donnees.periode(id))
	return _cache[id]


static func vider_cache() -> void:
	_cache.clear()


func _init(p: Dictionary) -> void:
	periode = p
	var debut := int(p["debut"])
	var annees := int(p["fin"]) - debut + 1 if p.has("fin") else ANNEES_PAR_DEFAUT
	n_cases = 12 * annees + 1
	ab_debut = Dates.ab(debut, 1)
	ab0 = ab_debut - 1
	_rng = Hasard.new(int(p["graine"]))
	# Prolongation (lot 10a) : les segments qui partent de décembre de extension.depuis - 1 (ou après) tirent dans un
	# flux propre, pour que les cours déjà joués (jusqu'à 1988) ne changent pas quand on ajoute des années.
	var ext: Dictionary = p.get("extension", {})
	if not ext.is_empty():
		_flux.append([Dates.ab(int(ext["depuis"]) - 1, 12) - ab0, Hasard.new(int(ext["graine"]))])
	# Segments de chapitre (lot 11, S4 ; marche.json) : chacun tire dans son propre flux, à partir de décembre qui précède.
	for s: Dictionary in p.get("segments", []):
		if bool(s.get("avant", false)):
			# Lot 13 (S2) : segment placé AVANT la période de base (debut_base) : flux propre, les tirages de la période de base ne bougent pas
			_avant = Hasard.new(int(s["graine"]))
			_i_base = Dates.ab(int(p.get("debut_base", debut)) - 1, 12) - ab0
			continue
		_flux.append([Dates.lire(str(s["depuis"])) - 1 - ab0, Hasard.new(int(s["graine"]))])
	_flux.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	var annuel: Dictionary = Donnees.series()["annuel"]

	# Indice : ancrages durs = clôtures annuelles, puis points mensuels de la période
	var anc := {}
	var annuels := {}
	for y in range(debut - 1, debut + annees):
		if not annuel.has(str(y)):
			continue
		var i := Dates.ab(y, 12) - ab0
		anc[i] = log(float(annuel[str(y)][0]))
		annuels[i] = true
	for a in p.get("ancragesIndice", []):
		var i := Dates.lire(a[0]) - ab0
		if i >= 0 and i < n_cases and not annuels.has(i):
			anc[i] = log(float(a[1]))
	var crise := {}
	for d in p.get("moisCrise", []):
		crise[Dates.lire(d) - ab0] = true
	var sigma_indice := func(i: int) -> float: return SIGMA_CRISE if crise.has(i) else SIGMA_NORMAL
	var log_i := _pont(_trier(anc), sigma_indice)
	indice.resize(n_cases)
	for k in n_cases:
		indice[k] = exp(float(log_i[k]))

	# Actions : ln P = beta × ln I + résidu (pont brownien entre les ancrages propres)
	for pr in p["produits"]:
		infos[pr["id"]] = pr
		if pr["type"] != "action":
			continue
		var beta := float(pr["beta"])
		var pts := {}
		for a in pr["ancrages"]:
			var i := Dates.lire(a[0]) - ab0
			if i >= n_cases:
				continue    # ancrage au-delà de la fenêtre (période tronquée)
			pts[i] = log(Format.vers_euros(float(a[1]), pr.get("devise", "€"))) - beta * float(log_i[i])
		var sig := float(pr["volSpe"]) / sqrt(12.0)
		# flux_propre / cache (lot 12) : tirages dans un flux privé (graine de la période + id), pour ne décaler aucun cours existant
		var prive: Hasard = Hasard.new(int(p["graine"]) + ("flux:" + str(pr["id"])).hash()) if (bool(pr.get("flux_propre", false)) or bool(pr.get("cache", false))) else null
		var sigma_titre := func(_i: int) -> float: return sig
		var resid := _pont(_trier(pts), sigma_titre, prive)
		if pr.has("ancrages_precoces") and not pts.is_empty():
			_pont_precoce(resid, pr, beta, sig, int(_trier(pts)[0][0]))
		var serie := PackedFloat64Array()
		serie.resize(n_cases)
		for k in n_cases:
			serie[k] = NAN if resid[k] == null else exp(beta * float(log_i[k]) + float(resid[k]))
		prix[pr["id"]] = serie
		if p.has("segments") and not pts.is_empty():
			_prolonger(serie, int(_trier(pts).back()[0]), sig, prive)

	# Fonds : VL(m) = VL(m-1) × I(m)/I(m-1) × (1 + d/12) × (1 − f/12)
	for pr in p["produits"]:
		if pr.has("taux_nets"):
			prix[pr["id"]] = _monetaire(pr)   # lot 10a bis : SICAV monétaire (taux courts de l'année, sans aléa)
		elif pr.has("suit"):
			prix[pr["id"]] = _suivi(pr)   # lot 12 S3 : produit qui suit une série du monde (l'or), sans aucun tirage
		elif pr["type"] == "sicav":
			# gestion : le produit de la période, sinon le catalogue, sinon la règle commune (lot 11, S4)
			var gestion := float(pr.get("gestion", Donnees.produit(str(pr["id"])).get("gestion", Donnees.regles()["sicav"]["gestion"])))
			var i_debut := maxi(0, Dates.lire(str(pr["dispo"])) - 1 - ab0) if pr.has("dispo") else _i_base
			prix[pr["id"]] = _fonds(i_debut, Format.vers_euros(float(pr["vl0"]), pr.get("devise", "€")), gestion, annuel)


## Ancrage « précoce » d'un titre (lot 13, actions génériques) : un point de décembre antérieur à la première case de la période (ex. 12/1976,
## 26 F), relié au premier ancrage ordinaire par un pont brownien tiré dans un flux privé DISTINCT (graine + « flux_pre: » + id) : les tirages des ponts
## suivants (1994-2008) ne bougent pas d'un bit. Calculé en mois absolus (la valeur d'un mois ne dépend pas de l'origine de la période : P0 et P1
## donnent les mêmes cours) ; l'indice de l'ancrage est la clôture annuelle de series.json.
func _pont_precoce(resid: Array, pr: Dictionary, beta: float, sig: float, i1: int) -> void:
	var a: Array = (pr["ancrages_precoces"] as Array)[0]
	var ab_p := Dates.lire(str(a[0]))
	var an := Dates.annee(ab_p)
	var indice_p := float(Donnees.series()["annuel"][str(an)][0])
	var x0 := log(Format.vers_euros(float(a[1]), pr.get("devise", "€"))) - beta * log(indice_p)
	var x1: float = resid[i1]
	var n := (i1 + ab0) - ab_p
	if n <= 1:
		return
	var tirage := Hasard.new(int(periode["graine"]) + ("flux_pre:" + str(pr["id"])).hash())
	var w: Array[float] = [0.0]
	for j in range(1, n + 1):
		w.append(w[j - 1] + sig * tirage.student4())
	for j in range(0, n):
		var k := ab_p + j - ab0
		if k < 0 or k >= n_cases:
			continue
		var t := float(j) / n
		resid[k] = x0 if j == 0 else x0 + (x1 - x0) * t + w[j] - t * w[n]

## Pont brownien en log entre des points [[i, x], ...] triés ; cases hors des points = null.
## Hasard du flux qui couvre le pont commençant à la case i0 (flux de base, prolongation de 1993, segments de chapitre).
func _tirage(i0: int) -> Hasard:
	if _avant != null and i0 < _i_base:
		return _avant
	var h := _rng
	for f: Array in _flux:
		if i0 >= int(f[0]):
			h = f[1]
	return h


## Après son dernier ancrage (période prolongée par des segments), un titre suit l'indice (bêta 1) avec son bruit
## propre, tiré dans le flux du segment.
func _prolonger(serie: PackedFloat64Array, derniere: int, sig: float, prive: Hasard = null) -> void:
	if derniere >= n_cases - 1 or is_nan(serie[derniere]):
		return
	for k in range(derniere + 1, n_cases):
		serie[k] = serie[k - 1] * indice[k] / indice[k - 1] * exp(sig * (prive if prive != null else _tirage(k - 1)).student4())


func _pont(points: Array, sigma: Callable, prive: Hasard = null) -> Array:
	var x := []
	x.resize(n_cases)
	if points.size() == 1:   # un seul ancrage (lot 12 : « actions ») : la série part de ce point, sans pont
		x[int(points[0][0])] = points[0][1]
	for p in range(points.size() - 1):
		var i0: int = points[p][0]
		var x0: float = points[p][1]
		var i1: int = points[p + 1][0]
		var x1: float = points[p + 1][1]
		var n := i1 - i0
		var tirage: Hasard = prive if prive != null else _tirage(i0)
		var w: Array[float] = [0.0]
		for j in range(1, n + 1):
			w.append(w[j - 1] + float(sigma.call(i0 + j)) * tirage.student4())
		x[i0] = x0
		for j in range(1, n):
			var t := float(j) / n
			x[i0 + j] = x0 + (x1 - x0) * t + w[j] - t * w[n]
		x[i1] = x1
	return x


func _trier(d: Dictionary) -> Array:
	var cles := d.keys()
	cles.sort()
	var out := []
	for k in cles:
		out.append([int(k), float(d[k])])
	return out


## SICAV monétaire : VL(m) = VL(m-1) × (1 + taux net de l'année / 12), à partir de décembre avant « debut » ; NAN avant.
func _monetaire(pr: Dictionary) -> PackedFloat64Array:
	var vl := PackedFloat64Array()
	vl.resize(n_cases)
	vl.fill(NAN)
	var i0 := Dates.lire(str(pr["debut"])) - 1 - ab0
	if i0 < 0 or i0 >= n_cases:
		return vl
	vl[i0] = Format.vers_euros(float(pr["vl0"]), pr.get("devise", "€"))
	var taux: Dictionary = pr["taux_nets"]
	for i in range(i0 + 1, n_cases):
		var an := str(Dates.annee(ab0 + i))
		var t := float(taux.get(an, taux[str(taux.keys()[taux.size() - 1])])) / 100.0
		vl[i] = vl[i - 1] * (1.0 + t / 12.0)
	return vl


## Produit qui suit une série de series.json (« suit » : « or » → series.json > or, fins d'année en euros par once, et or_mensuel
## facultatif { "AAAA-MM": cours } qui prime) : VL = le cours, interpolé géométriquement entre deux points connus, constant après le
## dernier, NAN avant le premier point et avant « dispo ». Aucun tirage aléatoire : aucune autre série ne bouge (lot 12 S3).
func _suivi(pr: Dictionary) -> PackedFloat64Array:
	var vl := PackedFloat64Array()
	vl.resize(n_cases)
	vl.fill(NAN)
	var cle := str(pr["suit"])
	var series: Dictionary = Donnees.series()
	var pts := {}
	for an: String in (series.get(cle, {}) as Dictionary):
		pts[Dates.ab(int(an), 12) - ab0] = float(series[cle][an])
	for d: String in (series.get(cle + "_mensuel", {}) as Dictionary):
		pts[Dates.lire(d) - ab0] = float(series[cle + "_mensuel"][d])
	if pts.is_empty():
		return vl
	var tri := _trier(pts)
	var i_dispo := maxi(0, Dates.lire(str(pr["dispo"])) - 1 - ab0) if pr.has("dispo") else 0
	for k in n_cases:
		if k < int(tri[0][0]) or k < i_dispo:
			continue
		if k >= int(tri[tri.size() - 1][0]):
			vl[k] = float(tri[tri.size() - 1][1])
			continue
		for p in range(tri.size() - 1):
			var i0: int = tri[p][0]
			var i1: int = tri[p + 1][0]
			if k >= i0 and k <= i1:
				var t := float(k - i0) / float(i1 - i0)
				vl[k] = float(tri[p][1]) * pow(float(tri[p + 1][1]) / float(tri[p][1]), t)
				break
	return vl


func _fonds(debut_i: int, vl_debut: float, gestion: float, annuel: Dictionary) -> PackedFloat64Array:
	var vl := PackedFloat64Array()
	vl.resize(n_cases)
	vl.fill(NAN)
	vl[debut_i] = vl_debut
	for i in range(debut_i - 1, -1, -1) if (_i_base > 0 and debut_i == _i_base) else []:   # lot 13 (P0) : cases avant la base, remontées à partir de la valeur de départ (rien avant sans segment « avant »)
		var d0 := float(annuel[str(Dates.annee(ab0 + i + 1))][1]) / 100.0
		vl[i] = vl[i + 1] / (indice[i + 1] / indice[i] * (1.0 + d0 / 12.0) * (1.0 - gestion / 100.0 / 12.0))
	for i in range(debut_i + 1, n_cases):
		var d := float(annuel[str(Dates.annee(ab0 + i))][1]) / 100.0
		vl[i] = vl[i - 1] * indice[i] / indice[i - 1] * (1.0 + d / 12.0) * (1.0 - gestion / 100.0 / 12.0)
	return vl


# ---------- Accès aux cours ----------

## Cours de fin du mois m (0 = janvier de la première année ; -1 = décembre précédent). NAN si indisponible.
func cours(id: String, m: int) -> float:
	if not prix.has(id):
		return NAN
	var serie: PackedFloat64Array = prix[id]
	return serie[clampi(m + 1, 0, n_cases - 1)]


## Nombre de mois de la fenêtre de marché (180 pour P1).
func nb_mois() -> int:
	return n_cases - 1


func valeur_indice(m: int) -> float:
	return indice[clampi(m + 1, 0, n_cases - 1)]


## Nom de l'indice à la date a (court : « CAC 40 » ; sinon : « le CAC 40 »).
func nom_indice(a: int, court := true) -> String:
	var v: Variant = Donnees.en_vigueur(periode.get("nomsIndice", []), a)
	if v == null:
		return "l'indice"
	return v[1] if court else v[2]


func disponible(id: String, a: int) -> bool:
	if not infos.has(id):
		return false
	var pr: Dictionary = infos[id]
	return not pr.has("dispo") or Dates.lire(pr["dispo"]) <= a


# ---------- Séries datées (statiques) ----------

static func taux_livret(a: int) -> float:
	var v: Variant = Donnees.en_vigueur(Donnees.series()["livretTaux"], a)
	return float(v[1]) if v != null else 0.0


static func plafond_livret(a: int) -> float:
	var v: Variant = Donnees.en_vigueur(Donnees.series()["livretPlafond"], a)
	if v == null:
		return INF
	return Format.vers_euros(float(v[1]), v[2] if v.size() > 2 else "€")


static func rdt_dividende(annee: int) -> float:
	return float(Donnees.series()["annuel"][str(annee)][1])


static func inflation(annee: int) -> float:
	return float(Donnees.series()["inflation"].get(str(annee), 0.0))


## Hausse des prix « sur 12 mois » lisible par l'interface (lot 13, docs/59 §4.2) : le taux d'inflation de l'année de la date a
## (series.json > inflation, moyenne annuelle), en %, comme le relevé de décembre (« les prix ont monté de 13,6 % »).
static func inflation_12_mois(a: int) -> float:
	return inflation(Dates.annee(a))


## IPC annuel, base 100 en 2025 (valeur placée en janvier).
static func ipc_annee(y: int) -> float:
	if _ipc_an.is_empty():
		_ipc_an[2025] = 100.0
		for k in range(2025, 1976, -1):
			_ipc_an[k - 1] = _ipc_an[k] / (1.0 + inflation(k) / 100.0)
		_ipc_an[2026] = 100.0 * (1.0 + inflation(2025) / 100.0)
	return _ipc_an[clampi(y, 1976, 2026)]


## IPC du mois, interpolé géométriquement entre deux janviers.
static func ipc(a: int) -> float:
	var y := Dates.annee(a)
	var f := (Dates.mois(a) - 1) / 12.0
	return ipc_annee(y) * pow(ipc_annee(y + 1) / ipc_annee(y), f)


static func euros_aujourdhui(eur: float, a: int) -> float:
	return eur * 100.0 / ipc(a)


## Prix de la baguette en euros, interpolé linéairement entre les points de janvier.
static func baguette(a: int) -> float:
	var pts: Array = Donnees.series()["baguette"]
	var x := Dates.annee(a) + (Dates.mois(a) - 1) / 12.0
	for i in range(pts.size() - 1):
		var y0 := float(pts[i][0])
		var y1 := float(pts[i + 1][0])
		if x >= y0 and x <= y1:
			var v0 := Format.vers_euros(float(pts[i][1]), pts[i][2] if pts[i].size() > 2 else "€")
			var v1 := Format.vers_euros(float(pts[i + 1][1]), pts[i + 1][2] if pts[i + 1].size() > 2 else "€")
			return v0 + (v1 - v0) * (x - y0) / (y1 - y0)
	var der: Array = pts[pts.size() - 1]
	return Format.vers_euros(float(der[1]), der[2] if der.size() > 2 else "€")


## Taux d'imposition en vigueur : { cto, pea5 }.
static func impot(a: int) -> Dictionary:
	return Donnees.regle_datee(Donnees.regles()["impots"], a)


## Taxe forfaitaire (%) sur le prix de vente de l'or à la date a (regles.json > metaux ; lot 12 S3).
static func taxe_metaux(a: int) -> float:
	return float(Donnees.regle_datee(Donnees.regles()["metaux"], a)["taux"])


## Barème de courtage en vigueur : { taux, min }.
static func frais(a: int) -> Dictionary:
	return Donnees.regle_datee(Donnees.regles()["frais"], a)


## Frais de courtage d'un ordre d'actions : max(minimum, taux × montant).
static func frais_courtage(a: int, brut: float) -> float:
	if brut <= 0.0:
		return 0.0
	var f := frais(a)
	return maxf(float(f["min"]), float(f["taux"]) / 100.0 * brut)


static func taux_agios(a: int) -> float:
	return float(Donnees.regle_datee(Donnees.regles()["agios"], a)["taux"])
