extends SceneTree
## Lot 09-L, L0 / CA-L1 : non-régression au bit près de 1984-1988, figée AVANT la migration vers les chapitres
## (état de main après le lot 08b). Ce test appelle Donnees.config_demo, qui reste un alias pour toujours ; ses valeurs
## attendues (REFERENCE ci-dessous) ne doivent plus jamais changer pendant le lot 09.
## Chaque partie est résumée par une ligne : patrimoine final (8 décimales, euros internes), frais, impôts, nombre
## d'interruptions, titre, rang du joueur dans le classement final, nombre d'entrées d'historique et empreinte md5 de la
## suite des textes de l'historique.
## Reference recalculee le 2026-12-09 (recette lot 11, M2 / A1) : SEULS les md5 de l'historique ont change (centimes retires des textes joueur sous 1 000 F : le
## patrimoine, les frais, les impots, les interruptions, le titre, le rang et le nombre d'entrees sont identiques a la reference precedente).
## RE-GEL du 2026-12-10 (lot 12, accueil, commit 2/2) : l'or entre dans la file d'accueil de Gérard (pause « R_or » au mois 4) ; journal docs/lots/reference_1984.md.
## Régénérer (seulement si un changement de règle est voulu et validé) :
##   Godot_console --headless --path godot --script res://tests/test_reference_1984.gd -- --figer

