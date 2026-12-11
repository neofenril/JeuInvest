class_name Produits
extends RefCounted
## Produits d'épargne de la démo V2 (11 §1.7) : PEL, emprunt d'État 10 ans, assurance-vie fonds en francs.
## Fonctions statiques qui agissent sur un portefeuille d'une partie (aucun nœud). Montants en euros.
## Simplifications (bulles « Simplifié » des fiches) : prime du PEL comprise dans le taux, clôture avant 4 ans
## au taux du CEL ; emprunt revendu au prix d'achat plus les intérêts courus (A13) ; assurance-vie : intérêts
## crédités au 31/12, rachat imposé sur la part de gains selon l'âge du contrat (A42).

const EPS := 0.005


static var _params_src: Dictionary = {}
static var _params_cache: Dictionary = {}


## Paramètres datés des produits (pel, av, succession, emprunt, pea, scpi…) : les `parametres` de chaque entrée du
## catalogue (data/produits.json), exposés sous leur clé. Même dictionnaire à chaque appel tant que le catalogue ne change pas.
static func params() -> Dictionary:
	var cat := Donnees.charger("produits")
	if cat != _params_src or _params_cache.is_empty():
		_params_src = cat
		_params_cache = {}
		for id in cat:
			var p: Variant = cat[id]
			if p is Dictionary and (p as Dictionary).has("parametres"):
				for k in (p as Dictionary)["parametres"]:
					_params_cache[k] = (p as Dictionary)["parametres"][k]
	return _params_cache


## Valeur datée d'une liste [[AAAA-MM, texte], …] à la date a : le dernier texte dont la date est passée ; avant la première date, le premier.
static func _datee(liste: Array, a: int) -> String:
	var res := str(liste[0][1])
	for x in liste:
		if Dates.lire(str(x[0])) <= a:
			res = str(x[1])
	return res


## Champ de présentation d'un produit (« nom » ou « court ») : le catalogue (clé datée « noms » / « courts », ou le champ lui-même
## en chaîne ou en liste datée), sinon la fiche du produit dans la période de marché ; sinon `defaut`.
static func _champ(id: String, cle: String, a: int, defaut: String) -> String:
	var cat := Donnees.produit(id)
	var n: Variant = cat.get(cle + "s", null)   # noms / courts : liste datée qui laisse « nom » / « court » en chaîne (lecture par l'interface avant le lot 12)
	if n == null:
		n = cat.get(cle, null)
	if n == null:
		for pr: Dictionary in Donnees.charger("periode_p1").get("produits", []):
			if str(pr.get("id", "")) == id:
				n = pr.get(cle, null)
	if n is Array and not (n as Array).is_empty():
		return _datee(n, a)
	return str(n) if n != null else defaut


## Nom d'un produit à la date a (lot 11 J4) : « nom » chaîne, ou liste datée [[AAAA-MM, nom], …] (le dernier nom dont la date est passée ;
## avant la première date, le premier), ou clé « noms » (lot 12 D7 : « Elf Aquitaine » devient TotalFinaElf en 03/2000, Total en 05/2003).
## Catalogue d'abord, sinon la fiche du produit dans la période de marché ; sinon l'id.
static func nom(id: String, a: int) -> String:
	return _champ(id, "nom", a, id)


## Nom court d'un produit à la date a (même règle que nom ; repli : le nom).
static func court(id: String, a: int) -> String:
	return _champ(id, "court", a, nom(id, a))


## Produit de marché de la période (fiche de periode_p1 : titres, fonds, séries cachées) ; {} s'il n'y en a pas.
static func _fiche_marche(id: String) -> Dictionary:
	for pr: Dictionary in Donnees.charger("periode_p1").get("produits", []):
		if str(pr.get("id", "")) == id:
			return pr
	return {}


## Lot 13 : les titres nommés (elf, loreal, peugeot, saintgobain, bnp) ne sont plus jamais achetables (« fin » 1976-12) ; les tests qui vérifient la
## mécanique d'un titre nommé (dividendes, enveloppes, krach…) lèvent ce verrou ; le jeu ne le touche jamais.
const TITRES_NOMMES := ["elf", "loreal", "peugeot", "saintgobain", "bnp"]
static var nommes_achetables_pour_test := false


