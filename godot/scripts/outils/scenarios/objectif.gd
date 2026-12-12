extends RefCounted
## Étapes de capture de l'objectif de partie (lot 12, objectif-I ; CA-I6) : écran de choix, talon du curseur (3 zones, coup dur encaissé, écarté,
## mise en route), panneau d'explication, notification d'objectif, bloc de fin (atteint, en partie, manqué ; PC serré et téléphone), ligne de la
## carte de passage, parcours complet (intro -> COMMENCER -> choix -> talon) et non-régression (sans objectif : rien de nouveau à l'écran).
## Les états fabriqués (zones, bilans) ne servent qu'ici : le jeu les lit toujours dans Objectifs. Lignes « UI objectif … » lues par la série.

const ETAPES := ["objectif_choix", "objectif_choix_choisi", "objectif_talon", "objectif_talon_orange", "objectif_talon_rouge", "objectif_talon_grace",
	"objectif_talon_ecarte", "objectif_talon_rodage", "objectif_notif", "objectif_panneau", "objectif_panneau_toit", "fin_objectif", "fin_objectif_partie",
	"fin_objectif_manque", "fin_objectif_toit", "fin_objectif_serre", "passage_objectif", "objectif_flux", "objectif_sans"]

var sc: ScenariosCapture
var _mesure: RefCounted


