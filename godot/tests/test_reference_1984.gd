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
## RE-GEL n° 2 du 2026-12-11 (lot 13, vie complète, commit 2) : naissance tirée dans 1984-10 -> 1985-12 (jumeaux 1/6), héritage tiré dans 1986-06 -> 1988-09, nouveaux types de vie du monde ; voir docs/lots/reference_1984.md.
## Régénérer (seulement si un changement de règle est voulu et validé) :
##   Godot_console --headless --path godot --script res://tests/test_reference_1984.gd -- --figer

const REFERENCE := {
	"integrale_g7_actif": "fin=fin patrimoine=23655.18347275 frais=45.62095596 impots=7.35501224 interruptions=13 titre=apprenti rang=2 historique=42 md5=6d35487d2f904bf9b6091d8c023a23ae",
	"integrale_g7_passif": "fin=fin patrimoine=20277.81127666 frais=0.00000000 impots=0.00000000 interruptions=12 titre=neveu_matelas rang=3 historique=34 md5=d66332a1a3f7fd298fb938b98811f411",
	"tout_allume_g7_actif_alterner": "fin=fin patrimoine=15133.11766067 frais=45.62095596 impots=5.47618703 interruptions=28 titre=apprenti rang=2 historique=85 md5=80a2881d06b911e48bd549c99b9e2c61",
	"tout_allume_g7_passif_depenser": "fin=fin patrimoine=9255.74733039 frais=0.00000000 impots=0.00000000 interruptions=26 titre=cigale rang=3 historique=73 md5=d30e5ab8c0e04a6f6451238340548b46",
	"tout_peugeot_g7": "fin=fin patrimoine=22324.84491545 frais=329.03503242 impots=188.10198544 interruptions=27 titre=apprenti rang=1 historique=81 md5=45c939b9838d6b300205c7a4a5b61839",
	"profil_bon_pere_g7": "fin=fin patrimoine=15011.69389559 frais=343.06499905 impots=290.61844341 interruptions=26 titre=marin rang=2 historique=75 md5=a0fe1787becfc15c4433378702715e53",
	"profil_golden_boy_g7": "fin=fin patrimoine=17527.71538105 frais=574.16750147 impots=0.00000000 interruptions=26 titre=golden_boy rang=2 historique=79 md5=85b569855efeb741da0346a3852faf1d",
	"profil_escargots_g7": "fin=fin patrimoine=13784.22880226 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=76 md5=180cc34ab1f6ba7e7f058d5310481d9f",
	"profil_fourmi_g7": "fin=fin patrimoine=19742.20110101 frais=0.00000000 impots=0.00000000 interruptions=26 titre=fourmi rang=3 historique=75 md5=7dfa4c82a683cbb406749b2a1709e271",
	"profil_cigale_g7": "fin=fin patrimoine=10950.90986550 frais=0.00000000 impots=0.00000000 interruptions=26 titre=cigale rang=3 historique=75 md5=bfad5787fc1121efd4486bb448e0dc0e",
	"profil_marin_g7": "fin=fin patrimoine=17367.53866618 frais=356.39523165 impots=0.00000000 interruptions=26 titre=marin rang=2 historique=79 md5=7f7b829dd0fd842a4c1301dd7cdf10ed",
	"profil_neveu_matelas_g7": "fin=fin patrimoine=11908.36023032 frais=0.00000000 impots=0.00000000 interruptions=26 titre=neveu_matelas rang=3 historique=75 md5=fe1c926c0cbeb2cb60883eefd041a465",
	"profil_ecureuil_g7": "fin=fin patrimoine=13784.22880226 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=76 md5=180cc34ab1f6ba7e7f058d5310481d9f",
	"profil_apprenti_g7": "fin=fin patrimoine=16800.31012109 frais=130.28259355 impots=0.00000000 interruptions=26 titre=apprenti rang=2 historique=75 md5=19d7d153e710c7499831194ce6859c93",
	"pref_g01": "fin=fin patrimoine=14160.32933179 frais=138.49183537 impots=45.54169368 interruptions=26 titre=fourmi rang=2 historique=77 md5=166ae0169d1f556127aaa27d4c68239f",
	"pref_g02": "fin=fin patrimoine=24490.68897985 frais=163.84200202 impots=90.40307329 interruptions=24 titre=apprenti rang=2 historique=71 md5=5230ab3f0f8c014d339113c9dc33ed6d",
	"pref_g03": "fin=fin patrimoine=16800.87888441 frais=102.99217679 impots=79.90691260 interruptions=26 titre=apprenti rang=2 historique=77 md5=09e1cc21b45f417cf82e8074376c9344",
	"pref_g04": "fin=fin patrimoine=15720.31188827 frais=589.76375441 impots=0.00000000 interruptions=24 titre=bon_pere rang=2 historique=78 md5=570e23384f629f1d034751b623cd4d40",
	"pref_g05": "fin=fin patrimoine=13814.55602874 frais=276.82172767 impots=0.00000000 interruptions=27 titre=marin rang=2 historique=78 md5=c224c27f4186e818ff438e09f0d1e4e8",
	"pref_g06": "fin=fin patrimoine=17584.46991976 frais=666.91069204 impots=0.00000000 interruptions=24 titre=bon_pere rang=2 historique=75 md5=27baad8ed6b34c012d8873789ba7f254",
	"pref_g07": "fin=fin patrimoine=10710.95947248 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=79 md5=329ae2e569755c8d6c26e652c5d4ccfc",
	"pref_g08": "fin=fin patrimoine=18989.75086742 frais=91.99204971 impots=29.46239458 interruptions=26 titre=apprenti rang=2 historique=77 md5=bacaf41ea5f6e3dc2ba572a18063819d",
	"pref_g09": "fin=fin patrimoine=15034.58971350 frais=306.07017301 impots=0.00000000 interruptions=24 titre=fourmi rang=2 historique=70 md5=2ce9f12d1e174392dc2013def01b61bb",
	"pref_g10": "fin=fin patrimoine=9240.68163461 frais=159.07637931 impots=0.00000000 interruptions=25 titre=neveu_matelas rang=3 historique=76 md5=e781124c725eb772baad3c9de2a63fe6",
	"pref_g11": "fin=fin patrimoine=16804.37771650 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=75 md5=58cfbfcfef562f29ab695564e5f47bf2",
	"pref_g12": "fin=fin patrimoine=14646.90199009 frais=125.39208481 impots=14.83478706 interruptions=26 titre=apprenti rang=2 historique=76 md5=bd25e9b20af99016d26c806c9b8ee717",
	"pref_g13": "fin=fin patrimoine=26245.40095818 frais=575.63364482 impots=232.06784431 interruptions=24 titre=fourmi rang=2 historique=70 md5=7394b94bf8f5360683781673211fec4d",
	"pref_g14": "fin=fin patrimoine=16068.73265007 frais=0.00000000 impots=0.00000000 interruptions=26 titre=ecureuil rang=3 historique=75 md5=6fdcfa804eb51a4d9bcc0606599e53d0",
	"pref_g15": "fin=fin patrimoine=14210.74218503 frais=0.00000000 impots=0.00000000 interruptions=23 titre=escargots rang=3 historique=69 md5=4f201b49fd7efb63d87681157a7f5e98",
	"pref_g16": "fin=fin patrimoine=11209.51641711 frais=62.56292757 impots=25.34289069 interruptions=24 titre=escargots rang=4 historique=69 md5=ac6398651ed2ed0ccce9bf91f61ab783",
	"pref_g17": "fin=fin patrimoine=12533.95142745 frais=0.00000000 impots=0.00000000 interruptions=24 titre=neveu_matelas rang=3 historique=73 md5=b5ecbd5d5da8d528dfa7d0d71871c2b2",
	"pref_g18": "fin=fin patrimoine=15703.98654749 frais=0.00000000 impots=0.00000000 interruptions=24 titre=ecureuil rang=3 historique=66 md5=a80788918ea1b14f828af6c25bf4c9b6",
	"pref_g19": "fin=fin patrimoine=21167.26115459 frais=116.63537011 impots=59.99580769 interruptions=24 titre=fourmi rang=3 historique=73 md5=fdf1ed02858f4da9cb8b5cefafd920c4",
	"pref_g20": "fin=fin patrimoine=16294.38672093 frais=248.68903721 impots=0.00000000 interruptions=26 titre=apprenti rang=2 historique=72 md5=ee0c895c54a540b1ee05161af89647ca",
}