## Le produit peut-il être acheté (ou présenté) à la date a (lot 12 S2) ? Faux après son « fin » (catalogue ou fiche de marché ; un titre
## détenu reste coté et se vend), et faux pour une série cachée (« cache », marche.json : coté seulement pour Jean-Mi).
static func achetable(id: String, a: int) -> bool:
	var cat := Donnees.produit(id)
	var fiche := _fiche_marche(id)
	if bool(cat.get("cache", false)) or bool(fiche.get("cache", false)):
		return false
	if nommes_achetables_pour_test and TITRES_NOMMES.has(id):
		return true
	var fin: String = str(cat.get("fin", fiche.get("fin", "")))
	return fin == "" or a <= Dates.lire(fin)


## L'or (famille « or » du catalogue) : ni action ni SICAV pour le krach, les titres et les versements (lot 12 G1, G2).
static func est_or(id: String) -> bool:
	return str(Donnees.produit(id).get("famille", "")) == "or"


## Série cachée (cotée mais absente du catalogue, du carnet et des présentations) ?
static func cache(id: String) -> bool:
	return bool(Donnees.produit(id).get("cache", false)) or bool(_fiche_marche(id).get("cache", false))

static func f(francs: float) -> float:
	return francs / Format.TAUX_EURO


# =====================================================================
# Taux datés
# =====================================================================

## Taux du PEL ouvert à la date a : [taux prime comprise, taux hors prime] (%).
static func taux_pel(a: int) -> Array:
	var v: Variant = Donnees.en_vigueur(params()["pel"]["taux"], a)
	if v == null:
		v = params()["pel"]["taux"][0]
	return [float(v[1]), float(v[2])]


## Taux net du fonds en francs crédité pour l'année (%).
static func taux_av(annee: int) -> float:
	var t: Dictionary = params()["av"]["taux"]
	if t.has(str(annee)):
		return float(t[str(annee)])
	var cles := t.keys()
	cles.sort()
	return float(t[cles[0]]) if annee < int(cles[0]) else float(t[cles[cles.size() - 1]])


## Taux de l'emprunt d'État 10 ans acheté l'année donnée (taux long, series.json).
static func taux_emprunt(annee: int) -> float:
	return float(Donnees.series()["annuel"][str(annee)][2])


## Prélèvement (%) sur les gains d'un rachat d'assurance-vie pour un contrat de « age » mois.
static func taux_rachat_av(age: int, ouverture_ab := -1) -> float:
	var t := 0.0
	for x in table_rachat_av(ouverture_ab):
		if age >= int(x[0]):
			t = float(x[1])
	return t


## Table de rachat applicable : celle des contrats ouverts depuis le 01/01/1990 (8 ans, produits.json > av.parametres.av.rachat_1990)
## quand la date d'ouverture est connue et postérieure, sinon celle des contrats 1983-1989.
static func table_rachat_av(ouverture_ab := -1) -> Array:
	var av: Dictionary = params()["av"]
	if ouverture_ab >= 0 and av.has("rachat_avant_1983") and ouverture_ab < Dates.lire(str(av.get("rachat_avant_1983_depuis", "1983-01"))):
		return av["rachat_avant_1983"]   # lot 13 : contrats d'avant 1983, gains exonérés
	if ouverture_ab >= 0 and av.has("rachat_1990") and ouverture_ab >= Dates.lire(str(av.get("rachat_1990_depuis", "1990-01"))):
		return av["rachat_1990"]
	return av["rachat"]


# =====================================================================
# PEL
# =====================================================================

## Un montant en francs de la règle du PEL (300 F par mois…), ramené à la rampe de salaire d'un départ 1977 (coefficient 0,55 → 1,00
## de 01/1977 à 01/1984), arrondi à 10 F ; coefficient 1,0 (tout départ de 1984 et après, ou sans partie) : la valeur exacte.
static func suivre_rampe(valeur_f: float, e: EtatPartie) -> float:
	if e == null:
		return valeur_f
	var c := e.coef_salaire()
	return valeur_f if c >= 1.0 else maxf(10.0, roundf(valeur_f * c / 10.0) * 10.0)