func jouer(etape: String) -> void:
	var jeu := sc.jeu
	var modales: Modales = jeu.modales
	_mesure = load("res://scripts/outils/scenarios/interface.gd").new()
	_mesure.set("sc", sc)
	match etape:
		"objectif_choix", "objectif_choix_choisi":
			sc.partir_de_la_rue(etape)
			Partie.bloquee = true
			modales.objectif(Partie.etat)
			await sc.attendre_que(func() -> bool: return modales.genre_courant == "objectif" and modales.courant != null, 4.0)
			await sc.delai(1.0)
			var rien := str(modales.etat_objectif().infos.get("choisi", "?")) == ""
			if etape == "objectif_choix_choisi":
				await sc.touche(KEY_2)
				await sc.delai(0.5)
			_lire_choix(modales, rien)
			_mesurer(etape, modales.courant)
			if etape == "objectif_choix":
				# Clavier : Échap ne ferme pas ; 3 puis Entrée valide ; l'écran se ferme sur l'objectif voulu
				await sc.touche(KEY_ESCAPE)
				await sc.delai(0.3)
				var ouvert := modales.genre_courant == "objectif"
				await sc.touche(KEY_RIGHT)
				await sc.touche(KEY_RIGHT)
				var apres_fleches := modales.etat_objectif().choisi()
				print("UI objectif clavier echap_ignore=%s fleches=%s incoherences=%d" % ["oui" if ouvert else "non", apres_fleches, 0 if (ouvert and apres_fleches == "toit") else 1])
		"objectif_talon", "objectif_talon_orange", "objectif_talon_rouge", "objectif_talon_grace", "objectif_talon_ecarte", "objectif_talon_rodage":
			await _partie_avec_objectif("fructifier", "1984-08")
			var s := Objectifs.etat(Partie.etat)
			var zone: String = {"objectif_talon": "vert", "objectif_talon_orange": "orange", "objectif_talon_rouge": "rouge", "objectif_talon_grace": "grace",
				"objectif_talon_ecarte": "ecarte", "objectif_talon_rodage": "rodage"}[etape]
			s = _fabriquer(s, zone)
			jeu.hud.maj_objectif(s, false)
			jeu.hud.talon.deplier(false)
			await sc.delai(0.8)
			_lire_talon(jeu.hud, zone)
			_mesurer(etape, jeu.hud.talon)
		"objectif_notif":
			await _partie_avec_objectif("fructifier", "1984-08")
			var s2 := _fabriquer(Objectifs.etat(Partie.etat), "orange")
			jeu.hud.maj_objectif(s2, false)
			jeu.hud.talon.deplier(false)
			var n := {"type": "objectif", "source": "maison", "cls": "neutre", "pause": false, "titre": "Objectif : à surveiller", "objectif": "fructifier", "zone": "orange",
				"texte": "Vos placements devraient rapporter à peu près comme le Livret A : Tata Livret n'est pas loin."}
			jeu.hud.notifier(n, Partie.etat.ab_courant())
			await sc.delai(1.2)
			var haut: float = jeu.hud.notifs.get_global_rect().position.y
			var bas_talon: float = jeu.hud.talon.global_position.y + TalonObjectif.CACHE + TalonObjectif.VISIBLE
			print("UI objectif notif picto=%s sous_talon=%s incoherences=%d" % [("oui" if jeu.hud.notifs.find_child("PictoObjectif", true, false) != null else "non"), ("oui" if haut >= bas_talon else "non"),
				0 if (jeu.hud.notifs.find_child("PictoObjectif", true, false) != null and haut >= bas_talon) else 1])
			_mesurer(etape, jeu.hud.notifs)
		"objectif_panneau", "objectif_panneau_toit":
			var id := "toit" if etape == "objectif_panneau_toit" else "dormir"
			await _partie_avec_objectif(id, "1984-08")
			jeu.hud.maj_objectif(Objectifs.etat(Partie.etat), false)
			jeu.hud.talon.deplier(false)
			var temps_avant := Partie.bloquee
			await sc.touche(KEY_O)
			await sc.delai(1.0)
			var pan: PanneauObjectif = jeu.hud.panneau_obj
			if pan == null:
				print("UI objectif panneau ouvert=non incoherences=1")
				return
			print("UI objectif panneau id=%s constats=%d hypotheses=%d defile=%s temps_inchange=%s zone=%s" % [id, int(pan.infos.get("constats", -1)), int(pan.infos.get("hypotheses", -1)),
				str(pan.infos.get("defile", false)), "oui" if Partie.bloquee == temps_avant else "non incoherences=1", str(pan.etat.get("zone", ""))])
			_mesurer(etape, pan)
			var vp := Rect2(Vector2.ZERO, sc.get_viewport().get_visible_rect().size).grow(1.0)
			print("UI objectif panneau dans_ecran=%s" % ("oui" if vp.encloses(pan.get_global_rect()) else "non incoherences=1"))
			await sc.touche(KEY_ESCAPE)
			await sc.delai(0.3)
			print("UI objectif panneau echap_ferme=%s" % ("oui" if jeu.hud.panneau_obj == null else "non incoherences=1"))
			await sc.touche(KEY_O)
			await sc.delai(0.4)
			if jeu.hud.panneau_obj != null:
				await sc.touche(KEY_O)
				await sc.delai(0.3)
			print("UI objectif panneau touche_O=%s" % ("oui" if jeu.hud.panneau_obj == null else "non incoherences=1"))
			await sc.touche(KEY_O)
			await sc.delai(0.8)
		"fin_objectif", "fin_objectif_partie", "fin_objectif_manque", "fin_objectif_toit", "fin_objectif_serre":
			await _fin(etape, jeu)
		"passage_objectif":
			sc.partir_de_la_rue(etape)
			var c := {"annee": 1989, "date": "janvier 1989", "chapitre": "1989", "nom_chapitre": "Christine, 1989-1993", "patrimoine": 120000.0, "ecart_tata_pct": 8.0, "rang": 2, "fin_partie": "1993-12",
				"texte_attente": "Une nouvelle période commence.", "objectif_ligne": "Votre objectif : bonne direction"}
			Partie.bloquee = true
			modales.passage(c, Vector2(-1, -1))
			await sc.delai(1.4)
			print("UI objectif passage ligne=%s incoherences=%d" % ["oui" if modales.courant.find_child("LigneObjectif", true, false) != null else "non", 0 if modales.courant.find_child("LigneObjectif", true, false) != null else 1])
			_mesurer(etape, modales.courant)
		"objectif_flux":
			await _flux(jeu)
		"objectif_sans":
			sc.partir_de_la_rue(etape)
			Partie.changer_vitesse(0)
			jeu.hud.notifier({"type": "vie", "source": "maison", "cls": "neutre", "pause": false, "titre": "Une notification", "texte": "Sans objectif : à sa place d'avant."}, Partie.etat.ab_courant())
			await sc.delai(1.0)
			var y: float = jeu.hud.notifs.position.y
			print("UI objectif sans talon_visible=%s notifs_y=%d attendu=%d incoherences=%d" % [str(jeu.hud.talon.visible), int(y), int(Hud.HAUT + 16.0), 0 if (not jeu.hud.talon.visible and int(y) == int(Hud.HAUT + 16.0)) else 1])
			_mesurer(etape, jeu.hud)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [int(_mesure.get("_pix_min")), int(_mesure.get("_atk_min")), int(_mesure.get("_chiffres_pixelify"))])