const REFERENCE := {
	"integrale_g7_actif": "fin=fin patrimoine=26242.45879351 frais=132.64355118 impots=10.46605823 interruptions=12 titre=apprenti rang=2 historique=35 md5=3c650087770b20d21f93807a33d64f2e",
	"integrale_g7_passif": "fin=fin patrimoine=22205.06363415 frais=0.00000000 impots=0.00000000 interruptions=12 titre=neveu_matelas rang=3 historique=26 md5=45ffc42b5812a4414dd84105099b0d3a",
	"tout_allume_g7_actif_alterner": "fin=fin patrimoine=18132.70028149 frais=112.90485057 impots=10.46605823 interruptions=27 titre=apprenti rang=2 historique=81 md5=9cae8d2e6beaee2d2f9a67064dca3871",
	"tout_allume_g7_passif_depenser": "fin=fin patrimoine=12036.71418441 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=4 historique=66 md5=2fbaeaeba109912218163c6a79c2f654",
	"tout_peugeot_g7": "fin=fin patrimoine=33918.58100084 frais=358.03488444 impots=201.93518782 interruptions=27 titre=apprenti rang=1 historique=78 md5=71a0a950a31ffc1207966e9e540fcf97",
	"profil_bon_pere_g7": "fin=fin patrimoine=19299.66826203 frais=334.60060849 impots=180.15048137 interruptions=26 titre=bon_pere rang=2 historique=72 md5=dc1d75bfd522e8269997f20da861d7b4",
	"profil_golden_boy_g7": "fin=fin patrimoine=23089.13590119 frais=570.74933816 impots=60.34182382 interruptions=26 titre=golden_boy rang=2 historique=69 md5=7d2bae8ce0519d23474487ae2d752615",
	"profil_escargots_g7": "fin=fin patrimoine=16423.86161212 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=3 historique=71 md5=85a00dc730a550f0dcad5676b2d5fcdf",
	"profil_fourmi_g7": "fin=fin patrimoine=22308.24243736 frais=0.00000000 impots=0.00000000 interruptions=26 titre=fourmi rang=3 historique=66 md5=cd1a966795e79cc010fe7052499e5e48",
	"profil_cigale_g7": "fin=fin patrimoine=16054.78970581 frais=0.00000000 impots=0.00000000 interruptions=26 titre=cigale rang=3 historique=66 md5=16a5f20979cfadbbae82b52443dcbc11",
	"profil_marin_g7": "fin=fin patrimoine=22657.38850690 frais=374.21089692 impots=0.00000000 interruptions=26 titre=marin rang=2 historique=69 md5=616d574d0249eb8a6db6fb55f50d3169",
	"profil_neveu_matelas_g7": "fin=fin patrimoine=15847.93961535 frais=0.00000000 impots=0.00000000 interruptions=26 titre=neveu_matelas rang=3 historique=67 md5=3c0da6052a317f0e5bb191c2b1630463",
	"profil_ecureuil_g7": "fin=fin patrimoine=17647.71452317 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=68 md5=b0a9c48795e06d3fa89a7374cd909a3c",
	"profil_apprenti_g7": "fin=fin patrimoine=20966.68940617 frais=139.08587031 impots=0.00000000 interruptions=26 titre=apprenti rang=2 historique=69 md5=0ddd1c5d601019a4a74553c918c358ea",
	"pref_g01": "fin=fin patrimoine=13504.93049573 frais=93.78629719 impots=29.25434433 interruptions=27 titre=fourmi rang=2 historique=71 md5=3b425f6ed21bbdc74d4f277abb7f3057",
	"pref_g02": "fin=fin patrimoine=17185.69545184 frais=129.71796362 impots=90.43925913 interruptions=26 titre=apprenti rang=2 historique=73 md5=621eebedcc3cc4c671629d3d82e8c746",
	"pref_g03": "fin=fin patrimoine=17401.33756653 frais=104.20894703 impots=76.87676678 interruptions=27 titre=bon_pere rang=2 historique=72 md5=48fb4d5c537accac2a73f06b3ffd0dd2",
	"pref_g04": "fin=fin patrimoine=15981.34503868 frais=459.88310116 impots=31.61675238 interruptions=25 titre=marin rang=2 historique=74 md5=f83eeb1eddd0eda31a9ceacc61e0bd8e",
	"pref_g05": "fin=fin patrimoine=16324.81374391 frais=238.46272700 impots=0.00000000 interruptions=26 titre=marin rang=2 historique=76 md5=85f07169bcdb264584ce4ca1a16236d9",
	"pref_g06": "fin=fin patrimoine=19892.01117637 frais=546.95083743 impots=0.00000000 interruptions=26 titre=bon_pere rang=2 historique=71 md5=262f3d7ddcc62ad533414f72f0a4b999",
	"pref_g07": "fin=fin patrimoine=14365.19141954 frais=0.00000000 impots=0.00000000 interruptions=27 titre=cigale rang=3 historique=68 md5=1f881432bbdf11007c2797621fa8f9f8",
	"pref_g08": "fin=fin patrimoine=21539.46711335 frais=73.42678330 impots=30.27699671 interruptions=27 titre=apprenti rang=2 historique=72 md5=c8b81d2a130d9fd25b3be84d418e15da",
	"pref_g09": "fin=fin patrimoine=12370.53534295 frais=129.57828973 impots=0.00000000 interruptions=27 titre=fourmi rang=2 historique=68 md5=eb41121fc51510372e0fdfd7e4733e7d",
	"pref_g10": "fin=fin patrimoine=8905.68972535 frais=117.77515713 impots=13.84651109 interruptions=26 titre=fourmi rang=3 historique=69 md5=0c8e1257bc5a997016f2bb66c8d23729",
	"pref_g11": "fin=fin patrimoine=18187.21398527 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=71 md5=4c81b759449736ae832ac61ff7c9f2b4",
	"pref_g12": "fin=fin patrimoine=14461.44477988 frais=110.82218441 impots=10.79478402 interruptions=27 titre=golden_boy rang=2 historique=69 md5=71c3d902e68b6c9130e2d09d6ccb9dc1",
	"pref_g13": "fin=fin patrimoine=26230.43544700 frais=569.32997392 impots=170.71975378 interruptions=26 titre=fourmi rang=2 historique=70 md5=b04593cebb1eb9b4659625a588762422",
	"pref_g14": "fin=fin patrimoine=17326.55909621 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=69 md5=a7b2d834d9a31d8c15255d75c707a15b",
	"pref_g15": "fin=fin patrimoine=11402.02125789 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=3 historique=69 md5=22aa9e375328b8dd73926cfe3223a0b0",
	"pref_g16": "fin=fin patrimoine=13817.49212320 frais=40.06503652 impots=21.39868766 interruptions=25 titre=escargots rang=4 historique=75 md5=134b949b31501442e369b5c5368ba98a",
	"pref_g17": "fin=fin patrimoine=14580.74147251 frais=0.00000000 impots=0.00000000 interruptions=25 titre=neveu_matelas rang=3 historique=68 md5=490f7d5661f9f3d986d5ee30235c0325",
	"pref_g18": "fin=fin patrimoine=16162.43399102 frais=0.00000000 impots=0.00000000 interruptions=25 titre=ecureuil rang=3 historique=64 md5=a635e4e9a83cf8d16011526a80b28b1a",
	"pref_g19": "fin=fin patrimoine=21900.69369763 frais=89.40729723 impots=62.61616470 interruptions=27 titre=fourmi rang=2 historique=69 md5=8732449cd6a9f845966ecb049be2a6b5",
	"pref_g20": "fin=fin patrimoine=16173.77185752 frais=203.02038621 impots=0.00000000 interruptions=27 titre=marin rang=2 historique=74 md5=aaf46ce0e1b0bae559130b39dfac64b1",
}

