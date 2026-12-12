extends Node
## Recette 13-F du testeur : une sauvegarde au format 0.8 (ecrite avec le code 552c6ff) est relue par le VRAI bouton CONTINUER de l'ecran
## titre, puis la partie est jouee jusqu'au bilan. Sans TESTEUR_SAV08 (chemin du .sav) le test se termine tout de suite.
## user:// : dossier isole de la copie de recette ; records redirige. Variables : TESTEUR_SAV08, TESTEUR_IMG (dossier de photos).

var ok := 0
var ko := 0
var scene: Node


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		ok += 1
		print("OK  ", nom, ("  [" + detail + "]") if detail != "" else "")
	else:
		ko += 1
		print("KO  ", nom, "  [", detail, "]")


func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _photo(nom: String) -> void:
	var d := OS.get_environment("TESTEUR_IMG")
	if d == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, nom])


func _ready() -> void:
	var src := OS.get_environment("TESTEUR_SAV08")
	if src == "":
		get_tree().quit(0)
		return
	Partie.chemin_records = "user://recette_continuer_records.sav"
	Records.effacer(Partie.chemin_records)
	var dest := "user://partie_en_cours.sav"
	DirAccess.copy_absolute(src, ProjectSettings.globalize_path(dest))
	verifier("sauvegarde 0.8 copiee dans user:// isole", FileAccess.file_exists(dest))
	var brut := Sauvegarde.lire(dest)
	verifier("Sauvegarde.lire : format lisible", not brut.is_empty())
	scene = load("res://scenes/principal.tscn").instantiate()
	add_child(scene)
	await _images(20)
	var titre: Node = scene.get("titre")
	verifier("ecran titre present", titre != null)
	var bj: Button = titre.get("bouton_jouer")
	var lr: Label = titre.get("l_reprise")
	verifier("le bouton affiche CONTINUER", bj.text == "CONTINUER", bj.text)
	print("TITRE ligne reprise : ", lr.text, " | visible=", lr.visible)
	verifier("ligne de reprise lisible (date, patrimoine)", lr.visible and lr.text.contains("Partie en cours") and not lr.text.contains("{") and not lr.text.contains("null"), lr.text)
	await _photo("continuer_titre")
	bj.pressed.emit()
	await get_tree().create_timer(2.5).timeout
	var e: EtatPartie = Partie.etat
	verifier("partie reprise (etat present)", e != null)
	if e == null:
		get_tree().quit(1)
		return
	print("REPRISE chapitre=", e.chapitre_depart, " date=", Dates.texte(e.ab_courant()), " fin=", e.fin, " patrimoine=", snappedf(e.patrimoine(e.joueur), 0.01), " historique=", e.historique.size())
	await _photo("continuer_reprise")
	var motifs: Array[RegEx] = []
	for p in ["\\{[A-Za-z_0-9]+\\}", "%[sdf]", "\\bnull\\b", "\\bNaN\\b", "\\[\\[", "<[a-z_]+>"]:
		var re := RegEx.new()
		re.compile(p)
		motifs.append(re)
	var residus := 0
	var modales: Modales = scene.get("modales")
	# ecran visible : balayage des textes
	for n: Node in get_tree().root.find_children("*", "Control", true, false):
		var txt := ""
		if n is Label:
			txt = (n as Label).text
		elif n is RichTextLabel:
			txt = (n as RichTextLabel).text
		elif n is Button:
			txt = (n as Button).text
		if txt == "" or not (n as Control).is_visible_in_tree():
			continue
		for re in motifs:
			if re.search(txt) != null:
				residus += 1
				print("RESIDU ecran : ", txt.left(100))
	# Mon foyer, carnet, historique : ouvrir pour balayer
	Partie.bloquee = true
	for t in ["carnet", "historique"]:
		if t == "carnet":
			modales.ouvrir_banque(e, "livret", -2.0)
		else:
			scene.call("ouvrir_historique", "")
		await get_tree().create_timer(1.5).timeout
		for n: Node in get_tree().root.find_children("*", "Control", true, false):
			var txt2 := ""
			if n is Label:
				txt2 = (n as Label).text
			elif n is RichTextLabel:
				txt2 = (n as RichTextLabel).text
			elif n is Button:
				txt2 = (n as Button).text
			if txt2 == "" or not (n as Control).is_visible_in_tree():
				continue
			for re in motifs:
				if re.search(txt2) != null:
					residus += 1
					print("RESIDU ", t, " : ", txt2.left(100))
		await _photo("continuer_" + t)
		if modales.ouverte():
			modales.fermer("fermer")
		await _images(10)
	Partie.bloquee = false
	verifier("aucun jeton visible apres la reprise (ecran, carnet, historique)", residus == 0, str(residus))
	# fin de partie par le moteur (comme le jeu : strategie de test), balayage des modales et notifications
	var garde := 0
	var lef := 0
	while e.fin == "" and garde < 600:
		garde += 1
		if not e.modale.is_empty():
			var txt3 := JSON.stringify(e.contenu_modale())
			for re in motifs:
				if re.search(txt3) != null and not txt3.contains("{mise}"):
					residus += 1
					print("RESIDU modale ", Dates.texte(e.ab_courant()), " : ", re.search(txt3).get_string())
			if e.ab_courant() >= Dates.ab(2002, 3) and txt3.contains("Lefranc") and not txt3.contains("retraite"):
				lef += 1
				print("LEFRANC modale ", Dates.texte(e.ab_courant()), " : ", txt3.left(120))
		StrategieTest.jouer_mois(e, true)
		var res: Dictionary = e.avancer()
		var tn := JSON.stringify(res.get("notifs", []))
		for re in motifs:
			if re.search(tn) != null:
				residus += 1
				print("RESIDU notif ", Dates.texte(e.ab_courant()), " : ", re.search(tn).get_string())
	verifier("la partie reprise va jusqu'au bilan final (fin=%s, %s)" % [e.fin, Dates.texte(e.ab_courant())], e.fin == "fin", Dates.texte(e.ab_courant()))
	verifier("aucun jeton dans les modales / notifications jusqu'a la fin", residus == 0, str(residus))
	verifier("aucun Lefranc apres 03/2002", lef == 0, str(lef))
	var b := Bilan.calculer(e)
	verifier("bilan calculable a la fin", not b.is_empty() and float(b.get("nominal", {}).get("vous", -1.0)) > 0.0)
	Sauvegarde.effacer(dest)
	scene.queue_free()
	await _images(5)
	print("=== recette continuer 0.8 : %d OK, %d KO ===" % [ok, ko])
	get_tree().quit(1 if ko > 0 else 0)
