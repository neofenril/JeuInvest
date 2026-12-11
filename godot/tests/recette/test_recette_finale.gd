extends Node
## Recette finale du lot 10 (testeur) : UNE partie reelle complete par la vraie scene principale (saut « prochain courrier »),
## sauvegarde et records ISOLES. Sans TESTEUR_FINALE=1 le test se termine tout de suite (il n'est pas une verification du jeu en serie).
## Variables : TESTEUR_CH = 1984 | 1989 (chapitre de depart), TESTEUR_GRAINE, TESTEUR_ACTIF = 1 | 0, TESTEUR_REPRISE = 1 (sauvegarde puis
## reprise a la carte de passage 1988 -> 1989), TESTEUR_RAZ = 1 (efface le records isole), TESTEUR_FMT = tel, TESTEUR_IMG = dossier de photos.

var ok := 0
var ko := 0
var scene: Node
var modales: Modales
var seq: Node
var vus: Dictionary = {}
var motifs: Array[RegEx] = []
var chemin_records := "user://recette_finale_records.sav"
var notifs: Array = []
var ecran_vus: Dictionary = {}
var residus_ecran := 0
var audit_fait := false
var t_scan := 0
var theme_vu := ""
var appel_vu: Dictionary = {}
var morel_vu: Dictionary = {}


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		ok += 1
		print("OK  ", nom, ("  [" + detail + "]") if detail != "" else "")
	else:
		ko += 1
		print("KO  ", nom, "  [", detail, "]")


var _th2 := ""
func _process(_d: float) -> void:
	if scene == null or not is_instance_valid(scene) or Partie.etat == null:
		return
	var v: Node = scene.get("ville")
	if v == null:
		return
	var t := str(v.call("theme_actuel"))
	if t != _th2:
		_th2 = t
		var mais: Node = v.get("maison")
		print("THEMEPROC %s a %s t=%d modale_moteur=%s ouverte=%s porte=%s" % [t, Dates.texte(Partie.etat.ab_courant()), Time.get_ticks_msec(), str(Partie.etat.modale.get("kind", "")), str(modales.ouverte() if modales != null else false), str(mais.get("porte_ouverte")) if mais != null else "?"])


func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	if OS.get_environment("TESTEUR_FINALE") != "1":
		get_tree().quit(0)
		return
	for p in ["\\{[A-Za-z_0-9]+\\}", "%[sdf]", "\\bnull\\b", "\\bNaN\\b", "\\binf\\b", "<[a-z_]+>", "\\$\\{", "TODO", "XXX", "\\[\\[", "\\bnan\\b", "\\bundefined\\b", "\\bFLAG\\b", "\\bTBD\\b", "§"]:
		var re := RegEx.new()
		re.compile(p)
		motifs.append(re)
	if OS.get_environment("TESTEUR_FMT") == "tel2":
		Ecran.basculer_telephone("169")
		await get_tree().create_timer(0.5).timeout
	elif OS.get_environment("TESTEUR_FMT") == "tel":
		Ecran.basculer_telephone()
		await get_tree().create_timer(0.5).timeout
	var pid := OS.get_process_id()
	Partie.chemin_sauvegarde = "user://recette_finale_%d.sav" % pid
	Partie.chemin_records = chemin_records
	if OS.get_environment("TESTEUR_RAZ") == "1":
		Records.effacer(chemin_records)
	if OS.get_environment("TESTEUR_OUVRIR") == "1":
		Donnees.ouvrir_pour_test(["1977", "2004"])
	var ch := OS.get_environment("TESTEUR_CH") if OS.get_environment("TESTEUR_CH") != "" else "1984"
	var graine := int(OS.get_environment("TESTEUR_GRAINE")) if OS.get_environment("TESTEUR_GRAINE") != "" else 7
	var actif := OS.get_environment("TESTEUR_ACTIF") != "0"
	var reprise := OS.get_environment("TESTEUR_REPRISE") == "1"
	var r := await _partie(ch, graine, actif, reprise)
	Partie.notif_recue.disconnect(_noter_notif)
	var dossiers := Records.lire(chemin_records)
	print("RECETTE records apres : ", str(dossiers["chapitres"]))
	# scan des notifications et de l'historique
	var n_res := 0
	for n in notifs:
		n_res += _scanner(str(n), "notif")
	for h in Partie.etat.historique:
		n_res += _scanner(str(h), "historique")
	print("RECETTE residus dans les donnees brutes (informatif) : %d" % n_res)
	verifier("aucun jeton / gabarit residuel A L'ECRAN ni dans les modales (%d textes vus)" % ecran_vus.size(), residus_ecran == 0 and int(r["residus"]) == 0, "%d + %d" % [residus_ecran, int(r["residus"])])
	Sauvegarde.effacer(Partie.chemin_sauvegarde)
	print("=== recette finale %s graine %d actif=%s reprise=%s : %d OK, %d KO ===" % [ch, graine, str(actif), str(reprise), ok, ko])
	get_tree().quit(1 if ko > 0 else 0)