var _ok := 0
var _ko := 0


func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var figer := OS.get_cmdline_user_args().has("--figer")
	var lignes := _toutes_les_parties()
	if figer:
		print("const REFERENCE := {")
		for nom: String in lignes:
			print("\t\"%s\": \"%s\"," % [nom, lignes[nom]])
		print("}")
	else:
		verifier("La table de référence couvre toutes les parties (%d)" % lignes.size(), REFERENCE.size() == lignes.size(), "%d attendues" % REFERENCE.size())
		for nom: String in lignes:
			verifier("1984-1988 au bit près : %s" % nom, str(REFERENCE.get(nom, "")) == lignes[nom], "obtenu : %s / attendu : %s" % [lignes[nom], str(REFERENCE.get(nom, "(absent)"))])
	_remettre_strategie()
	print("")
	print("=== test_reference_1984 : %d OK, %d KO (%d ms) ===" % [_ok, _ko, Time.get_ticks_msec() - t0])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, condition: bool, detail := "") -> void:
	if condition:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _remettre_strategie() -> void:
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"
	StrategieTest.politique_echeance = "auto"
	StrategieTest.strategie = ""


func _toutes_les_parties() -> Dictionary:
	var out := {}
	# Mois par mois, avec les stratégies de base (cartes, projets et rue éteints, comme le test d'origine).
	out["integrale_g7_actif"] = _resume(_mois_par_mois(7, true, false, "epargner", ""))
	out["integrale_g7_passif"] = _resume(_mois_par_mois(7, false, false, "epargner", ""))
	# Cartes, projets et rue allumés.
	out["tout_allume_g7_actif_alterner"] = _resume(_mois_par_mois(7, true, true, "alterner", ""))
	out["tout_allume_g7_passif_depenser"] = _resume(_mois_par_mois(7, false, true, "depenser", ""))
	out["tout_peugeot_g7"] = _resume(_mois_par_mois(7, true, true, "alterner", "peugeot"))
	# Les 9 profils de titres (cartes, projets, rue allumés).
	for pid: String in StrategieTest.PROFILS_TITRES:
		out["profil_%s_g7" % pid] = _resume(_profil(7, StrategieTest.PROFILS_TITRES[pid]))
	# 20 parties de la population de référence.
	for g in range(1, 21):
		out["pref_g%02d" % g] = _resume(_profil(g, StrategieTest.profil_reference(g)))
	return out


func _mois_par_mois(g: int, actif: bool, tout: bool, cartes: String, strategie: String) -> EtatPartie:
	StrategieTest.politique_cartes = cartes
	StrategieTest.politique_projets = "moins_cher"
	StrategieTest.politique_echeance = "auto"
	StrategieTest.strategie = strategie
	var cfg := Donnees.config_demo(g)
	if tout:
		cfg["cartes"] = true
		cfg["projets"] = true
		cfg["rue"] = true
	var e := EtatPartie.new()
	e.demarrer(cfg)
	var garde := 0
	while e.fin == "" and garde < 400:
		garde += 1
		StrategieTest.jouer_mois(e, actif)
		if not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	_remettre_strategie()
	return e


func _profil(g: int, profil: Dictionary) -> EtatPartie:
	var cfg := Donnees.config_demo(g)
	cfg["cartes"] = true
	cfg["projets"] = true
	cfg["rue"] = true
	var e := EtatPartie.new()
	e.demarrer(cfg)
	StrategieTest.jouer_partie_profil(e, profil)
	return e


func _resume(e: EtatPartie) -> String:
	var b := Bilan.calculer(e)
	var rang := 0
	for i in (b["classement"] as Array).size():
		if str(b["classement"][i]["id"]) == "vous":
			rang = i + 1
	var titre := str((b["titre"] as Dictionary).get("id", "-"))
	var textes := ""
	for h: Dictionary in e.historique:
		textes += "%d|%s|%s|%s\n" % [int(h.get("m", 0)), str(h.get("type", "")), str(h.get("titre", "")), str(h.get("resume", ""))]
	return "fin=%s patrimoine=%.8f frais=%.8f impots=%.8f interruptions=%d titre=%s rang=%d historique=%d md5=%s" % [
		e.fin, e.patrimoine(e.joueur), float(e.stats["frais"]), float(e.stats["impots"]),
		(e.banque["interruptions_liste"] as Array).size(), titre, rang, e.historique.size(), textes.md5_text()]