static func ouvrir_pel(e: EtatPartie, w: Portefeuille, depot: float, mensuel: float) -> Dictionary:
	var p: Dictionary = params()["pel"]
	var a := e.ab_courant()
	var mini_f := suivre_rampe(float(p["mensuel_min_F"]), e)
	if not w.pel.is_empty():
		return {"ok": false, "msg": "Vous avez déjà un PEL."}
	if depot < f(mini_f) - EPS:
		return {"ok": false, "msg": "Un PEL s'ouvre avec %s au moins." % Format.montant(f(mini_f), a)}
	if depot > w.cc + EPS:
		return {"ok": false, "msg": "Le compte courant ne suffit pas."}
	var t := taux_pel(a)
	w.cc -= depot
	w.pel = {"ouvert_m": e.m, "taux": t[0], "taux_hp": t[1], "mensuel": maxf(mensuel, f(mini_f)),
		"solde": depot, "verse": depot, "interets": 0.0, "courus": 0.0, "verse_annee": depot}
	return {"ok": true, "montant": depot}


static func verser_pel(e: EtatPartie, w: Portefeuille, montant: float) -> Dictionary:
	if w.pel.is_empty():
		return {"ok": false, "msg": "Pas de PEL ouvert."}
	var plaf := f(float(params()["pel"]["plafond_F"]))
	montant = minf(montant, maxf(0.0, plaf - float(w.pel["verse"])))
	if montant <= EPS:
		return {"ok": false, "msg": "Indiquez un montant."}
	if montant > w.cc + EPS:
		return {"ok": false, "msg": "Le compte courant ne suffit pas."}
	w.cc -= montant
	w.pel["solde"] = float(w.pel["solde"]) + montant
	w.pel["verse"] = float(w.pel["verse"]) + montant
	w.pel["verse_annee"] = float(w.pel.get("verse_annee", 0.0)) + montant
	return {"ok": true, "montant": montant}


## Clôture : avant 4 ans, les intérêts sont recalculés au taux réduit (sans prime).
static func devis_cloture_pel(e: EtatPartie, w: Portefeuille) -> Dictionary:
	if w.pel.is_empty():
		return {"ok": false, "msg": "Pas de PEL ouvert."}
	var p: Dictionary = params()["pel"]
	var age := e.m - int(w.pel["ouvert_m"])
	var interets := float(w.pel["interets"]) + float(w.pel["courus"])
	var anticipee := age < int(p["duree_mois"])
	var garde := interets
	if anticipee:
		garde = interets * float(p["taux_cloture_anticipee"]) / float(w.pel["taux"])
	var recu := float(w.pel["verse"]) + garde
	return {"ok": true, "recu": recu, "penalite": interets - garde, "anticipee": anticipee, "age": age,
		"echeance_ab": e.ab_de(int(w.pel["ouvert_m"]) + int(p["duree_mois"]))}


static func cloturer_pel(e: EtatPartie, w: Portefeuille) -> Dictionary:
	var d := devis_cloture_pel(e, w)
	if not d["ok"]:
		return d
	w.cc += float(d["recu"])
	w.pel = {}
	return d


# =====================================================================
# Emprunt d'État
# =====================================================================

static func acheter_emprunt(e: EtatPartie, w: Portefeuille, montant: float) -> Dictionary:
	if montant <= EPS:
		return {"ok": false, "msg": "Indiquez un montant."}
	if montant > w.cc + EPS:
		return {"ok": false, "msg": "Le compte courant ne suffit pas."}
	var t := taux_emprunt(Dates.annee(e.ab_courant()))
	w.cc -= montant
	w.emprunts.append({"m": e.m, "taux": t, "nominal": montant})
	return {"ok": true, "montant": montant, "taux": t}