func _scan_ecran() -> void:
	for n: Node in get_tree().root.find_children("*", "Control", true, false):
		var txt := ""
		if n is Label:
			txt = (n as Label).text
		elif n is RichTextLabel:
			txt = (n as RichTextLabel).text
		elif n is Button:
			txt = (n as Button).text
		if txt == "" or ecran_vus.has(txt) or not (n as Control).is_visible_in_tree():
			continue
		ecran_vus[txt] = true
		var nr := _scanner(txt, "ECRAN")
		residus_ecran += nr
		if nr > 0:
			print("RESIDU chemin : ", n.get_path(), " ancetres : ", n.get_parent().name, " / ", n.get_parent().get_parent().name, " ab=", Dates.texte(Partie.etat.ab_courant()))
			_photo_residu.call_deferred("residu_%d" % residus_ecran)


func _photo_residu(nom: String) -> void:
	await _photo(nom)


func _audit_historique() -> void:
	audit_fait = true
	var e := Partie.etat
	var nb := e.historique.size()
	scene.call("ouvrir_historique", "")
	await get_tree().create_timer(1.2).timeout
	_scan_ecran()
	await _photo("historique")
	if modales.ouverte():
		modales.fermer("fermer")
	await _images(10)
	var relus := 0
	for i in nb:
		if modales.relire_historique(e, i):
			relus += 1
			await _images(6)
			_scan_ecran()
			residus_ecran += _scanner_modale("relecture%d" % i)
			if modales.ouverte():
				modales.fermer("fermer")
			await _images(4)
	print("RECETTE audit historique : %d entrees, %d relues" % [nb, relus])
	verifier("audit historique : toutes les entrees relisibles", relus == nb, "%d / %d" % [relus, nb])
	await _images(10)

func _noter_notif(n: Dictionary) -> void:
	notifs.append(n)
	if str(n.get("titre", "")).contains("retraite") or str(n.get("texte", "")).contains("Morel"):
		print("MOREL notif %s : %s | pause=%s" % [Dates.texte(Partie.etat.ab_courant()), str(n), str(n.get("pause", "?"))])
		_photo_residu.call_deferred("morel_notif")


func _scanner(texte: String, ou: String) -> int:
	var c := 0
	for re in motifs:
		var m := re.search(texte)
		if m != null:
			c += 1
			print("RESIDU %s : « %s » dans « %s »" % [ou, m.get_string(), texte.substr(maxi(0, m.get_start() - 40), 120)])
	return c


func _textes_modale() -> Array:
	var out: Array = []
	if modales.courant == null:
		return out
	for l: Node in modales.courant.find_children("*", "Label", true, false):
		out.append((l as Label).text)
	for l: Node in modales.courant.find_children("*", "RichTextLabel", true, false):
		out.append((l as RichTextLabel).text)
	for l: Node in modales.courant.find_children("*", "Button", true, false):
		out.append((l as Button).text)
	return out


func _scanner_modale(cle: String) -> int:
	var n := 0
	for t in _textes_modale():
		n += _scanner(str(t), "modale " + cle)
	return n


