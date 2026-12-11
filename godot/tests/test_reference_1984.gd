extends SceneTree
## Lot 09-L, L0 / CA-L1 : non-régression au bit près de 1984-1988, figée AVANT la migration vers les chapitres
## (état de main après le lot 08b). Ce test appelle Donnees.config_demo, qui reste un alias pour toujours ; ses valeurs
## attendues (REFERENCE ci-dessous) ne doivent plus jamais changer pendant le lot 09.
## Chaque partie est résumée par une ligne : patrimoine final (8 décimales, euros internes), frais, impôts, nombre
## d'interruptions, titre, rang du joueur dans le classement final, nombre d'entrées d'historique et empreinte md5 de la
## suite des textes de l'historique.
## Reference recalculee le 2026-12-09 (recette lot 11, M2 / A1) : SEULS les md5 de l'historique ont change (centimes retires des textes joueur sous 1 000 F : le
## patrimoine, les frais, les impots, les interruptions, le titre, le rang et le nombre d'entrees sont identiques a la reference precedente).
## RE-GEL du 2026-12-10 (lot 12, accueil, commit 3) : l'or entre dans la file d'accueil de Gérard après le PEL (pause « R_or » au mois 8, ou 10 si un coup dur occupe la fenêtre) ; journal docs/lots/reference_1984.md.
## RE-GEL du 2026-12-11 (lot 13, générique, commit 2 « allumage », re-gel n° 1) : actions génériques sur 1984-1993 (D06 -> « actions » ; D07 Saint-Gobain -> manchette du kiosque ; titres nommés « fin » 1976-12), SCPI présentée derrière les actions, SICAV monétaire en notification ; journal docs/lots/reference_1984.md, section « Vague 2, re-gel n° 1 ».
## RE-GEL n° 1 bis du 2026-12-11 (lot 13, générique) : la SCPI de 1984 est annoncée par notification sans pause (plus de R_scpi en pause) ; voir docs/lots/reference_1984.md.
## Régénérer (seulement si un changement de règle est voulu et validé) :
##   Godot_console --headless --path godot --script res://tests/test_reference_1984.gd -- --figer