## Revente (au prix d'achat) d'un montant de nominal, des tranches les plus anciennes aux plus récentes,
## avec les intérêts courus depuis le dernier coupon, imposés comme le coupon.
static func devis_vente_emprunt(e: EtatPartie, w: Portefeuille, montant: float, tout := false) -> Dictionary:
	var total := w.valeur_emprunts()
	if total <= EPS:
		return {"ok": false, "msg": "Vous n'avez pas d'emprunt d'État."}
	var reste := total if tout else minf(maxf(0.0, montant), total)
	if reste <= EPS:
		return {"ok": false, "msg": "Indiquez un montant."}
	var taux_impot := float(params()["emprunt"]["impot_coupons"]) / 100.0
	var couru := 0.0
	var parts := []
	for t in w.emprunts:
		if reste <= EPS:
			break
		var part := minf(reste, float(t["nominal"]))
		var mois := (e.m - int(t["m"])) % 12
		couru += part * float(t["taux"]) / 100.0 * mois / 12.0
		parts.append(part)
		reste -= part
	var nominal := total if tout else minf(maxf(0.0, montant), total)
	var impot := couru * taux_impot
	return {"ok": true, "nominal": nominal, "couru": couru, "impot": impot, "recu": nominal + couru - impot, "parts": parts}


static func vendre_emprunt(e: EtatPartie, w: Portefeuille, montant: float, tout := false) -> Dictionary:
	var d := devis_vente_emprunt(e, w, montant, tout)
	if not d["ok"]:
		return d
	var parts: Array = d["parts"]
	for i in parts.size():
		w.emprunts[i]["nominal"] = float(w.emprunts[i]["nominal"]) - float(parts[i])
	w.emprunts = w.emprunts.filter(func(t: Dictionary) -> bool: return float(t["nominal"]) > EPS)
	w.cc += float(d["recu"])
	w.impots += float(d["impot"])
	return d


# =====================================================================
# Assurance-vie (fonds en francs)
# =====================================================================

static func verser_av(e: EtatPartie, w: Portefeuille, montant: float) -> Dictionary:
	if montant <= EPS:
		return {"ok": false, "msg": "Indiquez un montant."}
	if montant > w.cc + EPS:
		return {"ok": false, "msg": "Le compte courant ne suffit pas."}
	var frais := montant * float(params()["av"]["entree"]) / 100.0
	if w.av.is_empty():
		w.av = {"ouvert_m": e.m, "valeur": 0.0, "courus": 0.0, "primes": 0.0, "ombre": 0.0, "ombre_courus": 0.0}
	w.cc -= montant
	w.av["valeur"] = float(w.av["valeur"]) + montant - frais
	w.av["primes"] = float(w.av["primes"]) + montant
	w.av["ombre"] = float(w.av["ombre"]) + montant
	w.frais += frais
	return {"ok": true, "montant": montant, "frais": frais, "net": montant - frais}


## Rachat : seule la part de gains du retrait est imposée, au taux de l'âge du contrat (11 §1.7.2).
static func devis_rachat_av(e: EtatPartie, w: Portefeuille, montant: float, tout := false) -> Dictionary:
	if w.av.is_empty():
		return {"ok": false, "msg": "Pas d'assurance-vie."}
	var dispo := float(w.av["valeur"]) + float(w.av["courus"])
	montant = dispo if tout else minf(maxf(0.0, montant), dispo)
	if montant <= EPS:
		return {"ok": false, "msg": "Indiquez un montant."}
	var age := e.m - int(w.av["ouvert_m"])
	var gains_total := maxf(0.0, dispo - float(w.av["primes"]))
	var gains := montant * gains_total / dispo if dispo > 0.0 else 0.0
	var ouv_ab := e.ab_de(int(w.av["ouvert_m"]))
	var table := table_rachat_av(ouv_ab)
	var taux := taux_rachat_av(age, ouv_ab)
	var impot := gains * taux / 100.0
	var exo := 0
	for x in table:
		if float(x[1]) == 0.0:
			exo = int(x[0])
	return {"ok": true, "montant": montant, "dispo": dispo, "gains": gains, "taux": taux, "impot": impot, "recu": montant - impot,
		"age": age, "exoneration_ab": e.ab_de(int(w.av["ouvert_m"]) + exo), "tout": tout or montant >= dispo - EPS}


static func racheter_av(e: EtatPartie, w: Portefeuille, montant: float, tout := false) -> Dictionary:
	var d := devis_rachat_av(e, w, montant, tout)
	if not d["ok"]:
		return d
	var x := float(d["montant"]) / float(d["dispo"])
	var ombre_part := x * (float(w.av["ombre"]) + float(w.av["ombre_courus"]))
	w.ombre_realise += ombre_part - float(d["montant"])
	if d["tout"]:
		w.av = {}
	else:
		for k in ["valeur", "courus", "ombre", "ombre_courus"]:
			w.av[k] = float(w.av[k]) * (1.0 - x)
		w.av["primes"] = maxf(0.0, float(w.av["primes"]) - (float(d["montant"]) - float(d["gains"])))
	w.cc += float(d["recu"])
	w.impots += float(d["impot"])
	return d


