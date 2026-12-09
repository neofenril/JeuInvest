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
## Cette référence garde désormais le moteur (socle et jeu) contre toute dérive involontaire de 1989-1993.
const CHRISTINE := {
	"1": "22572.73666880 4ac82206354f0934566f29d07f4315b3",
	"2": "22477.16511261 186b4dcd27a1b07d141d3077820295c5",
	"3": "25520.91359360 f9265f317eeb9016fcec0a82b8b84831",
	"4": "21023.14759571 a482fcfa1677fb7e3b387727649ef5b7",
	"5": "22686.22707502 872f59891ca3bfc8277b46a334c9050d",
	"6": "24534.13321601 0f0b24e57c90bff4b3d01a4eba7f3c3c",
	"7": "19297.64061850 b382c192a0f81daf9ad4033a5e77c087",
	"8": "21957.10243114 f7792434b1c33e8c6ab23f05e495826f",
	"9": "23926.05839412 b217ed1a1b53cb9a2acf231185496dce",
	"10": "22404.12351190 ffaad62eb313e76fc31e2da147456de8",
	"11": "20558.21828827 61e2307f84960ad2ae6783fa004c0401",
	"12": "20991.87329338 ad554ba6b7d66428c83c0b1bbbbf06cf",
	"13": "23236.44662328 f5b1492b6792eb3d089cc329a916121c",
	"14": "20755.09536656 304713042c321455aea90d4ae9109832",
	"15": "25681.10398078 c8ca80ea573acadbb5dc9f50db2a6aec",
	"16": "21666.89550902 898878d80bdbace9529c1f797a3d4547",
	"17": "25312.46273413 32ae53ec2625dd109ab5bd676f464715",
	"18": "22355.75539778 cfe0724a64370e2da7b48e4d9225955e",
	"19": "22396.10033862 8be2936b89c8b1a2adc524ff519f15a6",
	"20": "25880.56963642 01cc48528caa7f2b5e6847069be360aa",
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