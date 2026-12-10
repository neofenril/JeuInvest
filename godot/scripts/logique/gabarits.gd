class_name Gabarits
extends RefCounted
## Textes sans genre ni prénom en dur (lot 10a, M9 ; lot_10a.md §1 bis). Un seul rendu pour tout le jeu :
## Gabarits.rendre(texte, contexte) ; le contexte vient de Gabarits.contexte(etat) ou de Gabarits.profil(...).
## Le genre vient du PROFIL (sexe du joueur, sexe du proche), jamais du prénom. Logique pure, sans nœud.
##
## Jetons (la casse de la première lettre est conservée : {Proche} -> « Sylvie », {Elle} -> « Elle ») :
##   {prenom}        prénom du joueur                       {prenoms}   prénoms des enfants, joints par « et »
##   {age}           âge du joueur au départ de la partie (lot 13 : titre.qui = « {prenom}, {age} ans, et {proche} »)
##   {proche}        prénom du proche (conjoint ou ami)     {conjoint}  idem (alias lisible pour un couple)
##   {de_proche}     « de Sylvie » / « d'Odette » (élision) {de_conjoint} idem
##   {e} {il} {le} {civilite}  JOUEUR : e muet (« ravi{e} »), il / elle, le / la, Monsieur / Madame
##   {e_p} {il_p} {le_p} {civilite_p}  PROCHE (suffixe _p) : mêmes accords selon le sexe du proche
##   (pas de {elle} : ambigu quand le proche est un homme ; décision du chef de projet, 19/11)
## Les autres jetons du jeu ({montant}, {taux}, …) sont laissés tels quels : Format.gabarit les remplit ensuite.
## Un jeton inconnu reste intact (le test de chaque chapitre repère tout « {x} » résiduel).

const VOYELLES := "aeiouyâàäéèêëîïôöûùüœAEIOUYÂÀÄÉÈÊËÎÏÔÖÛÙÜŒHh"


## Profil de rendu : joueur {prenom, sexe "h"|"f"}, proche {prenom, sexe, lien "conjoint"|"ami"} (ou {}), prénoms des enfants.
static func profil(joueur: Dictionary, proche: Dictionary = {}, enfants: Array = []) -> Dictionary:
	return {"joueur": {"prenom": str(joueur.get("prenom", "")), "sexe": _sexe(joueur.get("sexe", "h")), "age": int(joueur.get("age", 0))},
		"proche": proche.duplicate(true), "enfants": enfants.duplicate()}


static func _sexe(s: Variant) -> String:
	return "f" if str(s).to_lower() in ["f", "femme", "feminin", "féminin"] else "h"


## Contexte d'une partie. Joueur : sexe de la config (« sexe »), sinon du profil (« sexe » ou « feminin »), sinon homme.
## Proche : config / profil « proche » {prenom, sexe, lien}, à défaut la conjointe de la banque (prénom du chapitre) de
## sexe opposé à celui du joueur (le conjoint change de genre avec le joueur).
static func contexte(e: EtatPartie) -> Dictionary:
	var prof: Dictionary = e.sal["profils"].get(e.profil, {})
	var sexe: Variant = e.config_depart.get("sexe", prof.get("sexe", "f" if bool(prof.get("feminin", false)) else "h"))
	var proche: Dictionary = e.config_depart.get("proche", prof.get("proche", {}))
	if proche.is_empty():
		var nom := str(Banquier.donnees().get("conjointe", ""))
		if nom != "":
			proche = {"prenom": nom, "sexe": "h" if _sexe(sexe) == "f" else "f", "lien": "conjoint"}
	var enfants := []
	for x: Dictionary in e.config_depart.get("enfants_initiaux", []):
		enfants.append(str(x["prenom"]))
	for ev in e.calendrier:
		if ev["type"] == "naissance" and ev.get("declenche", false):
			enfants.append_array(ev.get("prenoms", []))
	return profil({"prenom": e.prenom(), "sexe": sexe, "age": int(e.config_depart.get("age", int(prof.get("age", 0)) + e.m_depart / 12))}, proche, enfants)   # sans « age » dans la config : âge du profil en janvier de la période + années écoulées au départ