# =====================================================================
# Le temps
# =====================================================================

## Fin du mois : intérêts courus du PEL et de l'assurance-vie, crédités au 31/12. Renvoie les intérêts crédités.
static func fin_de_mois(e: EtatPartie, w: Portefeuille) -> float:
	var a := e.ab_courant()
	var decembre := Dates.mois(a) == 12
	var credite := 0.0
	var du_joueur := w == e.joueur
	if not w.pel.is_empty():
		var acquis := float(w.pel["solde"]) * float(w.pel["taux"]) / 100.0 / 12.0
		w.pel["courus"] = float(w.pel["courus"]) + acquis
		if du_joueur:
			e.noter_flux("interets", "pel", acquis, not decembre)
		if decembre:
			var i := float(w.pel["courus"])
			w.pel["solde"] = float(w.pel["solde"]) + i
			w.pel["interets"] = float(w.pel["interets"]) + i
			w.pel["courus"] = 0.0
			credite += i
	if not w.av.is_empty():
		var t := taux_av(Dates.annee(a)) / 100.0 / 12.0
		w.av["courus"] = float(w.av["courus"]) + float(w.av["valeur"]) * t
		if du_joueur:
			e.noter_flux("interets", "av", float(w.av["valeur"]) * t, not decembre)
		w.av["ombre_courus"] = float(w.av["ombre_courus"]) + float(w.av["ombre"]) * t
		if decembre:
			var i2 := float(w.av["courus"])
			w.av["valeur"] = float(w.av["valeur"]) + i2
			w.av["ombre"] = float(w.av["ombre"]) + float(w.av["ombre_courus"])
			w.av["courus"] = 0.0
			w.av["ombre_courus"] = 0.0
			credite += i2
	return credite


## Début du mois : versement automatique du PEL, coupons des emprunts d'État (à la date anniversaire).
## Renvoie les notifications et le total des coupons nets.
static func entree_mois(e: EtatPartie, w: Portefeuille, notifs: Array, avec_notifs: bool) -> float:
	var a := e.ab_courant()
	if not w.pel.is_empty() and int(w.pel["ouvert_m"]) < e.m:
		var v := minf(float(w.pel["mensuel"]), maxf(0.0, f(float(params()["pel"]["plafond_F"])) - float(w.pel["verse"])))
		if v > EPS and w.cc >= v:
			w.cc -= v
			w.pel["solde"] = float(w.pel["solde"]) + v
			w.pel["verse"] = float(w.pel["verse"]) + v
			w.pel["verse_annee"] = float(w.pel.get("verse_annee", 0.0)) + v
			if w == e.joueur and e.banquier_actif():
				Versements.noter(e, "pel", v, 0.0)
		elif v > EPS and avec_notifs:
			notifs.append({"type": "info", "source": "banque", "cls": "neutre", "titre": "Versement du PEL reporté",
				"texte": "Le compte courant ne suffisait pas pour le versement de %s ce mois-ci." % Format.entier(v, a)})
	var net_total := 0.0
	var taux_impot := float(params()["emprunt"]["impot_coupons"]) / 100.0
	for t in w.emprunts:
		var age := e.m - int(t["m"])
		if age > 0 and age % 12 == 0:
			var coupon := float(t["nominal"]) * float(t["taux"]) / 100.0
			var impot := coupon * taux_impot
			w.cc += coupon - impot
			w.impots += impot
			net_total += coupon - impot
			if w == e.joueur:
				e.noter_flux("coupon", "emprunt", coupon - impot)
	if net_total > EPS and avec_notifs:
		notifs.append({"type": "coupon", "source": "banque", "cls": "gain", "montant": net_total, "titre": "Coupon de l'emprunt d'État",
			"texte": "L'État vous verse les intérêts de l'année, après 16 %% d'impôt : %s sur votre compte courant." % Format.montant(net_total, a, false, true)})
	return net_total
