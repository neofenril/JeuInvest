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
## Régénérer (seulement si un changement de règle est voulu et validé) :
##   Godot_console --headless --path godot --script res://tests/test_reference_1984.gd -- --figer

const REFERENCE := {
	"integrale_g7_actif": "fin=fin patrimoine=25908.33651490 frais=96.92081791 impots=10.46605823 interruptions=12 titre=apprenti rang=2 historique=35 md5=82209e7735d21478ab6577369e2f687d",
	"integrale_g7_passif": "fin=fin patrimoine=22205.06363415 frais=0.00000000 impots=0.00000000 interruptions=12 titre=neveu_matelas rang=3 historique=26 md5=2504d6d05bda3a2c08359f4d4f2120b5",
	"tout_allume_g7_actif_alterner": "fin=fin patrimoine=16956.28810192 frais=70.55745991 impots=20.53430678 interruptions=28 titre=apprenti rang=2 historique=79 md5=24ee31a5c24a7c22ea4a9c7c8eb80803",
	"tout_allume_g7_passif_depenser": "fin=fin patrimoine=10664.67302928 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=4 historique=67 md5=19e3a97acd9c10322d1e9ae7830d173b",
	"tout_peugeot_g7": "fin=fin patrimoine=33220.89197550 frais=363.62366541 impots=193.22729996 interruptions=28 titre=apprenti rang=1 historique=72 md5=bc1467ae82e3851186cb3944cfbffbe6",
	"profil_bon_pere_g7": "fin=fin patrimoine=16864.02192955 frais=288.72760741 impots=261.26583987 interruptions=28 titre=bon_pere rang=2 historique=75 md5=9d5370d7917d67abedd69f8fa1e11904",
	"profil_golden_boy_g7": "fin=fin patrimoine=20745.72727897 frais=491.78599433 impots=46.21831483 interruptions=27 titre=golden_boy rang=2 historique=73 md5=1d619fa843f4aea37fe747d22f082c90",
	"profil_escargots_g7": "fin=fin patrimoine=14647.00163974 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=68 md5=0178b7d39c16575f221ad0827458c2c2",
	"profil_fourmi_g7": "fin=fin patrimoine=21426.75972760 frais=0.00000000 impots=0.00000000 interruptions=27 titre=fourmi rang=3 historique=71 md5=2259671826b1693087d1fc99aa268b5c",
	"profil_cigale_g7": "fin=fin patrimoine=14365.68190511 frais=0.00000000 impots=0.00000000 interruptions=27 titre=cigale rang=3 historique=69 md5=e509b2de1e20301e612b1b0e4e8b7727",
	"profil_marin_g7": "fin=fin patrimoine=20428.07360492 frais=325.85764530 impots=0.00000000 interruptions=27 titre=marin rang=2 historique=73 md5=3971770c88338a9e79098ed73a94768b",
	"profil_neveu_matelas_g7": "fin=fin patrimoine=13911.83709643 frais=0.00000000 impots=0.00000000 interruptions=27 titre=neveu_matelas rang=3 historique=69 md5=6cca88b22e92bb0e23afcd796b659571",
	"profil_ecureuil_g7": "fin=fin patrimoine=15871.09110855 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=69 md5=10f649a695a6442db0b6a56ad44920b2",
	"profil_apprenti_g7": "fin=fin patrimoine=19057.19176822 frais=121.54247422 impots=0.00000000 interruptions=27 titre=apprenti rang=2 historique=70 md5=ccf68b9a2f7fb530274e8856cdf20133",
	"pref_g01": "fin=fin patrimoine=12989.06313624 frais=76.98719809 impots=27.11460530 interruptions=28 titre=fourmi rang=2 historique=77 md5=653070876da92c33b5372e335ef3fb4c",
	"pref_g02": "fin=fin patrimoine=14713.21732221 frais=108.78650203 impots=72.21593711 interruptions=27 titre=apprenti rang=2 historique=74 md5=0da9f988e54f05c2e5bc816a7c9d2723",
	"pref_g03": "fin=fin patrimoine=16560.58130969 frais=100.76186188 impots=71.33025630 interruptions=27 titre=bon_pere rang=2 historique=72 md5=2ba305b76630a9a0923686a6d610bb10",
	"pref_g04": "fin=fin patrimoine=12870.97758596 frais=397.70564463 impots=51.81853630 interruptions=26 titre=marin rang=2 historique=69 md5=3a0609bdcf00ebd468e1c3bb4058888d",
	"pref_g05": "fin=fin patrimoine=15113.91745735 frais=217.66400054 impots=0.00000000 interruptions=27 titre=marin rang=2 historique=77 md5=f0eed26e393627430f3ebc438c1f9a72",
	"pref_g06": "fin=fin patrimoine=17084.91869957 frais=480.60326859 impots=0.00000000 interruptions=28 titre=bon_pere rang=2 historique=76 md5=ee50b83f0818711df5de582f84790162",
	"pref_g07": "fin=fin patrimoine=12688.05827619 frais=0.00000000 impots=0.00000000 interruptions=28 titre=ecureuil rang=3 historique=72 md5=85d20ccd358f845caac6cd85fee764c2",
	"pref_g08": "fin=fin patrimoine=21539.46711335 frais=73.42678330 impots=30.27699671 interruptions=28 titre=apprenti rang=2 historique=77 md5=1fc41a1fd590213784d03c8c4cc76d8c",
	"pref_g09": "fin=fin patrimoine=12370.53534295 frais=129.57828973 impots=0.00000000 interruptions=27 titre=fourmi rang=2 historique=68 md5=10ef1e26f397ae660c1f65b0fc2b56ae",
	"pref_g10": "fin=fin patrimoine=8491.85751670 frais=112.47450333 impots=12.95384116 interruptions=27 titre=fourmi rang=3 historique=74 md5=a979138c76c4b4d3f7b01edbce47094a",
	"pref_g11": "fin=fin patrimoine=17717.34362206 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=71 md5=78b2e10ccc77833efae2dbc70da439b8",
	"pref_g12": "fin=fin patrimoine=14461.44477988 frais=110.82218441 impots=10.79478402 interruptions=28 titre=golden_boy rang=2 historique=74 md5=7b11ddaa291067f26e037c5cd4e522fb",
	"pref_g13": "fin=fin patrimoine=25657.16950328 frais=552.57922851 impots=178.03478386 interruptions=27 titre=fourmi rang=2 historique=73 md5=c6ba6d0e39c5db99bae3e9f78338e80c",
	"pref_g14": "fin=fin patrimoine=16230.16446437 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=74 md5=2219d80d2feb9b791b7123b41097c2a4",
	"pref_g15": "fin=fin patrimoine=11317.04897830 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=4 historique=73 md5=022a9a929decec9aa7f970a047620085",
	"pref_g16": "fin=fin patrimoine=11555.25909493 frais=55.34119125 impots=20.53117077 interruptions=27 titre=escargots rang=4 historique=75 md5=983260eaef0f7f9a3bd9a67111f7e1ac",
	"pref_g17": "fin=fin patrimoine=14580.74147251 frais=0.00000000 impots=0.00000000 interruptions=26 titre=neveu_matelas rang=3 historique=71 md5=5e87016d6feee45d2becd7f5f3b2abaa",
	"pref_g18": "fin=fin patrimoine=15692.56362781 frais=0.00000000 impots=0.00000000 interruptions=26 titre=fourmi rang=3 historique=72 md5=b463e5cf0c7c2f1f2ee289874d8e5f79",
	"pref_g19": "fin=fin patrimoine=21698.70654381 frais=89.40729723 impots=62.61616470 interruptions=28 titre=fourmi rang=2 historique=74 md5=7ed83057d5a00a543d63c910d88d77d0",
	"pref_g20": "fin=fin patrimoine=20311.37616290 frais=226.06049692 impots=0.00000000 interruptions=28 titre=apprenti rang=2 historique=73 md5=14c8909e090cdc10f1769c8e40867a6e",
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
