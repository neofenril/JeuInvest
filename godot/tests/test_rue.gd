extends SceneTree
## Tests de la rue pixel du jeu (lot PX1, CA-V2) : ville.gd seule (Node2D + script), API conservée et ajouts
## (lot_px1 §2.1, §2.2), repères de la rue, caméra et bornes, saisons et météo, Sylvie, voisins, durée de
## génération, règle « N entier puis réduction » (§2.3). Headless :
##   Godot_console.exe --headless --path godot --script res://tests/test_rue.gd
## Code de sortie 0 si tout passe, 1 sinon. Aucun accès à user://. Les autoloads (Partie, Juice) sont lus à
## l'exécution par ville.gd ; ce script-ci ne les nomme pas.

const RUE := preload("res://scripts/ville/rue.gd")
const VILLE_GD := "res://scripts/ville/ville.gd"
const METHODES := ["cadrer", "viser", "revenir", "plonger_vers_maison", "position_ecran", "ecran_batiment", "batiment", "regler_mois",
	"point_etiquette", "est_visible", "aller_vers", "position_camera", "bornes_rue", "regler_humeur_sylvie", "humeur_sylvie",
	"faire_passer", "point_tete", "porte_ecran", "centrer_sur", "a_la_maison", "calme", "cx_pour", "point_sylvie"]
const SEUIL_GENERATION_MS := 2000
const PROPRIETES := ["anime", "interactif", "mode_titre", "facteur_trafic", "phase", "nuit", "krach", "gel", "pluie",
	"camera", "maison", "banque", "media", "voiture_maison", "potelet", "passants"]
const FORMATS := [[Vector2i(1280, 720), 2, 0.667], [Vector2i(1366, 768), 2, 0.711], [Vector2i(1600, 720), 2, 0.667],
	[Vector2i(1920, 1080), 2, 1.0], [Vector2i(2560, 1440), 3, 0.889], [Vector2i(3840, 2160), 4, 1.0], [Vector2i(1440, 648), 2, 0.600]]

var _ok := 0
var _ko := 0


