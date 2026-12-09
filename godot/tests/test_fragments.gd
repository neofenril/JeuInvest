extends SceneTree
## Lot 11, S4 (CA-S4) : fragments de chapitre fusionnés par Donnees (catalogue.json, profils.json, marche.json), gestion par
## produit (fonds), ancrages supplémentaires d'un titre existant, cours de 1978 à 1993 inchangés, 20 parties de Christine.
## Jeu d'essai : tests/donnees/fragments (un chapitre « 1994 » ouvert qui porte les trois fragments).

const REEL := "res://data/chapitres"
const ESSAI := "res://tests/donnees/fragments"

## Référence pour 1989-1993 avant tout changement du socle (main b83bfb0) : partie passive de Christine, graines 1 à 20,
## cartes / projets / rue allumés : « patrimoine final (8 décimales) md5 de var_to_str(vers_dict) ».
## Valable tant que le contenu de 1989 est celui du lot 10d (carte K4 présente) : ensuite la référence est celle du jeu (lot 11, J1-J2).
const CHRISTINE := {
	"1": "21677.69026765 e5452ecb201a8fe0d12bd891bfdc93a4",
	"2": "22477.16511261 a91b07a5ec6aff1e0ac94170dd8e46c3",
	"3": "21745.69009288 510ed3f2ed5567896f45c2d1c72055c5",
	"4": "20721.73391949 7d3615fa2533e3b17421d18f32d5f105",
	"5": "19968.40943130 c746e2060960a1dc9a55f1d4327819f0",
	"6": "22547.58790706 50a85471520b337ad6de3e530b76ed82",
	"7": "22000.80128643 1f794610b213fea8bba3302344948b4a",
	"8": "21957.10243114 904f870c9a65f13b750aa5825226667c",
	"9": "23029.82457411 4a4e99f14c2f337da715faf632c62381",
	"10": "21013.66553332 fa05e6d7585b4334e9760728441191af",
	"11": "20596.33054258 4244495142d5363049263611de65cf61",
	"12": "20991.87329338 3692135d9677a99e1f664992faf3170b",
	"13": "23236.44662328 58f76580a308208351eae932298e0819",
	"14": "20755.09536656 53328d19dfa452870948810c538e7397",
	"15": "22448.80536465 cc3c131430ad4b41582f5cdf49901219",
	"16": "21666.89550902 5a2799a9c9366abda02256cd162ffad7",
	"17": "22755.41885906 dc8b72c76d423ab5265eb2a5940e3202",
	"18": "22112.18879073 594afa99f71b9205eeb254a9992efcb2",
	"19": "22190.59101392 6c6eff956a0353ea803a1ddf2aa4db36",
	"20": "22940.70711087 0bd60f51582009f43fc6a362542f566f",
}

var _ok := 0
var _ko := 0


