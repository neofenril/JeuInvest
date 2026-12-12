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
## RE-GEL n° 2 ter du 2026-12-11 (lot 13, vie, arbitrage 2 C1/C2) : le PEL n'est plus décalé en 08/1984 par un coup dur tiré après une carte (1 partie sur 34 : pref_g11, voiture au mois 5 -> 8) ; voir docs/lots/reference_1984.md.
## RE-GEL n° 3 du 2026-12-12 (lot 14, les actions avant la SICAV) : suite de 1984 D06 (actions) puis D05 (SICAV, échéance au mois 31, lot_14.md §9), file d'accueil et carnet dans le même ordre ; voir docs/lots/reference_1984.md.
## Régénérer (seulement si un changement de règle est voulu et validé) :
##   Godot_console --headless --path godot --script res://tests/test_reference_1984.gd -- --figer

const REFERENCE := {
	"integrale_g7_actif": "fin=fin patrimoine=23500.10495559 frais=61.17845445 impots=7.07212715 interruptions=14 titre=apprenti rang=2 historique=42 md5=a5109029d998461c9bcbbd9f127b79d6",
	"integrale_g7_passif": "fin=fin patrimoine=19968.14434949 frais=0.00000000 impots=0.00000000 interruptions=12 titre=neveu_matelas rang=3 historique=34 md5=ade1f00e80592347d68713a27f12f46b",
	"tout_allume_g7_actif_alterner": "fin=fin patrimoine=15299.77280539 frais=75.47425551 impots=6.22347189 interruptions=27 titre=apprenti rang=2 historique=81 md5=a85c062b351c2ba17a56f8281a83b89a",
	"tout_allume_g7_passif_depenser": "fin=fin patrimoine=8122.85571014 frais=0.00000000 impots=0.00000000 interruptions=26 titre=escargots rang=4 historique=74 md5=5614caabe96b0eecf71de71c08be0e7a",
	"tout_peugeot_g7": "fin=fin patrimoine=21227.43764567 frais=320.66879102 impots=174.60933991 interruptions=27 titre=apprenti rang=2 historique=84 md5=121336e14a27f9c3eaaa110e48594de9",
	"profil_bon_pere_g7": "fin=fin patrimoine=14743.19974438 frais=266.42020298 impots=304.02358415 interruptions=28 titre=bon_pere rang=2 historique=81 md5=90fd14d3ea5e2b17f86cb5b6d4b762f4",
	"profil_golden_boy_g7": "fin=fin patrimoine=18207.90096058 frais=536.58477201 impots=61.77922392 interruptions=27 titre=golden_boy rang=2 historique=78 md5=b731639ea54a380c218b9436dd81a77a",
	"profil_escargots_g7": "fin=fin patrimoine=12782.35417694 frais=0.00000000 impots=0.00000000 interruptions=27 titre=escargots rang=3 historique=79 md5=39a87eedddde02a4c0081ca4359ae483",
	"profil_fourmi_g7": "fin=fin patrimoine=19425.23555985 frais=0.00000000 impots=0.00000000 interruptions=27 titre=fourmi rang=3 historique=74 md5=7eeeae0ea3af9c5472368bba923e68b3",
	"profil_cigale_g7": "fin=fin patrimoine=10603.53300948 frais=0.00000000 impots=0.00000000 interruptions=27 titre=cigale rang=3 historique=76 md5=844aa9169ebe479e05064681c65a9ba9",
	"profil_marin_g7": "fin=fin patrimoine=17983.86753556 frais=263.60126478 impots=37.70632045 interruptions=27 titre=marin rang=2 historique=79 md5=3ce43cb141993ba5d1edc703292565c3",
	"profil_neveu_matelas_g7": "fin=fin patrimoine=12391.42819279 frais=0.00000000 impots=0.00000000 interruptions=26 titre=neveu_matelas rang=3 historique=75 md5=00f3e8befe7c3f5017e34a7a1bb91474",
	"profil_ecureuil_g7": "fin=fin patrimoine=13995.71955296 frais=0.00000000 impots=0.00000000 interruptions=27 titre=ecureuil rang=3 historique=76 md5=eba0b10f7b6e795b911f4f1f516c0e12",
	"profil_apprenti_g7": "fin=fin patrimoine=17083.94917479 frais=98.18868429 impots=11.88117362 interruptions=27 titre=apprenti rang=2 historique=79 md5=6b6d8e012c2bda95326543672b54a13e",
	"pref_g01": "fin=fin patrimoine=15356.15892010 frais=134.80783595 impots=56.92154901 interruptions=25 titre=fourmi rang=2 historique=77 md5=6f1a76ec529f4c44a7684e43d996d38b",
	"pref_g02": "fin=fin patrimoine=23119.54781607 frais=128.21022255 impots=98.11314708 interruptions=26 titre=apprenti rang=2 historique=76 md5=8b1b71e5290f78d97ecf8a0a3b432e95",
	"pref_g03": "fin=fin patrimoine=18446.73363698 frais=85.94155224 impots=101.43956746 interruptions=26 titre=bon_pere rang=2 historique=76 md5=84391800e7c729e3e5f42ad2fa94526b",
	"pref_g04": "fin=fin patrimoine=14284.49202018 frais=540.44884732 impots=0.00000000 interruptions=24 titre=marin rang=2 historique=79 md5=502b69758b12704b36a417dd2ee097b3",
	"pref_g05": "fin=fin patrimoine=12570.16926684 frais=193.24897368 impots=0.00000000 interruptions=27 titre=apprenti rang=2 historique=79 md5=ddae380512100f91090578361ec54ba6",
	"pref_g06": "fin=fin patrimoine=16810.20659751 frais=634.66330029 impots=0.00000000 interruptions=24 titre=golden_boy rang=2 historique=76 md5=a5f2fe00a98159cb687b214b8a334ce6",
	"pref_g07": "fin=fin patrimoine=10356.30673513 frais=0.00000000 impots=0.00000000 interruptions=28 titre=ecureuil rang=3 historique=80 md5=e92b3b7b35b35669405f6b667c50bffa",
	"pref_g08": "fin=fin patrimoine=18492.29421554 frais=85.67219338 impots=28.70834619 interruptions=26 titre=apprenti rang=2 historique=75 md5=1c9043df28ff1b8d289f17103dfd17b5",
	"pref_g09": "fin=fin patrimoine=13401.69397905 frais=271.95820764 impots=0.00000000 interruptions=26 titre=fourmi rang=2 historique=70 md5=a4575e46dd059741e7faf30ba829f0b8",
	"pref_g10": "fin=fin patrimoine=8422.35059623 frais=146.54196756 impots=0.00000000 interruptions=24 titre=neveu_matelas rang=3 historique=74 md5=0b63773139eb094b224fa657da22918c",
	"pref_g11": "fin=fin patrimoine=17481.61205586 frais=0.00000000 impots=0.00000000 interruptions=26 titre=fourmi rang=3 historique=70 md5=03408e4a4541e341c975e81eb04cd8bf",
	"pref_g12": "fin=fin patrimoine=14187.30475304 frais=96.42938018 impots=0.00000000 interruptions=23 titre=apprenti rang=2 historique=74 md5=50cee4e5fa84c0f2458fee43fe7b5ce5",
	"pref_g13": "fin=fin patrimoine=25324.89948912 frais=545.47674828 impots=226.11355722 interruptions=25 titre=fourmi rang=2 historique=71 md5=a53c688e08e206d77c27473f1aa65a2e",
	"pref_g14": "fin=fin patrimoine=15829.43493391 frais=0.00000000 impots=0.00000000 interruptions=25 titre=ecureuil rang=3 historique=71 md5=b405a52aed844a8cc211f9f6f7126740",
	"pref_g15": "fin=fin patrimoine=13132.98434813 frais=0.00000000 impots=0.00000000 interruptions=25 titre=escargots rang=3 historique=72 md5=eb3ce5068f94972b24a1594b340eadb6",
	"pref_g16": "fin=fin patrimoine=11284.53546827 frais=63.08785766 impots=25.68407971 interruptions=23 titre=neveu_matelas rang=3 historique=73 md5=dba1414a2817d4985edb1e1fea9f9bd1",
	"pref_g17": "fin=fin patrimoine=12224.28450028 frais=0.00000000 impots=0.00000000 interruptions=25 titre=neveu_matelas rang=3 historique=72 md5=01b3f0c9866c99078d5cd17dbc7ebe6d",
	"pref_g18": "fin=fin patrimoine=15095.55778961 frais=0.00000000 impots=0.00000000 interruptions=24 titre=ecureuil rang=3 historique=67 md5=e7056c48d31f3052f7832949ab61d06f",
	"pref_g19": "fin=fin patrimoine=22130.42435594 frais=101.55482370 impots=72.51827071 interruptions=24 titre=fourmi rang=2 historique=73 md5=28a1f901f54cc38b64ded7aa4030e740",
	"pref_g20": "fin=fin patrimoine=16132.59082344 frais=240.96733802 impots=0.00000000 interruptions=25 titre=apprenti rang=2 historique=74 md5=2a6558f4e2c3102ea85406191fddf1f5",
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
