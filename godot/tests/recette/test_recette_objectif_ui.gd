extends Node
## Recette lot 12 objectif (testeur) : ecran de choix de l'objectif par la vraie principal.tscn, user:// isole.
## A. NOUVELLE PARTIE : intro -> COMMENCER -> ecran de choix (obligatoire, temps fige, pas de sauvegarde, Echap / clic exterieur sans effet,
##    Entree seule ne valide pas, 3 / fleches / Entree), talon, historique, panneau (touche O), temps qui repart.
## B. Reprise : jamais d'ecran de choix, talon et objectif retrouves.   C. Sauvegarde sans objectif : pas d'ecran, pas de talon.
## D. REJOUER AUTREMENT : l'ecran revient.   E. Choix au toucher (carte puis CHOISIR).
## Variables : TESTEUR_FMT = tel1 | tel2 | pc (defaut), TESTEUR_IMG = dossier de photos.

var ok := 0
var ko := 0
var scene: Node
var modales: Modales


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		ok += 1
		print("OK  ", nom)
	else:
		ko += 1
		print("KO  ", nom, "  [", detail, "]")


func _photo(nom: String) -> void:
	var dossier := OS.get_environment("TESTEUR_IMG")
	if dossier == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dossier, OS.get_environment("TESTEUR_FMT"), nom])