func _initialize() -> void:
	_essai()
	_catalogue()
	_profils()
	_marche()
	_reel()
	_christine()
	print("")
	print("=== test_fragments : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _essai() -> void:
	Donnees.racine_chapitres = ESSAI
	Donnees.regler_chapitre("")
	Donnees.vider_cache()
	Marche.vider_cache()


func _reel() -> void:
	Donnees.racine_chapitres = REEL
	Donnees.regler_chapitre("")
	Donnees.vider_cache()
	Marche.vider_cache()


func _catalogue() -> void:
	print("--- catalogue.json ---")
	var fiche := Banquier.info_produit("zz_essai")
	verifier("Le produit du catalogue d'un chapitre est visible (Banquier.info_produit)", str(fiche.get("nom", "")) == "Produit d'essai" and str(fiche.get("type", "")) == "sicav")
	verifier("Ses paramètres sont exposés par Produits.params()", int(Produits.params().get("essai_k", {}).get("valeur", 0)) == 42)
	verifier("Les produits du monde sont toujours là (livret, sicav, pel)", not Banquier.info_produit("livret").is_empty() and not Banquier.info_produit("sicav").is_empty() and not Banquier.info_produit("pel").is_empty())
	var monde: Dictionary = Donnees.charger("produits")
	var r := Donnees.fusionner_ajouts(monde, [{"source": "essai/catalogue.json", "donnees": {"livret": {"type": "livret"}, "zz_neuf": {"type": "sicav"}}}])
	verifier("Un id en double est signalé (« livret »), jamais écrasé ; l'id neuf est ajouté",
		(r["doublons"] as Array).size() == 1 and "livret" in str((r["doublons"] as Array)[0]) and (r["dict"] as Dictionary).has("zz_neuf") and (r["dict"]["livret"] as Dictionary).has("nom"), str(r["doublons"]))
	var r2 := Donnees.fusionner_ajouts(monde, [{"source": "a", "donnees": {"zz_a": {}}}, {"source": "b", "donnees": {"zz_a": {}}}])
	verifier("Un id en double entre deux chapitres est signalé aussi", (r2["doublons"] as Array).size() == 1 and "b" in str((r2["doublons"] as Array)[0]))


func _profils() -> void:
	print("--- profils.json ---")
	var p: Dictionary = Donnees.salaires()["profils"]
	verifier("Le profil d'un chapitre s'ajoute à ceux du monde", p.has("zz_profil") and p.has("technicien") and p.has("christine"))


func _marche() -> void:
	print("--- marche.json (segment) ---")
	var mk := Marche.pour_periode("P1")
	verifier("La fenêtre s'étend à la fin du segment : 17 ans (1978-1994), 205 cases", mk.n_cases == 205 and mk.nb_mois() == 204, "%d cases" % mk.n_cases)
	verifier("Le segment est déclaré dans la période (graine 4242)", (mk.periode.get("segments", []) as Array).size() == 1 and int(mk.periode["segments"][0]["graine"]) == 4242)
	var m_dec := Dates.lire("1994-12") - mk.ab_debut
	var m_mar := Dates.lire("1994-03") - mk.ab_debut
	var elf := mk.cours("elf", m_dec)
	verifier("Un ancrage ajouté à un titre existant est atteint (Elf 12/1994 = 450 F)", absf(elf - 450.0 / Format.TAUX_EURO) < 0.001, str(elf))
	var za := mk.cours("zz_action", m_mar)
	var zb := mk.cours("zz_action", m_dec)
	verifier("Un titre neuf suit ses ancrages (100 F en 03/1994, 120 F en 12/1994) et n'existe pas avant sa mise en vente",
		absf(za - 100.0 / Format.TAUX_EURO) < 0.001 and absf(zb - 120.0 / Format.TAUX_EURO) < 0.001 and is_nan(mk.cours("zz_action", m_mar - 1)))
	# Fonds : gestion propre au produit
	var f3 := mk.cours("zz_fonds", m_dec)
	var f0 := mk.cours("zz_fonds0", m_dec)
	var rapport := f3 / f0
	var attendu := pow(1.0 - 0.003 / 12.0, 12.0)
	verifier("Fonds à 0,3 % de gestion : suit celui sans gestion moins 0,3 %/an (écart < 0,05 point sur 12 mois)", absf(rapport - attendu) < 0.0005, "%.5f contre %.5f" % [rapport, attendu])
	var sicav_m := mk.cours("sicav", Dates.lire("1993-12") - mk.ab_debut)
	verifier("La SICAV existante garde la gestion de regles.json (1,5 %) : valeur positive et finie en 12/1993", sicav_m > 0.0 and not is_nan(sicav_m))
	var contexte: Array = mk.periode.get("contexte", [])
	var trouve := false
	for c: Dictionary in contexte:
		if str(c.get("titre", "")) == "Essai":
			trouve = true
	verifier("Le contexte du segment s'ajoute à celui de la période", trouve)
	var identiques := true
	_reel()
	var mk_reel := Marche.pour_periode("P1")
	_essai()
	var mk2 := Marche.pour_periode("P1")
	for k in range(0, 193):
		if mk2.indice[k] != mk_reel.indice[k]:
			identiques = false
	for id: String in mk_reel.prix:
		for k in range(0, 193):
			var a: float = (mk2.prix[id] as PackedFloat64Array)[k]
			var b: float = (mk_reel.prix[id] as PackedFloat64Array)[k]
			if not (is_nan(a) and is_nan(b)) and a != b:
				identiques = false
	verifier("Les cours de 1978 à 1993 (indice et titres) restent identiques au bit avec le segment de 1994", identiques)


func _christine() -> void:
	print("--- Christine, 20 parties (1989-1993) ---")
	var foyer := Donnees.charger_dans("1989", "foyer")
	if not (foyer.get("cartes", {}) as Dictionary).has("K4"):
		print("--  Référence non applicable : le contenu de 1989 a changé (carte K4 retirée, lot 11 J1) ; voir test_revenus_subis pour la nouvelle référence.")
		return
	StrategieTest.politique_cartes = "epargner"
	var ecarts: Array = []
	for g in range(1, 21):
		var c := Donnees.config_chapitre("1989", g)
		c["banquier"] = true
		c["cartes"] = true
		c["projets"] = true
		c["rue"] = true
		var e := EtatPartie.new()
		e.demarrer(c)
		var garde := 0
		while e.fin == "" and garde < 400:
			garde += 1
			StrategieTest.jouer_mois(e, false)
			var n := 0
			while not e.modale.is_empty() and n < 6:
				n += 1
				e.resolution_auto()
			e.avancer()
		var obtenu := "%.8f %s" % [e.patrimoine(e.joueur), var_to_str(e.vers_dict()).md5_text()]
		if obtenu != str(CHRISTINE[str(g)]):
			ecarts.append("g%d : %s (attendu %s)" % [g, obtenu, CHRISTINE[str(g)]])
	verifier("20 parties de Christine : patrimoine final et état complet identiques à la référence d'avant le lot 11", ecarts.is_empty(), "\n".join(ecarts.slice(0, 3)))