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
## Régénérer (seulement si un changement de règle est voulu et validé) :
##   Godot_console --headless --path godot --script res://tests/test_reference_1984.gd -- --figer

const REFERENCE := {
	"integrale_g7_actif": "fin=fin patrimoine=26162.39381893 frais=96.92081791 impots=7.92078241 interruptions=12 titre=apprenti rang=2 historique=36 md5=3813e053ccb031edcf885ad61517fbd2",
	"integrale_g7_passif": "fin=fin patrimoine=22205.06363415 frais=0.00000000 impots=0.00000000 interruptions=12 titre=neveu_matelas rang=3 historique=27 md5=02e278ecb22fb1329e5675362414d58e",
	"tout_allume_g7_actif_alterner": "fin=fin patrimoine=17368.10380120 frais=78.00989354 impots=10.46674819 interruptions=28 titre=bon_pere rang=2 historique=80 md5=4e43ef17df51d8e857158e55f1769d4f",
	"tout_allume_g7_passif_depenser": "fin=fin patrimoine=10664.67302928 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=4 historique=68 md5=467b1e25f168a8036a7e2974e36d2a96",
	"tout_peugeot_g7": "fin=fin patrimoine=27936.17275439 frais=362.88374713 impots=197.90496858 interruptions=28 titre=apprenti rang=2 historique=72 md5=f34cfad24161fb362b0f1120b724d1ef",
	"profil_bon_pere_g7": "fin=fin patrimoine=16864.02192955 frais=288.72760741 impots=261.26583987 interruptions=28 titre=bon_pere rang=2 historique=75 md5=d7edacf21363fcca12d9eeeaf7954d6a",
	"profil_golden_boy_g7": "fin=fin patrimoine=20745.72727897 frais=491.78599433 impots=46.21831483 interruptions=27 titre=golden_boy rang=2 historique=73 md5=eb6d6eefd1d8cd1911e2c5fa2195cf0b",
	"profil_escargots_g7": "fin=fin patrimoine=14647.00163974 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=69 md5=a9f1b179e28d13323375ce9f57edd0d7",
	"profil_fourmi_g7": "fin=fin patrimoine=21426.75972760 frais=0.00000000 impots=0.00000000 interruptions=27 titre=fourmi rang=3 historique=72 md5=880b1c4151c70736c844305a8b64e186",
	"profil_cigale_g7": "fin=fin patrimoine=14365.68190511 frais=0.00000000 impots=0.00000000 interruptions=27 titre=cigale rang=3 historique=70 md5=174e9aed8bf0bd34c941e060e2819400",
	"profil_marin_g7": "fin=fin patrimoine=20428.07360492 frais=325.85764530 impots=0.00000000 interruptions=27 titre=marin rang=2 historique=73 md5=a77a688e8754bc37aaa7d3d0d98ba0da",
	"profil_neveu_matelas_g7": "fin=fin patrimoine=13911.83709643 frais=0.00000000 impots=0.00000000 interruptions=27 titre=neveu_matelas rang=3 historique=70 md5=f0fe1aa2cfab16a2eb24e7205de04e50",
	"profil_ecureuil_g7": "fin=fin patrimoine=15871.09110855 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=70 md5=c3850dd26fffd0ae10e3dff2b337c640",
	"profil_apprenti_g7": "fin=fin patrimoine=19057.19176822 frais=121.54247422 impots=0.00000000 interruptions=27 titre=apprenti rang=2 historique=70 md5=9f83c64142f813db37727e873c71f138",
	"pref_g01": "fin=fin patrimoine=12743.70145495 frais=76.74961968 impots=19.49827604 interruptions=28 titre=fourmi rang=2 historique=78 md5=dd169fd4b942a091ac947dfaf81de560",
	"pref_g02": "fin=fin patrimoine=14083.72564180 frais=108.18047520 impots=51.11987036 interruptions=27 titre=apprenti rang=2 historique=75 md5=ff4c7f1d0e8338f7f764044918ee6ff9",
	"pref_g03": "fin=fin patrimoine=15827.86107976 frais=93.89129494 impots=48.79209435 interruptions=27 titre=bon_pere rang=2 historique=73 md5=47a8fc92d141b6963e27d537f163c34e",
	"pref_g04": "fin=fin patrimoine=12870.97758596 frais=397.70564463 impots=51.81853630 interruptions=26 titre=marin rang=2 historique=69 md5=5e822a75111b8c257b2309c04c17fe83",
	"pref_g05": "fin=fin patrimoine=15113.91745735 frais=217.66400054 impots=0.00000000 interruptions=27 titre=marin rang=2 historique=77 md5=61a4a31573c8d23a83cabcabb3586074",
	"pref_g06": "fin=fin patrimoine=17084.91869957 frais=480.60326859 impots=0.00000000 interruptions=28 titre=bon_pere rang=2 historique=76 md5=c9d788de6bc33e5e5339b674765d1da5",
	"pref_g07": "fin=fin patrimoine=12688.05827619 frais=0.00000000 impots=0.00000000 interruptions=28 titre=ecureuil rang=3 historique=73 md5=6f2f6a9b14735a9070da1778677d7cc9",
	"pref_g08": "fin=fin patrimoine=21290.91782193 frais=63.18339003 impots=21.45152398 interruptions=28 titre=apprenti rang=2 historique=78 md5=7b6573d60ebe6435862306e5dddba70a",
	"pref_g09": "fin=fin patrimoine=12284.75854607 frais=125.63317134 impots=0.00000000 interruptions=28 titre=fourmi rang=2 historique=69 md5=93032731aeeecf0f94aa5822d336fbf0",
	"pref_g10": "fin=fin patrimoine=8491.85751670 frais=112.47450333 impots=12.95384116 interruptions=27 titre=fourmi rang=3 historique=75 md5=978c7497ee2a4df1be68c7e2d9c02440",
	"pref_g11": "fin=fin patrimoine=17717.34362206 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=72 md5=5f808657385b5bd70f277e3c572ffbb0",
	"pref_g12": "fin=fin patrimoine=14461.44477988 frais=110.82218441 impots=10.79478402 interruptions=28 titre=golden_boy rang=2 historique=74 md5=eff762c776a2f297cc71ba99afa42a74",
	"pref_g13": "fin=fin patrimoine=25657.16950328 frais=552.57922851 impots=178.03478386 interruptions=27 titre=fourmi rang=2 historique=73 md5=49d689d020e83e0b29b0b8c9907b1c7e",
	"pref_g14": "fin=fin patrimoine=16230.16446437 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=75 md5=e9b088f42ceae7336dbfd69c91554d19",
	"pref_g15": "fin=fin patrimoine=11317.04897830 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=4 historique=74 md5=c00e927a21118c3627421aebf7dafb33",
	"pref_g16": "fin=fin patrimoine=11432.66142074 frais=47.44759781 impots=15.09914703 interruptions=27 titre=escargots rang=4 historique=76 md5=639c11451982b50e842776eab55ddc97",
	"pref_g17": "fin=fin patrimoine=14580.74147251 frais=0.00000000 impots=0.00000000 interruptions=26 titre=neveu_matelas rang=3 historique=72 md5=6e3a8a1fec3e365783d53f19cf0d99e9",
	"pref_g18": "fin=fin patrimoine=15692.56362781 frais=0.00000000 impots=0.00000000 interruptions=26 titre=fourmi rang=3 historique=73 md5=884ae70d6abaf6cb7eed11aa21b547e7",
	"pref_g19": "fin=fin patrimoine=21112.69646417 frais=88.50110763 impots=43.16045722 interruptions=28 titre=fourmi rang=3 historique=75 md5=07502f4c2eab8cc70a5b4c831ef72f3c",
	"pref_g20": "fin=fin patrimoine=20311.37616290 frais=226.06049692 impots=0.00000000 interruptions=28 titre=apprenti rang=2 historique=73 md5=256ae68b4faa1286f8b7ac443d2660bf",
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
