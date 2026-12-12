extends SceneTree
## Lot 11, S4 (CA-S4) : fragments de chapitre fusionnés par Donnees (catalogue.json, profils.json, marche.json), gestion par
## produit (fonds), ancrages supplémentaires d'un titre existant, cours de 1978 à 1993 inchangés, 20 parties de Christine.
## Jeu d'essai : tests/donnees/fragments (un chapitre « 1994 » ouvert qui porte les trois fragments).

const REEL := "res://data/chapitres"
const ESSAI := "res://tests/donnees/fragments"

## Référence pour 1989-1993 avant tout changement du socle (main b83bfb0) : partie passive de Christine, graines 1 à 20,
## cartes / projets / rue allumés : « patrimoine final (8 décimales) md5 de var_to_str(vers_dict) ».
## Référence recalculée le 2026-12-09 sur lot/11 (intégration) : les valeurs de main b83bfb0 ne tenaient plus pour 3 raisons : (1) K4, K5, T2, T5, H16, T11 retirées
## (le pilote « epargner » acceptait K4 : le revenu et la suite des tirages changent) ; (2) événements de revenu subis tirés dans un flux propre (J2) ; (3) champs d'état
## neufs (frais_par_canal, canaux) : le md5 change même quand le patrimoine est identique (parties 2, 8, 12, 13, 14 et 16 : même patrimoine, md5 différent).
## Recette lot 11 (A1, M2) : md5 recalcules le 2026-12-09, patrimoines identiques (titres des cartes du foyer rendus, centimes retires des textes).
## Recalée le 2026-12-10 (lot 12, accueil) : la file d'accueil remplace le rattrapage de 1989, les présentations changent de mois.
## Recalée le 2026-12-11 (lot 13, générique, re-gel n° 1) : B3 présente « actions » (plus les titres nommés) et la BNP devient une manchette de kiosque (B5 retirée) : seuls les textes de l'historique changent, les patrimoines passifs restent identiques.
## Recalée le 2026-12-11 (fusion de main dans lot/13-generique) : md5 seuls, patrimoines identiques.
## Cette référence garde désormais le moteur (socle et jeu) contre toute dérive involontaire de 1989-1993.
## Lot 12 objectif (O3) : md5 recalculés le 2026-12-09 après la correction du marché 1990-1993 (docs/50 §7 : nouvelles fins de mois, SME en 08/1992, notification 09/1992 dans l'historique) ; patrimoines changés : aucun (les joueurs passifs ne détiennent rien en Bourse).
## Lot 14 (2026-12-12) : md5 recalculés (carnet avec l'or : rang / total des cartes ; actions avant la SICAV), voir docs/lots/reference_1984.md.
## RE-GEL n° 2 du 2026-12-11 (lot 13 vie) : héritage tiré, types de vie du monde : patrimoines et md5 changés (docs/lots/reference_1984.md).
const CHRISTINE := {
	"1": "20272.55304422 ac9e55de78772de30b0d75a308939304",
	"2": "20527.07322324 579d9728edfb67b2a031e970814bfecc",
	"3": "23720.53527392 1a3539adab193ba0a8020e74a9cc0dfc",
	"4": "23373.75588119 265f597653a6fcd55edd0b89a021c889",
	"5": "20740.88023288 b936b8237816da21b8288fdfdf8be7fb",
	"6": "21601.20100721 3f9ab8f9209dd29ca35b5e0e151d7ea9",
	"7": "22290.05763717 ca6a0866997e675e1c78a0bf17e68ddf",
	"8": "20298.86132405 85a9e835d132d530bc85663f3b8cca01",
	"9": "24864.23621383 c1f508d32703de72d3efa1db650caa54",
	"10": "22794.24875625 7c64d5d5c796fc4dbf1347b1ab4cd0ce",
	"11": "22636.91727223 5f2ada42a175ed025eb2abbe803fc877",
	"12": "21388.06584473 b94bb91ada7e127522ecc896ff08440a",
	"13": "22613.31052405 d2dc2a3112baef221d8d2c6479db538d",
	"14": "21265.01633300 ffab385d100233b4ec35ea3273f5a854",
	"15": "23034.94720371 80707472216834cda1bbab586009cd17",
	"16": "22755.35348146 c9636886c353f1612d9906548d979ba7",
	"17": "20894.97865213 41293ff717739cb6058ee5831f759ad2",
	"18": "23023.20797539 5f8fcb00352ae6f739dd761755aef6b9",
	"19": "20346.57801885 abeddf45c8e35571b8dea2c5bef4a7f6",
	"20": "20767.90730614 941993904a7589d76823519bbbf0ab60",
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
	Donnees.restreindre_pour_test(["1984", "1989", "1994"])   # lot 12-F : le « 1994 » du jeu d'essai est ouvert ; les vrais 1994 et 1999 ne comptent pas ici
	Donnees.regler_chapitre("")
	Donnees.vider_cache()
	Marche.vider_cache()


func _reel() -> void:
	Donnees.racine_chapitres = REEL
	Donnees.restreindre_pour_test(["1984", "1989"])   # lot 12-F : ce test mesure le chemin 1984 -> 1993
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
		print("REF Christine g%d : %s" % [g, obtenu])
		if obtenu != str(CHRISTINE[str(g)]):
			ecarts.append("g%d : %s (attendu %s)" % [g, obtenu, CHRISTINE[str(g)]])
	verifier("20 parties de Christine : patrimoine final et état complet identiques à la référence d'avant le lot 11", ecarts.is_empty(), "\n".join(ecarts.slice(0, 3)))