func _partie(ch: String, graine: int, actif: bool, reprise: bool) -> Dictionary:
	StrategieTest.politique_projets = "plus_cher"
	StrategieTest.politique_echeance = "vendre"
	StrategieTest.politique_cartes = "epargner" if graine == 7 else "alterner"
	scene = load("res://scenes/principal.tscn").instantiate()
	add_child(scene)
	await _images(5)
	modales = scene.get("modales")
	seq = scene.get("sequences")
	var cfg := Donnees.config_chapitre(ch, graine)
	cfg["cartes"] = true
	cfg["projets"] = true
	cfg["rue"] = true
	scene.set("_ignorer_modales", true)
	Partie.nouvelle_partie(cfg)
	scene.set("_ignorer_modales", false)
	scene.call("_apres_mise_en_place")
	Partie.etat.resolution_auto()
	Partie.notif_recue.connect(_noter_notif)
	scene.call("demarrer_direct", 0)
	var e := Partie.etat
	print("RECETTE depart : chapitre=%s fin=%s prenom=%s patrimoine=%.2f ab=%s" % [e.chapitre_depart, str(cfg.get("fin", "")), str(e.get("prenom")), e.patrimoine(e.joueur), Dates.texte(e.ab_courant())])
	var res := {"residus": 0}
	var t0 := Time.get_ticks_msec()
	var sig := ""
	var t_vu := Time.get_ticks_msec()
	var traite := ""
	var repris := false
	var interruptions := 0
	var instants: Array = []   # Lot 11 : TESTEUR_INSTANTS="1991-06,1993-06" = photos du carnet et de Mon foyer a ces dates
	for s_i in OS.get_environment("TESTEUR_INSTANTS").split(",", false):
		instants.append(Dates.lire(s_i))
	while Time.get_ticks_msec() - t0 < 1500000:
		await get_tree().process_frame
		e = Partie.etat
		if Time.get_ticks_msec() - t_scan > 250:
			t_scan = Time.get_ticks_msec()
			_scan_ecran()
		if modales.genre_courant == "fin" and modales.courant != null:
			break
		var kind := str(e.modale.get("kind", ""))
		var s := "%d|%s|%s|%s|%s|%s" % [e.ab_courant(), str(e.modale.get("id", "")), str(modales.ouverte()), str(seq.occupe), modales.genre_courant, str(Partie.saut_actif)]
		if kind == "carte":
			s += "|" + modales.etat_carte().phase
		elif kind == "projet":
			s += "|" + modales.etat_projet().phase + str(modales.etat_projet().en_confirmation)
		if s != sig:
			sig = s
			t_vu = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - t_vu > 40000:
			verifier("bloque : %s" % s, false)
			break
		if modales.ouverte() and modales.genre_courant == "intro":
			await get_tree().create_timer(1.2).timeout
			res["residus"] += _scanner_modale("intro")
			await _photo("intro_" + ch)
			modales.fermer("commencer")
			await _images(10)
			continue
		# Lot 12-F : journal du theme du decor (THEMECHG) et portrait du banquier a la fenetre (MOREL)
		var th := str(scene.get("ville").call("theme_actuel"))
		if th != theme_vu:
			print("THEMECHG %s -> %s a %s t=%d (genre modale=%s ouverte=%s kind=%s)" % [theme_vu, th, Dates.texte(e.ab_courant()), Time.get_ticks_msec(), modales.genre_courant, str(modales.ouverte()), str(e.modale.get("kind", ""))])
			if theme_vu != "" and th == "1990":
				for k in 6:
					await get_tree().create_timer(0.2).timeout
					print("THEMESNAP %d t=%d genre=%s ouverte=%s porte=%s" % [k, Time.get_ticks_msec(), modales.genre_courant, str(modales.ouverte()), str(scene.get("ville").get("maison").get("porte_ouverte"))])
					await _photo("theme_%d" % k)
			theme_vu = th
		if modales.ouverte() and modales.genre_courant == "appel" and modales.portrait != null and e.ab_courant() >= Dates.lire("2002-03") and not morel_vu.has(e.ab_courant()) and morel_vu.size() < 3:
			morel_vu[e.ab_courant()] = true
			await _images(10)
			print("MOREL %s : portrait.ab=%s prefixe=%s identite=%s Noms=%s banque.ville=%s" % [Dates.texte(e.ab_courant()), str(modales.portrait.ab), Portrait.prefixe(modales.portrait.ab), str(Banquier.identite(e.ab_courant())), Noms.banquier(e.ab_courant()), str(scene.get("ville").get("banque").get("banquier"))])
			await _photo("morel_appel_" + Dates.texte(e.ab_courant()).replace(" ", "_"))
		if modales.ouverte() and modales.genre_courant == "appel" and modales.courant != null and not appel_vu.has(e.ab_courant()) and appel_vu.size() < 14:
			appel_vu[e.ab_courant()] = true
			await _images(25)
			if modales.genre_courant == "appel" and modales.courant != null:
				var vpr := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(1.0)
				var rc := modales.courant.get_global_rect()
				var hors := 0
				for b: Node in modales.courant.find_children("*", "Button", true, false):
					if (b as Button).is_visible_in_tree() and not vpr.encloses((b as Button).get_global_rect()):
						hors += 1
				print("APPEL %s dans_ecran=%s boutons_hors_ecran=%d rect=%s vue=%s" % [Dates.texte(e.ab_courant()), str(vpr.encloses(rc)), hors, str(rc), str(vpr.size)])
				await _photo("appel_" + Dates.texte(e.ab_courant()).replace(" ", "_"))
		# Lot 12-F : ecran de choix de l'objectif (apres COMMENCER). TESTEUR_OBJ = rang 0 | 1 | 2 (defaut 1).
		if modales.ouverte() and modales.genre_courant == "objectif" and modales.courant != null:
			await get_tree().create_timer(1.2).timeout
			if modales.genre_courant != "objectif" or modales.courant == null:
				continue
			_scan_ecran()
			res["residus"] += _scanner_modale("objectif")
			await _photo("objectif_choix_" + ch)
			var cho: ChoixObjectif = modales.etat_objectif()
			var rang := int(OS.get_environment("TESTEUR_OBJ")) if OS.get_environment("TESTEUR_OBJ") != "" else 1
			cho.choisir_rang(rang)
			await _images(4)
			print("RECETTE objectif choisi : ", cho.choisi())
			cho.valider()
			await _images(20)
			continue
		if not e.modale.is_empty():
			if not modales.ouverte():
				continue
			var cle := "%d|%s|%s|%s" % [e.ab_courant(), str(e.modale.get("id", "")), str(e.modale.get("etape", "")), kind]
			if kind == "carte" or kind == "projet":
				var mm: ModaleCarte = modales.etat_carte() if kind == "carte" else modales.etat_projet()
				if mm.phase == "conclusion":
					mm.passer()
					continue
				if mm.phase != "attente" or modales.genre_courant != kind:
					continue
				if traite == cle and kind == "carte":
					continue
				if traite == cle and kind == "projet" and not (mm as ModaleProjet).en_confirmation:
					continue
				if traite != cle:
					interruptions += 1
					await _images(15)
					res["residus"] += _scanner_modale(kind + str(e.modale.get("id", "")))
					print("RECETTE modale %s %s %s" % [Dates.texte(e.ab_courant()), kind, str(e.modale.get("id", ""))])
					print("RECETTE textes %s %s : %s" % [Dates.texte(e.ab_courant()), str(e.modale.get("id", "")), " || ".join(PackedStringArray(_textes_modale().map(func(x): return str(x))))])
					# Lot 11 : la carriere a choix (K4/K5) n'existe plus : plus de photo speciale.
				traite = cle
				await _agir(e, kind, mm, actif)
			elif traite != cle:
				traite = cle
				interruptions += 1
				await _images(20)
				print("RECETTE modale %s %s %s" % [Dates.texte(e.ab_courant()), kind, str(e.modale.get("id", ""))])
				res["residus"] += _scanner_modale(kind + str(e.modale.get("id", "")))
				# Lot 11 : photo des courriers de revenu subi.
				if kind == "vie" and str(e.contenu_modale().get("effet", "")) == "revenu":
					await _photo("revenu_" + str(e.contenu_modale().get("titre", "x")).to_lower().replace(" ", "_").replace("ô", "o"))
				if kind in ["gazette", "passage", "vie", "marche"]:
					print("RECETTE textes %s %s : %s" % [Dates.texte(e.ab_courant()), str(e.modale.get("id", "")), " || ".join(PackedStringArray(_textes_modale().map(func(x): return str(x))))])
				if kind == "passage":
					await get_tree().create_timer(1.5).timeout
					await _photo("passage")
					if reprise and not repris and (OS.get_environment("TESTEUR_REPRISE_A") == "" or Dates.texte(e.ab_courant()) == OS.get_environment("TESTEUR_REPRISE_A")):
						repris = true
						await _reprise_au_passage()
						traite = ""
						e = Partie.etat
						continue
				if kind in ["gazette", "marche"] and not vus.has(kind):
					vus[kind] = true
					await _photo(kind + "_" + ch)
				if modales.ouverte() and not e.modale.is_empty():
					modales.fermer(StrategieTest.choix_modale(e, actif))
			continue
		if modales.ouverte() and modales.genre_courant == "banque":
			await _images(20)
			res["residus"] += _scanner_modale("banque")
			if modales.ouverte() and modales.genre_courant == "banque":
				modales.fermer("fermer")
			continue
		if not instants.is_empty() and not seq.occupe and not modales.ouverte() and not Partie.saut_actif and not Partie.bloquee and e.modale.is_empty() and e.fin == "" and e.ab_courant() >= int(instants[0]):
			var ab_p: int = int(instants.pop_front())
			await _photos_etat(e, ab_p)
			if instants.is_empty() and OS.get_environment("TESTEUR_STOP") == "1":
				print("RECETTE arret apres les instants demandes")
				break
			continue
		if seq.occupe or modales.ouverte() or Partie.saut_actif or Partie.bloquee:
			continue
		if not audit_fait and e.m >= e.m_fin - 3:
			await _audit_historique()
			continue
		if e.m >= e.m_fin:
			StrategieTest.jouer_mois(e, actif)
			Partie.changer_vitesse(3)
			continue
		StrategieTest.jouer_mois(e, actif)
		Partie.sauter_jusqu_au_prochain_arret()
	e = Partie.etat
	verifier("partie finie, ecran de fin ouvert (fin=%s %s)" % [e.fin, Dates.texte(e.ab_courant())], e.fin == "fin" and modales.genre_courant == "fin", "")
	await get_tree().create_timer(4.0).timeout
	var mf: ModaleReleveFin = modales.etat_fin()
	var f: Dictionary = mf.infos_fin
	res["residus"] += _scanner_modale("fin")
	print("RECETTE infos_fin=%s" % str(f))
	print("RECETTE patrimoine moteur=%.2f interruptions=%d" % [e.patrimoine(e.joueur), interruptions])
	var db: Dictionary = {}
	var v = modales.get("dernier_bilan")
	if v is Dictionary:
		db = v
	print("RECETTE bilan=%s" % str(db))
	if not db.is_empty():
		var vous := float(db.get("nominal", {}).get("vous", -1.0))
		var tata := float(db.get("nominal", {}).get("tata", db.get("nominal", {}).get("livret", -1.0)))
		print("RECETTE nominal=%s ecart_tata_pct=%s annee_fin=%s" % [str(db.get("nominal", {})), str(db.get("ecart_tata_pct", "?")), str(db.get("annee_fin", "?"))])
		verifier("bilan : nominal.vous == patrimoine moteur", absf(vous - e.patrimoine(e.joueur)) < 1.0, "%.2f | %.2f" % [vous, e.patrimoine(e.joueur)])
		if tata > 0.0:
			var pct := (vous / tata - 1.0) * 100.0
			verifier("bilan : ecart Tata recalcule == affiche (%.3f)" % pct, absf(pct - float(db.get("ecart_tata_pct", 1e9))) < 0.05, str(db.get("ecart_tata_pct", "?")))
	await _photo("fin_" + ch)
	var vp := Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(1.0)
	verifier("panneau de fin dans l'ecran", vp.encloses(modales.courant.get_global_rect()), str(modales.courant.get_global_rect()))
	var tous: Array = []
	for t in _textes_modale():
		tous.append(str(t))
	print("RECETTE textes fin : %s" % " || ".join(PackedStringArray(tous)))
	# fermer vers le titre pour que les records soient ecrits (deja ecrits a la fin) et verifier le fichier
	var rec := Records.lire(chemin_records)
	verifier("records v2 : fichier lisible, chapitre %s present" % ch, (rec["chapitres"] as Dictionary).has(ch), str(rec["chapitres"].keys()))
	res["interruptions"] = interruptions
	scene.queue_free()
	await _images(5)
	Partie.bloquee = false
	return res