var _n_journal := 0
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
	if OS.get_cmdline_user_args().has("--journal"):   # lot 13 vie : une ligne par partie (pauses « mois relatif:id », cartes, titre) pour le journal du re-gel
		var pauses := []
		for it: Dictionary in e.banque["interruptions_liste"]:
			pauses.append("%d:%s" % [int(it.get("m", 0)) - e.m_depart, str(it.get("id", it.get("kind", "?")))])
		var cartes := []
		for j: Dictionary in e.foyer.get("jouees", []):
			cartes.append(str(j["id"]))
		var abandons := []
		for sid in (e.foyer.get("creneaux", {}) as Dictionary):
			if str(e.foyer["creneaux"][sid].get("etat", "")) == "abandonne":
				abandons.append("%s=%s" % [sid, str(e.foyer["creneaux"][sid].get("abandon", "?"))])
		print("A|%d|%s" % [_n_journal, " ".join(PackedStringArray(abandons))])
		print("J|%d|%s|%.2f|%s|%s|%s" % [_n_journal, titre, e.patrimoine(e.joueur), " ".join(PackedStringArray(pauses)), " ".join(PackedStringArray(cartes)), str(e.calendrier.filter(func(x: Dictionary) -> bool: return x["type"] in ["naissance", "deces_parent"]).map(func(x: Dictionary) -> String: return "%s@%d" % [x["type"], int(x["m"]) - e.m_depart]))])
		_n_journal += 1
	return "fin=%s patrimoine=%.8f frais=%.8f impots=%.8f interruptions=%d titre=%s rang=%d historique=%d md5=%s" % [
		e.fin, e.patrimoine(e.joueur), float(e.stats["frais"]), float(e.stats["impots"]),
		(e.banque["interruptions_liste"] as Array).size(), titre, rang, e.historique.size(), textes.md5_text()]