## Contexte d'un chapitre SANS partie (écran de départ) : prénom, sexe et âge du profil du chapitre, proche du profil, de la config ou
## conjointe de la banque du chapitre. Sert à rendre chapitre.json > titre > qui (lot 13, M-UX).
static func contexte_chapitre(id: String) -> Dictionary:
	var conf: Dictionary = Donnees.infos_chapitre(id).get("config", {})
	var prof: Dictionary = Donnees.salaires()["profils"].get(str(conf.get("profil", "")), {})
	var sexe: Variant = conf.get("sexe", prof.get("sexe", "f" if bool(prof.get("feminin", false)) else "h"))
	var pn: Dictionary = prof.get("prenoms", {})
	var prenom := str(conf.get("prenom", pn.get(str(conf.get("periode", "P1")), pn.get("P1", ""))))
	var proche: Dictionary = conf.get("proche", prof.get("proche", {}))
	if proche.is_empty():
		var nom := str(Donnees.charger_dans(id, "banque").get("conjointe", ""))
		if nom != "":
			proche = {"prenom": nom, "sexe": "h" if _sexe(sexe) == "f" else "f", "lien": "conjoint"}
	var debut_per := int(Donnees.periode(str(conf.get("periode", "P1"))).get("debut", 1978))
	var age := int(conf["age"]) if conf.has("age") else int(prof.get("age", 0)) + Dates.annee(Dates.lire(str(conf.get("debut", "%d-01" % debut_per)))) - debut_per
	return profil({"prenom": prenom, "sexe": sexe, "age": age}, proche, [])


## Ligne « qui l'on joue » d'un chapitre (chapitre.json > titre > qui, rendue) ; "" si le chapitre n'en porte pas (ligne masquée).
static func titre_qui(id: String) -> String:
	var q := str(Donnees.infos_chapitre(id).get("titre", {}).get("qui", ""))
	return rendre(q, contexte_chapitre(id)) if q != "" else ""


static func _elision(prenom: String) -> String:
	if prenom == "":
		return ""
	return ("d'" if VOYELLES.contains(prenom.left(1)) else "de ") + prenom


static func _maj(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1) if s != "" else s


## Remplace les jetons de genre et de prénom ; renvoie le texte (les jetons étrangers restent intacts).
static func rendre(texte: String, ctx: Dictionary) -> String:
	if not texte.contains("{"):
		return texte
	var j: Dictionary = ctx.get("joueur", {})
	var p: Dictionary = ctx.get("proche", {})
	var h := _sexe(j.get("sexe", "h")) == "h"
	var ph := _sexe(p.get("sexe", "f")) == "h"
	var pp := str(p.get("prenom", ""))
	var valeurs := {
		"prenom": str(j.get("prenom", "")), "prenoms": " et ".join(PackedStringArray(ctx.get("enfants", []))), "age": str(j.get("age", "")),
		"proche": pp, "conjoint": pp, "de_proche": _elision(pp), "de_conjoint": _elision(pp),
		"e": "" if h else "e", "il": "il" if h else "elle", "civilite": "Monsieur" if h else "Madame", "le": "le" if h else "la",
		"e_p": "" if ph else "e", "il_p": "il" if ph else "elle", "civilite_p": "Monsieur" if ph else "Madame", "le_p": "le" if ph else "la",
	}
	var sortie := texte
	for cle: String in valeurs:
		sortie = sortie.replace("{" + cle + "}", str(valeurs[cle]))
		var maj := _maj(cle)
		if maj != cle:
			sortie = sortie.replace("{" + maj + "}", _maj(str(valeurs[cle])))
	return sortie


## Jetons de genre ou de prénom restants dans un texte déjà rendu (contrôle des chapitres) : [«{proche}», …].
static func residuels(texte: String) -> Array:
	var out := []
	var rx := RegEx.create_from_string("\\{[A-Za-zÀ-ÿ_]+\\}")
	for m in rx.search_all(texte):
		out.append(m.get_string())
	return out