func _reprise_au_passage() -> void:
	var e := Partie.etat
	var avant := {"ab": e.ab_courant(), "pat": snappedf(e.patrimoine(e.joueur), 0.01), "cc": snappedf(e.joueur.cc, 0.01), "livret": snappedf(e.joueur.livret, 0.01),
		"modale": str(e.modale.get("kind", "")), "histo": e.historique.size(), "non_lues": e.non_lues()}
	var ok_s := Partie.sauvegarder()
	verifier("sauvegarde au passage 1988->1989 ecrite", ok_s and Sauvegarde.existe(Partie.chemin_sauvegarde), "")
	var d := Sauvegarde.lire(Partie.chemin_sauvegarde)
	verifier("sauvegarde relue (non vide)", not d.is_empty(), "")
	scene.queue_free()
	await _images(8)
	Partie.bloquee = false
	Partie.vitesse = 0
	scene = load("res://scenes/principal.tscn").instantiate()
	add_child(scene)
	await _images(5)
	modales = scene.get("modales")
	seq = scene.get("sequences")
	var rep: bool = scene.call("reprendre", d)
	verifier("reprise du passage acceptee", rep, "")
	scene.call("demarrer_direct", 0)
	await get_tree().create_timer(2.0).timeout
	e = Partie.etat
	var apres := {"ab": e.ab_courant(), "pat": snappedf(e.patrimoine(e.joueur), 0.01), "cc": snappedf(e.joueur.cc, 0.01), "livret": snappedf(e.joueur.livret, 0.01),
		"modale": str(e.modale.get("kind", "")), "histo": e.historique.size(), "non_lues": e.non_lues()}
	print("RECETTE reprise avant=%s apres=%s" % [str(avant), str(apres)])
	verifier("reprise : meme date, patrimoine, compte, livret, modale (passage), historique", avant == apres, "%s | %s" % [str(avant), str(apres)])
	verifier("reprise : la carte de passage est rouverte", modales.genre_courant == "passage" and modales.ouverte(), modales.genre_courant)
	print("REPRISE theme apres chargement = %s (date %s, modale %s, porte %s)" % [str(scene.get("ville").call("theme_actuel")), Dates.texte(e.ab_courant()), modales.genre_courant, str(scene.get("ville").get("maison").get("porte_ouverte"))])
	await _photo("passage_reprise")