func _mesurer(nom: String, racine: Node) -> void:
	_mesure.call("_mesurer", nom, racine)


## Partie réelle de 1984 avec l'objectif `id` choisi dès le départ (comme après l'écran de choix), jouée jusqu'à `mois`.
func _partie_avec_objectif(id: String, mois: String) -> void:
	sc.partir_de_la_rue("objectif")
	Partie.changer_vitesse(0)
	Partie.choisir_objectif(id)
	StrategieTest.aller_a(Partie.etat, Dates.lire(mois), true)
	while not Partie.etat.modale.is_empty():
		Partie.etat.resolution_auto()
	sc.rafraichir_apres_saut()
	Partie.bloquee = true


## État de curseur fabriqué pour une zone donnée (le reste vient de la vraie partie).
func _fabriquer(s: Dictionary, zone: String) -> Dictionary:
	var out := s.duplicate(true)
	var d := Objectifs.donnees()
	out["zone"] = zone
	out["libelle"] = str(d["zones"][zone])
	out["position"] = {"vert": 85.0, "orange": 50.0, "rouge": 18.0, "grace": 45.0, "ecarte": 0.0, "rodage": 60.0}[zone]
	if zone == "rodage":
		out["constats"] = []
	return out


func _lire_choix(modales: Modales, rien: bool) -> void:
	var infos := modales.etat_objectif().infos
	var cartes: Array = infos.get("cartes", [])
	var c: Control = modales.courant
	var hauteurs: Array = []
	for n in c.find_children("Objectif_*", "Button", true, false):
		hauteurs.append(int((n as Control).size.y))
	var memes: bool = hauteurs.size() == 3 and hauteurs[0] == hauteurs[1] and hauteurs[1] == hauteurs[2]
	var textes := cartes.map(func(o: Dictionary) -> String: return str(o["id"]))
	print("UI objectif choix cartes=%d ids=%s hauteurs_egales=%s aucune_preselection=%s bouton_grise=%s taille_texte=%d incoherences=%d" % [cartes.size(), str(textes), str(memes), str(rien),
		str((c.find_child("Choisir", true, false) as Button).disabled), int(infos.get("taille_texte", 0)),
		0 if (cartes.size() == 3 and memes and (rien or str(infos.get("choisi", "")) != "")) else 1])


func _lire_talon(hud: Hud, zone: String) -> void:
	var l: Dictionary = hud.talon.lecture()
	var vp := Rect2(Vector2.ZERO, hud.get_viewport_rect().size).grow(1.0)
	print("UI objectif talon zone=%s libelle=« %s » position=%d visible=%s largeur=%d dans_ecran=%s incoherences=%d" % [str(l["zone"]), str(l["libelle"]), int(l["position"]), str(l["visible"]), int(l["largeur"]),
		"oui" if vp.encloses(hud.talon.get_global_rect()) else "non", 0 if (str(l["zone"]) == zone and vp.encloses(hud.talon.get_global_rect())) else 1])