const REFERENCE := {
	"integrale_g7_actif": "fin=fin patrimoine=26162.39381893 frais=96.92081791 impots=7.92078241 interruptions=11 titre=apprenti rang=2 historique=36 md5=383151a46d6e774c09063905cf017da8",
	"integrale_g7_passif": "fin=fin patrimoine=22205.06363415 frais=0.00000000 impots=0.00000000 interruptions=11 titre=neveu_matelas rang=3 historique=27 md5=3cbffe8309c735b46e4a43c754bae011",
	"tout_allume_g7_actif_alterner": "fin=fin patrimoine=17372.91089371 frais=78.00989354 impots=10.46674819 interruptions=27 titre=bon_pere rang=2 historique=80 md5=a59cefe5fc87b9a80990ae15ef1125d4",
	"tout_allume_g7_passif_depenser": "fin=fin patrimoine=10664.67302928 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=4 historique=69 md5=ea8c39ffbd5071119eae511d5c162e79",
	"tout_peugeot_g7": "fin=fin patrimoine=26179.95244994 frais=331.27504464 impots=190.54011724 interruptions=28 titre=apprenti rang=2 historique=76 md5=3b3eb74eb9d7efd2898f5ce4ba2a0c5c",
	"profil_bon_pere_g7": "fin=fin patrimoine=16864.02192955 frais=288.72760741 impots=261.26583987 interruptions=27 titre=bon_pere rang=2 historique=76 md5=84e1f35918ece3861bbf982377fea91e",
	"profil_golden_boy_g7": "fin=fin patrimoine=20745.72727897 frais=491.78599433 impots=46.21831483 interruptions=26 titre=golden_boy rang=2 historique=74 md5=98b37d7cef544e6b95d9d9e48b8e43f4",
	"profil_escargots_g7": "fin=fin patrimoine=14647.00163974 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=3 historique=70 md5=581cd5648fa2e8473ff5c4695350a1e8",
	"profil_fourmi_g7": "fin=fin patrimoine=21426.75972760 frais=0.00000000 impots=0.00000000 interruptions=26 titre=fourmi rang=3 historique=73 md5=a032ef98debc9a183bf59b97d2a9248c",
	"profil_cigale_g7": "fin=fin patrimoine=14365.68190511 frais=0.00000000 impots=0.00000000 interruptions=26 titre=cigale rang=3 historique=71 md5=4fedd7c0c6cc6207518e2e3cf85d028e",
	"profil_marin_g7": "fin=fin patrimoine=20428.07360492 frais=325.85764530 impots=0.00000000 interruptions=26 titre=marin rang=2 historique=74 md5=e4dd52252220a10c338b36c07e574c7e",
	"profil_neveu_matelas_g7": "fin=fin patrimoine=13911.83709643 frais=0.00000000 impots=0.00000000 interruptions=26 titre=neveu_matelas rang=3 historique=71 md5=5d4995249c2fc2bbf6be95b02a0b1044",
	"profil_ecureuil_g7": "fin=fin patrimoine=15871.09110855 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=71 md5=611e8b57b7c656890d93c1ee2464a8e0",
	"profil_apprenti_g7": "fin=fin patrimoine=19057.19176822 frais=121.54247422 impots=0.00000000 interruptions=26 titre=apprenti rang=2 historique=71 md5=d6e738d6be49f0283e76bbd4e05e41bd",
	"pref_g01": "fin=fin patrimoine=12743.70145495 frais=76.74961968 impots=19.49827604 interruptions=27 titre=fourmi rang=2 historique=79 md5=fdff4af47670eb70d713df0facb8caba",
	"pref_g02": "fin=fin patrimoine=14083.72564180 frais=108.18047520 impots=51.11987036 interruptions=26 titre=apprenti rang=2 historique=77 md5=1b8a9d76bdeb8297ac18d6ab845b8d5b",
	"pref_g03": "fin=fin patrimoine=15827.86107976 frais=93.89129494 impots=48.79209435 interruptions=26 titre=bon_pere rang=2 historique=75 md5=805909bde092c393b62b565aff6871ef",
	"pref_g04": "fin=fin patrimoine=12870.97758596 frais=397.70564463 impots=51.81853630 interruptions=25 titre=marin rang=2 historique=70 md5=fe38acf10e2519b351dc4eb0fb2d1845",
	"pref_g05": "fin=fin patrimoine=15113.91745735 frais=217.66400054 impots=0.00000000 interruptions=26 titre=marin rang=2 historique=78 md5=4acb4e36562c66d5a87b2cf50047ad17",
	"pref_g06": "fin=fin patrimoine=17084.91869957 frais=480.60326859 impots=0.00000000 interruptions=27 titre=bon_pere rang=2 historique=77 md5=73349e07b8290ed5e2faa025a4404097",
	"pref_g07": "fin=fin patrimoine=12688.05827619 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=74 md5=98506977ab5c744f2a5e9687ae71eb2e",
	"pref_g08": "fin=fin patrimoine=21290.91782193 frais=63.18339003 impots=21.45152398 interruptions=27 titre=apprenti rang=2 historique=80 md5=81a14361c68d56e3592532e48a632522",
	"pref_g09": "fin=fin patrimoine=12284.75854607 frais=125.63317134 impots=0.00000000 interruptions=27 titre=fourmi rang=2 historique=70 md5=50d3c58b18eadafcb6a6a680f8f2bc92",
	"pref_g10": "fin=fin patrimoine=8491.85751670 frais=112.47450333 impots=12.95384116 interruptions=26 titre=fourmi rang=3 historique=76 md5=fbc50e27ef803295afe6a2da71f947c4",
	"pref_g11": "fin=fin patrimoine=17717.34362206 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=3 historique=73 md5=0fbdff9130e8e76c37e1819b6110b7e5",
	"pref_g12": "fin=fin patrimoine=14461.44477988 frais=110.82218441 impots=10.79478402 interruptions=27 titre=golden_boy rang=2 historique=75 md5=c6ce1c97cb20f98167f64ab4236ff4c1",
	"pref_g13": "fin=fin patrimoine=25657.16950328 frais=552.57922851 impots=178.03478386 interruptions=26 titre=fourmi rang=2 historique=74 md5=be48332ec49c085f11211bf1e5c31192",
	"pref_g14": "fin=fin patrimoine=16230.16446437 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=76 md5=5f1c88a9cbc81e80fabfe77320e754f8",
	"pref_g15": "fin=fin patrimoine=11317.04897830 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=4 historique=75 md5=494196cef29a63d8c759ed2d157fed47",
	"pref_g16": "fin=fin patrimoine=11432.66142074 frais=47.44759781 impots=15.09914703 interruptions=26 titre=escargots rang=4 historique=78 md5=c785e0728ebd2f6ff4c1baac11ef17d8",
	"pref_g17": "fin=fin patrimoine=14580.74147251 frais=0.00000000 impots=0.00000000 interruptions=25 titre=neveu_matelas rang=3 historique=73 md5=816a52a8ece3338abf242ce38d8ad8ad",
	"pref_g18": "fin=fin patrimoine=15692.56362781 frais=0.00000000 impots=0.00000000 interruptions=25 titre=fourmi rang=3 historique=74 md5=8fcc3bfefff3ffe75ddb9e78f2c0cf53",
	"pref_g19": "fin=fin patrimoine=21112.69646417 frais=88.50110763 impots=43.16045722 interruptions=27 titre=fourmi rang=3 historique=77 md5=da1a826c5330f75e0d87cf2c80ed0133",
	"pref_g20": "fin=fin patrimoine=20311.37616290 frais=226.06049692 impots=0.00000000 interruptions=27 titre=apprenti rang=2 historique=74 md5=4b6f28af93908621d7cd9da99b459d40",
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