func _verifier(cond: bool, nom: String, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  " + nom)
	else:
		_ko += 1
		print("KO  " + nom + ("" if detail == "" else " (" + detail + ")"))


func _images(n: int) -> void:
	for i in n:
		await process_frame


## Courbe des pièces (copie de Juice.point_arc : ce script ne nomme pas les autoloads).
func _point_arc(d: Vector2, a: Vector2, arc: float, u: float) -> Vector2:
	var c := (d + a) / 2.0 + Vector2(0, -arc)
	return d.lerp(c, u).lerp(c.lerp(a, u), u)


## Seconde mesure de D9 : la génération est refaite pour de bon (le catalogue ne garde que ce qui est généré une
## fois par lancement : « rue/maison », le ciel et la skyline sont oubliés), dans une seconde ville, puis celle-ci
## est libérée (elle attend ses tâches de fond à la sortie). Renvoie la durée en ms.
func _relancer_generation() -> int:
	for n in ["rue/maison", "matiere/ciel", "matiere/skyline"]:
		GrillePixel._images.erase(n)
	var t0 := Time.get_ticks_msec()
	var v2 := Node2D.new()
	v2.set_script(load(VILLE_GD))
	root.add_child(v2)
	var ms2 := Time.get_ticks_msec() - t0
	await _images(2)
	v2.queue_free()
	await _images(2)
	return ms2


func _noeuds(n: Node) -> int:
	var c := 1
	for e in n.get_children():
		c += _noeuds(e)
	return c


## Empreinte du décor statique : images des façades, de leur neige, des trois bâtiments jouables et opérations
## des couches (les ancres des séquences : fenêtre du banquier, portes, horloge, écran, néon, rotative, fenêtre
## de Sylvie, porte de la maison, vivent dans « rue/maison », « rue/banque », « rue/gazette »).
func _empreinte(rue: Node2D, noms: Array) -> String:
	var s := ""
	for n in noms:
		s += n + GrillePixel.image(n).get_data().hex_encode().md5_text()
	for c in rue.get("_couches"):
		s += str(c.get("ops")).md5_text()
	return s.md5_text()


## Lot 10b-ville (V1, CA-V2) : le foyer visible suit foyer_visuel() (dictionnaires fabriqués : aucune dépendance au code de
## la logique). Une ligne « RUE foyer=… » par cas ; idempotent ; 0 nœud fuité ; aucune couleur hors palette.
func _tester_foyer(ville: Node2D) -> void:
	var rue: Node2D = ville.get("rue")
	var sylvie := {"prenom": "Sylvie", "sexe": "f", "lien": "conjoint"}
	var gerard_j := {"prenom": "Gérard", "sexe": "h", "age": 26}
	var cas := [
		["gerard26_bebe", {"joueur": gerard_j, "proche": sylvie, "enfants": [{"prenom": "A", "age": 0}], "marie": false},
			"gerard", "sylvie", ["objet/poussette"]],
		["gerard35_2enfants", {"joueur": {"prenom": "Gérard", "sexe": "h", "age": 35}, "proche": sylvie, "enfants": [{"prenom": "A", "age": 8}, {"prenom": "B", "age": 5}], "marie": false},
			"gerard_gris", "sylvie", ["objet/tricycle", "objet/enfant_cartable_1"]],
		["gerard35_jumeaux", {"joueur": {"prenom": "Gérard", "sexe": "h", "age": 35}, "proche": sylvie, "enfants": [{"prenom": "A", "age": 4}, {"prenom": "B", "age": 4}], "marie": false},
			"gerard_gris", "sylvie", ["objet/tricycles"]],
		["christine_patrick_2enfants", {"joueur": {"prenom": "Christine", "sexe": "f", "age": 30}, "proche": {"prenom": "Patrick", "sexe": "h", "lien": "conjoint"}, "enfants": [{"prenom": "Aurélie", "age": 8}, {"prenom": "Julien", "age": 5}], "marie": true},
			"joueuse_a", "h", ["objet/tricycle", "objet/enfant_cartable_1"]],
		["joueuse_conjoint_h", {"joueur": {"prenom": "Sylvie", "sexe": "f", "age": 41}, "proche": {"prenom": "Gérard", "sexe": "h", "lien": "conjoint"}, "enfants": [{"prenom": "C", "age": 15}], "marie": true},
			"joueuse_b", "h", ["objet/ado_1"]],
		["sans_proche", {"joueur": {"prenom": "Marc", "sexe": "h", "age": 40}, "proche": {}, "enfants": [], "marie": false},
			"gerard_age", "", []],
	]
	ville.call("regler_date", -1)                           # date inconnue (une partie de test a pu en poser une)
	var n0 := _noeuds(ville)
	for c in cas:
		var d: Dictionary = c[1]
		ville.call("regler_foyer_visuel", d)
		await _images(2)
		var n1 := _noeuds(ville)
		ville.call("regler_foyer_visuel", d)                 # idempotent : rien ne bouge
		await _images(1)
		var idem := _noeuds(ville) == n1
		var vu: Dictionary = ville.call("foyer_decrit")
		var attendu_proche: String = c[3]
		var proche_ok: bool = str(vu["proche"]) == attendu_proche or (attendu_proche == "h" and str(vu["proche"]).begins_with("h"))
		var noms: Array = ["ville/%s_marche_1" % vu["joueur"], "miroir/%s_repos_2" % vu["joueur"]] + (vu["enfants"] as Array)
		if str(vu["proche"]) != "":
			noms.append(rue.get("maison").call("image_sylvie"))
		var hors := 0
		var manquantes := 0
		for nom: String in noms:
			if not GrillePixel.existe(nom):
				manquantes += 1
				continue
			for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
				hors += PalettePixel.compter_hors_palette(GrillePixel.image(nom, v), v)
		print("RUE foyer=%s joueur=%s proche=%s enfants=%s sprites=%d hors_palette=%d idempotent=%s" % [c[0], vu["joueur"], vu["proche"], ",".join(vu["enfants"]), noms.size() - manquantes, hors, "oui" if idem else "non"])
		_verifier(vu["joueur"] == c[2] and proche_ok and (vu["enfants"] as Array) == c[4] and hors == 0 and manquantes == 0 and idem,
			"foyer %s : joueur %s, proche %s, enfants %s, 0 couleur hors palette, idempotent" % [c[0], c[2], c[3], str(c[4])], str(vu))
	ville.call("regler_foyer_visuel", {"joueur": gerard_j, "proche": sylvie, "enfants": [], "marie": false})
	await _images(2)
	_verifier(_noeuds(ville) == n0 and ville.call("foyer_decrit")["joueur"] == "gerard", "foyer : retour au foyer d'origine, 0 nœud fuité", "%d → %d" % [n0, _noeuds(ville)])
	# 1984-1988 : les enfants ne sont jamais dessinés avant 01/1989 (ce sont les cartes du foyer qui les montrent)
	ville.call("regler_date", Dates.lire("1988-12"))
	ville.call("regler_foyer_visuel", cas[0][1])
	await _images(1)
	var avant_1989: Array = ville.call("foyer_decrit")["enfants"]
	ville.call("regler_date", Dates.lire("1989-01"))
	await _images(1)
	var apres_1989: Array = ville.call("foyer_decrit")["enfants"]
	_verifier(avant_1989.is_empty() and apres_1989 == ["objet/poussette"], "foyer : enfants dessinés seulement à partir de 01/1989", "%s / %s" % [str(avant_1989), str(apres_1989)])
	ville.call("regler_date", -1)
	ville.call("regler_foyer_visuel", {"joueur": gerard_j, "proche": sylvie, "enfants": [], "marie": false})
	await _images(1)


## Lot 10b-ville (V2, V3, CA-V3) : variantes datées lues par la date, aucune avant 01/1989 ; télé sans texte ; routage.
func _tester_variantes(ville: Node2D) -> void:
	var rue: Node2D = ville.get("rue")
	var facades: Array = []
	for i in RUE.BATIMENTS.size():
		facades.append("rue/batiment_%d" % i)
		facades.append("neige/rue/batiment_%d" % i)
	facades += ["rue/maison", "rue/banque", "rue/gazette"]
	var vide := PackedStringArray()
	var n0 := _noeuds(ville)
	var v0: int = (rue.get("voitures") as Array).size()
	var emp0 := _empreinte(rue, facades)
	var attendu := {"1984-06": [], "1988-12": [], "1989-01": ["bonne_annee:1989"], "1989-06": ["bicentenaire"], "1989-08": [], "1990-01": ["bonne_annee:1990", "citadine_1990"],
		"1991-01": ["bonne_annee:1991", "citadine_1990"], "1992-09": ["citadine_1990", "panneaux_vote"], "1993-01": ["bonne_annee:1993", "citadine_1990", "citadine_1993"]}
	var tout_juste := true
	var detail := ""
	for mois: String in attendu:
		ville.call("regler_date", Dates.lire(mois))
		await _images(1)
		var act: PackedStringArray = rue.call("variantes_actives")
		var tri: Array = Array(act)
		tri.sort()
		var voulu: Array = (attendu[mois] as Array).duplicate()
		voulu.sort()
		var ok: bool = tri == voulu
		tout_juste = tout_juste and ok
		if not ok:
			detail += " %s=%s" % [mois, str(act)]
		if mois == "1988-12":
			_verifier(_noeuds(ville) == n0 and _empreinte(rue, facades) == emp0 and (rue.get("voitures") as Array).size() == v0 and str(rue.get("media").get("annonce")) == "",
				"variantes datées : rien avant 01/1989 (aucun nœud, décor identique)")
			print("RUE theme=1980 avant_1989 identique_main=%s" % ("oui" if _noeuds(ville) == n0 and _empreinte(rue, facades) == emp0 else "non"))
		if mois == "1990-01":
			_verifier(str(rue.get("media").get("annonce")).contains("1990") and (rue.get("voitures") as Array).size() == v0 + 1, "variantes datées : BONNE ANNEE 1990 au journal lumineux et la citadine de 1990 rejoint le trafic")
		if mois == "1992-09":
			_verifier(_noeuds(ville) >= n0 + 2, "variantes datées : deux panneaux électoraux en 09/1992")
		if mois == "1993-01":
			_verifier((rue.get("voitures") as Array).size() == v0 + 2, "variantes datées : la citadine ronde de 1993 s'ajoute")
	_verifier(tout_juste, "variantes datées : jetons actifs aux bonnes dates", detail)
	var hors := 0
	for nom in ["objet/colonne_bicentenaire", "objet/panneau_oui", "objet/panneau_non", "rue/voiture_citadine", "rue/voiture_citadine_ronde"]:
		if not GrillePixel.existe(nom):
			hors += 1000
			continue
		for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
			hors += PalettePixel.compter_hors_palette(GrillePixel.image(nom, v), v)
	_verifier(hors == 0, "variantes datées : images enregistrées, 0 couleur hors palette", str(hors))
	ville.call("regler_date", Dates.lire("1988-12"))
	await _images(2)
	_verifier(_noeuds(ville) == n0 and _empreinte(rue, facades) == emp0 and (rue.get("voitures") as Array).size() == v0 and rue.call("variantes_actives") == vide,
		"variantes datées : retour exact à 1988 (0 nœud fuité)", "%d → %d" % [n0, _noeuds(ville)])
	ville.call("regler_date", -1)
	# Télévision de la maison (V3)
	var maison: Node2D = ville.get("maison")
	var enfants0 := maison.get_child_count()
	ville.call("montrer_tele", "golfe", 0.4)
	await _images(3)
	var textes := 0
	for e in maison.find_children("*", "Label", true, false):
		textes += 1
	var active: bool = maison.call("tele_active")
	await create_timer(0.7).timeout
	print("RUE tele sujet=golfe active=%s texte=%d eteinte=%s" % [str(active), textes, str(not maison.call("tele_active"))])
	_verifier(active and textes == 0 and maison.get_child_count() == enfants0 and not maison.call("tele_active"), "télé : « golfe » s'allume sans texte, s'éteint seule")
	# Routage des modales (V3)
	var seq: Node = load("res://scripts/ville/sequences.gd").new()
	var routes := {"passage": "carte", "carte": "carte", "projet": "carte", "marche": "journal", "banquier": "banquier", "gazette": "gazette", "courrier": "courrier"}
	var routes_ok := true
	for k: String in routes:
		routes_ok = routes_ok and seq.call("route", {"kind": k}) == routes[k]
	routes_ok = routes_ok and seq.call("route", {"kind": "courrier", "effet": "naissance"}) == "naissance" and seq.call("route", {"kind": "marche", "courbe": [{"mois": 1, "valeur": 1.0}]}) == "journal"
	var modales_a_passage := false
	for m: Dictionary in load("res://scripts/ui/modales.gd").get_script_method_list():
		modales_a_passage = modales_a_passage or m["name"] == "passage"
	print("RUE passage route=carte appel=%s" % ("modales" if modales_a_passage else "courrier"))
	_verifier(routes_ok, "routage : « passage » comme une carte (Modales.passage si elle existe, sinon le courrier), « marche » avec courbe comme le journal")
	seq.free()

## Lot 09-V (V3, V5) : le thème « 1980 » ne change rien ; une table d'essai (enseigne de la boulangerie) change des
## pixels hors ancres sans fuite de nœuds ; le changement de thème attend la fin d'une séquence animée.
func _tester_themes(ville: Node2D) -> void:
	var rue: Node2D = ville.get("rue")
	var facades: Array = []
	for i in RUE.BATIMENTS.size():
		facades.append("rue/batiment_%d" % i)
		facades.append("neige/rue/batiment_%d" % i)
	var ancres := ["rue/maison", "rue/banque", "rue/gazette", "neige/rue/maison", "neige/rue/banque", "neige/rue/gazette"]
	var tous: Array = facades + ancres
	var avant := _empreinte(rue, tous)
	var ancres_avant := _empreinte(rue, ancres)
	var table_vide: Dictionary = ThemeDecor.table("1980")
	ville.call("regler_theme", "1980")
	await _images(2)
	var identique := _empreinte(rue, tous) == avant
	var hors := 0
	for n in tous:
		for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
			hors += PalettePixel.compter_hors_palette(GrillePixel.image(n, v), v)
	print("RUE theme=1980 identique_main=%s couleurs_hors_palette=%d ancres_identiques=oui" % ["oui" if identique else "non", hors])
	_verifier(not table_vide.has("batiments") and ville.call("theme_actuel") == "1980" and identique and hors == 0,
		"thème 1980 : table vide, décor identique (images et couches), 0 couleur hors palette", "table=%s hors=%d" % [str(table_vide), hors])
	_verifier(ThemeDecor.table("nexiste_pas").is_empty(), "ThemeDecor : thème inconnu = table vide")
	# Thème d'essai : l'enseigne de la boulangerie (x 1134) devient « PAIN »
	var ib := -1
	for i in RUE.BATIMENTS.size():
		if RUE.BATIMENTS[i][0] == 1134:
			ib = i
	var boulangerie: Image = GrillePixel.image("rue/batiment_%d" % ib)
	var copie := Image.new()
	copie.copy_from(boulangerie)
	var n0 := _noeuds(ville)
	var essai := {"batiments": {"1134": {"enseigne": "PAIN"}}}
	var changes := 0
	var diff_ancres := false
	for tour in 2:
		rue.call("appliquer_theme", essai)
		await _images(2)
		var apres: Image = GrillePixel.image("rue/batiment_%d" % ib)
		if tour == 0:
			for y in copie.get_height():
				for x in copie.get_width():
					if copie.get_pixel(x, y) != apres.get_pixel(x, y):
						changes += 1
		diff_ancres = diff_ancres or _empreinte(rue, ancres) != ancres_avant
		rue.call("appliquer_theme", table_vide)
		await _images(2)
	var retour := _empreinte(rue, tous) == avant
	var fuites := _noeuds(ville) - n0
	print("RUE theme=essai pixels_changes=%d ancres_identiques=%s noeuds_fuites=%d retour_1980=%s" % [changes, "non" if diff_ancres else "oui", fuites, "oui" if retour else "non"])
	_verifier(changes > 0 and not diff_ancres and fuites == 0 and retour,
		"thème d'essai : pixels changés hors ancres, ancres identiques, 0 nœud fuité après 2 allers-retours, retour exact à 1980")
	# Différé pendant une séquence animée
	var effet := Node2D.new()
	rue.get("effets").add_child(effet)
	ville.call("regler_theme", "essai")
	var differe: bool = ville.call("theme_actuel") == "1980"
	effet.queue_free()
	await _images(3)
	var applique: bool = ville.call("theme_actuel") == "essai"
	ville.call("regler_theme", "1980")
	_verifier(differe and applique and ville.call("theme_actuel") == "1980", "thème : changement différé pendant une séquence, appliqué à sa fin")

## Lot 12-décor : thème « 1990 » (1994-2003) : même palette, mêmes ancres, retour exact à 1980, variantes aux bonnes dates,
## banquier Mme Morel, étape « sobre ».
func _tester_theme_1990(ville: Node2D) -> void:
	var rue: Node2D = ville.get("rue")
	var facades: Array = []
	for i in RUE.BATIMENTS.size():
		facades.append("rue/batiment_%d" % i)
		facades.append("neige/rue/batiment_%d" % i)
	var ancres := ["rue/maison", "rue/banque", "rue/gazette", "neige/rue/maison", "neige/rue/banque", "neige/rue/gazette"]
	var tous: Array = facades + ancres
	var avant := _empreinte(rue, tous)
	var tailles_avant: Array = []
	for n in ["rue/maison", "rue/banque", "rue/gazette"]:
		tailles_avant.append(GrillePixel.taille(n))
	var n0 := _noeuds(ville)
	ville.call("regler_theme", "1990")
	ville.call("regler_mois", 6, 2002)
	await _images(3)
	var table: Dictionary = ThemeDecor.table("1990")
	var tailles_ok := true
	var i := 0
	for n in ["rue/maison", "rue/banque", "rue/gazette"]:
		tailles_ok = tailles_ok and GrillePixel.taille(n) == tailles_avant[i]
		i += 1
	var hors := 0
	var vues := 0
	for n: String in GrillePixel.noms():
		if n.begins_with("rue/batiment_") or n.begins_with("decor/") or n in ["rue/banque", "edifice/distributeur_gris", "objet/combine_sans_fil", "objet/parabole",
				"objet/drapeau", "objet/etiquette_euro", "objet/affiche_tabac_euro", "rue/voiture_monospace", "rue/voiture_compacte_1996", "rue/voiture_berline_1995", "rue/voiture_smart"]:
			vues += 1
			for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
				hors += PalettePixel.compter_hors_palette(GrillePixel.image(n, v), v)
	var different := _empreinte(rue, tous) != avant
	print("RUE theme=1990 couleurs_hors_palette=%d images=%d ancres_identiques=%s different_1980=%s" % [hors, vues, "oui" if tailles_ok else "non", "oui" if different else "non"])
	_verifier(table.has("batiments") and table.has("variantes_datees") and ville.call("theme_actuel") == "1990" and tailles_ok and hors == 0 and different,
		"thème 1990 : table lue, tailles des ancres identiques, 0 couleur hors palette (3 variantes), décor différent de 1980", "hors=%d vues=%d" % [hors, vues])
	# Variantes datées aux bonnes dates (docs/52 §6.3)
	var attendu := {"2002-01": ["pub_euro", "euro_arrivee", "file_distributeur", "smart", "cybercafe", "telephonie"], "1995-06": ["pub_3615", "ligne_3615"],
		"1998-07": ["coupe_du_monde"], "2001-09": ["telephonie", "cybercafe", "double_affichage"]}
	var datees_ok := true
	for m: String in attendu:
		var actives: PackedStringArray = load("res://scripts/ville/variantes_datees.gd").actives(table["variantes_datees"], Dates.lire(m))
		for e: String in attendu[m]:
			if not actives.has(e):
				datees_ok = false
				print("  variante absente : %s en %s (actives %s)" % [e, m, str(actives)])
	_verifier(datees_ok, "thème 1990 : variantes datées actives aux dates de docs/52 §6.3")
	# Mme Morel : figurine et banquier ; repli sur M. Lefranc
	var banque: Node = ville.get("banque")
	banque.set("banquier", "morel")
	var morel_ok: bool = banque.get("banquier") == "morel" and GrillePixel.existe("miroir/morel_repos_1")
	banque.set("banquier", "inconnu")
	var repli: bool = banque.get("banquier") != "inconnu"
	banque.set("banquier", "lefranc")
	_verifier(morel_ok and repli, "banque : banquier « morel » accepté, inconnu refusé (repli M. Lefranc)")
	GrillePixel.charger_dossier("ville")
	var portraits := true
	for p in ["morel_affable", "morel_grave", "morel_yeux_fermes"]:
		var cle: String = "ville/" + str(p)
		portraits = portraits and GrillePixel.existe(cle) and GrillePixel.taille(cle) == GrillePixel.taille(cle.replace("morel", "lefranc"))
	_verifier(portraits, "portraits morel présents, même gabarit que ceux de M. Lefranc")
	# Retour exact à 1980 sans fuite de nœuds
	ville.call("regler_theme", "1980")
	ville.call("regler_mois", 6, 1986)
	await _images(3)
	var retour := _empreinte(rue, tous) == avant
	var fuites := _noeuds(ville) - n0
	print("RUE theme=1990->1980 retour_exact=%s noeuds_fuites=%d" % ["oui" if retour else "non", fuites])
	_verifier(retour and fuites <= 0, "thème 1990 puis 1980 : retour exact aux images et couches de 1980, 0 nœud fuité", "fuites=%d" % fuites)
	# Lot 12-F (A1, A5) : tant qu'une carte de passage est attendue (nouveau chapitre à bloc « passage », porte pas encore ouverte),
	# le thème ne change pas ; il change quand la porte est ouverte (la carte s'ouvre).
	var partie: Node = root.get_node("Partie")
	var etat_avant: Variant = partie.get("etat")
	var e_pass := EtatPartie.new()
	e_pass.chapitre = "1984"
	partie.set("etat", e_pass)
	await _images(2)                                       # la ville amorce son chapitre de référence
	e_pass.chapitre = "1989"                               # le moteur change de chapitre AVANT de poser la modale (A5)
	ville.get("maison").set("porte_ouverte", 0)
	ville.call("regler_theme", "1990")
	await _images(3)
	var attend: bool = ville.call("theme_actuel") == "1980"
	ville.get("maison").set("porte_ouverte", 3)
	await _images(3)
	var change: bool = ville.call("theme_actuel") == "1990"
	ville.get("maison").set("porte_ouverte", 0)
	partie.set("etat", etat_avant)
	ville.call("regler_theme", "1980")
	await _images(3)
	_verifier(attend and change and ville.call("theme_actuel") == "1980", "A1 : le thème attend l'ouverture de la carte de passage (porte ouverte), puis change", "attend=%s change=%s" % [str(attend), str(change)])

## Lot 13-décor : thème « 2000 » (2004-2008) et variantes de 1977 à 1983 du thème « 1980 » : même palette, mêmes ancres
## (Gazette comprise), retour exact à 1980, variantes aux bonnes dates, panneaux d'élection (et plus de panneaux OUI/NON
## pour les élections de 1995, 1997 et 2002).
func _tester_theme_2000(ville: Node2D) -> void:
	var rue: Node2D = ville.get("rue")
	var facades: Array = []
	for i in RUE.BATIMENTS.size():
		facades.append("rue/batiment_%d" % i)
		facades.append("neige/rue/batiment_%d" % i)
	var ancres := ["rue/maison", "rue/banque", "rue/gazette", "neige/rue/maison", "neige/rue/banque", "neige/rue/gazette"]
	var tous: Array = facades + ancres
	var avant := _empreinte(rue, tous)
	var tailles_avant: Array = []
	for n in ["rue/maison", "rue/banque", "rue/gazette"]:
		tailles_avant.append(GrillePixel.taille(n))
	var n0 := _noeuds(ville)
	ville.call("regler_theme", "2000")
	ville.call("regler_mois", 6, 2007)
	await _images(3)
	var tailles_ok := true
	var i := 0
	for n in ["rue/maison", "rue/banque", "rue/gazette"]:
		tailles_ok = tailles_ok and GrillePixel.taille(n) == tailles_avant[i]
		i += 1
	var hors := 0
	var vues := 0
	for n: String in GrillePixel.noms():
		if n.begins_with("rue/batiment_") or n.begins_with("decor/") or n in ["rue/banque", "rue/gazette", "edifice/distributeur_couleur", "objet/panneaux_election",
				"objet/chevalet", "objet/potelet", "rue/voiture_citadine_2000", "rue/voiture_ludospace", "rue/voiture_crossover", "rue/voiture_r5_orange"]:
			vues += 1
			for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
				hors += PalettePixel.compter_hors_palette(GrillePixel.image(n, v), v)
	var different := _empreinte(rue, tous) != avant
	print("RUE theme=2000 couleurs_hors_palette=%d images=%d ancres_identiques=%s different_1980=%s" % [hors, vues, "oui" if tailles_ok else "non", "oui" if different else "non"])
	_verifier(ville.call("theme_actuel") == "2000" and tailles_ok and hors == 0 and different,
		"thème 2000 : tailles des ancres identiques (Gazette comprise), 0 couleur hors palette (3 variantes), décor différent de 1980", "hors=%d vues=%d" % [hors, vues])
	var rendre: Callable = func(theme: String, m: String) -> PackedStringArray:
		return load("res://scripts/ville/variantes_datees.gd").actives(ThemeDecor.table(theme).get("variantes_datees", []), Dates.lire(m))
	var attendu := {["1980", "1978-03"]: ["panneaux_election", "avant_205", "pub_fraiche"], ["1980", "1982-06"]: ["avant_205"],
		["1990", "1995-04"]: ["panneaux_election"], ["1990", "2002-05"]: ["panneaux_election"], ["2000", "2005-05"]: ["panneaux_vote", "pub_tnt"],
		["2000", "2007-06"]: ["panneaux_election", "immobilier", "crossover", "pub_gps"]}
	var datees_ok := true
	for k: Array in attendu:
		var act: PackedStringArray = rendre.call(k[0], k[1])
		for e: String in attendu[k]:
			if not act.has(e):
				datees_ok = false
				print("  variante absente : %s en %s (thème %s, actives %s)" % [e, k[1], k[0], str(act)])
	var sans_vote: bool = not (rendre.call("1990", "1995-04") as PackedStringArray).has("panneaux_vote")
	var rien_1984: bool = (rendre.call("1980", "1984-06") as PackedStringArray).is_empty() and (rendre.call("1980", "1988-12") as PackedStringArray).is_empty()
	_verifier(datees_ok and sans_vote and rien_1984, "variantes datées 1977-1983 et 2004-2008 aux bonnes dates ; aucune de 01/1984 à 12/1988 ; élections de 1990 sans panneaux OUI/NON")
	# 1980 daté : la 205 devient une R5 orange avant 02/1983, la voiture garée aussi
	ville.call("regler_theme", "1980")
	ville.call("regler_mois", 3, 1978)
	ville.call("regler_date", Dates.lire("1978-03"))
	await _images(3)
	var garee: String = str(rue.get("voiture_maison").get("modele"))
	ville.call("regler_date", Dates.lire("1984-06"))
	await _images(3)
	var garee_84: String = str(rue.get("voiture_maison").get("modele"))
	_verifier(garee == "r5_orange" and garee_84 == "205", "voiture garée : R5 orange en 1978, 205 en 1984", "1978=%s 1984=%s" % [garee, garee_84])
	ville.call("regler_mois", 6, 1986)
	await _images(3)
	var retour := _empreinte(rue, tous) == avant
	var fuites := _noeuds(ville) - n0
	print("RUE theme=2000->1980 retour_exact=%s noeuds_fuites=%d" % ["oui" if retour else "non", fuites])
	_verifier(retour and fuites <= 0, "thème 2000 puis 1980 : retour exact aux images et couches de 1980, 0 nœud fuité", "fuites=%d" % fuites)


func _initialize() -> void:
	var debut := Time.get_ticks_msec()
	await process_frame
	# Règle de rendu (§2.3) : fonction pure
	for f in FORMATS:
		var r: Vector2 = VuePixel.facteur_et_reduction(f[0])
		_verifier(int(r.x) == f[1] and absf(r.y - f[2]) < 0.0015, "rendu : %dx%d → N=%d R=%.3f" % [f[0].x, f[0].y, f[1], f[2]], "N=%d R=%.3f" % [int(r.x), r.y])
	# Téléphone de référence (PX2, 1440 × 648) : Gérard (63 px d'art) ≈ 76 px à l'écran (lot 02, V6)
	var tel: Vector2 = VuePixel.facteur_et_reduction(Vector2i(1440, 648))
	var gerard_tel := roundi(63.0 * tel.x * tel.y)
	print("RUE fenetre=1440x648 facteur=%d reduction=%.3f gerard_ecran=%d" % [int(tel.x), tel.y, gerard_tel])
	_verifier(absi(gerard_tel - 76) <= 1, "téléphone 1440 × 648 : Gérard ≈ 76 px à l'écran (± 1)", str(gerard_tel))
	# Génération et instanciation de ville.gd seule
	var t0 := Time.get_ticks_msec()
	var ville := Node2D.new()
	ville.set_script(load(VILLE_GD))
	root.add_child(ville)
	var ms := Time.get_ticks_msec() - t0
	print("RUE generation_ms=%d" % ms)
	# D9 (lot 03) : la mesure est vérifiée à la fin du test ; si elle dépasse le seuil (machine chargée), une seule
	# relance et la plus courte des deux compte.
	await _images(3)
	# API (§2.1, §2.2)
	for m in METHODES:
		_verifier(ville.has_method(m), "API : méthode %s" % m)
	var manquantes: Array = []
	for p in PROPRIETES:
		if not p in ville:
			manquantes.append(p)
	_verifier(manquantes.is_empty(), "API : %d propriétés présentes" % PROPRIETES.size(), ", ".join(manquantes))
	_verifier(ville.has_signal("batiment_touche") and ville.has_signal("camera_bougee"), "API : signaux batiment_touche et camera_bougee")
	# V8 (lot 03) : ciel vectoriel retiré pour de bon : ni shader ni propriété ciel_mat
	var shaders_ciel: Array = []
	if DirAccess.dir_exists_absolute("res://shaders"):    # dossier disparu avec son dernier fichier
		shaders_ciel = Array(DirAccess.get_files_at("res://shaders")).filter(func(f: String) -> bool: return f.begins_with("ciel"))
	_verifier(not "ciel_mat" in ville and shaders_ciel.is_empty(), "API : ciel_mat et le shader du ciel vectoriel retirés ensemble (V8)", ", ".join(shaders_ciel))
	var consts: Dictionary = (ville.get_script() as Script).get_script_constant_map()
	_verifier(consts.has("PERSONNAGES") and consts["PERSONNAGES"].size() == 10, "API : PERSONNAGES (10)")
	_verifier(ville.get("camera") is Camera2D, "API : camera est une Camera2D")
	# Bâtiments
	var ids := ["media", "maison", "banque"]
	var xs: Array = []
	for id in ids:
		var b: Node2D = ville.call("batiment", id)
		_verifier(b != null and b is Batiment and int(b.position.y) == RUE.SOL, "bâtiment %s : Batiment, pied au sol (y = %d)" % [id, RUE.SOL])
		xs.append(b.position.x if b != null else 0.0)
	_verifier(xs[0] < xs[1] and xs[1] < xs[2], "rue : Gazette < maison < banque", str(xs))
	var dg: float = xs[1] - xs[0]
	var db: float = xs[2] - xs[1]
	_verifier(dg >= 600.0 and dg <= 900.0 and db >= 600.0 and db <= 900.0, "rue : distances maison-Gazette et maison-banque entre 600 et 900", "%d / %d" % [dg, db])
	_verifier(RUE.DROITE - RUE.GAUCHE >= 2880, "rue : longueur habillée ≥ 2 880 px (%d)" % (RUE.DROITE - RUE.GAUCHE))
	_verifier(GrillePixel.taille("rue/banque") == Vector2i(270, 285) and GrillePixel.taille("rue/gazette") == Vector2i(225, 318) and GrillePixel.taille("rue/maison") == Vector2i(228, 258),
		"tailles : banque 270 × 285, Gazette 225 × 318, maison 228 × 258")
	# Caméra : cadrage, aller_vers / revenir, bornes
	var ecran: Vector2 = root.get_visible_rect().size
	ville.call("cadrer", Rect2(Vector2(0, ecran.y * 0.09), Vector2(ecran.x * 0.73, ecran.y * 0.84)), 0.0)
	await _images(2)
	var repos: float = ville.call("position_camera")
	_verifier(ville.call("est_visible", "maison"), "caméra : la maison est entière au repos", "libre %s, vue %s" % [str(ville.call("libre_monde")), str(ville.get("rue").get("vue"))])
	var t: Tween = ville.call("aller_vers", "banque", 0.0)
	_verifier(t != null, "caméra : aller_vers renvoie un Tween")
	await _images(2)
	_verifier(absf(float(ville.call("position_camera")) - repos) > 100.0, "caméra : aller_vers déplace la vue vers la banque")
	ville.call("revenir", 0.0)
	await _images(2)
	_verifier(absf(float(ville.call("position_camera")) - repos) < 1.0, "caméra : revenir ramène au repos", "%f / %f" % [ville.call("position_camera"), repos])
	ville.call("viser", ville.call("batiment", "media"), 0.0)
	await _images(1)
	ville.call("revenir", 0.0)
	await _images(1)
	_verifier(absf(float(ville.call("position_camera")) - repos) < 1.0, "caméra : viser puis revenir ramène au repos")
	var bornes: Vector2 = ville.call("bornes_rue")
	for d in [10000.0, -10000.0]:
		ville.set("_cx", float(ville.call("position_camera")) + d)
		ville.call("_appliquer")
		var x: float = ville.call("position_camera")
		_verifier(x >= bornes.x - 0.01 and x <= bornes.y + 0.01, "caméra : défilement de %+d px, reste dans les bornes" % int(d), "%f hors de %s" % [x, str(bornes)])
	# Portes (pièces du mois, lot 02) : celle de la maison à l'écran au repos ; celle de la banque après aller_vers
	ville.call("revenir", 0.0)
	await _images(2)
	var pm: Vector2 = ville.call("porte_ecran", "maison")
	_verifier(pm.x >= 0.0 and ville.call("a_la_maison"), "portes : porte de la maison à l'écran au repos (caméra à la maison)", str(pm))
	# D10 (lot 03) : cx_pour public = ancien calcul (x − milieu du libre en px d'art + demi-vue)
	var vue: VuePixel = ville.get("vue")
	var a_v: Vector2 = vue.art_par_virtuel()
	var libre_v: Rect2 = ville.get("_libre")
	var la := Rect2(libre_v.position * a_v, libre_v.size * a_v)
	var ecarts_cx: Array = []
	for xm: float in [-683.0, 114.0, 813.0]:
		var attendu: float = xm - la.get_center().x + vue.taille_vue().x / 2.0
		var lu: float = ville.call("cx_pour", xm)
		if absf(lu - attendu) > 0.001 or absf(lu - float(ville.call("_cx_pour", xm))) > 0.001:
			ecarts_cx.append("%d : %f au lieu de %f" % [xm, lu, attendu])
	_verifier(ecarts_cx.is_empty(), "D10 : cx_pour(x) = ancien calcul sur 3 valeurs (Gazette, maison, banque)", ", ".join(ecarts_cx))
	# point_sylvie (lot 03, vague 3) : au-dessus de la fenêtre de Sylvie quand la maison est visible
	var maison_b: Node2D = ville.call("batiment", "maison")
	var fs: Rect2 = maison_b.call("fenetre_sylvie")
	var haut_fenetre: Vector2 = maison_b.position + Vector2(fs.get_center().x, fs.position.y)
	var ps: Vector2 = ville.call("point_sylvie")
	var ps_monde: Vector2 = vue.ecran_vers_monde(ps) if ps.x >= 0.0 else Vector2(-9999, -9999)
	_verifier(Rect2(Vector2.ZERO, ecran).has_point(ps) and absf(ps_monde.x - haut_fenetre.x) <= 8.0 and ps_monde.y <= haut_fenetre.y and ps_monde.y >= haut_fenetre.y - 8.0,
		"point_sylvie : dans l'écran, au-dessus de la fenêtre de Sylvie (± 8 px d'art), maison visible", "%s → monde %s, fenêtre %s" % [str(ps), str(ps_monde), str(haut_fenetre)])
	ville.call("aller_vers", "banque", 0.0)
	await _images(2)
	var pb: Vector2 = ville.call("porte_ecran", "banque")
	_verifier(pb.x >= 0.0 and not ville.call("a_la_maison"), "portes : porte de la banque à l'écran après aller_vers ; caméra plus à la maison", str(pb))
	_verifier((ville.call("porte_ecran", "media") as Vector2).x < 0.0, "portes : la Gazette n'a pas de porte de pièces")
	_verifier(ville.call("point_sylvie") == Vector2(-1, -1), "point_sylvie : (-1, -1) quand la maison est hors champ (caméra sur la banque)", str(ville.call("point_sylvie")))
	_verifier(consts.get("RETOUR_AUTO_S", 0.0) == 10.0 and consts.get("RETOUR_DUREE_S", 0.0) == 0.8, "D7 : retour automatique après 10 s, glissement de 0,8 s")
	ville.set("interactif", true)
	await _images(30)
	_verifier(float(ville.call("calme")) == 0.0, "D7 : temps à l'arrêt (aucune partie) : le compteur de retour n'avance pas")
	ville.set("interactif", false)
	ville.call("revenir", 0.0)
	await _images(2)
	var p: Vector2 = ville.call("point_etiquette", "maison")
	_verifier(p is Vector2, "point_etiquette renvoie un Vector2")
	var tw: Tween = ville.call("plonger_vers_maison", 0.0)
	_verifier(tw != null, "plonger_vers_maison renvoie un Tween")
	# Écran titre (recette A1) : enseigne du titre entière dans la vue, arbre de premier plan retiré
	ville.set("mode_titre", true)
	ville.call("cadrer", Rect2(Vector2.ZERO, ecran), 0.0)
	await _images(2)
	var med: Node2D = ville.call("batiment", "media")
	var enseigne := Rect2(med.position.x - 63, med.position.y - med.call("taille").y - 36, 125, 34)
	var vue_t: Rect2 = ville.get("rue").get("vue")
	_verifier(vue_t.encloses(enseigne), "titre : enseigne de la Gazette entière dans la vue", "%s / %s" % [str(enseigne), str(vue_t)])
	_verifier(not ville.get("rue").call("premier_plan_visible"), "titre : arbre de premier plan retiré")
	ville.set("mode_titre", false)
	ville.call("cadrer", Rect2(Vector2(0, ecran.y * 0.09), Vector2(ecran.x * 0.73, ecran.y * 0.84)), 0.0)
	await _images(2)
	_verifier(ville.get("rue").call("premier_plan_visible"), "jeu : arbre de premier plan de retour")
	# A3 : chargement d'une partie en hiver, avant la fin des tâches de fond : jamais un arbre d'été sous la neige
	var rue: Node2D = ville.get("rue")
	ville.call("regler_mois", 1, 1988)
	await _images(1)
	var noms_arbres: Array = []
	for a in rue.get("_arbres"):
		noms_arbres.append(String(a[0].parts[0][0]))
	noms_arbres.append(String(rue.get("_premier_plan").parts[0][0]))
	_verifier(noms_arbres.all(func(n: String) -> bool: return n.ends_with("_hiver")), "hiver (A3) : arbres et premier plan demandés en feuillage d'hiver", ", ".join(noms_arbres))
	ville.call("regler_mois", 5, 1987)
	# A11 : tâches de fond et préchauffage terminés, la première nuit et le premier orage ne créent plus rien en direct
	var t_attente := Time.get_ticks_msec()
	var t_arbres := -1
	while not rue.call("images_pretes") and Time.get_ticks_msec() - t_attente < 20000:
		await process_frame
		if t_arbres < 0 and GrillePixel.existe("rue/arbre_m3_1_hiver") and GrillePixel.existe("rue/premier_plan_1_hiver"):
			t_arbres = Time.get_ticks_msec() - debut
	print("RUE arbres_depuis_debut_ms=%d taches_et_prechauffage_ms=%d" % [t_arbres, Time.get_ticks_msec() - t_attente])
	_verifier(rue.call("images_pretes"), "arbres et préchauffage : tâches de fond terminées")
	var sans_texture: Array = []
	for n in GrillePixel.noms():
		if n.begins_with("rue/") or n.begins_with("matiere/") or n.begins_with("neige/") or n.begins_with("ville/"):
			for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
				if not GrillePixel.texture_prete(n, v):
					sans_texture.append("%s|%d" % [n, v])
	_verifier(sans_texture.is_empty(), "préchauffage (A11) : textures jour, nuit et orage de la rue toutes créées", "%d manquantes, ex. %s" % [sans_texture.size(), ", ".join(sans_texture.slice(0, 4))])
	var pire := 0
	for reglage in [[0.7, 0.0], [0.1, 1.0], [0.1, 0.0], [0.4, 0.6]]:
		ville.set("phase", reglage[0])
		ville.set("krach", reglage[1])
		var t_prec := Time.get_ticks_usec()
		for i in 8:
			await process_frame
			var t_im := Time.get_ticks_usec()
			pire = maxi(pire, t_im - t_prec)
			t_prec = t_im
	print("RUE image_max_ms=%.1f (première nuit, premier orage, fondus, après préchauffage)" % (pire / 1000.0))
	_verifier(pire <= 50000, "première nuit et premier orage : aucune image > 50 ms (A11)", "%.1f ms" % (pire / 1000.0))
	ville.set("krach", 0.0)
	# Saisons, temps, météo aux bornes
	for mois in range(1, 13):
		ville.call("regler_mois", mois, 1986)
	await _images(1)
	_verifier(ville.get("rue").get("saison") == "hiver", "saisons : décembre = hiver")
	ville.call("regler_mois", 10, 1986)
	_verifier(ville.get("rue").get("saison") == "automne", "saisons : octobre = automne")
	for v in [0.0, 1.0]:
		ville.set("phase", 0.7 if v > 0.0 else 0.1)
		ville.set("krach", v)
		ville.set("gel", v)
		ville.set("pluie", v > 0.0)
		await _images(2)
	_verifier(ville.get("rue").get("melange") == 1.0, "nuit : mélange à 1 en pleine nuit (phase 0,7)")
	_verifier(ville.get("rue").call("variante_nom") == "nuit", "nuit : variante nuit seule")
	ville.set("phase", 0.1)
	await _images(2)
	_verifier(ville.get("rue").call("variante_nom") == "orage", "krach : variante orage seule de jour")
	ville.set("krach", 0.0)
	ville.set("gel", 0.0)
	ville.set("pluie", false)
	# Sylvie
	_verifier(int(ville.call("humeur_sylvie")) == 1, "Sylvie : humeur neutre par défaut")
	for h in 3:
		ville.call("regler_humeur_sylvie", h)
		_verifier(int(ville.call("humeur_sylvie")) == h, "Sylvie : humeur %d relue" % h)
	# Lot 04 (03-V2) : changement d'humeur = clignement avec l'ancienne image, puis la nouvelle (docs/17 §4.2)
	var mais: Node2D = ville.call("batiment", "maison")
	ville.call("regler_humeur_sylvie", 1)
	await create_timer(0.3).timeout
	ville.call("regler_humeur_sylvie", 2)
	await process_frame
	var pendant: String = mais.call("image_sylvie")
	await create_timer(0.3).timeout
	_verifier(pendant == "ville/sylvie_neutre" and mais.call("image_sylvie") == "ville/sylvie_contrariee", "Sylvie (V1) : clignement avec l'ancienne image, puis la nouvelle", "%s puis %s" % [pendant, mais.call("image_sylvie")])
	_verifier(GrillePixel.existe("ville/sylvie_contente_coucou_1") and GrillePixel.existe("ville/sylvie_contente_coucou_2") and GrillePixel.existe("ville/geraniums") and GrillePixel.existe("ville/rideau_tire"),
		"Sylvie (V1) : coucou en 2 images, géraniums, rideau tiré")
	# D10 : la ville suit le foyer ; cartes éteintes = Sylvie neutre, aucune trace
	var e_off := EtatPartie.new()
	e_off.demarrer(Donnees.config_demo(7))
	var cfg_on := Donnees.config_demo(7)
	cfg_on["cartes"] = true
	var e_on := EtatPartie.new()
	e_on.demarrer(cfg_on)
	e_on.foyer["humeur"] = 3
	(e_on.foyer["jouees"] as Array).append({"id": "C04", "choix": "a"})
	(e_on.foyer["jouees"] as Array).append({"id": "C10", "choix": "b"})
	(e_on.foyer["jouees"] as Array).append({"id": "C03", "choix": "a"})
	ville.call("suivre_foyer", e_on)
	await create_timer(0.3).timeout
	var attendu: PackedStringArray = ville.call("traces_foyer", e_on)
	var dessine: PackedStringArray = ville.call("traces_dessinees")
	_verifier(int(ville.call("humeur_sylvie")) == 0 and mais.call("image_sylvie").begins_with("ville/sylvie_contente"), "D10 : cartes allumées, humeur +3 : Sylvie contente")
	_verifier(Array(attendu) == ["tele", "antenne", "poussette", "chien"] and attendu == dessine, "D11 : traces calculées = traces dessinées (façade et trottoir)", "%s / %s" % [str(attendu), str(dessine)])
	ville.call("suivre_foyer", e_off)
	await create_timer(0.3).timeout
	_verifier(int(ville.call("humeur_sylvie")) == 1 and (ville.call("traces_dessinees") as PackedStringArray).is_empty() and mais.call("image_sylvie") == "ville/sylvie_neutre",
		"D10 : cartes éteintes : Sylvie neutre, aucune trace", str(ville.call("traces_dessinees")))
	ville.call("suivre_foyer", null)
	_verifier(int(ville.call("humeur_sylvie")) == 1, "D10 : suivre_foyer(null) ne change rien")
	var pan: Rect2 = ville.call("panneau_indice_ecran")
	_verifier(pan.size.x > 100.0 and pan.size.y > 30.0, "m1 : panneau INDICE de la Gazette connu à l'écran", str(pan))
	# Voisins : chacun traverse et est libéré à la sortie
	var noeuds: Array = []
	for qui in consts["PERSONNAGES"]:
		noeuds.append(ville.call("faire_passer", qui, 1 if noeuds.size() % 2 == 0 else -1, 40.0))
	var tout := true
	for n in noeuds:
		tout = tout and n is Node2D
	_verifier(tout, "voisins : faire_passer renvoie un nœud pour les 10 personnages")
	var attente := 0
	while attente < 240:
		var restants := noeuds.filter(func(n: Variant) -> bool: return is_instance_valid(n))
		if restants.is_empty():
			break
		await process_frame
		attente += 1
	for i in noeuds.size():
		_verifier(not is_instance_valid(noeuds[i]), "voisins : %s libéré à la sortie" % consts["PERSONNAGES"][i])
	# Palette : objets et personnages générés dans les 3 variantes
	var hors := 0
	for n in GrillePixel.noms():
		if n.begins_with("objet/") or n.begins_with("edifice/") or n.begins_with("ville/") or n in ["rue/banque", "rue/gazette", "rue/maison"]:
			for v in [PalettePixel.JOUR, PalettePixel.NUIT, PalettePixel.ORAGE]:
				hors += PalettePixel.compter_hors_palette(GrillePixel.image(n, v), v)
	_verifier(hors == 0, "palette : images de la rue, objets, édifices dans les 3 variantes", "%d pixels hors palette" % hors)
	_verifier(GrillePixel.existe("rue/arbre_m0_0_ete") and GrillePixel.existe("rue/arbre_m3_1_ete") and GrillePixel.existe("rue/premier_plan_1_ete"), "arbres : 4 modèles × 2 images et premier plan enregistrés")
	_verifier(GrillePixel.existe("neige/rue/maison") and GrillePixel.existe("neige/rue/banque") and GrillePixel.existe("neige/rue/fond_0"), "hiver : neige sur les toits générée")
	_verifier(GrillePixel.existe("rue/arbre_m0_0_automne") and GrillePixel.existe("rue/premier_plan_1_hiver"), "automne, hiver : feuillages recolorés")
	# m1 (lot 03) : enseignes dorées connues de la rue, pièces qui passent au-dessus
	var ens: Array = RUE.enseignes()
	_verifier(ens.size() == 6, "enseignes : 5 boutiques et la BANQUE", str(ens.size()))
	var epicerie: Rect2 = ens[2]
	var img_ep: Image = GrillePixel.image("rue/batiment_7")
	var h_ep := img_ep.get_height()
	var dorees := 0
	for y in range(int(epicerie.position.y), int(epicerie.end.y)):
		for x in range(int(epicerie.position.x), int(epicerie.end.x)):
			if PalettePixel.nom_de(img_ep.get_pixel(x - 354, y - (RUE.SOL - h_ep))) == "or":
				dorees += 1
	_verifier(dorees >= 100, "enseignes : le rectangle d'ÉPICERIE couvre ses lettres dorées (%d px or)" % dorees)
	var seq: Node = load("res://scripts/ville/sequences.gd").new()
	seq.set("ville", ville)
	var mb: Node2D = ville.call("batiment", "maison")
	var bq: Node2D = ville.call("batiment", "banque")
	var milieu_p: float = (mb.position.x + mb.call("porte").get_center().x + bq.position.x + bq.call("porte").get_center().x) / 2.0
	ville.call("centrer_sur", milieu_p, 0.0)
	await _images(2)
	var d_p: Vector2 = ville.call("porte_ecran", "banque")
	var a_p: Vector2 = ville.call("porte_ecran", "maison")
	var arc: float = seq.call("arc_pieces", d_p, a_p)
	var touches_arc := 0
	var touches_120 := 0
	for k in 65:
		for r: Rect2 in seq.call("enseignes_ecran", float(seq.get_script().get_script_constant_map()["PIECE_COTE"]) / 2.0):
			if r.has_point(_point_arc(d_p, a_p, arc, k / 64.0)):
				touches_arc += 1
			if r.has_point(_point_arc(d_p, a_p, 120.0, k / 64.0)):
				touches_120 += 1
	print("RUE pieces arc=%d portes=%s,%s touches_arc=%d touches_arc_120=%d" % [roundi(arc), str(d_p), str(a_p), touches_arc, touches_120])
	_verifier(d_p.x >= 0.0 and a_p.x >= 0.0 and touches_arc == 0, "m1 : de la banque à la maison, l'arc choisi (%d px) ne touche aucune enseigne (l'ancien arc de 120 px : %d points)" % [roundi(arc), touches_120])
	seq.free()
	await _tester_foyer(ville)
	await _tester_variantes(ville)
	await _tester_themes(ville)
	await _tester_theme_1990(ville)
	await _tester_theme_2000(ville)
	# D9 (lot 03) : durée de génération, meilleure de 2 mesures (relance seulement si la 1re dépasse le seuil ;
	# --rue-relance la force pour l'éprouver)
	var ms_retenue := ms
	if ms > SEUIL_GENERATION_MS or "--rue-relance" in OS.get_cmdline_user_args():
		var ms2: int = await _relancer_generation()
		ms_retenue = mini(ms, ms2)
		print("RUE generation_ms=%d relance_ms=%d retenue_ms=%d seuil_ms=%d" % [ms, ms2, ms_retenue, SEUIL_GENERATION_MS])
	else:
		print("RUE generation_ms=%d relance=non retenue_ms=%d seuil_ms=%d" % [ms, ms_retenue, SEUIL_GENERATION_MS])
	_verifier(ms_retenue <= SEUIL_GENERATION_MS, "génération de la rue ≤ 2 000 ms, meilleure de 2 mesures si la 1re dépasse (≈ 1,3 s à vide ; D9)", "%d ms" % ms_retenue)
	ville.queue_free()
	await _images(2)
	# Sortie propre : une rue quittée pendant que ses tâches de fond tournent les attend (blocage à la sortie, PX1-bis)
	var rue2 := Node2D.new()
	rue2.set_script(RUE)
	root.add_child(rue2)
	RUE._tache(func(res: Dictionary) -> void:
		OS.delay_msec(300)
		res["test/sortie"] = [Image.create_empty(2, 2, false, Image.FORMAT_RGBA8), Vector2i.ZERO])
	var t_sortie := Time.get_ticks_msec()
	rue2.queue_free()
	await _images(2)
	_verifier(RUE._taches.is_empty() and GrillePixel.existe("test/sortie"), "sortie : tâches de fond attendues et récoltées quand la rue quitte l'arbre", "%d en cours après %d ms" % [RUE._taches.size(), Time.get_ticks_msec() - t_sortie])
	print("test_rue : %d OK, %d KO (%d ms)" % [_ok, _ko, Time.get_ticks_msec() - debut])
	quit(1 if _ko > 0 else 0)
