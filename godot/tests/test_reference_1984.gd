extends SceneTree
## Lot 09-L, L0 / CA-L1 : non-régression au bit près de 1984-1988, figée AVANT la migration vers les chapitres
## (état de main après le lot 08b). Ce test appelle Donnees.config_demo, qui reste un alias pour toujours ; ses valeurs
## attendues (REFERENCE ci-dessous) ne doivent plus jamais changer pendant le lot 09.
## Chaque partie est résumée par une ligne : patrimoine final (8 décimales, euros internes), frais, impôts, nombre
## d'interruptions, titre, rang du joueur dans le classement final, nombre d'entrées d'historique et empreinte md5 de la
## suite des textes de l'historique.
## Reference recalculee le 2026-12-09 (recette lot 11, M2 / A1) : SEULS les md5 de l'historique ont change (centimes retires des textes joueur sous 1 000 F : le
## patrimoine, les frais, les impots, les interruptions, le titre, le rang et le nombre d'entrees sont identiques a la reference precedente).
## Régénérer (seulement si un changement de règle est voulu et validé) :
##   Godot_console --headless --path godot --script res://tests/test_reference_1984.gd -- --figer

const REFERENCE := {
	"integrale_g7_actif": "fin=fin patrimoine=26242.45879351 frais=132.64355118 impots=10.46605823 interruptions=11 titre=apprenti rang=2 historique=34 md5=f959b7f8fe8ebd624fad2e6fd040e1ff",
	"integrale_g7_passif": "fin=fin patrimoine=22205.06363415 frais=0.00000000 impots=0.00000000 interruptions=11 titre=neveu_matelas rang=3 historique=25 md5=0217fc8a71116ebba94dc1f93b8d2416",
	"tout_allume_g7_actif_alterner": "fin=fin patrimoine=17406.22626259 frais=119.21486975 impots=17.58231861 interruptions=27 titre=bon_pere rang=2 historique=78 md5=775cbc8d508922bcd682aff11197c945",
	"tout_allume_g7_passif_depenser": "fin=fin patrimoine=10664.67302928 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=4 historique=68 md5=ca0ff515973831ef9780832c33c89005",
	"tout_peugeot_g7": "fin=fin patrimoine=33220.89197550 frais=363.62366541 impots=193.22729996 interruptions=27 titre=apprenti rang=1 historique=73 md5=20a0b18cebca1fef50f46503ffe33da6",
	"profil_bon_pere_g7": "fin=fin patrimoine=16864.02192955 frais=288.72760741 impots=261.26583987 interruptions=27 titre=bon_pere rang=2 historique=74 md5=7e57a4d11c4194b5537387c3afe8712b",
	"profil_golden_boy_g7": "fin=fin patrimoine=20745.72727897 frais=491.78599433 impots=46.21831483 interruptions=26 titre=golden_boy rang=2 historique=72 md5=ad2946b8673b87b05f799e67782b5959",
	"profil_escargots_g7": "fin=fin patrimoine=14647.00163974 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=3 historique=67 md5=22449f9f9a7c0565ea9a829cbf06bfce",
	"profil_fourmi_g7": "fin=fin patrimoine=21426.75972760 frais=0.00000000 impots=0.00000000 interruptions=26 titre=fourmi rang=3 historique=70 md5=1227780afcd78f55171df5ad5d9403e3",
	"profil_cigale_g7": "fin=fin patrimoine=14365.68190511 frais=0.00000000 impots=0.00000000 interruptions=26 titre=cigale rang=3 historique=68 md5=38924de1d4a62e89ac4386e831c800d2",
	"profil_marin_g7": "fin=fin patrimoine=20428.07360492 frais=325.85764530 impots=0.00000000 interruptions=26 titre=marin rang=2 historique=72 md5=88ebaf23f20f8add701fbf3aa9273ebf",
	"profil_neveu_matelas_g7": "fin=fin patrimoine=13911.83709643 frais=0.00000000 impots=0.00000000 interruptions=26 titre=neveu_matelas rang=3 historique=70 md5=f55bb27f23c4f8df10dff6d01f26018c",
	"profil_ecureuil_g7": "fin=fin patrimoine=15871.09110855 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=68 md5=646532c228cfdd43f556b5deb7c40c54",
	"profil_apprenti_g7": "fin=fin patrimoine=19057.19176822 frais=121.54247422 impots=0.00000000 interruptions=26 titre=apprenti rang=2 historique=69 md5=4a370ec4e579cb83f2ae9260822b38a4",
	"pref_g01": "fin=fin patrimoine=12989.06313624 frais=76.98719809 impots=27.11460530 interruptions=27 titre=fourmi rang=2 historique=76 md5=bb87e88c6081a3d8533f3af841f3527f",
	"pref_g02": "fin=fin patrimoine=14713.21732221 frais=108.78650203 impots=72.21593711 interruptions=26 titre=apprenti rang=2 historique=73 md5=1385218a386047cad22569f577570903",
	"pref_g03": "fin=fin patrimoine=17602.51850253 frais=105.76423801 impots=72.99939913 interruptions=27 titre=bon_pere rang=2 historique=75 md5=73a1e02fd30bb8759415045f3509bba9",
	"pref_g04": "fin=fin patrimoine=12870.97758596 frais=397.70564463 impots=51.81853630 interruptions=25 titre=marin rang=2 historique=68 md5=9f3691f53625324a75521ce9801bfa0a",
	"pref_g05": "fin=fin patrimoine=15113.91745735 frais=217.66400054 impots=0.00000000 interruptions=26 titre=marin rang=2 historique=76 md5=ec3e28b174c427ad22321e3de8d69c56",
	"pref_g06": "fin=fin patrimoine=17084.91869957 frais=480.60326859 impots=0.00000000 interruptions=27 titre=bon_pere rang=2 historique=75 md5=a60781dac916ae48fc6df5ba81ab7740",
	"pref_g07": "fin=fin patrimoine=12688.05827619 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=71 md5=40fcf7cde9752a9af5400f5f45abdef1",
	"pref_g08": "fin=fin patrimoine=21539.46711335 frais=73.42678330 impots=30.27699671 interruptions=27 titre=apprenti rang=2 historique=76 md5=230e764cd88ab3fedb6d03203284e36e",
	"pref_g09": "fin=fin patrimoine=12184.16641937 frais=129.57828973 impots=0.00000000 interruptions=27 titre=fourmi rang=2 historique=72 md5=0afc8eef25bba39e97737f146c029b24",
	"pref_g10": "fin=fin patrimoine=8491.85751670 frais=112.47450333 impots=12.95384116 interruptions=26 titre=fourmi rang=3 historique=73 md5=f1f49d661851dadbf442f4a2cbf94b60",
	"pref_g11": "fin=fin patrimoine=17717.34362206 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=73 md5=19acc0eed0ae3079e3115eeaae96f840",
	"pref_g12": "fin=fin patrimoine=14461.44477988 frais=110.82218441 impots=10.79478402 interruptions=27 titre=golden_boy rang=2 historique=73 md5=d8420632645e2d635d0d1a248bce26f0",
	"pref_g13": "fin=fin patrimoine=25657.16950328 frais=552.57922851 impots=178.03478386 interruptions=26 titre=fourmi rang=2 historique=72 md5=83eaf24f027e5d9a09ba6d02a0bfe502",
	"pref_g14": "fin=fin patrimoine=16230.16446437 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=73 md5=29ec93406178848cb7fdbd3cbc77ff26",
	"pref_g15": "fin=fin patrimoine=11317.04897830 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=4 historique=72 md5=69683c7cace0ca8db9e9bcbb0a1ae883",
	"pref_g16": "fin=fin patrimoine=11555.25909493 frais=55.34119125 impots=20.53117077 interruptions=26 titre=escargots rang=4 historique=72 md5=6c4bab06d9610f64c3378af6685c7ad5",
	"pref_g17": "fin=fin patrimoine=14580.74147251 frais=0.00000000 impots=0.00000000 interruptions=25 titre=neveu_matelas rang=3 historique=70 md5=a913c081e380ecbb2a44c9eb28309882",
	"pref_g18": "fin=fin patrimoine=15692.56362781 frais=0.00000000 impots=0.00000000 interruptions=25 titre=fourmi rang=3 historique=71 md5=9d3f65965eb0bce2165dd5061b0e827c",
	"pref_g19": "fin=fin patrimoine=21698.70654381 frais=89.40729723 impots=62.61616470 interruptions=27 titre=fourmi rang=2 historique=73 md5=ecfb2b21f3d3cbd404bb3f39c6823811",
	"pref_g20": "fin=fin patrimoine=20311.37616290 frais=226.06049692 impots=0.00000000 interruptions=27 titre=apprenti rang=2 historique=72 md5=f27640a8b6e5f5e49127a1e0fc02b47e",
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