func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _attendre(cond: Callable, max_s: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call() and Time.get_ticks_msec() - t0 < int(max_s * 1000.0):
		await get_tree().process_frame
	return cond.call()


func _touche(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	await _images(2)
	var ev2 := InputEventKey.new()
	ev2.keycode = code
	ev2.physical_keycode = code
	ev2.pressed = false
	Input.parse_input_event(ev2)
	await _images(3)


func _clic(pos: Vector2) -> void:
	for p in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = pos
		ev.global_position = pos
		ev.pressed = p
		Input.parse_input_event(ev)
		await _images(2)


func _instancier() -> void:
	if scene != null:
		scene.queue_free()
		await _images(3)
	scene = load("res://scenes/principal.tscn").instantiate()
	add_child(scene)
	await _images(8)
	modales = scene.get("modales")


func _ready() -> void:
	var fmt := OS.get_environment("TESTEUR_FMT")
	if fmt == "tel1" or fmt == "tel2":
		Ecran.basculer_telephone()
		await get_tree().create_timer(0.5).timeout
	var pid := OS.get_process_id()
	Partie.chemin_records = "user://recette_ob_%d_records.sav" % pid
	Partie.chemin_sauvegarde = "user://recette_ob_%d.sav" % pid
	Sauvegarde.effacer(Partie.chemin_sauvegarde)
	Reglages.intro_force = true
	await _test()
	Sauvegarde.effacer(Partie.chemin_sauvegarde)
	Records.effacer(Partie.chemin_records)
	print("=== recette objectif UI : %d OK, %d KO ===" % [ok, ko])
	get_tree().quit(1 if ko > 0 else 0)


func _vers_ecran_choix() -> bool:
	await _attendre(func() -> bool: return modales.genre_courant == "intro" and modales.courant != null, 8.0)
	await get_tree().create_timer(1.5).timeout
	for i in 12:
		await _touche(KEY_ENTER)
		print("    DEBUG Entree ", i, " genre=", modales.genre_courant, " actifs=", str(modales.boutons_actifs))
		await get_tree().create_timer(1.0).timeout
		if modales.genre_courant != "intro":
			break
	return await _attendre(func() -> bool: return modales.genre_courant == "objectif" and modales.courant != null, 20.0)


func _test() -> void:
	# ---- A
	await _instancier()
	scene.call("demander_nouvelle_partie")
	var vu := await _vers_ecran_choix()
	verifier("A1 : l'ecran de choix s'ouvre juste apres COMMENCER", vu, modales.genre_courant)
	var e := Partie.etat
	var m0 := e.m
	await get_tree().create_timer(1.2).timeout
	verifier("A2 : temps fige, aucun objectif pose, pas de sauvegarde ecrite pendant le choix", Partie.bloquee and not Objectifs.actif(e) and not Sauvegarde.existe(Partie.chemin_sauvegarde),
		"bloquee=%s actif=%s sauv=%s" % [Partie.bloquee, Objectifs.actif(e), Sauvegarde.existe(Partie.chemin_sauvegarde)])
	await get_tree().create_timer(2.0).timeout
	verifier("A3 : 2 s plus tard, meme mois", e.m == m0, "%d -> %d" % [e.m, m0])
	var ch := modales.etat_objectif()
	verifier("A4 : 3 cartes, aucune pre-selection, CHOISIR grise", ch._cartes.size() == 3 and ch.choisi() == "" and ch._valider.disabled)
	print("    DEBUG apres vers_ecran_choix : genre=%s courant=%s vu=%s" % [modales.genre_courant, str(modales.courant), str(vu)])
	await _photo("choix")
	await _touche(KEY_ESCAPE)
	print("    DEBUG apres Echap : genre=%s" % modales.genre_courant)
	await _clic(Vector2(4, 300))
	print("    DEBUG apres clic1 : genre=%s" % modales.genre_courant)
	await _clic(Vector2(get_viewport().get_visible_rect().size.x - 3, get_viewport().get_visible_rect().size.y - 3))
	print("    DEBUG apres clic2 : genre=%s" % modales.genre_courant)
	verifier("A5 : Echap et clic exterieur sans effet", modales.genre_courant == "objectif" and modales.courant != null)
	await _touche(KEY_ENTER)
	verifier("A6 : Entree sans choix ne valide pas (selectionne seulement)", modales.genre_courant == "objectif" and Partie.bloquee, ch.choisi())
	await _touche(KEY_2)
	var c2 := ch.choisi()
	await _touche(KEY_RIGHT)
	var c3 := ch.choisi()
	await _touche(KEY_RIGHT)
	var c3b := ch.choisi()
	await _touche(KEY_LEFT)
	var c2b := ch.choisi()
	verifier("A7 : touche 2 = toit, fleche droite = fructifier (et butee), fleche gauche = toit", c2 == "toit" and c3 == "fructifier" and c3b == "fructifier" and c2b == "toit", "%s %s %s %s" % [c2, c3, c3b, c2b])
	verifier("A8 : CHOISIR degrise, choix pas encore valide", not ch._valider.disabled and not Objectifs.actif(e))
	await _photo("choix_choisi")
	await _touche(KEY_ENTER)
	var ferme := await _attendre(func() -> bool: return modales.genre_courant != "objectif", 4.0)
	await get_tree().create_timer(1.8).timeout
	verifier("A9 : Entree valide : ecran ferme, objectif = toit, talon visible, temps repart", ferme and Objectifs.id_de(e) == "toit" and scene.hud.talon.visible and not Partie.bloquee,
		"id=%s talon=%s bloquee=%s" % [Objectifs.id_de(e), scene.hud.talon.visible, Partie.bloquee])
	var h := e.historique.filter(func(x: Dictionary) -> bool: return str(x.get("type", "")) == "objectif")
	verifier("A10 : une entree d'historique 'Votre objectif : Un toit a vous' (source maison)", h.size() == 1 and str(h[0].get("titre", "")).contains("Un toit") and str(h[0].get("source", "")) == "maison", str(h))
	await _photo("talon")
	await get_tree().create_timer(1.0).timeout
	var tentatives := 0
	while modales.ouverte() and tentatives < 4:
		tentatives += 1
		print("    DEBUG modale ouverte apres le choix : ", modales.genre_courant)
		await _touche(KEY_O)
		verifier("A10b : touche O sans effet pendant une modale (%s)" % modales.genre_courant, scene.hud.panneau_obj == null)
		modales.fermer(StrategieTest.choix_modale(e, true))
		await get_tree().create_timer(2.0).timeout
	if false:
		print("    DEBUG modale ouverte apres le choix : ", modales.genre_courant)
		await _touche(KEY_O)
		verifier("A10b : touche O sans effet pendant une modale (appel du banquier)", scene.hud.panneau_obj == null)
		modales.fermer(StrategieTest.choix_modale(e, true))
		await get_tree().create_timer(2.0).timeout
	await _touche(KEY_O)
	await get_tree().create_timer(0.8).timeout
	var pan_ouvert: bool = scene.hud.panneau_obj != null
	print("    DEBUG avant O : genre=%s vitesse=%s talon=%s" % [modales.genre_courant, str(Partie.vitesse), str(scene.hud.talon.visible)])
	verifier("A11 : touche O ouvre le panneau sans pause du temps", pan_ouvert and not Partie.bloquee, "pan=%s bloquee=%s genre=%s" % [pan_ouvert, str(Partie.bloquee), modales.genre_courant])
	await _photo("panneau")
	var m1 := e.m
	await _touche(KEY_ESCAPE)
	await get_tree().create_timer(0.5).timeout
	verifier("A12 : Echap ferme le panneau", scene.hud.panneau_obj == null)
	await _attendre(func() -> bool: return e.m > m1 or modales.ouverte(), 12.0)
	verifier("A13 : le temps continue (mois avance ou pop-up legitime)", e.m > m1 or modales.ouverte(), "m %d -> %d vitesse %s" % [m1, e.m, str(Partie.vitesse)])
	# ---- B reprise
	await _attendre(func() -> bool: return not modales.ouverte(), 1.0)
	Partie.sauvegarder()
	verifier("B0 : sauvegarde ecrite", Sauvegarde.existe(Partie.chemin_sauvegarde))
	var sauvee := Sauvegarde.lire(Partie.chemin_sauvegarde)
	var pos_avant := float(Objectifs.etat(e).get("position", -1.0))
	await _instancier()
	var okr: bool = scene.call("reprendre", sauvee)
	scene.set("en_titre", true)
	scene.call("jouer")
	var vu_choix := false
	for i in 300:
		await get_tree().process_frame
		if modales.genre_courant == "objectif":
			vu_choix = true
	await get_tree().create_timer(1.0).timeout
	var e2 := Partie.etat
	verifier("B1 : reprise : jamais d'ecran de choix, objectif toit conserve, curseur affiche a la meme position", okr and not vu_choix and Objectifs.id_de(e2) == "toit" and scene.hud.talon.visible
		and is_equal_approx(float(Objectifs.etat(e2).get("position", -2.0)), pos_avant), "ok=%s vu=%s id=%s pos %s/%s" % [okr, vu_choix, Objectifs.id_de(e2), Objectifs.etat(e2).get("position", -2), pos_avant])
	await _photo("reprise")
	# ---- C sauvegarde sans objectif (ancienne partie)
	var cfg := Donnees.config_chapitre("1984", 5)
	cfg["banquier"] = true
	cfg["cartes"] = true
	cfg["projets"] = true
	cfg["rue"] = true
	await _instancier()
	scene.set("_ignorer_modales", true)
	Partie.nouvelle_partie(cfg)
	scene.set("_ignorer_modales", false)
	scene.call("_apres_mise_en_place")
	Partie.sauvegarde_auto = true
	Partie.sauvegarder()
	var vieille := Sauvegarde.lire(Partie.chemin_sauvegarde)
	var d_obj: Dictionary = vieille.get("etat", vieille) if vieille.get("etat", null) is Dictionary else vieille
	if d_obj.has("objectif_etat"):
		d_obj.erase("objectif_etat")   # comme une sauvegarde d'avant le lot 12
	await _instancier()
	var okc: bool = scene.call("reprendre", vieille)
	scene.set("en_titre", true)
	scene.call("jouer")
	var vu_c := false
	for i in 300:
		await get_tree().process_frame
		if modales.genre_courant == "objectif":
			vu_c = true
	verifier("C1 : sauvegarde sans objectif : reprise sans ecran de choix, talon cache, objectif vide", okc and not vu_c and not scene.hud.talon.visible and not Objectifs.actif(Partie.etat) and Objectifs.etat(Partie.etat).is_empty(), "ok=%s vu=%s talon=%s" % [okc, vu_c, scene.hud.talon.visible])
	await get_tree().create_timer(2.0).timeout
	# ---- D rejouer autrement (nouvelle_partie sans config apres une fin)
	await _instancier()
	scene.call("nouvelle_partie")
	scene.call("demarrer_direct", 1)
	var vu_d := await _vers_ecran_choix()
	verifier("D1 : REJOUER AUTREMENT : intro puis ecran de choix, sans objectif herite", vu_d and not Objectifs.actif(Partie.etat) and Partie.bloquee)
	# ---- E toucher
	var ch5 := modales.etat_objectif()
	var carte: Button = ch5._cartes[0]["bouton"]
	carte.pressed.emit()
	await _images(4)
	verifier("E1 : toucher la carte 1 la selectionne (dormir), pas encore valide", ch5.choisi() == "dormir" and modales.genre_courant == "objectif")
	carte.pressed.emit()
	await _images(4)
	verifier("E2 : retoucher la carte choisie ne valide pas", modales.genre_courant == "objectif")
	ch5._valider.pressed.emit()
	var f5 := await _attendre(func() -> bool: return modales.genre_courant != "objectif", 4.0)
	await get_tree().create_timer(1.5).timeout
	verifier("E3 : CHOISIR (toucher) valide : objectif dormir, talon visible", f5 and Objectifs.id_de(Partie.etat) == "dormir" and scene.hud.talon.visible)