func _agir(e: EtatPartie, kind: String, mm: ModaleCarte, actif: bool) -> void:
	await _images(8)
	var choix_id := StrategieTest.choix_modale(e, actif)
	if kind == "carte":
		mm.choisir(choix_id)
		await _images(2)
		return
	var mp := mm as ModaleProjet
	mp.choisir(choix_id)
	await _images(8)
	if mp.en_confirmation:
		mp.choisir(choix_id)
	await _images(2)


## Lot 11 : carnet de la banque (fiche SCPI) puis « Mon foyer » photographies a la date courante, avec les textes des tuiles et du foyer.
func _photos_etat(e: EtatPartie, ab_p: int) -> void:
	var d := Dates.texte(e.ab_courant())
	print("MOREL sonde %s : Noms.banquier=%s prefixe=%s identite=%s ville.banque.banquier=%s" % [d, Noms.banquier(e.ab_courant()), Portrait.prefixe(e.ab_courant()), str(Banquier.identite(e.ab_courant())), str(scene.get("ville").get("banque").get("banquier"))])
	await _photo("rue_" + d.replace(" ", "_"))
	Partie.bloquee = true
	var pid_p := OS.get_environment("TESTEUR_PANNEAU") if OS.get_environment("TESTEUR_PANNEAU") != "" else "scpi"
	modales.ouvrir_banque(e, pid_p, -2.0)
	await get_tree().create_timer(2.0).timeout
	if OS.get_environment("TESTEUR_AUTO") == "1":
		modales.banque.call("_afficher_automatique", pid_p)
		await get_tree().create_timer(1.0).timeout
		print("RECETTE auto %s : %s" % [d, " || ".join(PackedStringArray(_textes_modale().map(func(x): return str(x))))])
		await _photo("auto_" + pid_p + "_" + d.replace(" ", "_"))
	print("RECETTE carnet %s : %s" % [d, " || ".join(PackedStringArray(_textes_modale().map(func(x): return str(x))))])
	var pres := {}
	for pid in Banquier.ordre_carnet():
		pres[pid] = PanneauBanque.mois_presentation(e, str(pid))
	print("RECETTE presentations %s : %s" % [d, str(pres)])
	await _photo("carnet_" + d.replace(" ", "_"))
	if modales.ouverte():
		modales.fermer("fermer")
	await _images(10)
	scene.call("toucher_batiment", "maison")
	await get_tree().create_timer(1.5).timeout
	print("RECETTE foyer %s : %s" % [d, " || ".join(PackedStringArray(_textes_modale().map(func(x): return str(x))))])
	await _photo("foyer_" + d.replace(" ", "_"))
	if modales.ouverte():
		modales.fermer("fermer")
	await _images(10)
	Partie.bloquee = false

func _photo(nom: String) -> void:
	var dossier := OS.get_environment("TESTEUR_IMG")
	if dossier == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dossier, OS.get_environment("TESTEUR_FMT"), nom])