## Écran de fin avec le bloc « VOTRE OBJECTIF » (bilan réel de 1984 jusqu'en 1988, verdict fabriqué).
func _fin(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	var id := "toit" if etape == "fin_objectif_toit" else "fructifier"
	await _partie_avec_objectif(id, "1988-06")
	var e := Partie.etat
	var mf := modales.etat_fin()
	var verdict: String = {"fin_objectif": "atteint", "fin_objectif_partie": "en_partie", "fin_objectif_manque": "manque", "fin_objectif_toit": "en_partie", "fin_objectif_serre": "atteint"}[etape]
	var ob := Objectifs.bilan(e)
	ob["verdict"] = verdict
	ob["mois_vert"] = {"atteint": 84, "en_partie": 52, "manque": 12}[verdict]
	ob["mois_comptes"] = 120
	var b := Objectifs.donnees()["bilan"] as Dictionary
	if id == "toit":
		ob["etapes"] = [{"annee": 1988, "etat": "atteinte"}, {"annee": 1993, "etat": "ecartee"}]
		ob["phrase"] = str(b["toit.en_partie"])
	elif verdict == "atteint":
		ob["phrase"] = Format.gabarit(str(b["fructifier.general"]), {"E": "1,8 point", "ecart_reel": "+ 41 %"})
	elif verdict == "en_partie":
		ob["phrase"] = Format.gabarit(str(b["fructifier.general"]), {"E": "0,6 point", "ecart_reel": "+ 3 %"})
	else:
		ob["phrase"] = Format.gabarit(str(b["fructifier.bourse_moins"]), {"E": "1,2 point", "ecart_reel": "− 4 %"})
	var fab := {"objectif": ob}
	if etape == "fin_objectif_serre":
		# Plusieurs titres (dix ans) : mode serré au PC
		fab["titres"] = [{"id": "marin", "nom": "Le marin par gros temps", "pourquoi": "Tempête traversée.", "ordre": 6, "chapitre": "1984"},
			{"id": "ecureuil", "nom": "L'écureuil", "pourquoi": "Régulier.", "ordre": 3, "chapitre": "1989"}]
		fab["titre"] = (fab["titres"] as Array)[0]
	mf.bilan_force = fab
	Partie.changer_vitesse(0)
	modales.fin_demo(e)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "fin" and modales.courant != null, 6.0)
	await sc.delai(2.5)
	# Lot 14 : le bloc complet est sur l'onglet « La rue et le foyer » ; la ligne du verdict sur l'onglet « L'essentiel »
	var court := modales.courant.find_child("VerdictObjectif", true, false) as Control
	print("UI objectif essentiel verdict_court=%s incoherences=%d" % ["oui" if court != null and court.is_visible_in_tree() else "non", 0 if court != null and court.is_visible_in_tree() else 1])
	mf.onglets.montrer("rue_foyer")
	await sc.delai(1.8)
	var inf: Dictionary = mf.infos_objectif
	var vp := Rect2(Vector2.ZERO, sc.get_viewport().get_visible_rect().size).grow(1.0)
	var bloc := modales.courant.find_child("BlocObjectif", true, false) as Control
	var dans := bloc != null and vp.encloses(bloc.get_global_rect())
	var defile := mf.onglets.page("rue_foyer") as ScrollContainer
	print("UI objectif fin verdict=%s mot=« %s » mois=« %s » compact=%s dans_ecran=%s incoherences=%d" % [str(inf.get("verdict", "")), str(inf.get("mot", "")), str(inf.get("mois", "")),
		str(inf.get("compact", false)), "oui" if dans else ("defile" if (bloc != null and defile != null) else "non"), 0 if (bloc != null and (dans or defile != null)) else 1])
	await _mesure.call("controler_onglets", etape, modales)


## Parcours complet comme un joueur : nouvelle partie avec pop-up de début, COMMENCER, écran de choix (3, Entrée), talon.
func _flux(jeu: Node) -> void:
	var modales: Modales = jeu.modales
	Reglages.intro_force = true
	sc.partir_de_la_rue("objectif_flux")
	# demarrer_direct a lancé _intro_nouvelle_partie (intro_force) : pop-up de début, puis l'écran de choix
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "intro" and modales.courant != null, 4.0)
	var avant := Objectifs.actif(Partie.etat)
	await sc.delai(0.5)
	await sc.touche(KEY_ENTER)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "objectif" and modales.courant != null, 4.0)
	await sc.delai(1.0)
	var ouvert := modales.genre_courant == "objectif"
	var pre := modales.etat_objectif().choisi()
	await sc.touche(KEY_ENTER)   # rien de choisi : Entrée sélectionne la carte visée (la première)
	var apres_un := modales.etat_objectif().choisi()
	await sc.touche(KEY_3)
	var apres_trois := modales.etat_objectif().choisi()
	await sc.delai(0.4)
	_mesurer("objectif_flux_choix", modales.courant)
	await sc.touche(KEY_ENTER)
	await sc.delai(1.6)
	var s := Objectifs.etat(Partie.etat)
	print("UI objectif flux avant=%s ouvert=%s preselection=%s entree_selectionne=%s touche3=%s objectif_apres=%s talon_visible=%s historique=%s incoherences=%d" % [str(avant), str(ouvert), pre, apres_un, apres_trois,
		str(s.get("id", "")), str(jeu.hud.talon.visible), "oui" if _historique_a(Partie.etat) else "non",
		0 if (not avant and ouvert and pre == "" and apres_un == "dormir" and apres_trois == "fructifier" and str(s.get("id", "")) == "fructifier" and jeu.hud.talon.visible) else 1])
	_mesurer("objectif_flux", jeu.hud)
	Reglages.intro_force = false


func _historique_a(e: EtatPartie) -> bool:
	for h: Dictionary in e.historique:
		if str(h.get("type", "")) == "objectif":
			return true
	return false
