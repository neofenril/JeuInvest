extends RefCounted
## Étapes de capture et contrôles de l'interface pixel (lot PX2, lignes « UI ») :
## - planche_cadres : tous les cadres 9-patch et les icônes sur un fond uni ; chaque bloc T × T est uniforme ;
## - cibles : parcours des écrans (titre, rue, carte, journal, courrier, relevé, fin, info, confirmation,
##   menu, historique, fenêtre Banque) : cibles tactiles, textes qui débordent, plus petite taille Pixelify ;
## - hud : bouton HISTORIQUE (taille en px physiques, jamais recouvert, panneau ouvert et fermé) ;
## - polices_jeu : planche des polices du jeu (accents français, tnum d'Atkinson).

const ETAPES := ["planche_cadres", "cibles", "hud", "polices_jeu", "etiquettes_bord", "etiquettes_aller", "etiquettes_banque", "etiquettes_gazette",
	"courrier_confirmation", "courrier_repos", "courrier_saut", "courrier_saut_pause", "courrier_inactif", "courrier_bulle", "notifs_saut", "badge_non_lus", "historique_nouveau",
	"etiquettes_balayage", "pastille_signe", "bulle",
	"carte", "carte_refus", "carte_conclusion", "carte_jumeaux", "carte_relue", "bulle_humeur", "etiquette_humeur",
	"mon_foyer", "mon_foyer_eteint", "banque_fermee",
	"projet_choix", "projet_conclusion", "projet_jour_j", "projet_confirmation", "projet_jour_j_conclusion", "etiquette_projet", "foyer_projet", "banque_guichet",
	"rue_bloc", "rue_pastille", "rue_eteinte", "rue_notifs", "historique_rue", "krach_jours", "krach_sans_jours", "un_an_apres", "un_an_apres_vendu", "un_an_apres_renforce", "un_an_apres_exemple", "fin_rue", "fin_rue_negatif", "fin_sans_rue", "fin_titre", "fin_record", "fin_hors_record", "fin_sans_titre", "titre_record", "titre_sans_records", "titres_collection", "intro",
	"frise_10ans", "mon_argent_10ans", "carnet_13", "depart_n", "frise_84", "pel_1977", "chapitre",
	"portraits_foyer", "fin_1988", "intro_christine", "titre_palmares_v2", "golfe_un_an_apres", "passage_1989", "vitrine_golfe", "fiche_scpi", "vente_differee", "fiche_pea", "pep_en_savoir_plus", "choix_depart", "fin_1993", "fin_1993_long", "collection_chapitres", "fin_6_titres", "fin_5_titres", "deces",
	"courrier_licenciement", "courrier_augmentation",
	# Lot 14 : onglets de l'écran de fin (l'image montre l'onglet nommé, tous les onglets sont contrôlés)
	"fin_onglet_1", "fin_onglet_2", "fin_onglet_3", "fin_onglet_4", "fin_titre_onglet_2", "fin_titre_onglet_3", "fin_titre_onglet_4",
	"fin_1993_onglet_2", "fin_rue_onglet_3", "fin_sans_rue_onglet_3", "fin_sans_titre_onglet_3",
	"carnet_or_passage"]
const RACINE_ESSAI := "res://tests/donnees/chapitres"   # jeu d'essai à deux chapitres ouverts (en attendant les données de 1989)
const MOIS_COURRIER := "1986-01"   # départ des étapes du bouton COURRIER (prochain arrêt : novembre 1986, D07)
const ACCENTS := "ÉÈÊÀÇÔŒÙÎ àéèêçôœùî « » ‹ › · − ×"   # « → » : absent des polices, plus jamais affiché (F1-L)

var sc: ScenariosCapture
var _pix_min := 999
var _onglet_final := 1   # écran de fin : rang (1 à 4) de l'onglet montré sur l'image


func jouer(etape: String) -> void:
	var jeu := sc.jeu
	# Étapes « ..._onglet_N » de l'écran de fin : même partie que l'étape de base, l'image montre l'onglet N
	if etape.contains("_onglet_"):
		_onglet_final = int(etape.get_slice("_onglet_", 1))
		etape = etape.get_slice("_onglet_", 0)
		if etape == "fin":
			etape = "fin_6_titres"
	match etape:
		"planche_cadres":
			await _planche_cadres()
		"cibles":
			await _cibles(jeu)
		"hud":
			sc.partir_de_la_rue(etape)
			sc.aller_a(Dates.lire("1988-01"), true)
			await sc.delai(1.0)
			await _hud(jeu)
		"polices_jeu":
			await _polices_jeu()
		"frise_10ans", "mon_argent_10ans":
			await _dix_ans(etape, jeu)
		"carnet_13":
			await _carnet_13(jeu)
		"depart_n":
			await _depart_n(jeu)
		"frise_84":
			await _frise_84(jeu)
		"pel_1977":
			await _pel_1977(jeu)
		"chapitre":
			await _parcours_chapitre(jeu)
		"portraits_foyer":
			sc.partir_de_la_rue(etape)
			var planche := PanelContainer.new()
			planche.add_theme_stylebox_override("panel", Style.panneau(18))
			var rangee := HBoxContainer.new()
			rangee.add_theme_constant_override("separation", 18)
			planche.add_child(rangee)
			for pre: String in ["portrait_sylvie_", "portrait_proche_h_", "portrait_joueuse_"]:
				for h: String in ["contente", "neutre", "fachee"]:
					rangee.add_child(CadresPixel.icone(pre + h))
			jeu.modales.add_child(planche)
			planche.position = Vector2(60, 200)
			await sc.delai(0.8)
		"fin_6_titres", "fin_5_titres":
			await _fin_n_titres(etape, jeu)
		"deces":
			await _deces(jeu)
		"carnet_or_passage":
			await _carnet_or_passage(etape, jeu)
		"fin_1988", "intro_christine", "titre_palmares_v2", "golfe_un_an_apres", "passage_1989", "vitrine_golfe", "fiche_scpi", "vente_differee", "fiche_pea", "pep_en_savoir_plus", "choix_depart", "fin_1993", "fin_1993_long", "collection_chapitres":
			await _chapitres(etape, jeu)
		"courrier_licenciement", "courrier_augmentation":
			await _courrier_revenu(etape, jeu)
		"etiquettes_bord", "etiquettes_aller", "etiquettes_banque", "etiquettes_gazette":
			await _etiquettes(etape, jeu)
		"etiquettes_balayage":
			await _balayage(jeu)
		"pastille_signe":
			await _pastille_signe(jeu)
		"bulle":
			await _bulle(jeu)
		"carte", "carte_refus", "carte_conclusion", "carte_jumeaux", "carte_relue":
			await _carte(etape, jeu)
		"bulle_humeur", "etiquette_humeur":
			await _humeur(etape, jeu)
		"mon_foyer", "mon_foyer_eteint":
			await _mon_foyer(etape, jeu)
		"banque_fermee":
			await _banque_fermee(jeu)
		"projet_choix", "projet_conclusion", "projet_jour_j", "projet_confirmation", "projet_jour_j_conclusion", "etiquette_projet", "foyer_projet", "banque_guichet":
			await _projet(etape, jeu)
		"rue_bloc", "rue_pastille", "rue_eteinte":
			await _rue(etape, jeu)
		"rue_notifs":
			await _rue_notifs(jeu)
		"historique_rue":
			await _historique_rue(jeu)
		"krach_jours", "krach_sans_jours":
			await _krach_jours(etape, jeu)
		"un_an_apres", "un_an_apres_vendu", "un_an_apres_renforce", "un_an_apres_exemple":
			await _un_an_apres(etape, jeu)
		"fin_rue", "fin_rue_negatif", "fin_sans_rue":
			await _fin_rue(etape, jeu)
		"fin_titre", "fin_record", "fin_hors_record", "fin_sans_titre":
			await _fin_titre(etape, jeu)
		"titre_record", "titre_sans_records", "titres_collection":
			await _titre_palmares(etape, jeu)
		"intro":
			await _intro(jeu)
		_:
			await _courrier(etape, jeu)


# =====================================================================
# Bouton COURRIER, notifications du saut, badge des non-lus (lot 02, CA-I2, CA-I3, CA-I5, CA-I6)
# =====================================================================

func _courrier(etape: String, jeu: Node) -> void:
	sc.partir_de_la_rue(etape)
	var hud: Hud = jeu.hud
	var ville: Node2D = jeu.ville
	var modales: Modales = jeu.modales
	var e := Partie.etat
	sc.aller_a(Dates.lire(MOIS_COURRIER), true)
	StrategieTest.jouer_mois(e, true)   # la modale du mois d'arrivée, s'il y en a une, est résolue : saut possible
	if not e.modale.is_empty():
		e.resolution_auto()
	sc.rafraichir_apres_saut()
	Partie.changer_vitesse(0 if etape == "courrier_saut_pause" else 1)
	await sc.delai(1.0)
	match etape:
		"courrier_repos":
			var p: Control = hud.etiquettes["banque"]
			var y0 := p.position.y
			hud.sauter_etiquette("banque")
			var decale := p.position.y == y0 - 3.0
			await sc.delai(0.3)
			print("UI sauter_etiquette decale=%s retour=%s" % ["oui" if decale else "non", "oui" if p.position.y == y0 else "non"])
			Partie.changer_vitesse(0)
			await sc.delai(0.6)
		"courrier_saut", "courrier_saut_pause", "notifs_saut", "badge_non_lus", "historique_nouveau":
			jeu.demander_saut()
			print("UI saut depart=%s vitesse=%d saut=%s" % [Dates.texte(e.ab_courant()), Partie.vitesse, "oui" if Partie.saut_actif else "non"])
			await sc.delai(1.6)
			if etape == "notifs_saut":
				# En 1986, les notifications sont rares : 4 notifications de plus, rangées dans le vrai historique
				# pendant le saut (donc non lues) et diffusées comme par Partie (notif_recue puis mois_passe), pour
				# montrer la pile de 3, la 4e qui pousse la plus ancienne vers HISTORIQUE et le badge qui compte la
				# fiche à son arrivée. Image « _vol » pendant le vol, image finale après.
				var modeles := e.historique_recent("").filter(func(h: Dictionary) -> bool: return h["genre"] == "notif").slice(0, 4)
				for h: Dictionary in modeles:
					var n: Dictionary = (h["contenu"] as Dictionary).duplicate(true)
					n["pendant_saut"] = true
					e.historiser_evenement(n)
					hud.notifier(n, e.ab_courant())
					await sc.delai(0.12)
				hud.maj_badge(e.non_lues())   # comme principal._on_mois après les notifications du mois
				var avant := hud.texte_badge_affiche()
				await sc.delai(0.05)
				var en_vol := hud.find_child("FicheVolante", true, false) != null
				await RenderingServer.frame_post_draw
				var chemin := ScenariosCapture.option("capture").replace(".png", "_vol.png")
				if chemin.is_relative_path():
					chemin = ProjectSettings.globalize_path("res://").path_join(chemin)
				sc.get_viewport().get_texture().get_image().save_png(chemin)
				await sc.delai(0.6)
				print("UI notifs historisees=%d fiche_en_vol=%s badge_pendant_vol=« %s » badge_apres=« %s »" % [modeles.size(), "oui" if en_vol else "non", avant, hud.texte_badge_affiche()])
				print("UI badge n=%s = non_lues=%d (notifs_saut, après l'arrivée de la fiche)" % [hud.texte_badge_affiche(), e.non_lues()])
			print("UI saut anime=%s gel=%.2f badge_pause=%s vitesse=%d saut=%s trafic=%.2f bouton=%s mois=%s" % ["oui" if ville.get("anime") else "non", float(ville.get("gel")),
				"oui" if hud.badge_pause.visible and hud.badge_pause.text == "EN PAUSE" else "non", Partie.vitesse, "oui" if Partie.saut_actif else "non",
				float(ville.get("facteur_trafic")), hud.etat_courrier(), Dates.texte(e.ab_courant())])
			if etape == "notifs_saut":
				_notifs_compactes(hud)
			elif etape in ["badge_non_lus", "historique_nouveau"]:
				await sc.attendre_que(func() -> bool: return e.non_lues() >= 3 or not Partie.saut_actif, 6.0)
				jeu.demander_saut()   # nouvel appui : le saut s'arrête, la vitesse d'avant revient
				Partie.changer_vitesse(0)
				await sc.delai(0.6)
				print("UI badge n=%s = non_lues=%d (saut arrêté : %s, vitesse %d)" % [hud.texte_badge_affiche(), e.non_lues(), "oui" if not Partie.saut_actif else "non", Partie.vitesse])
				if etape == "historique_nouveau":
					jeu.ouvrir_historique("")
					await sc.delai(1.2)
					var nouveaux := modales.courant.find_children("Nouveau", "Label", true, false).size() if modales.ouverte() else 0
					var pastilles := modales.courant.find_children("Nouveautes", "Control", true, false).size() if modales.ouverte() else 0
					print("UI historique_nouveau etiquettes=%d pastilles=%d non_lues=%d" % [nouveaux, pastilles, e.non_lues()])
		"courrier_confirmation":
			Partie.changer_vitesse(0)
			jeu._confirmer_saut()   # forcée : la préférence locale n'est jamais lue en capture
			await sc.delai(0.8)
			var cf := jeu.confirmation_saut as Control
			var cases := cf.find_child("Case", true, false) as Control
			var bs := [cf.get("b_avancer"), cf.get("b_annuler")]
			var ech := sc.get_viewport().get_final_transform().get_scale().x
			var cibles_ok := true
			for bt: Control in bs:
				var rr := bt.get_global_rect()
				cibles_ok = cibles_ok and rr.size.y * ech >= 48.0 and rr.size.x * ech >= 48.0
			var vp := Rect2(Vector2.ZERO, sc.get_viewport().get_visible_rect().size).grow(1.0)
			var dedans_cf := vp.encloses((cf.find_child("Titre", true, false) as Control).get_global_rect()) and vp.encloses((bs[0] as Control).get_global_rect()) and vp.encloses((bs[1] as Control).get_global_rect()) and vp.encloses(cases.get_global_rect())
			print("UI confirmation saut fenetre dans_ecran=%s cibles_48=%s temps_fige=%s" % ["oui" if dedans_cf else "non", "oui" if cibles_ok else "non", "oui" if Partie.bloquee else "non"])
		"courrier_inactif":
			jeu.ouvrir_banque("", -2.0)
			await sc.delai(1.2)
			print("UI courrier inactif bouton=%s modale=%s" % [hud.etat_courrier(), modales.genre_courant])
		"courrier_bulle":
			Partie.changer_vitesse(0)
			await sc.delai(0.3)
			hud.montrer_bulle_courrier()   # forcée (comme --bulle-courrier) : jamais lue ni écrite en capture
			await sc.delai(0.8)
			var b := hud.find_child("BulleCourrier", true, false) as Control
			print("UI bulle visible=%s dans_libre=%s" % ["oui" if b != null and b.is_visible_in_tree() else "non",
				"oui" if b != null and hud.rect_libre().grow(1.0).encloses(b.get_global_rect()) else "non"])
	var r := hud.b_courrier.get_global_rect()
	var echelle := sc.get_viewport().get_final_transform().get_scale().x
	print("UI courrier etat=%s taille=%dx%d px libelle=%s dans_barre=%s" % [hud.etat_courrier(), roundi(r.size.x * echelle), roundi(r.size.y * echelle),
		"oui" if (hud.b_courrier.get_node("Contenu").get_child(1) as Control).visible else "non",
		"oui" if hud.barre.get_global_rect().grow(1.0).encloses(r) else "non"])
	_mesurer(etape, hud)


## Notifications compactes du saut : une ligne chacune, dans le rectangle libre (CA-I5).
func _notifs_compactes(hud: Hud) -> void:
	var libre := hud.rect_libre()
	var n := 0
	var une_ligne := true
	var dedans := true
	for c in hud.notifs.get_children():
		if not c.has_meta("compacte") or (c as Control).is_queued_for_deletion():
			continue
		n += 1
		var p := c as Control
		if p.size.y > 78.0:
			une_ligne = false
		if not libre.grow(1.0).encloses(p.get_global_rect()):
			dedans = false
	print("UI notifs compactes=%d une_ligne=%s dans_libre=%s badge=%s non_lues=%d" % [n, "oui" if une_ligne else "non", "oui" if dedans else "non", hud.texte_badge_affiche(), Partie.etat.non_lues()])


# =====================================================================
# Étiquettes et flèches de bord bornées au rectangle libre (C8)
# =====================================================================

func _etiquettes(etape: String, jeu: Node) -> void:
	sc.partir_de_la_rue(etape)
	var hud: Hud = jeu.hud
	var ville: Node2D = jeu.ville
	await sc.delai(1.2)
	match etape:
		"etiquettes_banque":
			ville.call("aller_vers", "banque", 0.3)
			await sc.delai(0.8)
		"etiquettes_gazette":
			ville.call("aller_vers", "media", 0.3)
			await sc.delai(0.8)
		"etiquettes_aller":
			var f: Control = hud.etiquettes["banque"]
			print("UI aller avant banque cachee=%s mode=%s" % ["non" if ville.call("est_visible", "banque") else "oui", "fleche" if str(f.get_meta("fleche", "")) != "" else "sous"])
			await sc.clic_dehors(sc.position_fenetre(f))   # vrai toucher simulé au centre de la flèche
			await sc.delai(1.2)
			print("UI aller banque visible=%s" % ["oui" if ville.call("est_visible", "banque") else "non"])
	hud.placer_etiquettes()
	await sc.get_tree().process_frame
	var libre := hud.rect_libre()
	for id in ["maison", "media", "banque"]:
		var p: Control = hud.etiquettes[id]
		var mode := "fleche" if str(p.get_meta("fleche", "")) != "" else "sous"
		print("UI etiquette %s mode=%s dans_libre=%s rect=%s libre=%s" % [id, mode, "oui" if libre.encloses(p.get_global_rect()) else "non", str(p.get_global_rect()), str(libre)])
	await sc.delai(1.5)   # glissement de la caméra terminé avant la capture et la sortie


## C3 (passage 2) : toute la rue balayée par pas de 30 px d'art, panneau ouvert (PC) : aucune étiquette ni
## flèche chevauchée, toutes dans le rectangle libre, et pour maison / banque flèche ⇔ porte invisible.
## Captures : cadrage de pieces_glisse (maison presque entière au bord gauche, image « _glisse »), puis
## celui de pieces_or (entre les deux portes ; au téléphone, banque entière), image finale.
func _balayage(jeu: Node) -> void:
	sc.partir_de_la_rue("etiquettes_balayage")
	var hud: Hud = jeu.hud
	var ville: Node2D = jeu.ville
	await sc.delai(1.0)
	hud.basculer_panneau(not Ecran.compact())
	await sc.delai(0.4)
	var b: Vector2 = ville.call("bornes_rue")
	var decalage: float = ville.call("cx_pour", 0.0)
	var n := 0
	var chev := 0
	var hors := 0
	var incoh := 0
	var cx := b.x
	while cx <= b.y + 29.0:
		ville.call("centrer_sur", minf(cx, b.y) - decalage, 0.0)
		hud.placer_etiquettes()
		n += 1
		var m := _mesure_etiquettes(hud, ville)
		chev += m[0]
		hors += m[1]
		incoh += m[2]
		if m[0] + m[1] + m[2] > 0 and chev + hors + incoh <= 6:
			print("UI etiquettes ecart cx=%.0f chevauchements=%d hors_libre=%d incoherences=%d" % [ville.call("position_camera"), m[0], m[1], m[2]])
		cx += 30.0
	print("UI etiquettes balayage positions=%d chevauchements=%d hors_libre=%d incoherences=%d" % [n, chev, hors, incoh])
	var maison: Node2D = ville.get("maison")
	var banque: Node2D = ville.get("banque")
	var milieu: float = (maison.position.x + maison.call("porte").get_center().x + banque.position.x + banque.call("porte").get_center().x) / 2.0
	for cadrage: Array in [["glisse", milieu - 150.0], ["milieu", milieu]]:
		ville.call("centrer_sur", float(cadrage[1]), 0.0)
		hud.placer_etiquettes()
		await sc.delai(0.6)
		var m2 := _mesure_etiquettes(hud, ville)
		print("UI etiquettes cadrage=%s chevauchements=%d hors_libre=%d incoherences=%d fleches=%s" % [cadrage[0], m2[0], m2[1], m2[2],
			str(["maison", "media", "banque"].map(func(id: String) -> String: return "%s:%s" % [id, str(hud.etiquettes[id].get_meta("fleche", "")) if str(hud.etiquettes[id].get_meta("fleche", "")) != "" else "non"]))])
		if cadrage[0] == "glisse":
			await RenderingServer.frame_post_draw
			var chemin := ScenariosCapture.option("capture").replace(".png", "_glisse.png")
			if chemin.is_relative_path():
				chemin = ProjectSettings.globalize_path("res://").path_join(chemin)
			sc.get_viewport().get_texture().get_image().save_png(chemin)


## C7 (passage 2) : écart forcé de + 198 F à − 4 F (roulement de 0,6 s), vérifié à chaque image : le signe du
## chiffre affiché, la couleur et la flèche de la pastille vont ensemble. La capture montre l'état final (− 4 F).
func _pastille_signe(jeu: Node) -> void:
	sc.partir_de_la_rue("pastille_signe")
	var hud: Hud = jeu.hud
	var a := Partie.etat.ab_courant()
	await sc.delai(1.0)
	hud.rouler_ecart(Produits.f(-4.0), Produits.f(198.0), a, 0.0, false)
	await sc.get_tree().process_frame
	var images := 0
	var incoherences := 0
	var signes := {}
	hud.rouler_ecart(Produits.f(198.0), Produits.f(-4.0), a, 0.6)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 900:
		await sc.get_tree().process_frame
		images += 1
		signes[hud.l_ecart.text.left(1)] = true
		if not hud.pastille_coherente():
			incoherences += 1
	print("UI pastille signe images=%d incoherences=%d textes_vus=%s final=« %s »" % [images, incoherences, str(signes.keys()), hud.l_ecart.text])


## [chevauchements, hors du rectangle libre, incohérences flèche / porte] des étiquettes à l'instant.
func _mesure_etiquettes(hud: Hud, ville: Node2D) -> Array:
	var libre := hud.rect_libre()
	var rects: Array = []
	var chev := 0
	var hors := 0
	var incoh := 0
	for id: String in ["maison", "media", "banque"]:
		var p: Control = hud.etiquettes[id]
		var r := Rect2(p.position, p.size)
		if not libre.grow(1.0).encloses(r):
			hors += 1
		for q: Rect2 in rects:
			if r.grow(4.0).intersects(q):
				chev += 1
		rects.append(r)
		if id != "media":
			var fleche := str(p.get_meta("fleche", "")) != ""
			var porte_cachee: bool = ville.call("porte_ecran", id) == Vector2(-1, -1)
			if fleche != porte_cachee:
				incoh += 1
	return [chev, hors, incoh]


# =====================================================================
# Carte de dilemme (lot 04, 03-I2 : I1, CA-I2)
# =====================================================================

## Nouvelle partie de capture (graine fixe) avec les cartes allumées, dans la rue, temps arrêté.
func partie_cartes(jeu: Node) -> void:
	var cfg := Donnees.config_demo(-1)
	cfg["cartes"] = true
	jeu.nouvelle_partie(cfg)
	Partie.etat.resolution_auto()   # carte du Livret A
	jeu.demarrer_direct(0)


## Avance (joueur actif, sans animation) jusqu'à la carte « id » ("" : la première) ; false si elle n'arrive pas.
func jusqu_a_carte(id := "", politique := "epargner") -> bool:
	var e := Partie.etat
	StrategieTest.politique_cartes = politique
	var garde := 0
	var ok := false
	while e.fin == "" and garde < 200:
		garde += 1
		if e.modale.get("kind", "") == "carte" and (id == "" or str(e.modale.get("id", "")) == id):
			ok = true
			break
		StrategieTest.jouer_mois(e, true)
		while not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	sc.rafraichir_apres_saut()
	return ok


## Ce que fait la séquence de la ville (contrat §4.3) : carte, choix, résolution, conclusion.
func jouer_carte(jeu: Node, choix_id: String) -> Dictionary:
	var modales: Modales = jeu.modales
	var porte: Vector2 = jeu.ville.call("porte_ecran", "maison")
	modales.carte(Partie.etat.contenu_modale(), porte)
	await sc.attendre_que(func() -> bool: return modales.etat_carte().phase == "attente", 5.0)
	var r := {}
	var attente := func(_g: String, id: String) -> void:
		r.merge(Partie.resoudre_modale(id))
	modales.choix_fait.connect(attente, CONNECT_ONE_SHOT)
	modales.etat_carte().choisir(choix_id)
	if not r.is_empty():
		await modales.conclure_carte(r, porte)
	return r


func _carte(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	partie_cartes(jeu)
	var e := Partie.etat
	if etape == "carte_jumeaux":
		e.forcer_naissance(true)   # moteur seul (sans le courrier animé du faire-part)
		e.resolution_auto()
	var voulue := "C04" if etape == "carte_jumeaux" else "C01"
	var ok := jusqu_a_carte(voulue)
	print("UI carte_etape %s carte=%s ok=%s mois=%s" % [etape, str(e.modale.get("id", "")), "oui" if ok else "non", Dates.texte(e.ab_courant())])
	if not ok:
		return
	if etape == "carte_refus":
		# Disponible ramené à 5 000 F : le Club Med (9 000 F) n'est plus payable, le camping l'est
		e.joueur.livret = 0.0
		e.joueur.cc = Produits.f(5000.0)
		jeu.hud.maj(e, false)
	var porte: Vector2 = jeu.ville.call("porte_ecran", "maison")
	var c := e.contenu_modale()
	match etape:
		"carte", "carte_refus", "carte_jumeaux":
			modales.carte(c, porte)
			await sc.attendre_que(func() -> bool: return modales.etat_carte().phase == "attente", 5.0)
			await sc.delai(0.4)
			var mc := modales.etat_carte()
			if etape == "carte_refus":
				var b: Button = mc.boutons.get("a")
				var ouverte_avant: bool = e.modale.get("kind", "") == "carte"
				# Toucher (clic simulé) puis touche 1 sur le choix désactivé : sans effet
				await sc.clic_dehors(sc.position_fenetre(b))
				await sc.touche(KEY_1)
				await sc.delai(0.2)
				print("UI carte refus=%s (touchers comptés %d, modale %s, phase %s, desactive=%s)" % ["ignore" if ouverte_avant and e.modale.get("kind", "") == "carte" and mc.phase == "attente" else "ACCEPTE",
					mc.refus, str(e.modale.get("id", "")), mc.phase, str(c["choix"][0].get("desactive", false))])
			# Échap et clic extérieur : sans effet
			await sc.touche(KEY_ESCAPE)
			await sc.clic_dehors()
			await sc.delai(0.4)
			print("UI carte echap_clic=%s (Échap et clic extérieur sans effet)" % ("ignores" if modales.genre_courant == "carte" else "FERMENT incoherences=1"))
			print("UI carte titre=« %s » choix=%s disponible=« %s »" % [str(c.get("titre", "")), ", ".join(PackedStringArray(mc.ordre)), (modales.courant.find_child("Disponible", true, false) as Label).text])
			_mesurer(etape, modales.courant)
			print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
		"carte_conclusion":
			modales.carte(c, porte)
			await sc.attendre_que(func() -> bool: return modales.etat_carte().phase == "attente", 5.0)
			var r := {}
			var attente := func(_g: String, id: String) -> void:
				r.merge(Partie.resoudre_modale(id))
			modales.choix_fait.connect(attente, CONNECT_ONE_SHOT)
			e.foyer["humeur"] = 1   # le choix « a » (+1) rend Sylvie contente : notification « humeur » → bulle après le rangement
			await sc.touche(KEY_1)
			if r.is_empty():
				print("UI carte conclusion=absente (choix refusé)")
				return
			jeu.derniere_bulle = null   # M7 : repère posé AVANT la conclusion (la bulle peut naître pendant le délai ci-dessous)
			modales.conclure_carte(r, porte)
			await sc.delai(1.0)
			var lq :=modales.courant.find_child("Consequence", true, false) as Label if modales.courant != null else null
			print("UI carte consequence=« %s » = r=« %s » egal=%s" % [lq.text if lq != null else "?", str(r.get("consequence", "")), "oui" if lq != null and lq.text == str(r.get("consequence", "")) else "non"])
			_mesurer(etape, modales.courant)
			print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
			await RenderingServer.frame_post_draw
			var nom_png := "res://captures/l4_carte_conclusion_vue%s.png" % ("_tel" if Ecran.compact() else "")
			sc.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(nom_png))
			# La bulle d'humeur née de cette carte n'apparaît qu'après le rangement (CA-I3)
			await sc.attendre_que(func() -> bool: return not modales.carte_en_cours, 8.0)
			await sc.delai(0.3)
			var apres: Bulle = jeu.derniere_bulle if is_instance_valid(jeu.derniere_bulle) else null
			print("UI bulle apres_carte=%s texte=« %s »" % ["oui" if apres != null else "non", apres.texte_label.text if apres != null else ""])
		"carte_relue":
			await jouer_carte(jeu, "a")
			await sc.delai(0.3)
			var i := e.historique.size() - 1
			while i >= 0 and str(e.historique[i]["genre"]) != "carte":
				i -= 1
			modales.relire_historique(e, i)
			await sc.delai(0.8)
			var lc := modales.courant.find_child("ChoixPris", true, false) as Label if modales.courant != null else null
			print("UI carte_relue choix=« %s »" % (lc.text if lc != null else "?"))
			_mesurer(etape, modales.courant)


# =====================================================================
# Projets (lot 05, 04-I : P1 à P5 ; contenus fabriqués sur le contrat lot_04 §4.2)
# =====================================================================

static func _f(francs: float) -> float:
	return Produits.f(francs)


## Contenu fabriqué de l'étape « choix » (P1, mars 1984). long : « sous » de plus de 2 lignes sur la 3e option (cas P2C).
static func fabriquer_choix(long := false) -> Dictionary:
	var sous3 := "Apport comptant, la vieille 4L en reprise"
	if long:
		sous3 = "Un PEL ouvert en 1984 verse chaque année une prime d'État et un taux fixe : l'apport vient de ce plan, qu'il faut garder au moins quatre ans."
	return {"kind": "projet", "etape": "choix", "source": "maison", "date": "MARS 1984", "ab": Dates.lire("1984-03"), "id": "P1",
		"titre": "Un projet pour 1986", "texte": "Sylvie et vous voulez vous offrir quelque chose d'ici avril 1986. Lequel ?",
		"choix": [
			{"id": "P1A", "titre": "Le salon et la chaîne hi-fi", "montant": _f(12000.0), "echeance_txt": "avril 1986", "icone": "salon", "sous": "Canapé, fauteuils et une vraie chaîne"},
			{"id": "P1B", "titre": "La Grèce pour les 30 ans de Sylvie", "montant": _f(16000.0), "echeance_txt": "avril 1986", "icone": "grece", "sous": "Deux semaines dans les Cyclades, à deux"},
			{"id": "P1C", "titre": "La Super 5 neuve", "montant": _f(30000.0), "echeance_txt": "avril 1986", "icone": "auto", "sous": sous3}]}


static func _vente_sicav() -> Dictionary:
	return {"id": "sicav", "nom": "SICAV Avenir", "vendu": _f(4145.0), "net": _f(4100.0), "frais": _f(0.0), "impot": _f(45.0), "penalite": 0.0,
		"texte_penalite": "Impôt sur la plus-value : 45 F.", "ecart_verse": _f(-300.0), "texte_ecart": "SICAV : 4 100 F, soit 300 F de moins que vos versements."}


static func _vente_pel() -> Dictionary:
	return {"id": "pel", "nom": "Plan d'épargne-logement", "vendu": _f(6250.0), "net": _f(5100.0), "frais": 0.0, "impot": 0.0, "penalite": _f(1150.0),
		"texte_penalite": "Prime d'État perdue : 1 150 F. Le PEL est clos avant 4 ans : seuls les intérêts au taux réduit sont versés.", "ecart_verse": _f(900.0),
		"texte_ecart": "PEL : 5 100 F, soit 900 F de plus que vos versements."}


## Les 3 cas du jour J (docs/24 §1.2) : "a" disponible suffisant, "b" manque couvert par les ventes, "c" rien ne suffit.
static func fabriquer_jour_j(cas: String) -> Dictionary:
	var c := {"kind": "projet", "etape": "echeance", "source": "maison", "date": "AVRIL 1986", "ab": Dates.lire("1986-04"), "id": "P1C",
		"titre": "Le jour J : La Super 5 neuve", "texte": "C'est le moment : La Super 5 neuve, 30 000 F.", "montant": _f(30000.0), "icone": "auto"}
	var realiser := {"id": "realiser", "titre": "Réaliser", "desactive": false, "sous": ""}
	var vendre := {"id": "realiser_en_vendant", "titre": "Réaliser en vendant", "desactive": false, "sous": ""}
	var reporter := {"id": "reporter", "titre": "Reporter de 4 mois", "desactive": false, "sous": "Nouvelle date : août 1986"}
	var renoncer := {"id": "renoncer", "titre": "Renoncer", "desactive": false, "sous": "Le projet est abandonné"}
	match cas:
		"a":
			c.merge({"disponible": _f(35000.0), "manque": 0.0, "ventes": [], "apres_ventes": _f(35000.0)})
			realiser["sous"] = "Le compte et le Livret A suffisent"
			vendre["desactive"] = true
			vendre["sous"] = "Rien à vendre : tout est disponible"
		"b":
			c.merge({"disponible": _f(21400.0), "manque": _f(8600.0), "ventes": [_vente_sicav(), _vente_pel()], "apres_ventes": _f(30600.0)})
			realiser["desactive"] = true
			realiser["sous"] = "Il manque 8 600 F sur le compte et le Livret A"
			vendre["sous"] = "Il faut vendre pour 8 600 F"
		_:
			c.merge({"disponible": _f(12000.0), "manque": _f(18000.0), "ventes": [_vente_sicav()], "apres_ventes": _f(16100.0)})
			realiser["desactive"] = true
			realiser["sous"] = "Il manque 18 000 F sur le compte et le Livret A"
			vendre["desactive"] = true
			vendre["sous"] = "Même en vendant, il manque 13 900 F"
	c["choix"] = [realiser, vendre, reporter, renoncer]
	return c


static func fabriquer_projet_en_cours() -> Dictionary:
	return {"id": "P1C", "nom": "La Super 5 neuve", "icone": "auto", "montant": _f(30000.0), "m_echeance": 0, "echeance_txt": "avril 1986", "mois_restants": 14,
		"report_utilise": false, "reportable": true, "disponible": _f(21400.0), "revendable": _f(4100.0), "atteint": false}


static func fabriquer_projets_passes() -> Array:
	return [{"id": "P1A", "nom": "Le salon et la chaîne hi-fi", "icone": "salon", "montant": _f(12000.0), "statut": "realise", "m": 0, "ab": Dates.lire("1986-04")},
		{"id": "P2B", "nom": "La Grèce pour les 30 ans de Sylvie", "icone": "grece", "montant": _f(16000.0), "statut": "realise_apres_report", "m": 0, "ab": Dates.lire("1987-08")},
		{"id": "P2C", "nom": "Le petit T3", "icone": "", "montant": _f(60000.0), "statut": "abandonne", "m": 0, "ab": Dates.lire("1988-02")}]


func _projet(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	var hud: Hud = jeu.hud
	var cas := ScenariosCapture.option("cas")
	if cas == "":
		cas = "b"
	partie_cartes(jeu)
	var e := Partie.etat
	if etape in ["foyer_projet", "etiquette_projet", "banque_guichet"]:
		jusqu_a_carte("C04")
		while not e.modale.is_empty():
			e.resolution_auto()
		sc.rafraichir_apres_saut()
	var porte: Vector2 = jeu.ville.call("porte_ecran", "maison")
	match etape:
		"projet_choix", "projet_conclusion":
			var c := fabriquer_choix(ScenariosCapture.option("long") == "oui")
			modales.projet(c, porte)
			await sc.attendre_que(func() -> bool: return modales.etat_projet().phase == "attente", 5.0)
			await sc.delai(0.3)
			var mp := modales.etat_projet()
			var recu := {}
			var coup := func(g: String, id: String) -> void: recu["id"] = id; recu["g"] = g
			modales.choix_fait.connect(coup)
			await sc.touche(KEY_ESCAPE)
			await sc.clic_dehors()
			await sc.delai(0.3)
			print("UI projet echap_clic=%s (ni Échap ni clic extérieur)" % ("ignores" if modales.genre_courant == "projet" and recu.is_empty() else "FERMENT incoherences=1"))
			print("UI projet choix options=%d = c=%d egal=%s ids=%s" % [mp.ordre.size(), (c["choix"] as Array).size(), "oui" if mp.ordre.size() == 3 else "non incoherences=1", ", ".join(PackedStringArray(mp.ordre))])
			var lignes_c: Array = []
			for id: String in mp.ordre:
				var b: Button = mp.boutons[id]
				lignes_c.append("%s | %s | %s" % [(b.find_child("TitreChoix", true, false) as Label).text, (b.find_child("Montant", true, false) as Label).text, (b.find_child("Echeance", true, false) as Label).text])
			for l in lignes_c:
				print("UI projet option « %s »" % l)
			await sc.touche(KEY_2)
			print("UI projet touche_2=%s" % str(recu.get("id", "AUCUN")))
			modales.choix_fait.disconnect(coup)
			if etape == "projet_conclusion":
				modales.conclure_projet({"choix": "P1B", "kind": "projet", "etape": "choix", "montant": _f(16000.0), "consequence": "C'est décidé : la Grèce, pour avril 1986."}, porte)
				await sc.delai(1.0)
			_mesurer(etape, modales.courant)
			print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
		"projet_jour_j", "projet_confirmation", "projet_jour_j_conclusion":
			var c := fabriquer_jour_j(cas)
			modales.projet(c, porte)
			await sc.attendre_que(func() -> bool: return modales.etat_projet().phase == "attente", 5.0)
			await sc.delai(0.3)
			var mp := modales.etat_projet()
			var recu := {}
			var coup := func(g: String, id: String) -> void: recu["id"] = id
			modales.choix_fait.connect(coup)
			for id: String in mp.ordre:
				var ch: Dictionary = mp.choix[id]
				if bool(ch.get("desactive", false)):
					var avant := mp.refus
					mp.choisir(id)
					print("UI projet refus=%s (%s désactivé, raison « %s »)" % ["ignore" if mp.refus == avant + 1 and recu.is_empty() else "ACCEPTE incoherences=1", id, str(ch.get("sous", ""))])
			print("UI projet jour_j cas=%s boutons=%s bandeau=%s" % [cas, ", ".join(PackedStringArray(mp.ordre)),
				", ".join(PackedStringArray(modales.courant.find_children("Valeur", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text)))])
			if etape == "projet_confirmation":
				mp.choisir("realiser_en_vendant")
				await sc.delai(0.4)
				var noms: Array = modales.courant.find_children("NomVente", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text)
				var attendu: Array = []
				for i in (c["ventes"] as Array).size():
					attendu.append("%d  %s" % [i + 1, str(c["ventes"][i]["nom"])])
				var tot := modales.courant.find_child("TotalVentes", true, false) as Label
				print("UI projet confirmation ventes=%s = plan=%s egal=%s total=%s emis_avant_confirmer=%s" % [str(noms), str(attendu), "oui" if noms == attendu else "non incoherences=1",
					tot.text if tot != null else "?", "OUI incoherences=1" if not recu.is_empty() else "non"])
				await sc.touche(KEY_ESCAPE)
				print("UI projet echap_confirmation=%s" % ("retour" if not mp.en_confirmation and modales.genre_courant == "projet" else "AUTRE incoherences=1"))
				mp.choisir("realiser_en_vendant")
				await sc.delai(0.3)
			elif etape == "projet_jour_j_conclusion":
				mp.choisir("renoncer")
				modales.conclure_projet({"choix": "renoncer", "kind": "projet", "etape": "echeance", "montant": 0.0, "consequence": "Projet abandonné.", "ventes": []}, porte)
				await sc.delai(0.8)
			modales.choix_fait.disconnect(coup)
			_mesurer(etape, modales.courant)
			print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
		"etiquette_projet":
			var texte := hud.maj_projet(e, fabriquer_projet_en_cours())
			await sc.delai(0.6)
			hud.placer_etiquettes()
			await sc.delai(0.3)
			print("UI etiquette_projet texte=« %s » attendu=« %s » chevauchements=%d" % [texte, "%s / %s" % [Format.nombre(Format.en_devise(_f(21400.0), "F")), Format.entier(_f(30000.0), e.ab_courant())], hud.chevauchements_etiquettes()])
			var sans := hud.maj_projet(e, {"_aucun": true})
			print("UI etiquette_projet sans_projet_ligne=« %s »" % ("" if sans == "" else sans))
			hud.maj_projet(e, fabriquer_projet_en_cours())
			await sc.delai(0.3)
			print("UI etiquette_projet chevauchements_apres=%d" % hud.chevauchements_etiquettes())
			_mesurer(etape, hud)
		"foyer_projet":
			var fab := {"projet": fabriquer_projet_en_cours(), "passes": fabriquer_projets_passes()}
			hud.maj_projet(e, fabriquer_projet_en_cours())
			Partie.changer_vitesse(0)
			modales.foyer(e, porte, fab)
			await sc.attendre_que(func() -> bool: return modales.genre_courant == "info" and modales.courant != null, 5.0)
			await sc.delai(0.8)
			var mf := modales.etat_foyer()
			var lp: Array = mf.lignes_projet.map(func(l: Label) -> String: return l.text)
			var ls: Array = mf.lignes_passes.map(func(l: Label) -> String: return l.text)
			for l in lp:
				print("UI foyer projet « %s »" % l)
			for l in ls:
				print("UI foyer passe « %s »" % l)
			var attendu_p: Array = ModaleFoyer.textes_projet(fab["projet"], e.ab_courant())
			print("UI foyer projet_egal=%s (lignes %d, attendues %d)" % ["oui" if lp == attendu_p else "non incoherences=1", lp.size(), attendu_p.size()])
			_mesurer(etape, modales.courant)
			print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
		"banque_guichet":
			# Le moteur 04-L fournit la ligne ; sans lui, une ligne fabriquée vérifie la mise en page
			jeu.ouvrir_banque("elf", -2.0)
			await sc.delai(1.0)
			var pb: PanneauBanque = modales.banque
			var ligne := pb.ligne_projet()
			var vue := modales.courant.find_child("LigneProjetGuichet", true, false) as Label
			print("UI guichet ligne=« %s » visible=%s (moteur : %s)" % [vue.text if vue != null else "?", str(vue.visible) if vue != null else "?", "04-L" if e.has_method("ligne_projet_guichet") else "absent"])
			if ligne == "":
				pb.ligne_fab = "Projet : la Super 5, avril 1986 (dans 14 mois) · 30 000 F"
				pb.call("_maj_carnet")
				await sc.delai(0.3)
			_mesurer(etape, modales.courant)
			pb.call("_afficher_ordre", "elf", "a", -1.0)
			await sc.delai(0.5)
			var lo := modales.courant.find_child("LigneProjetOrdre", true, false) as Label
			print("UI guichet ordre ligne=%s" % (("« %s »" % lo.text) if lo != null else "absente (téléphone ou pas de projet)"))
			print("UI guichet taille fenetre=%s min=%s ligne_en_tete=%s" % [str(pb.size), str(pb.get_combined_minimum_size()), str(pb._l_projet.visible)])
			_mesurer(etape + "_ordre", modales.courant)


# =====================================================================
# La rue (lot 06, 05-I : R1 à R7 ; contenus fabriqués conformes à lot_05 §4.3)
# =====================================================================

## classement_rue() fabriqué (patrimoines en francs ; Jean-Mi négatif après sa liquidation).
static func fabriquer_classement(negatif := true) -> Array:
	return [{"id": "livret", "nom": "Tata Livret", "initiale": "T", "patrimoine": 165300.0, "rang": 1, "vous": false, "reference": true},
		{"id": "vous", "nom": "Vous", "initiale": "G", "patrimoine": 160749.0, "rang": 2, "vous": true, "reference": false},
		{"id": "matelas", "nom": "Tonton Matelas", "initiale": "M", "patrimoine": 139800.0, "rang": 3, "vous": false, "reference": false},
		{"id": "jeanmi", "nom": "Jean-Mi", "initiale": "J", "patrimoine": -12400.0 if negatif else 98000.0, "rang": 4, "vous": false, "reference": false}]


static func fabriquer_jeanmi() -> Dictionary:
	return {"etape": "liquide", "etape_texte": "Liquidé : la bourse l'a ruiné", "patrimoine": -12400.0, "dette": 26041.0, "regle": "Achète à crédit"}


func _rue(etape: String, jeu: Node) -> void:
	var hud: Hud = jeu.hud
	sc.partir_de_la_rue(etape)
	var e := Partie.etat
	Partie.changer_vitesse(0)
	await sc.delai(0.6)
	if etape == "rue_eteinte":
		hud.maj_rue_eteinte(e)
		await sc.delai(0.4)
		print("UI rue eteinte bloc=%s rang=%s languette_texte=« %s »" % ["cache" if not hud.bloc_rue.visible else "VISIBLE incoherences=1", "cache" if not hud._languette_rang.visible else "VISIBLE incoherences=1", hud.languette.text.replace("\n", " ")])
		_mesurer(etape, hud)
		return
	var cl := fabriquer_classement()
	var rang := hud.maj_rue(e, cl, fabriquer_jeanmi())
	hud.basculer_panneau(etape == "rue_bloc" or not hud.compact)
	await sc.delai(0.8)
	var l := hud.bloc_rue.lignes_texte
	var signe := false
	for x: Dictionary in l:
		if bool(x["negatif"]):
			signe = str(x["montant"]).begins_with(Format.MOINS)
	var ordre_ok := l.size() == 4 and l.map(func(x: Dictionary) -> String: return str(x["id"])) == cl.map(func(x: Dictionary) -> String: return str(x["id"]))
	print("UI rue rang=%d lignes=%d negatif_signe=%s panneau_coupe=%s ordre=%s trois_colonnes=%s" % [rang, l.size(), "oui" if signe else "non", "oui incoherences=1" if hud.panneau_coupe() and hud.panneau.visible else "non", "oui" if ordre_ok else "non incoherences=1", str(hud.panneau_a_trois_colonnes())])
	for x: Dictionary in l:
		print("UI rue ligne rang=%s %s montant=%s vous=%s%s" % [BlocRue.rang_texte(int(x["rang"])), x["nom"], x["montant"], str(x["vous"]), (" etape=« %s »" % x["etape"]) if str(x["etape"]) != "" else ""])
	if etape == "rue_pastille":
		print("UI rue languette rang=« %s » sous=« %s » visible=%s" % [(hud._languette_rang.get_child(1) as Label).text, (hud._languette_rang.get_child(2) as Label).text, str(hud.languette.is_visible_in_tree())])
		_mesurer(etape, hud)
		hud.languette.pressed.emit()
		await sc.delai(0.5)
		print("UI rue languette_ouvre_panneau=%s" % ("oui" if hud.panneau.visible else "non incoherences=1"))
		hud.basculer_panneau(false)
		await sc.delai(0.3)
	else:
		_mesurer(etape, hud)


static func fabriquer_voisin(id: String) -> Dictionary:
	match id:
		"court":
			return {"type": "voisin", "source": "rue", "cls": "neutre", "id": "V02", "qui": "matelas", "titre": "Tonton Matelas", "cle": false, "long": false,
				"texte": "Une banque ? Et si elle saute ? Moi, c'est sous le matelas."}
		"long":
			return {"type": "voisin", "source": "rue", "cls": "neutre", "id": "V01", "qui": "lopez", "titre": "Mme Lopez", "cle": true, "long": true,
				"texte": "Vous connaissez vos voisins ?",
				"texte_long": "Vous connaissez vos voisins ? Tata Livret met tout sur son Livret A. Tonton Matelas garde tout sur son compte. Jean-Mi, vendeur chez Peugeot, attend le bon tuyau. Mêmes revenus, mêmes dépenses que vous : seule change la façon de placer."}
		"persistant":
			return {"type": "voisin", "source": "rue", "cls": "neutre", "id": "V07", "qui": "jeanmi", "titre": "Jean-Mi", "cle": true, "long": false, "persistant": true,
				"texte": "Tuyau du café : Peugeot ne peut que monter. J'ai tout mis, et même plus !"}
		"rang":
			return {"type": "rang", "source": "rue", "cls": "gain", "titre": "Dans la rue", "texte": "Vous repassez devant Jean-Mi.", "rang": 2}
		_:
			return {"type": "kiosque", "source": "media", "cls": "neutre", "titre": "LA GAZETTE", "texte": "Les Bleus sacrés champions d'Europe", "id": "K01"}


func _rue_notifs(jeu: Node) -> void:
	var hud: Hud = jeu.hud
	var modales: Modales = jeu.modales
	sc.partir_de_la_rue("rue_notifs")
	var e := Partie.etat
	Partie.changer_vitesse(0)
	await sc.delai(0.5)
	var a := e.ab_courant()
	var vus: Array = []
	for k in ["court", "long", "rang"]:
		var n := fabriquer_voisin(k)
		hud.notifier(n, a)
		vus.append(n)
		await sc.delai(0.5)
	# Les plus anciennes partent quand la place manque : chaque toast affiché porte le texte COURT de sa notification
	var textes: Array = hud.notifs.find_children("TexteNotif", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text)
	var attendus: Array = vus.map(func(n: Dictionary) -> String: return str(n["texte"]))
	var inclus := not textes.is_empty()
	for t: String in textes:
		inclus = inclus and attendus.has(t)
	var long_affiche := textes.has(str(fabriquer_voisin("long")["texte"]))
	print("UI rue_notifs toasts=%d textes_courts=%s lire=%s" % [textes.size(), "egaux" if inclus else "DIFFERENTS incoherences=1", ("oui" if hud.notifs.find_child("Lire", true, false) != null else "NON incoherences=1") if long_affiche else "sans objet (toast long parti)"])
	hud.notifier(fabriquer_voisin("persistant"), a)
	await sc.delai(0.5)
	print("UI rue_notifs source=« %s » liseré_bleu=%s" % [Hud.NOMS_SOURCES["rue"], "oui" if Style.NOMS_PALETTE_SOURCES["rue"] == "bleu_vif" else "non"])
	# La notification persistante reste affichée, sans pause : on laisse passer plus de 3 mois de temps de jeu (accéléré)
	Partie.changer_vitesse(3)
	var t_attente := 0.0
	while e.ab_courant() - a < 3 and t_attente < 14.0 and e.modale.is_empty():
		await sc.delai(0.25)
		t_attente += 0.25
	var reste := false
	for p: Control in hud._liste_notifs:
		if is_instance_valid(p) and p.find_child("IndicationPersistante", true, false) != null:
			reste = true
	print("UI rue_notifs persistante=%s mois_ecoules=%d pause=%s" % ["reste" if reste else "PARTIE incoherences=1", e.ab_courant() - a, "oui incoherences=1" if Partie.vitesse == 0 else "non"])
	Partie.changer_vitesse(0)
	# Relecture longue : texte ENTIER
	var nl := fabriquer_voisin("long")
	jeu.toucher_notif(nl)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "info" and modales.courant != null, 4.0)
	await sc.delai(0.6)
	var lt := modales.courant.find_child("TexteLecture", true, false) as Label
	print("UI rue_notifs relecture_longue=%s (%d mots) == texte_long egal=%s" % ["lue" if lt != null else "ABSENTE", str(lt.text if lt != null else "").split(" ", false).size(), "oui" if lt != null and lt.text == str(nl["texte_long"]) else "non incoherences=1"])
	_mesurer("rue_notifs_relecture", modales.courant)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
	await RenderingServer.frame_post_draw
	sc.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/l6_rue_relecture%s.png" % ("_tel" if Ecran.compact() else "")))
	modales.fermer("fermer")
	await sc.delai(0.4)
	hud.notifier(fabriquer_voisin("kiosque"), a)
	await sc.delai(0.8)


## Partie de capture (graine fixe) avec cartes, projets et rue allumés, dans la rue, temps arrêté.
func partie_tout_allume(jeu: Node) -> void:
	var cfg := Donnees.config_demo(-1)
	cfg["cartes"] = true
	cfg["projets"] = true
	cfg["rue"] = true
	jeu.nouvelle_partie(cfg)
	Partie.etat.resolution_auto()
	jeu.demarrer_direct(0)


## Le Lundi noir (CA-U5) : la modale du krach du vrai moteur (rue allumée) avec le tableau des 7 jours ; sans la rue : modale inchangée.
func _krach_jours(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	if etape == "krach_sans_jours":
		sc.partir_de_la_rue(etape)
	else:
		partie_tout_allume(jeu)
	var e := Partie.etat
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.aller_a_modale(e, "p1e6", true)
	sc.rafraichir_apres_saut()
	var c := e.contenu_modale()
	var jours: Array = c.get("jours", [])
	modales.donnees_demo["_vente_totale"] = e.devis_vente_totale(e.joueur)
	modales.donnees_demo["_ab"] = e.ab_courant()
	modales.journal(c, Vector2(960, 400), false)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "journal" and modales.courant != null, 5.0)
	await sc.delai(2.0)
	var mj: ModaleJournal = modales._journal
	var attendu: Array = jours.map(func(j: Dictionary) -> String: return "%s|%s|%s" % [ModaleJournal.texte_jour(str(j["jour"])), ModaleJournal.texte_indice(float(j["indice"])), ModaleJournal.texte_variation(float(j.get("variation", 0.0)), j == jours[0])])
	var lus: Array = mj.lignes_jours.map(func(l: Array) -> String: return "|".join(PackedStringArray(l)))
	var vue := sc.get_viewport().get_visible_rect()
	var choix := modales.courant.find_child("Choix", true, false) as Control
	var visibles := choix != null and vue.grow(1.0).encloses(choix.get_global_rect())
	for b in choix.find_children("*", "Button", true, false) if choix != null else []:
		visibles = visibles and vue.grow(1.0).encloses((b as Button).get_global_rect())
	if jours.is_empty():
		print("UI krach_jours sans_jours tableau=%s choix_visibles=%s (modale inchangée)" % ["ABSENT" if modales.courant.find_child("TableauJours", true, false) == null else "PRESENT incoherences=1", "oui" if visibles else "non incoherences=1"])
	else:
		print("UI krach_jours cases=%d choix_visibles=%s lignes=%d == jours=%d egal=%s cumul=%s certitude=« %s »" % [mj.cases, "oui" if visibles else "non incoherences=1", lus.size(), jours.size(), "oui" if lus == attendu else "non incoherences=1",
			ModaleJournal.texte_cumul(jours), ModaleJournal.phrase_certitude(jours)])
		for l in lus:
			print("UI krach_jours ligne « %s »" % l)
	_mesurer(etape, modales.courant)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])


## Contenu fabriqué de « Le krach, un an après » (lot_05 §4.3) : cas "vendu", "rien", "renforce" (le joueur a fait ce choix) ou "exemple".
static func fabriquer_gazette(cas: String) -> Dictionary:
	var u := {"vendu": 8400.0, "rien": 10900.0, "renforce": 15600.0}
	return {"kind": "gazette", "source": "media", "date": "OCTOBRE 1988", "ab": Dates.lire("1988-10"), "titre": "LE KRACH, UN AN APRÈS",
		"texte": "Un an après, la Bourse de Paris a dépassé son niveau d'avant le krach. Ceux qui pouvaient attendre ont retrouvé leur argent ; Jean-Mi, endetté, a dû vendre en pleine chute. En 1987, personne ne savait combien de temps il faudrait : après 1929, Wall Street a mis vingt-cinq ans.",
		"garde_fou": "Un seul exemple, pas une règle.", "legende_renforce": "{mise} de plus engagés", "mise": Produits.f(5000.0),
		"mention": "Exemple : vous n'avez ni actions ni SICAV en octobre 1987." if cas == "exemple" else "", "base": Produits.f(10000.0),
		"barres": [{"id": "vendu", "titre": "TOUT VENDU", "valeur": Produits.f(u["vendu"]), "choisi": cas == "vendu"},
			{"id": "rien", "titre": "RIEN FAIT", "valeur": Produits.f(u["rien"]), "choisi": cas == "rien"},
			{"id": "renforce", "titre": "RENFORCÉ", "valeur": Produits.f(u["renforce"]), "choisi": cas == "renforce"}],
		"choix": [{"id": "ok", "titre": "J'AI COMPRIS"}]}


## « Un an après » (CA-U6) : 3 barres == c["barres"], jamais triées, barre choisie entourée (aucune dans l'exemple), Échap sans effet, touche 1.
func _un_an_apres(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	var cas := etape.trim_prefix("un_an_apres").trim_prefix("_")
	if cas == "":
		cas = "rien"
	sc.partir_de_la_rue(etape)
	Partie.changer_vitesse(0)
	await sc.delai(0.5)
	var c := fabriquer_gazette(cas)
	modales.gazette(c, Vector2(960, 300))
	await sc.attendre_que(func() -> bool: return modales.etat_gazette().phase == "attente", 5.0)
	await sc.delai(0.4)
	var mg := modales.etat_gazette()
	var recu := {}
	var coup := func(g: String, id: String) -> void: recu["id"] = id; recu["g"] = g
	modales.choix_fait.connect(coup)
	await sc.touche(KEY_ESCAPE)
	await sc.clic_dehors()
	await sc.delai(0.3)
	var ferme_pas := modales.genre_courant == "gazette" and recu.is_empty()
	var ordre_ids: Array = mg.barres_vues.map(func(b: Dictionary) -> String: return str(b["id"]))
	var vals_ok := true
	for i in mg.barres_vues.size():
		vals_ok = vals_ok and str(mg.barres_vues[i]["valeur_txt"]) == Format.entier(float(c["barres"][i]["valeur"]), Dates.lire("1988-10"))
	var choisie := "aucune"
	for b: Dictionary in mg.barres_vues:
		if bool(b["choisi"]):
			choisie = str(b["id"])
	print("UI gazette barres=%d entouree=%s ordre=%s valeurs=%s == c[barres] echap_clic=%s mention=%s base=« %s »" % [mg.barres_vues.size(), choisie, ",".join(PackedStringArray(ordre_ids)),
		str(mg.barres_vues.map(func(b: Dictionary) -> String: return str(b["valeur_txt"]))), "ignores" if ferme_pas else "FERMENT incoherences=1", "oui" if modales.courant.find_child("Mention", true, false) != null else "non", mg.base_txt])
	if ordre_ids != ["vendu", "rien", "renforce"] or not vals_ok or mg.n_entourees != (0 if cas == "exemple" else 1):
		print("UI gazette incoherences=1")
	_mesurer("un_an_apres", modales.courant)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
	await RenderingServer.frame_post_draw
	if OS.has_feature("editor"):   # recette R-RUE M2 : res:// n'est pas inscriptible dans l'exe
		sc.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/l6_un_an_apres_vue_%s%s.png" % [cas, "_tel" if Ecran.compact() else ""]))
	await sc.touche(KEY_1)
	await sc.delai(0.2)
	print("UI gazette touche_1=%s" % str(recu.get("g", "AUCUN")) + "/" + str(recu.get("id", "")))
	modales.choix_fait.disconnect(coup)
	modales.conclure_gazette({"choix": "ok", "kind": "gazette", "notifs": []}, Vector2(-1, -1))
	await sc.delai(0.5)
	print("UI gazette conclusion=%s" % ("fiche disparue" if modales.genre_courant == "" and not modales.carte_en_cours else "RESTE incoherences=1"))


## Écran de fin (CA-U7) : 4 barres == classement_rue() (ou fabriqué : Jean-Mi négatif), rang, réplique ; rue éteinte : écran inchangé (2 barres).
func _fin_rue(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	if etape == "fin_sans_rue":
		sc.partir_de_la_rue(etape)
	else:
		partie_tout_allume(jeu)
	var e := Partie.etat
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.aller_a(e, Dates.lire("1988-06"), true)
	sc.rafraichir_apres_saut()
	Partie.changer_vitesse(0)
	var mf := modales.etat_fin()
	var classement: Array = e.classement_rue() if etape != "fin_rue_negatif" else fabriquer_classement()
	if etape == "fin_rue_negatif":
		mf.fab_rue = classement
	modales.fin_demo(e)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "fin" and modales.courant != null, 6.0)
	await sc.delai(2.5)
	if etape == "fin_sans_rue":
		print("UI fin barres=2 rue=eteinte pastille_rang=%s (écran identique à main)" % ("ABSENTE" if modales.courant.find_child("PastilleRang", true, false) == null else "PRESENTE incoherences=1"))
	else:
		var br := mf.barres_fin
		var lignes: Array = br.lignes if br != null else []
		var attendu: Array = classement.map(func(l: Dictionary) -> String: return "%d %s|%s" % [int(l["rang"]), str(l["nom"]).to_upper(), Format.entier(float(l["patrimoine"]) / Format.TAUX_EURO, e.ab_courant())])
		var lus: Array = lignes.map(func(l: Array) -> String: return "%s|%s" % [str(l[0]), Format.entier(float(l[1]), e.ab_courant())])
		var tr := modales.courant.find_child("TexteRang", true, false) as Label
		var rep := modales.courant.find_child("TexteReplique", true, false) as Label
		print("UI fin barres=%d rang=%d replique=%s egal_bilan=%s" % [lignes.size(), int(mf.infos_rue.get("rang", 0)), "oui" if rep != null else "non", "oui" if lus == attendu else "non incoherences=1"])
		for l in lus:
			print("UI fin ligne « %s »" % l)
		print("UI fin pastille=« %s » replique=« %s » projets=%s visage=%s" % [tr.text if tr != null else "?", rep.text if rep != null else "-", str(mf.infos_rue.get("projets", "-")), str(mf.infos_rue.get("visage", false))])
	await controler_onglets(etape, modales)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])


## Écran de fin de 07-I (docs/29 §1, CA-T11) : bilan réel (partie tout allumé jusqu'en 06/1988) avec titre et record fabriqués.
func _fin_titre(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	partie_tout_allume(jeu)
	var e := Partie.etat
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.aller_a(e, Dates.lire("1988-06"), true)
	sc.rafraichir_apres_saut()
	Partie.changer_vitesse(0)
	var mf := modales.etat_fin()
	var titre := {"id": "marin", "nom": "Le marin par gros temps", "pourquoi": "Vous avez traversé la tempête sans quitter le bateau.", "ordre": 6}
	var fab := {"titre": titre}
	match etape:
		"fin_titre":
			fab["record"] = {"ecrit": true, "deja_compte": false, "hors_record": false, "nouveau": false, "ancien": {}, "nouveau_titre": false,
				"record": {"ecart_pct": 12.0, "rang": 2, "titre_id": "marin", "titre_nom": titre["nom"], "prenom": "Gérard", "patrimoine": 160749.0, "date_reelle": "2026-11-13"}}
		"fin_record":
			fab["record"] = {"ecrit": true, "deja_compte": false, "hors_record": false, "nouveau": true, "nouveau_titre": true,
				"ancien": {"ecart_pct": 7.0, "rang": 3, "titre_nom": "L'écureuil"},
				"record": {"ecart_pct": 12.0, "rang": 2, "titre_id": "marin", "titre_nom": titre["nom"], "prenom": "Gérard", "patrimoine": 160749.0, "date_reelle": "2026-11-16"}}
			fab["ecart_tata_pct"] = 12.0
		"fin_hors_record":
			fab["record"] = {"ecrit": true, "deja_compte": false, "hors_record": true, "nouveau": false, "ancien": {}, "record": {}, "nouveau_titre": false}
		"fin_sans_titre":
			fab["titre"] = {}
			fab["record"] = {"ecrit": false, "hors_record": false, "nouveau": false, "nouveau_titre": false}
	mf.bilan_force = fab
	modales.fin_demo(e)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "fin" and modales.courant != null, 6.0)
	await sc.delai(2.5)
	var f: Dictionary = mf.infos_fin
	var nom_titre := str((fab["titre"] as Dictionary).get("nom", ""))
	var ok_titre := str(f.get("titre", "")) == nom_titre
	var vu := ""
	var nl := modales.courant.find_child("NomTitre", true, false) as Label
	var pl := modales.courant.find_child("PourquoiTitre", true, false) as Label
	if nl != null:
		vu = nl.text
	var coherent := (nl == null and nom_titre == "") or (nl != null and vu == nom_titre.to_upper() and pl != null and pl.text == "« %s »" % str((fab["titre"] as Dictionary)["pourquoi"]))
	var bt := modales.courant.find_children("*", "Button", true, false)
	var vp := Rect2(Vector2.ZERO, sc.get_viewport().get_visible_rect().size).grow(1.0)
	var boutons_ok := not bt.is_empty()
	for x: Node in bt:
		boutons_ok = boutons_ok and vp.encloses((x as Control).get_global_rect())
	var etoile := false
	for l: Node in modales.courant.find_children("*", "Label", true, false):
		var tx := (l as Label).text.to_lower()
		if tx.contains("étoile") or tx.contains("cousin indice"):
			etoile = true
	var panneau_ok := vp.encloses(modales.courant.get_global_rect())
	print("UI fin titre=« %s » pourquoi=%s record=%s projets=%s humeur=%d pct=%s collection=%s coherent_bilan=%s etoile=%s" % [str(f.get("titre", "")), "oui" if f.get("pourquoi", false) else "non", str(f.get("record", "?")),
		str(f.get("projets", "?")), int(f.get("humeur", -1)), str(f.get("pct", "")), "oui" if f.get("collection", false) else "non", "oui" if coherent and ok_titre else "non incoherences=1", "OUI incoherences=1" if etoile else "non"])
	print("UI fin boutons_visibles=%s panneau_dans_ecran=%s" % ["oui" if boutons_ok else "non", "oui" if panneau_ok else "non"])
	# Recette 0.6 (écran de fin lisible au téléphone) : taille minimale des textes à chiffres du récap
	var min_chiffres := 999
	var min_texte := 999
	for lb: Node in modales.courant.find_children("*", "Label", true, false):
		var lab := lb as Label
		if lab.text.strip_edges() == "":
			continue
		var fs := lab.get_theme_font_size("font_size")
		min_texte = mini(min_texte, fs)
		if Style.a_chiffre(lab.text):
			min_chiffres = mini(min_chiffres, fs)
	var seuil := 24 if Ecran.compact() else 20
	print("UI fin texte_min=%d chiffres_min=%d seuil=%d%s" % [min_texte, min_chiffres, seuil, "" if min_chiffres >= seuil else " incoherences=1"])
	await controler_onglets(etape, modales)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])

## Écran titre avec palmarès et collection (07-I, CA-T12, CA-T13) : records fabriqués dans un fichier isolé (jamais records.sav).
func _titre_palmares(etape: String, jeu: Node) -> void:
	var chemin := "user://records_capture_%d.sav" % OS.get_process_id()
	Records.effacer(chemin)
	Partie.chemin_records = chemin
	var tous := Titres.tous()
	if etape != "titre_sans_records":
		var base := {"prenom": "Gérard", "record_possible": true, "nominal": {"vous": 160749.0}, "rue": []}
		var lots := [[0, 12.0, "2026-11-12", "a"], [0, 7.0, "2026-11-14", "b"], [2, 3.0, "2026-11-13", "c"], [5, 1.0, "2026-11-15", "d"]]
		for l: Array in lots:
			var b := base.duplicate(true)
			b["titre"] = {"id": str(tous[int(l[0])]["id"]), "nom": str(tous[int(l[0])]["nom"])}
			b["ecart_tata_pct"] = float(l[1])
			Records.enregistrer(b, str(l[3]), chemin, str(l[2]))
	jeu.maj_titre()
	await sc.delai(3.0)
	var titre: EcranTitre = jeu.titre
	var rec := Records.lire(chemin)
	var vp := Rect2(Vector2.ZERO, sc.get_viewport().get_visible_rect().size).grow(1.0)
	var etat := "absent"
	if titre.rangee_palmares.visible:
		etat = "complet" if titre.l_palmares.get_parent().visible else "bouton"
	var cible_ok := true
	if titre.rangee_palmares.visible:
		var rb := titre.bouton_titres.get_global_rect()
		var ech := sc.get_viewport().get_final_transform().get_scale().x
		cible_ok = rb.size.y * ech >= 48.0 and vp.encloses(rb) and vp.encloses(titre.rangee_palmares.get_global_rect())
	var attendu := ""
	if not (rec["record"] as Dictionary).is_empty():
		attendu = str(rec["record"]["titre_nom"])
	print("UI titre palmares=%s texte=« %s » titres=%d/%d phrase_egale_fichier=%s cibles_ok=%s" % [etat, titre.l_palmares.text, (rec["collection"] as Dictionary).size(), tous.size(),
		"oui" if attendu == "" or titre.l_palmares.text.contains(attendu) else "non incoherences=1", "oui" if cible_ok else "non incoherences=1"])
	if etape == "titres_collection":
		jeu.ouvrir_titres()
		await sc.attendre_que(func() -> bool: return jeu.modales.genre_courant == "titres" and jeu.modales.courant != null, 4.0)
		await sc.delai(0.8)
		var mt: ModaleTitres = jeu.modales.etat_titres()
		var c: Control = jeu.modales.courant
		var inconnus := 0
		var conditions := false
		for l: Node in c.find_children("*", "Label", true, false):
			var tx := (l as Label).text
			if tx == "???":
				inconnus += 1
			if tx.to_lower().contains("condition") or tx.to_lower().contains("si vous"):
				conditions = true
		var tuiles_dans := true
		for tl: Node in c.find_children("Tuile_*", "PanelContainer", true, false):
			tuiles_dans = tuiles_dans and c.get_global_rect().grow(1.0).encloses((tl as Control).get_global_rect())
		print("UI titres tuiles=%d obtenus=%d inconnus=%d condition_visible=%s tuiles_dans_panneau=%s panneau_dans_ecran=%s" % [int(mt.infos["tuiles"]), int(mt.infos["obtenus"]), inconnus,
			"OUI incoherences=1" if conditions else "non", "oui" if tuiles_dans else "non incoherences=1", "oui" if vp.encloses(c.get_global_rect()) else "non incoherences=1"])
		_mesurer(etape, c)
		print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
	else:
		_mesurer(etape, titre)
	Records.effacer(chemin)

## Pop-up de début de nouvelle partie : blocs de data/intro.json, bouton COMMENCER, texte lisible, temps figé.
func _intro(jeu: Node) -> void:
	sc.partir_de_la_rue("intro")
	var modales: Modales = jeu.modales
	Partie.bloquee = true
	modales.intro(Partie.etat)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "intro" and modales.courant != null, 4.0)
	await sc.delai(0.8)
	var c: Control = modales.courant
	var vp := Rect2(Vector2.ZERO, sc.get_viewport().get_visible_rect().size).grow(1.0)
	var go := c.find_child("Commencer", true, false) as Button
	var ech := sc.get_viewport().get_final_transform().get_scale().x
	var min_chiffres := 999
	var min_texte := 999
	for lb: Node in c.find_children("*", "Label", true, false):
		var fs := (lb as Label).get_theme_font_size("font_size")
		min_texte = mini(min_texte, fs)
		if Style.a_chiffre((lb as Label).text):
			min_chiffres = mini(min_chiffres, fs)
	var d := Donnees.charger("intro")
	var ok_bouton := go != null and go.get_global_rect().size.y * ech >= 48.0 and vp.encloses(go.get_global_rect())
	print("UI intro blocs=%d/%d bouton_ok=%s panneau_dans_ecran=%s temps_fige=%s texte_min=%d chiffres_min=%d%s" % [int(modales.etat_intro().infos.get("blocs", 0)), (d.get("blocs", []) as Array).size(),
		"oui" if ok_bouton else "non incoherences=1", "oui" if vp.encloses(c.get_global_rect()) else "non incoherences=1", "oui" if Partie.bloquee else "non", min_texte, min_chiffres,
		"" if min_chiffres >= 24 else " incoherences=1"])
	_mesurer("intro", c)
	await RenderingServer.frame_post_draw
	if OS.has_feature("editor"):
		sc.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/l8_intro_vue%s.png" % ("_tel" if Ecran.compact() else "")))
	await sc.touche(KEY_ENTER)
	await sc.delai(0.6)
	print("UI intro entree_ferme=%s" % ("oui" if modales.genre_courant == "" else "non incoherences=1"))
	Partie.bloquee = false

## Historique : onglet LA RUE avec les vraies notifications de la rue (partie menée jusqu'à fin 1986), relecture de la plus longue.
func _historique_rue(jeu: Node) -> void:
	var modales: Modales = jeu.modales
	var cfg := Donnees.config_demo(-1)
	cfg["cartes"] = true
	cfg["projets"] = true
	cfg["rue"] = true
	jeu.nouvelle_partie(cfg)
	Partie.etat.resolution_auto()
	jeu.demarrer_direct(0)
	var e := Partie.etat
	StrategieTest.politique_cartes = "epargner"
	var garde := 0
	while e.fin == "" and e.ab_courant() < Dates.lire("1987-01") and garde < 100:
		garde += 1
		StrategieTest.jouer_mois(e, true)
		while not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	sc.rafraichir_apres_saut()
	var rue := e.historique_recent("rue")
	var autres := 0
	for h: Dictionary in rue:
		if str(h["source"]) != "rue":
			autres += 1
	print("UI historique_rue entrees=%d autres_sources=%d non_lues=%d genres=%s" % [rue.size(), autres, e.non_lues("rue"), str(rue.map(func(h: Dictionary) -> String: return str(h["genre"])).slice(0, 4))])
	jeu.ouvrir_historique("rue")
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "historique", 5.0)
	await sc.delai(1.0)
	var filtre := modales.courant.find_child("Filtre_rue", true, false) as Button
	print("UI historique_rue onglet=%s actif=%s libelle=« %s »" % ["present" if filtre != null else "ABSENT incoherences=1", str(filtre.button_pressed) if filtre != null else "?", filtre.text if filtre != null else ""])
	_mesurer("historique_rue", modales.courant)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])


## « Mon foyer » (lot 04, I3, CA-I4) : après 3 cartes jouées (politique alternée), humeur au choix
## (--humeur=contente|neutre|fachee). mon_foyer_eteint : partie sans cartes (bloc du foyer seul).
func _mon_foyer(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	var e: EtatPartie
	if etape == "mon_foyer_eteint":
		sc.partir_de_la_rue(etape)
		e = Partie.etat
		sc.aller_a(Dates.lire("1986-06"), true)
	else:
		partie_cartes(jeu)
		e = Partie.etat
		var garde := 0
		StrategieTest.politique_cartes = "alterner"
		while e.fin == "" and e.cartes_jouees().size() < 4 and garde < 200:
			garde += 1
			StrategieTest.jouer_mois(e, true)
			while not e.modale.is_empty():
				e.resolution_auto()
			e.avancer()
		while not e.modale.is_empty():
			e.resolution_auto()
		var voulu: int = {"contente": 2, "neutre": 0, "fachee": -2}.get(ScenariosCapture.option("humeur"), 0)
		if ScenariosCapture.option("humeur") != "":
			e.foyer["humeur"] = voulu
		sc.rafraichir_apres_saut()
	Partie.changer_vitesse(0)
	await sc.delai(0.8)
	jeu.toucher_batiment("maison")
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "info" and modales.courant != null, 5.0)
	await sc.delai(0.8)
	var mf := modales.etat_foyer()
	var jouees: Array = e.cartes_jouees()
	var attendues: Array = []
	for k in mini(ModaleFoyer.NB_CARTES, jouees.size()):
		attendues.append(ModaleFoyer.texte_carte(jouees[jouees.size() - 1 - k], e.ab_de(int(jouees[jouees.size() - 1 - k].get("m", e.m)))))
	var lues: Array = mf.lignes_cartes.map(func(l: Label) -> String: return l.text)
	print("UI foyer cartes=%d = attendues=%d egal=%s" % [lues.size(), attendues.size(), "oui" if lues == attendues else "non incoherences=1"])
	print("UI foyer phrase=« %s » = humeur_phrase=« %s » egal=%s" % [mf.l_phrase.text if mf.l_phrase != null else "-", e.humeur_phrase(), "oui" if (mf.l_phrase == null and not e.cartes_actives()) or (mf.l_phrase != null and mf.l_phrase.text == e.humeur_phrase() + ".") else "non incoherences=1"])
	print("UI foyer cause=« %s » = derniere_cause=« %s »" % [mf.l_cause.text if mf.l_cause != null else "-", e.derniere_cause_humeur()])
	for l in lues:
		print("UI foyer carte « %s »" % l)
	var nombres := 0
	for l in modales.courant.find_children("*", "Label", true, false):
		var t := (l as Label).text
		if t.begins_with("Sylvie") or t.begins_with("«"):
			nombres += 1 if RegEx.create_from_string("[0-9]").search(t) != null else 0
	print("UI foyer chiffres_dans_humeur=%d (attendu 0 : jamais de nombre ni de jauge)" % nombres)
	_mesurer(etape, modales.courant)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])
	# Fermeture : clic extérieur, Échap, [×]
	var ferme := {}
	var coup := func(_g: String, id: String) -> void: ferme["id"] = id
	modales.choix_fait.connect(coup)
	await sc.clic_dehors()
	await sc.delai(0.5)
	var r1 := str(ferme.get("id", "AUCUNE"))
	jeu.toucher_batiment("maison")
	await sc.delai(1.0)
	await sc.touche(KEY_ESCAPE)
	await sc.delai(0.5)
	var r2 := str(ferme.get("id", "AUCUNE"))
	jeu.toucher_batiment("maison")
	await sc.delai(1.0)
	(modales.courant.find_child("Fermer", true, false) as Button).pressed.emit()
	await sc.delai(0.5)
	print("UI foyer fermeture clic=%s echap=%s croix=%s" % [r1, r2, str(ferme.get("id", "AUCUNE"))])
	modales.choix_fait.disconnect(coup)
	# Réouvrir pour l'image finale
	jeu.toucher_batiment("maison")
	await sc.delai(1.0)


## Banque fermée pendant une carte (lot 04, I4, CA-I5).
func _banque_fermee(jeu: Node) -> void:
	var hud: Hud = jeu.hud
	var modales: Modales = jeu.modales
	partie_cartes(jeu)
	var e := Partie.etat
	if not jusqu_a_carte("C01"):
		print("UI banque_fermee carte=absente incoherences=1")
		return
	await sc.delai(0.5)
	var fermee_carte: bool = jeu.banque_fermee()
	hud.maj_banque_fermee(fermee_carte)
	var phrase_if := Hud.PHRASE_BANQUE_FERMEE
	# Le moteur refuse un ordre pendant la carte (04-L) : même phrase ; sans 04-L, l'ordre passe (écart signalé)
	var refus: Dictionary = e.acheter(e.joueur, "elf", Produits.f(1000.0)) if e.has_method("ordres_bloques") else {}
	var msg := str(refus.get("msg", "(moteur sans ordres_bloques)"))
	print("UI banque_fermee grise=%s phrase_visible=%s phrase=« %s » msg_moteur=« %s » egale=%s" % [str(hud.b_marche.disabled), str(hud.l_banque_fermee.visible), phrase_if, msg,
		"oui" if msg == phrase_if else ("sans objet (04-L absent)" if refus.is_empty() else "NON incoherences=1")])
	jeu.ouvrir_banque("", -2.0)
	await sc.delai(0.3)
	print("UI banque_fermee ouverte=%s (touche ou bâtiment : sans effet)" % ("OUI incoherences=1" if modales.genre_courant == "banque" else "non"))
	# Après la carte, la BANQUE se rouvre
	e.resolution_auto()
	hud.maj_banque_fermee(jeu.banque_fermee())
	print("UI banque_fermee apres_carte grise=%s" % str(hud.b_marche.disabled))
	# Image : carte de nouveau en attente
	if jusqu_a_carte("C03"):
		hud.maj_banque_fermee(jeu.banque_fermee())
		await sc.delai(0.6)


## Humeur de Sylvie (lot 04, I2, CA-I3) : bulle née d'une carte (après le rangement), picto de l'étiquette.
## etiquette_humeur : les 3 états (option --humeur=contente|neutre|fachee pour l'image, défaut fâchée).
func _humeur(etape: String, jeu: Node) -> void:
	var hud: Hud = jeu.hud
	partie_cartes(jeu)
	var e := Partie.etat
	if not jusqu_a_carte("C01"):
		print("UI humeur carte=absente incoherences=1")
		return
	if etape == "etiquette_humeur":
		var ecarts := 0
		for h: int in [2, 0, -2]:
			e.foyer["humeur"] = h
			var vu := hud.maj_humeur(e)
			if vu != e.humeur_visible():
				ecarts += 1
			print("UI etiquette humeur=%d picto=%d visible=%d" % [h, vu, e.humeur_visible()])
		var voulu: int = {"contente": 2, "neutre": 0, "fachee": -2}.get(ScenariosCapture.option("humeur"), -2)
		e.foyer["humeur"] = voulu
		hud.maj_humeur(e)
		e.foyer["actif"] = false
		var eteint := hud.maj_humeur(e)
		e.foyer["actif"] = true
		hud.maj_humeur(e)
		print("UI etiquette eteintes picto=%d (attendu -1) incoherences=%d" % [eteint, ecarts + (0 if eteint == -1 else 1)])
		await sc.delai(1.0)
		_mesurer(etape, hud)
		return
	# Bulle : humeur à +1 (neutre) ; le Club Med (+1) la rend contente → notification « humeur »
	e.foyer["humeur"] = 1
	hud.maj_humeur(e)
	jeu.derniere_bulle = null
	var modales: Modales = jeu.modales
	var porte: Vector2 = jeu.ville.call("porte_ecran", "maison")
	modales.carte(e.contenu_modale(), porte)
	await sc.attendre_que(func() -> bool: return modales.etat_carte().phase == "attente", 5.0)
	var r := {}
	var attente := func(_g: String, id: String) -> void:
		r.merge(Partie.resoudre_modale(id))
	modales.choix_fait.connect(attente, CONNECT_ONE_SHOT)
	modales.etat_carte().choisir("a")
	await sc.get_tree().process_frame
	var pendant := is_instance_valid(jeu.derniere_bulle)
	await modales.conclure_carte(r, porte)
	await sc.get_tree().process_frame
	await sc.get_tree().process_frame
	var b: Bulle = jeu.derniere_bulle if is_instance_valid(jeu.derniere_bulle) else null
	var empilee := hud.notifs.find_children("*", "Label", true, false).any(func(l: Node) -> bool: return (l as Label).text == (b.texte_label.text if b != null else "§"))
	print("UI bulle apres_carte=%s (pendant la carte : %s) texte=« %s » notif_empilee=%s" % ["oui" if b != null and not pendant else "non", "oui" if pendant else "non",
		b.texte_label.text if b != null else "", "OUI incoherences=1" if empilee else "aucune"])
	await sc.delai(0.6)
	if b != null:
		var libre := hud.rect_libre().grow(1.0)
		print("UI bulle_humeur ancre=%s dans_libre=%s duree=%.1f picto=%d humeur=%d" % ["point_sylvie" if jeu.ville.has_method("point_sylvie") else "porte_maison",
			"oui" if libre.encloses(b.rect_total()) else "non", b.duree, hud.maj_humeur(e), e.humeur_visible()])


# =====================================================================
# Bulle et pictos d'humeur (lot 03, I4, CA-I4)
# =====================================================================

## Une bulle « Sylvie est ravie » ancrée sur Sylvie (ville.point_sylvie, 03-V) ou à défaut sur la porte de la
## maison ; une bulle ancrée hors champ (cachée) ; une bulle trop haute pour tenir au-dessus de son ancre
## (pointe vers le haut, texte coupé en 2 lignes) ; les 3 pictos d'humeur à ×3 et agrandis à ×6.
func _bulle(jeu: Node) -> void:
	sc.partir_de_la_rue("bulle")
	var ville: Node2D = jeu.ville
	var hud: Hud = jeu.hud
	Partie.changer_vitesse(0)
	await sc.delai(1.5)
	var sylvie := ville.has_method("point_sylvie")
	var ancre := func() -> Vector2: return ville.call("point_sylvie") if ville.has_method("point_sylvie") else ville.call("porte_ecran", "maison")
	var calque: Node = Juice.calque_effets
	var b1 := Bulle.montrer(calque, "Sylvie est ravie", ancre, 60.0, "humeur_contente")
	var b2 := Bulle.montrer(calque, "Ancre hors champ : cachée", func() -> Vector2: return Vector2(-1, -1), 60.0)
	var libre := hud.rect_libre()
	var a3 := (libre.position + Vector2(libre.size.x * 0.75, 30.0)).round()
	var b3 := Bulle.montrer(calque, "Une bulle trop près du haut passe sous son ancre, et un texte trop long tient sur deux lignes au plus, coupé proprement à la fin.", func() -> Vector2: return a3, 60.0)
	# Pictos d'humeur : ×3 (taille du jeu) et ×6 (pour les relire)
	var planche := CadresPixel.panneau("panneau")
	planche.name = "Pictos"
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	planche.add_child(hb)
	for nom: String in ["humeur_contente", "humeur_neutre", "humeur_fachee"]:
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 12)
		var i3 := CadresPixel.icone(nom)
		i3.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ligne.add_child(i3)
		ligne.add_child(CadresPixel.icone(nom, {}, 6))
		v.add_child(ligne)
		var l := Style.label(nom.trim_prefix("humeur_").replace("fachee", "fâchée"), 20, Style.ui(), Style.TEXTE)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		hb.add_child(v)
	calque.add_child(planche)
	await sc.get_tree().process_frame
	planche.position = ((Vector2(libre.position.x + 24.0, libre.end.y - planche.get_combined_minimum_size().y - 24.0)) / 3.0).round() * 3.0
	await sc.delai(0.8)
	# Contrôles
	var bornes := libre.grow(1.0)
	var a1: Vector2 = ancre.call()
	var bout1 := b1.bout_pointe()
	var bout3 := b3.bout_pointe()
	var dans := bornes.encloses(b1.rect_total()) and bornes.encloses(b3.rect_total())
	var vise1 := absf(bout1.x - a1.x) <= 12.0 and (a1.y - bout1.y) >= 0.0 and (a1.y - bout1.y) <= 9.0
	var vise3 := absf(bout3.x - a3.x) <= 12.0 and (bout3.y - a3.y) >= 0.0 and (bout3.y - a3.y) <= 9.0
	var lignes3 := b3.texte_label.text.count("\n") + 1
	print("UI bulle ancre=%s a=%s bout=%s pointe=%s vise=%s dans_libre=%s" % ["point_sylvie" if sylvie else "porte_maison", a1, bout1, "bas" if b1.pointe_vers_bas else "haut", "oui" if vise1 else "non", "oui" if dans else "non"])
	print("UI bulle_haute a=%s bout=%s pointe=%s vise=%s lignes=%d texte=« %s »" % [a3, bout3, "bas" if b3.pointe_vers_bas else "haut", "oui" if vise3 else "non", lignes3, b3.texte_label.text.replace("\n", " / ")])
	print("UI bulle_cachee cachee_hors_champ=%s" % ("oui" if not b2.visible else "non"))
	print("UI bulle souris=%s (mouse_filter IGNORE partout)" % ("ignore" if [b1, b3].all(func(b: Bulle) -> bool: return b.find_children("*", "Control", true, false).all(func(c: Control) -> bool: return c.mouse_filter == Control.MOUSE_FILTER_IGNORE) and b.mouse_filter == Control.MOUSE_FILTER_IGNORE) else "non"))
	if not vise1 or not vise3 or not dans or b2.visible or b3.pointe_vers_bas or lignes3 > 2:
		print("UI bulle incoherences=1")
	_mesurer("bulle", b1)
	_mesurer("bulle_haute", b3)
	_mesurer("pictos", planche)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [_pix_min, _atk_min, _chiffres_pixelify])


# =====================================================================
# Planche des cadres (CA-I5)
# =====================================================================

func _planche_cadres() -> void:
	var calque := CanvasLayer.new()
	calque.layer = 20
	sc.add_child(calque)
	var fond := ColorRect.new()
	fond.color = PalettePixel.couleur("vert")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	calque.add_child(fond)
	var cadres: Array = CadresPixel.MARGES.keys()
	var x := 30.0
	var y := 30.0
	var places: Array = []   # Rect2 en px virtuels (positions et tailles multiples de 3)
	var vue := sc.get_viewport().get_visible_rect().size
	for nom: String in cadres:
		var p := Panel.new()
		p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p.add_theme_stylebox_override("panel", CadresPixel.style(nom))
		var taille := Vector2(150, 105)
		if x + taille.x > vue.x - 30.0:
			x = 30.0
			y += 135.0
		p.position = Vector2(x, y)
		p.size = taille
		calque.add_child(p)
		places.append(Rect2(p.position, taille))
		x += taille.x + 30.0
	y += 135.0
	x = 30.0
	for nom: String in ["pause", "lecture", "x2", "x3", "menu", "historique", "fleche_haut", "fleche_bas", "curseur", "drapeau", "croix",
			"source_maison", "source_banque", "source_media", "piece", "calendrier", "chevron_gauche", "chevron_droite",
			"bulle_pointe", "humeur_contente", "humeur_neutre", "humeur_fachee", "aimant",
			"portrait_sylvie_contente", "portrait_sylvie_neutre", "portrait_sylvie_fachee",
			"salon", "grece", "voiture", "club_med", "break", "maison", "source_rue"]:
		var t := CadresPixel.texture(nom)
		var r := TextureRect.new()
		r.texture = t
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if x + t.get_width() > vue.x - 30.0:
			x = 30.0
			y += 66.0
		r.position = Vector2(x, y)
		calque.add_child(r)
		places.append(Rect2(r.position, t.get_size()))
		x += t.get_width() + 30.0
	for i in 4:
		await sc.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := sc.get_viewport().get_texture().get_image()
	var t_fac := Ecran.facteur_texel()
	var irreguliers := 0
	var blocs := 0
	var echelle := sc.get_viewport().get_final_transform().get_scale().x
	var fautifs := {}
	for i in places.size():
		var r: Rect2 = places[i]
		var o := (r.position * echelle).round()
		var n := (r.size * echelle / t_fac).floor()
		for by in int(n.y):
			for bx in int(n.x):
				var x0 := int(o.x) + bx * t_fac
				var y0 := int(o.y) + by * t_fac
				if x0 + t_fac > img.get_width() or y0 + t_fac > img.get_height():
					continue
				blocs += 1
				var c0 := img.get_pixel(x0, y0)
				var ok := true
				for dy in t_fac:
					for dx in t_fac:
						if not img.get_pixel(x0 + dx, y0 + dy).is_equal_approx(c0):
							ok = false
				if not ok:
					irreguliers += 1
					fautifs[i] = int(fautifs.get(i, 0)) + 1
	print("UI cadres facteur_texel=%d irreguliers=%d (blocs %d, cadres %d, icônes %d, fenêtre %s, échelle %.5f, zone %s)%s" % [t_fac, irreguliers, blocs, cadres.size(),
		places.size() - cadres.size(), sc.get_window().size, echelle, Ecran.taille(), "" if fautifs.is_empty() else " fautifs " + str(fautifs)])


# =====================================================================
# Cibles tactiles, débordements, tailles Pixelify (CA-I6, CA-I8, CA-I9)
# =====================================================================

func _cibles(jeu: Node) -> void:
	var modales: Modales = jeu.modales
	var hud: Hud = jeu.hud
	var e: EtatPartie = Partie.etat
	await sc.delai(2.5)
	_mesurer("titre", jeu.titre)
	modales.confirmer("NOUVELLE PARTIE", "Une partie est en cours. Commencer une nouvelle partie l'effacera définitivement.", "EFFACER ET RECOMMENCER", "GARDER MA PARTIE")
	await sc.delai(0.8)
	_mesurer("confirmation", modales.courant)
	modales.fermer("non")
	await sc.delai(0.5)
	jeu.demarrer_direct(0)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "appel", 8.0)
	await sc.delai(1.8)
	_mesurer("carte_banquier", modales.courant)
	modales.fermer("plus_tard")
	await sc.attendre_que(func() -> bool: return not jeu.sequences.occupe and not modales.ouverte(), 6.0)
	Partie.changer_vitesse(0)
	await sc.delai(0.6)
	hud.basculer_panneau(true)
	await sc.delai(0.4)
	_mesurer("rue_panneau_ouvert", hud)
	hud.basculer_panneau(false)
	await sc.delai(0.4)
	_mesurer("rue_panneau_ferme", hud)
	hud.basculer_panneau(not Ecran.compact())
	jeu.ouvrir_menu()
	await sc.delai(0.6)
	_mesurer("menu", modales.courant)
	modales.fermer("reprendre")
	await sc.delai(0.6)
	jeu.toucher_batiment("maison")
	await sc.delai(0.8)
	_mesurer("info", modales.courant)
	modales.fermer("fermer")
	await sc.delai(0.6)
	# Fenêtre Banque : carnet et fiche, ordre, CHAQUE MOIS
	sc.aller_a(Dates.lire("1986-12"), true)
	jeu.ouvrir_banque("sicav", -2.0)
	await sc.delai(1.5)
	_mesurer("banque_carnet_fiche", modales.courant)
	var tailles := modales.courant.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is CarteProduit).map(func(c: Node) -> int: return int(c.get("taille_min_dessinee")))
	print("UI tuiles taille_min=%d (cartes %d ; m10 : aucun texte de tuile sous 20 px)" % [tailles.min() if not tailles.is_empty() else 0, tailles.size()])
	modales.banque.call("_afficher_ordre", "sicav", "a", -1.0)
	await sc.delai(0.6)
	_mesurer("banque_ordre", modales.courant)
	modales.banque.call("_afficher_automatique", "sicav")
	await sc.delai(0.6)
	_mesurer("banque_chaque_mois", modales.courant)
	modales.banque.fermer_demande.emit()
	await sc.delai(0.8)
	# Relevé (détail des frais)
	jeu.call("_detail_frais")
	await sc.delai(0.8)
	_mesurer("releve", modales.courant)
	modales.fermer("fermer")
	await sc.delai(0.6)
	# Journal du krach, puis le courrier qui suit
	sc.aller_a_modale("p1e6", true)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "journal", 15.0)
	await sc.delai(1.8)
	_mesurer("journal_krach", modales.courant)
	modales.call("_on_choix_journal", "rien")
	Partie.changer_vitesse(3)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "courrier", 15.0)
	await sc.delai(1.4)
	_mesurer("courrier", modales.courant)
	modales.fermer(str(e.contenu_modale()["choix"][0]["id"]) if not e.modale.is_empty() else "fermer")
	Partie.changer_vitesse(0)
	await sc.delai(1.0)
	# Carte de l'héritage (D08, la plus haute)
	sc.aller_a_modale("D08", true)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "appel", 10.0)
	await sc.delai(1.8)
	_mesurer("carte_heritage", modales.courant)
	modales.fermer("compris")
	await sc.attendre_que(func() -> bool: return not jeu.sequences.occupe and not modales.ouverte(), 6.0)
	Partie.changer_vitesse(0)
	# Historique : onglets et lignes
	sc.aller_a(Dates.lire("1988-06"), true)
	jeu.ouvrir_historique("")
	await sc.delai(1.2)
	_mesurer("historique", modales.courant)
	modales.fermer("fermer")
	await sc.delai(0.6)
	# Fin de la démonstration
	sc.aller_a(Dates.lire("1988-11"), true)
	Partie.changer_vitesse(3)
	await sc.attendre_que(func() -> bool: return modales.genre_courant == "fin", 20.0)
	await sc.delai(2.0)
	_mesurer("fin", modales.courant)
	print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d atkinson=%s" % [_pix_min, _atk_min, _chiffres_pixelify, "oui" if PolicesPixel.est_atkinson(hud.l_patr.get_theme_font("font")) and PolicesPixel.est_atkinson(hud.l_cc.get_theme_font("font")) else "non"])
	print("UI fleches_texte=%d (« → » affichés en texte ; 0 depuis F1-L)" % _fleches)


## Contrôles d'un écran (racine : fenêtre, HUD ou titre) : cibles tactiles (px physiques ; seuil :
## Style.cible_min() au téléphone, 40 px sur PC), textes qui débordent, conteneurs plus grands que leur
## place (hors_cadre), éléments hors de l'écran (hors_ecran), fenêtre et boutons visibles, polices.
func _mesurer(nom: String, racine: Node) -> void:
	if racine == null:
		print("UI cibles ecran=%s n=0 min=0 sous_seuil=1 (écran absent)" % nom)
		return
	var echelle := sc.get_viewport().get_final_transform().get_scale().x
	var mobile := Ecran.telephone_simule or OS.has_feature("mobile")
	var seuil := (Style.cible_min() * echelle - 0.5) if mobile else 40.0
	var vue := sc.get_viewport().get_visible_rect()
	var fenetre: bool = racine is Control and racine != sc.jeu.hud and racine != sc.jeu.titre
	var n := 0
	var mini := 99999.0
	var sous := []
	var debord := []
	var hors_cadre := []
	var hors_ecran := []
	var boutons_caches := []
	for c in racine.find_children("*", "Control", true, false) + [racine]:
		var ctl := c as Control
		if ctl == null or not ctl.is_visible_in_tree():
			continue
		var r := ctl.get_global_rect()
		var defile := _defilement_parent(ctl)
		var anime := _anime(ctl, racine)
		# Hors écran (hors défilement et animations) ; contrôles vides ou plein écran ignorés
		if defile == null and not anime and ctl.size.x > 1.0 and ctl.size.y > 1.0 and not vue.grow(1.0).encloses(r):
			hors_ecran.append("%s %s %s" % [ctl.get_class(), _nom(ctl), str(r)])
		# Conteneur plus grand que sa place : contenu coupé ou débordant (M1)
		if defile == null and ctl is Container and not (ctl is ScrollContainer):
			var besoin := ctl.get_combined_minimum_size()
			if besoin.y > ctl.size.y + 1.0 or besoin.x > ctl.size.x + 1.0:
				hors_cadre.append("%s %s besoin %dx%d place %dx%d" % [ctl.get_class(), _nom(ctl), roundi(besoin.x), roundi(besoin.y), roundi(ctl.size.x), roundi(ctl.size.y)])
		if defile == null and not anime and ctl.get_parent() is PanelContainer and ctl.get_parent() != racine.get_parent():
			var pr := (ctl.get_parent() as Control).get_global_rect()
			if not pr.grow(1.0).encloses(r):
				hors_cadre.append("%s dépasse de son cadre %s" % [_nom(ctl), _nom(ctl.get_parent())])
		if not vue.intersects(r):
			if fenetre and ctl is BaseButton and not (ctl as BaseButton).disabled and defile == null:   # dans une liste qui défile : hors vue = normal
				boutons_caches.append(_nom(ctl))
			continue
		# Défilement : seules les lignes visibles comptent
		if defile != null and not defile.get_global_rect().intersects(r.grow(-minf(2.0, minf(r.size.x, r.size.y) / 2.0 - 0.01)).abs()):
			continue
		if fenetre and ctl is BaseButton and not (ctl as BaseButton).disabled and defile == null and not vue.grow(1.0).encloses(r):
			boutons_caches.append(_nom(ctl))
		var cible := (ctl is BaseButton and ctl.mouse_filter != Control.MOUSE_FILTER_IGNORE and not (ctl as BaseButton).disabled) or ctl.has_meta("cible")
		if cible:
			n += 1
			# Taille au repos (sans l'échelle d'une animation en cours, ex. carte du carnet qui se retourne)
			var cote := minf(ctl.size.x, ctl.size.y) * echelle
			mini = minf(mini, cote)
			if cote < seuil - 0.01:
				sous.append("%s %s %dx%d" % [ctl.get_class(), _nom(ctl), roundi(ctl.size.x * echelle), roundi(ctl.size.y * echelle)])
		# Débordements : texte plus large que sa boîte sans retour à la ligne ni ellipse
		if ctl is Label:
			var l := ctl as Label
			if l.text != "" and l.autowrap_mode == TextServer.AUTOWRAP_OFF and not l.clip_text and l.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING \
					and l.get_minimum_size().x > l.size.x + 1.0:
				debord.append("Label « %s »" % l.text.left(24))
			_police(l, l.text)
		elif ctl is Button and (ctl as Button).text != "":
			var b := ctl as Button
			if not b.clip_text and b.get_minimum_size().x > b.size.x + 1.0:
				debord.append("Button « %s »" % b.text.left(24))
			_police(b, b.text)
	# HUD : le panneau « Mon argent » ne descend jamais sur la frise (M1 de la recette PX2)
	var hud: Hud = sc.jeu.hud
	if racine == hud and hud.panneau.is_visible_in_tree() and hud.panneau.get_global_rect().end.y > hud.bas.get_global_rect().position.y - 6.0 + 0.5:
		hors_cadre.append("panneau « Mon argent » sur la frise (bas %d, frise %d)" % [roundi(hud.panneau.get_global_rect().end.y), roundi(hud.bas.get_global_rect().position.y)])
	if fenetre and not vue.grow(1.0).encloses((racine as Control).get_global_rect()):
		hors_ecran.append("fenêtre %s" % str((racine as Control).get_global_rect()))
	if fenetre or racine == sc.jeu.titre:
		print("UI fenetre %s dans_ecran=%s boutons_visibles=%s%s" % [nom, "oui" if not fenetre or vue.grow(1.0).encloses((racine as Control).get_global_rect()) else "non",
			"oui" if boutons_caches.is_empty() else "non", "" if boutons_caches.is_empty() else " (" + ", ".join(boutons_caches) + ")"])
	print("UI cibles ecran=%s n=%d min=%d sous_seuil=%d%s" % [nom, n, roundi(mini if n > 0 else 0.0), sous.size(), "" if sous.is_empty() else " (" + ", ".join(sous) + ")"])
	print("UI debordements=%d hors_cadre=%d hors_ecran=%d ecran=%s%s" % [debord.size(), hors_cadre.size(), hors_ecran.size(), nom,
		"" if (debord + hors_cadre + hors_ecran).is_empty() else " (" + ", ".join((debord + hors_cadre + hors_ecran).slice(0, 6)) + ")"])


## Vrai si le contrôle ou un parent jusqu'à la racine est en cours d'animation (échelle ≠ 1 ou rotation).
func _anime(c: Node, racine: Node) -> bool:
	var p := c
	while p != null and p != racine.get_parent():
		if p is Control and ((p as Control).scale != Vector2.ONE or absf((p as Control).rotation) > 0.0001):
			return true
		p = p.get_parent()
	return false


var _atk_min := 999
var _chiffres_pixelify := 0
var _fleches := 0


func _police(c: Control, texte: String) -> void:
	var f: Font = c.get_theme_font("font")
	var t := c.get_theme_font_size("font_size")
	if texte.contains("→"):
		_fleches += 1
		print("UI fleche_en_texte « %s »" % texte.left(40).replace("\n", " "))
	if PolicesPixel.est_pixelify(f):
		if t < PolicesPixel.TAILLE_MIN_PIXELIFY:
			print("UI pixelify_petit taille=%d %s %s" % [t, c.get_class(), texte.left(20)])
		_pix_min = mini(_pix_min, t)
		var re := RegEx.create_from_string("[0-9]")
		if re.search(texte) != null:
			_chiffres_pixelify += 1
			print("UI chiffres_en_pixelify « %s »" % texte.left(30).replace("\n", " "))
	elif PolicesPixel.est_atkinson(f):
		if t < 20:
			print("UI atkinson_petit taille=%d « %s »" % [t, texte.left(30).replace("\n", " ")])
		_atk_min = mini(_atk_min, t)

func _defilement_parent(c: Node) -> ScrollContainer:
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer:
			return p
		p = p.get_parent()
	return null


func _nom(c: Control) -> String:
	if c is Button and (c as Button).text != "":
		return "« %s »" % (c as Button).text.left(16).replace("\n", " ")
	return String(c.name)


# =====================================================================
# HUD : bouton HISTORIQUE (CA-I7)
# =====================================================================

## Lot 10b (I1, I2) : frise et courbe de « Mon argent » sur 120 mois avec les VRAIES données (chapitre 1989 ouvert) : partie de 1984
## jouée jusqu'en 1991, coupure de chapitre réelle en janvier 1989.
func _dix_ans(etape: String, jeu: Node) -> void:
	var hud: Hud = jeu.hud
	sc.partir_de_la_rue(etape)
	await _aller_loin(Dates.lire("1991-06"))
	Partie.changer_vitesse(0)
	hud.maj(Partie.etat, false)
	await sc.delai(0.8)
	hud.basculer_panneau(true)
	await sc.delai(0.8)
	var fr := hud.frise
	var hb := hud.barre.get_child(0) as HBoxContainer
	print("UI barre_largeurs %s" % str(hb.get_children().map(func(c: Control) -> String: return "%s:%d%s" % [c.name, int(c.get_combined_minimum_size().x), "" if c.visible else "(cache)"])))
	print("UI %s mois=%d coupures=%d annee_paire_seule=%s" % [etape, fr.m_fin - fr.m_debut + 1, fr.coupures.size(),
		"oui" if not Frise.annee_ecrite(1985, 40.0, false) and Frise.annee_ecrite(1986, 40.0, false) else "non"])
	_mesurer(etape, hud)


## Avance la partie de la capture jusqu'à ab (StrategieTest.aller_a ne franchit que 100 mois par appel), modales résolues.
func _aller_loin(ab: int) -> void:
	var e := Partie.etat
	for pas in 3:
		StrategieTest.aller_a(e, mini(ab, e.ab_courant() + 90), true)
	while not e.modale.is_empty():
		e.resolution_auto()
	e.file.clear()


## Pire cas de l'écran de fin de dix ans (M5) : les titres et les noms de projets les plus longs des deux chapitres.
func _pire_cas_fin(b: Dictionary) -> void:
	var titres: Array = b.get("titres", [])
	if titres.size() >= 2:
		titres[0].merge({"nom": "L'écureuil de la Caisse d'épargne", "pourquoi": "30 % promis, 90 % perdus : plus la promesse est belle, plus le risque est grand."}, true)
		titres[1].merge({"nom": "Le déserteur de l'automne 1990", "pourquoi": "Revendables à tout moment, disait la brochure : personne n'a voulu les racheter."}, true)
	var liste: Array = []
	for nom in ["La Grèce pour les 30 ans de Sylvie", "Le salon et la chaîne hi-fi", "La maison avec jardin : l'apport", "Le Canada en camping-car"]:
		liste.append({"nom": nom, "etat": "abandonne"})
	b["projets"] = {"total": 4, "realises": 0, "liste": liste}


## Lot 10b (I3) : le vrai carnet de 1993 (chapitre 1989 : jusqu'à 13 produits) : 4 colonnes au PC, défilement au téléphone.
func _carnet_13(jeu: Node) -> void:
	var e := Partie.etat
	sc.partir_de_la_rue("carnet_13")
	# Recette lot 11 (M8) : plus de produits marqués « vus » sans être présentés (la tuile BNP affichait « présentée » sans mois) :
	# la vraie partie est jouée jusqu'en août 1993, quand le PEA (07/1992) et tout le carnet ont été réellement présentés au joueur actif.
	await _aller_loin(Dates.lire("1993-08"))
	print("UI carnet_13 produits_vus=%d ordre_carnet=%d" % [Banquier.produits_vus(e).size(), Banquier.ordre_carnet().size()])
	Partie.bloquee = true
	jeu.modales.ouvrir_banque(e, "sicav", -2.0)
	await sc.delai(3.0)
	var modales: Modales = jeu.modales
	var grille := modales.courant.find_child("GrilleCarnet", true, false) as GridContainer if is_instance_valid(modales.courant) else null
	print("UI carnet_13 cartes=%d colonnes=%d defilant=%s" % [grille.get_child_count() if grille != null else -1, grille.columns if grille != null else -1,
		"oui" if is_instance_valid(modales.courant) and modales.courant.find_child("Defilant", true, false) != null else "non"])
	_mesurer("carnet_13", modales.courant)


## Lot 10b étape 2 : écrans du chapitre 1989-1993 avec les vraies données. Les contenus (passage 1988 → 1989, vitrine du Golfe 08-09/1990,
## « un an après » 09/1991, bilan) viennent d'une vraie partie 1984 → 1993 jouée dans le processus ; seules les modales sont montrées
## (la rue derrière reste celle de 1984). Fiches SCPI / PEA / PEP : vraie partie posée à août 1992 (le PEA existe depuis 07/1992).
func _chapitres(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	match etape:
		"choix_depart":
			sc.partir_de_la_rue(etape)
			modales.choix_depart(ChoixDepart.cartes())
			await sc.delai(1.2)
			_mesurer(etape, modales.courant)
		"collection_chapitres", "titre_palmares_v2":
			var par: Array = Noms.titres_par_chapitre()
			var rec := {"chapitres": {}}
			for k in par.size():
				var ids: Array = (par[k]["titres"] as Array).map(func(t: Dictionary) -> String: return str(t["id"]))
				rec["chapitres"][str(par[k]["id"])] = {"collection": {ids[0]: {"nombre": 2, "premiere": "2026-11-10"}, ids[3]: {"nombre": 1, "premiere": "2026-11-12"}} if k == 0 else {ids[1]: {"nombre": 1, "premiere": "2026-11-18"}},
					"record_chapitre": {"ecart_pct": 8.0, "rang": 2, "titre_nom": "Le bon père de famille", "annee_fin": 1988, "ecart": 8.0},
					"records_partie": {"1993": {"ecart_pct": 12.0, "rang": 1, "annee_fin": 1993}} if k == 0 else {}}
			if etape == "collection_chapitres":
				sc.partir_de_la_rue(etape)
				modales.titres(rec, Titres.tous(), par)
				await sc.delai(1.2)
				_mesurer(etape, modales.courant)
			else:
				sc.partir_de_la_rue(etape)
				jeu.call("_entrer_titre")
				await sc.delai(0.6)
				jeu.titre.maj_palmares(rec, 9, par)
				await sc.delai(1.8)
				_mesurer(etape, jeu.titre)
		"fin_1988":
			# Fin d'une partie 1984-1988 figée (config_demo) : l'écran de fin de 1988, inchangé
			sc.partir_de_la_rue(etape)
			var e8 := EtatPartie.new()
			var c8 := Donnees.config_demo(5)
			c8["banquier"] = true
			c8["rue"] = true
			e8.demarrer(c8)
			var g8 := 0
			while e8.fin == "" and g8 < 400:
				g8 += 1
				while not e8.modale.is_empty():
					e8.resolution_auto()
				e8.avancer()
			modales.dernier_bilan = Bilan.calculer(e8)
			Partie.chemin_records = "user://capture_fin88_%d.sav" % OS.get_process_id()
			modales.fin_demo(e8)
			await sc.delai(1.6)
			await controler_onglets(etape, modales)
		"intro_christine":
			sc.partir_de_la_rue(etape)
			jeu.set("_ignorer_modales", true)
			Partie.nouvelle_partie(Donnees.config_chapitre("1989", 5))
			jeu.set("_ignorer_modales", false)
			Donnees.regler_chapitre("1989")
			modales.donnees_demo = Donnees.infos_chapitre()
			modales.intro(Partie.etat)
			await sc.delai(1.6)
			_mesurer(etape, modales.courant)
			print("UI intro_christine prenom=%s portrait=%s" % [str(Partie.etat.foyer_visuel()["joueur"]["prenom"]), str(modales.etat_intro().infos.get("portrait", false))])
		"passage_1989", "vitrine_golfe", "golfe_un_an_apres", "fin_1993", "fin_1993_long":
			sc.partir_de_la_rue(etape)
			var e := EtatPartie.new()
			var cfg := Donnees.config_chapitre("1984", 5)
			cfg["banquier"] = true
			cfg["rue"] = true
			cfg["cartes"] = true
			cfg["projets"] = true
			e.demarrer(cfg)
			var passage := {}
			var vitrine := {}
			var un_an := {}
			var garde := 0
			while e.fin == "" and garde < 400:
				garde += 1
				while not e.modale.is_empty():
					var c0 := e.contenu_modale()
					if str(c0.get("kind", "")) == "passage" and passage.is_empty():
						passage = c0
					if str(c0.get("kind", "")) == "marche" and c0.has("courbe") and vitrine.is_empty():
						vitrine = c0
					if str(c0.get("kind", "")) == "gazette" and e.ab_courant() >= Dates.lire("1991-01") and un_an.is_empty():
						un_an = c0
						if etape == "golfe_un_an_apres":
							Donnees.regler_chapitre(e.chapitre)   # textes du chapitre en cours pendant l'affichage
							modales.donnees_demo = Donnees.infos_chapitre()
							modales.gazette(c0, Vector2(-1, -1))
							await sc.delai(1.6)
							_mesurer(etape, modales.courant)
							return
					e.resolution_auto()
				e.avancer()
			Donnees.regler_chapitre(e.chapitre)
			modales.donnees_demo = Donnees.infos_chapitre()
			if etape == "passage_1989":
				Donnees.regler_chapitre("1989")
				modales.passage(passage, Vector2(-1, -1))
			elif etape == "vitrine_golfe":
				modales.journal(vitrine, Vector2(-1, -1), false)
			else:
				var b := Bilan.calculer(e)
				var chemin := "user://capture_chap_%d.sav" % OS.get_process_id()
				b["record"] = Records.enregistrer(b, "capture", chemin, "2026-11-19")
				if etape == "fin_1993_long":
					_pire_cas_fin(b)
				modales.dernier_bilan = b
				Records.effacer(chemin)
				Partie.chemin_records = chemin
				modales.fin_demo(e)
			await sc.delai(1.6)
			if etape == "passage_1989":
				_mesurer(etape, modales.courant)
				print("UI passage titre=%s valeurs=%s promesse=%s" % [modales.etat_passage().infos.get("titre", ""), str(modales.etat_passage().infos.get("valeurs", [])), modales.etat_passage().infos.get("promesse", "")])
			elif etape.begins_with("fin_1993"):
				print("UI fin_1993 plaques=%s records=%s" % [str(modales.etat_fin().infos_fin.get("plaques", 0)), str(modales.etat_fin().infos_fin.get("records", []))])
				await controler_onglets(etape, modales)
			else:
				_mesurer(etape, modales.courant)
		_:
			sc.partir_de_la_rue(etape)
			await _aller_loin(Dates.lire("1992-08"))
			var e2 := Partie.etat
			e2.joueur.cc = Produits.f(60000.0)
			for pid in ["scpi", "pea", "pep", "elf"]:
				if not Banquier.produits_vus(e2).has(pid):
					Banquier.produits_vus(e2).append(pid)
			if etape in ["vente_differee", "fiche_scpi"]:
				Partie.acheter("scpi", Produits.f(5000.0))
				if etape == "vente_differee":
					Partie.vendre_scpi(2)
			if etape == "fiche_pea":
				Partie.ouvrir_pea()
				Partie.verser_pea(Produits.f(5000.0))
				Partie.acheter("elf", Produits.f(2000.0), "pea")
			jeu.hud.maj(e2, false)
			Partie.bloquee = true
			modales.ouvrir_banque(e2, {"fiche_scpi": "scpi", "vente_differee": "scpi", "fiche_pea": "pea", "pep_en_savoir_plus": "pep"}[etape], -2.0)
			await sc.delai(2.0)
			_mesurer(etape, modales.courant)
	await sc.delai(0.3)


## Lot 13 (A2) : écran de fin d'une vraie partie de 5 titres (1984 -> 2008) ou 6 titres (1977 -> 2008), chapitres 1977 et 2004
## ouverts pour la capture seulement. Contrôle « UI fin_n » : panneau, patrimoine, bande Tata et QUITTER dans l'écran (PC).
func _fin_n_titres(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	sc.partir_de_la_rue(etape)
	Donnees.ouvrir_pour_test(["1977", "2004"] if etape == "fin_6_titres" else ["2004"])
	var depart := "1977" if etape == "fin_6_titres" else "1984"
	var e := EtatPartie.new()
	var cfg := Donnees.config_chapitre(depart, 5)
	cfg["banquier"] = true
	cfg["rue"] = true
	cfg["cartes"] = true
	cfg["projets"] = true
	e.demarrer(cfg)
	var garde := 0
	while e.fin == "" and garde < 500:
		garde += 1
		while not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	Donnees.regler_chapitre(e.chapitre)
	modales.donnees_demo = Donnees.infos_chapitre()
	var b := Bilan.calculer(e)
	# Pire cas : le bloc « VOTRE OBJECTIF » est affiché (colonne de gauche, 3 lignes) et le titre le plus long de chaque chapitre
	b["objectif"] = {"id": "fructifier", "nom": "Faire fructifier", "verdict": "en_partie", "mois_vert": 210, "mois_comptes": 384,
		"phrase": Format.gabarit(str((Objectifs.donnees()["bilan"] as Dictionary)["fructifier.general"]), {"E": "0,6 point", "ecart_reel": "+ 3 %"})}
	var chemin := "user://capture_fin_n_%d.sav" % OS.get_process_id()
	b["record"] = Records.enregistrer(b, "capture", chemin, "2026-12-11")
	modales.dernier_bilan = b
	Records.effacer(chemin)
	Partie.chemin_records = chemin
	modales.fin_demo(e)
	await sc.delai(1.8)
	var p: Control = modales.courant
	var vue_r: Rect2 = modales.get_viewport_rect()
	var vue := vue_r.size
	var rp := p.get_global_rect()
	var val := p.find_child("Patrimoine", true, false) as Control
	var boutons_dans := true
	for c: Button in p.find_children("*", "Button", true, false):
		if c.text in ["QUITTER", "REJOUER AUTREMENT"]:
			boutons_dans = boutons_dans and vue_r.grow(1.0).encloses(c.get_global_rect())
	print("UI fin_n titres=%d chapitres=%s panneau=%dx%d ecran=%dx%d dans_ecran=%s boutons_visibles=%s patrimoine_dans=%s" % [int(e.fin == "fin") * (b.get("titres", []) as Array).size(),
		",".join(PackedStringArray((b.get("titres", []) as Array).map(func(t: Dictionary) -> String: return str(t.get("chapitre", ""))))), roundi(rp.size.x), roundi(rp.size.y), roundi(vue.x), roundi(vue.y),
		"oui" if vue_r.grow(1.0).encloses(rp) else "non", "oui" if boutons_dans else "non", "oui" if val != null and vue_r.grow(1.0).encloses(val.get_global_rect()) else "non"])
	await controler_onglets(etape, modales)
	Donnees.fermer_pour_test()


## Lot 14 : contrôle chaque onglet de l'écran de fin (dans l'écran, sans chevauchement, onglet 1 sans défilement à tous les formats,
## aucun défilement au PC), puis laisse affiché l'onglet demandé par l'étape (_onglet_final) pour l'image.
func controler_onglets(etape: String, modales: Modales) -> void:
	var mf := modales.etat_fin()
	var o: Control = mf.onglets
	if o == null:
		print("UI onglet etape=%s incoherences=1 (aucun onglet)" % etape)
		return
	var ids: Array = o.ids
	var vue := modales.get_viewport_rect()
	var compact := Ecran.compact()
	for id: String in ids:
		o.montrer(id)
		await sc.delai(1.8 if id == "rue_foyer" else 0.5)
		var p: Control = modales.courant
		var page: Control = o.page(id)
		var contenu: Control = page.get_child(0) as Control if page is ScrollContainer else page
		var besoin := contenu.get_combined_minimum_size().y
		var place: float = (o.zone as Control).size.y
		var depasse := maxi(0, roundi(besoin - place))
		var dans := vue.grow(1.0).encloses(p.get_global_rect())
		var boutons := true
		for c: Button in p.find_children("*", "Button", true, false):
			if c.is_visible_in_tree() and c.get_parent().name != "BarreOnglets":
				boutons = boutons and vue.grow(1.0).encloses(c.get_global_rect())
		var chev := _chevauchements_feuille(p)
		# Onglet 1 : jamais de défilement ; les autres : aucun au PC (au téléphone, défilement permis)
		var faute := not dans or ((id == "essentiel" or not compact) and depasse > 0) or p.find_child("DefilementCorps", true, false) != null
		print("UI onglet etape=%s id=%s onglets=%d dans_ecran=%s boutons_visibles=%s defile_px=%d chevauchements=%d incoherences=%d" % [etape, id, ids.size(),
			"oui" if dans else "non", "oui" if boutons else "non", depasse, chev.size(), 1 if faute else 0])
		for x: String in chev.slice(0, 5):
			print("UI onglet chevauche %s" % x)
		_mesurer(etape + "_" + id, p)
	var final: String = str(ids[clampi(_onglet_final - 1, 0, ids.size() - 1)])
	o.montrer(final)
	await sc.delai(1.8 if final == "rue_foyer" else 0.6)


## Paires de libellés, boutons, images et graphiques visibles qui se recouvrent de plus de 2 px (hors ancêtre / descendant).
func _chevauchements_feuille(p: Control) -> Array:
	var vus: Array = []
	for n: Node in p.find_children("*", "Control", true, false):
		var c := n as Control
		if not (c is Label or c is Button or c is TextureRect or c is Barres or c is Courbe) or not c.is_visible_in_tree():
			continue
		var r := c.get_global_rect()
		var parent := c.get_parent()
		while parent != null and parent != p:
			if parent is ScrollContainer:
				r = r.intersection((parent as Control).get_global_rect())
			parent = parent.get_parent()
		if r.size.x > 1.0 and r.size.y > 1.0:
			vus.append([c, r])
	var out: Array = []
	for i in vus.size():
		for j in range(i + 1, vus.size()):
			var a := vus[i][0] as Control
			var b := vus[j][0] as Control
			if a.is_ancestor_of(b) or b.is_ancestor_of(a):
				continue
			var inter := (vus[i][1] as Rect2).intersection(vus[j][1])
			if inter.size.x > 2.0 and inter.size.y > 2.0:
				out.append("%s / %s" % [_nom(a), _nom(b)])
	return out


## Lot 14 (CA-I5) : départ 1977, or acheté en 1980, passage en 1984 : carnet avec la tuile de l'or « détenu » et sa fiche (VENDRE actif).
func _carnet_or_passage(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	sc.partir_de_la_rue(etape)
	jeu.set("_ignorer_modales", true)
	Donnees.regler_chapitre("1977")
	var cfg := Donnees.config_chapitre("1977", 5)
	cfg["banquier"] = true
	Partie.nouvelle_partie(cfg)
	Partie.changer_vitesse(0)
	jeu.set("_ignorer_modales", false)
	await sc.delai(0.6)   # le volet de la date de la nouvelle partie finit de basculer avant qu'on saute à 1984
	var e := Partie.etat
	_jouer_jusqu_a(e, Dates.ab(1980, 3))
	if not Banquier.produits_vus(e).has("or"):
		Banquier.produits_vus(e).append("or")
	e.joueur.cc += Produits.f(20000.0)
	var achat := e.acheter(e.joueur, "or", Produits.f(10000.0))
	_jouer_jusqu_a(e, Dates.ab(1984, 1))
	Donnees.regler_chapitre(e.chapitre)
	modales.donnees_demo = Donnees.infos_chapitre()
	jeu.hud.maj(e, false)
	Partie.bloquee = true
	modales.ouvrir_banque(e, "or", -2.0)
	await sc.delai(3.0)
	var tuile: CarteProduit = modales.banque._cartes.get("or")
	var vendre := modales.banque.zone_droite().find_child("BoutonVendre", true, false) as Button
	var ok := bool(achat.get("ok", false)) and tuile != null and tuile.is_visible_in_tree() and tuile.etat == "detenu" and vendre != null and not vendre.disabled
	print("UI carnet_or date=%s chapitre=%s tuile=%s vendre_actif=%s incoherences=%d" % [Dates.texte(e.ab_courant()), e.chapitre, str(tuile.etat) if tuile != null else "absente",
		"oui" if vendre != null and not vendre.disabled else "non", 0 if ok else 1])
	_mesurer(etape, modales.courant)


func _jouer_jusqu_a(e: EtatPartie, ab: int) -> void:
	var garde := 0
	while e.fin == "" and e.ab_courant() < ab and garde < 500:
		garde += 1
		StrategieTest.jouer_mois(e, false)
		while not e.modale.is_empty():
			e.resolution_auto()
		e.avancer()
	while not e.modale.is_empty():
		e.resolution_auto()


## Lot 13 (vie, §9.9) : le courrier du décès d'un parent (picto « deuil ») avec la note de transmission du banquier. Cherche le vrai
## événement dans une partie 1984 ; tant que lot/13-vie n'est pas dans main, le contenu est fabriqué (ligne « UI deces reel=non »).
func _deces(jeu: Node) -> void:
	var modales: Modales = jeu.modales
	sc.partir_de_la_rue("deces")
	Donnees.ouvrir_pour_test(["1977"])   # départ 1977, graine 9 : le décès tombe en 07/1983
	var e := EtatPartie.new()
	var cfg := Donnees.config_chapitre("1977", 9)
	cfg["banquier"] = true
	e.demarrer(cfg)
	var c := {}
	var garde := 0
	while c.is_empty() and e.fin == "" and garde < 200:
		garde += 1
		while not e.modale.is_empty():
			var c0 := e.contenu_modale()
			if str(c0.get("picto", "")) == "deuil" or str(c0.get("titre", "")) == "Un deuil":
				c = c0
				break
			e.resolution_auto()
		if c.is_empty():
			e.avancer()
	var reel := not c.is_empty()
	if not reel:
		e = EtatPartie.new()   # partie neuve (janvier 1984, en francs) : le contenu fabriqué est un contenu de 1984
		e.demarrer(cfg)
		c = {"titre": "Un deuil", "texte": "Votre père nous a quittés cette semaine. Les obsèques et les démarches coûtent 2 800 F ; la famille compte sur vous pour les avancer.",
			"picto": "deuil", "effet": "cout", "source": "maison", "courrier": true, "montant": -2800.0,
			"note_transmission": "Ce que vous laissez à vos proches dépend du contrat : une assurance-vie leur revient hors succession, sans les droits que prélèverait le notaire. Ce que vous détenez aujourd'hui sera transmis tel quel.",
			"choix": [{"id": "payer", "titre": "Payer"}]}
	var note := str(c.get("note_transmission", ""))
	print("UI deces reel=%s picto=%s note=%s mots_note=%d" % ["oui" if reel else "non", str(c.get("picto", "")), "oui" if note != "" else "non", note.split(" ", false).size()])
	modales.courrier(c, Vector2(400, 300), e)
	await sc.delai(1.8)
	var bloc := modales.courant.find_child("NoteTransmission", true, false) as Control if modales.courant != null else null
	var panneau := modales.courant.get_global_rect() if modales.courant != null else Rect2()
	var vue: Rect2 = modales.get_viewport_rect()
	print("UI deces note_affichee=%s dans_ecran=%s incoherences=%d" % ["oui" if bloc != null else "non", "oui" if vue.grow(1.0).encloses(panneau) else "non",
		0 if (note == "" or bloc != null) else 1])
	_mesurer("deces", modales.courant)
	Donnees.fermer_pour_test()


## Lot 13 (docs/59 §1) : l'écran de départ en grille avec les 6 chapitres RÉELS (1977 et 2004 ouverts pour la capture seulement) ;
## remplace depart_4 (qui fabriquait des cartes). Records fabriqués pour montrer les deux états de la dernière ligne.
func _depart_n(jeu: Node) -> void:
	sc.partir_de_la_rue("depart_n")
	Donnees.ouvrir_pour_test(["1977", "2004"])
	var fin_an := Donnees.derniere_annee()
	var stock := {"chapitres": {
		"1984": {"records_partie": {str(fin_an): {"ecart_pct": 12.0}}},
		"1989": {"records_partie": {str(fin_an): {"ecart_pct": -3.0}}}}}
	var cartes := ChoixDepart.cartes(stock)
	jeu.modales.choix_depart(cartes)
	await sc.delai(1.2)
	var depart: ChoixDepart = jeu.modales.etat_depart()
	var b: Array = depart._boutons
	var bas := 0.0
	for x: Button in b:
		bas = maxf(bas, x.get_global_rect().end.y)
	var vue: Vector2 = jeu.modales.get_viewport_rect().size
	var ordre := ",".join(PackedStringArray(cartes.map(func(c: Dictionary) -> String: return str(c["id"]))))
	var retour := depart.m.courant.find_child("Retour", true, false) as Control
	var focus := ""
	for k in b.size():
		if (b[k] as Button).has_focus():
			focus = str(depart._ids[k])
	var dans: bool = bas <= vue.y and (retour == null or retour.get_global_rect().end.y <= vue.y)
	var incoh: bool = b.size() != 6 or int(depart.infos.get("colonnes", 0)) != 3 or int(depart.infos.get("rangees", 0)) != 2 \
		or ordre != "1977,1984,1989,1994,1999,2004" or focus != "1984" or not dans
	var plus_petite := int((b.map(func(x: Button) -> float: return x.size.y) as Array).min())
	print("UI depart_n cartes=%d colonnes=%d rangees=%d ordre=%s focus=%s cible_min=%d plus_petite=%d retour=%d dans_ecran=%s incoherences=%d" % [b.size(),
		int(depart.infos.get("colonnes", 0)), int(depart.infos.get("rangees", 0)), ordre, focus, int(Ecran.cible_min()), plus_petite,
		int(retour.size.y) if retour != null else 0, "oui" if dans else "non", 1 if incoh else 0])
	_mesurer("depart_n", jeu.modales.courant)
	Donnees.fermer_pour_test()


## Lot 13 (recette A1) : l'écran « Chaque mois » et la fiche du PEL d'un départ 1977 lisent les planchers de la rampe de salaire
## (170 F par mois et 2 000 F par an en août 1977), pas les 300 F / 3 600 F du plein salaire.
func _pel_1977(jeu: Node) -> void:
	sc.partir_de_la_rue("pel_1977")
	Donnees.ouvrir_pour_test(["1977"])
	Donnees.restreindre_pour_test(["1977"])
	jeu.call("nouvelle_partie", jeu.call("_config", "1977"))
	jeu.call("demarrer_direct", 0)
	await sc.delai(0.5)
	await _aller_loin(Dates.lire("1977-08"))
	Partie.changer_vitesse(0)
	var e := Partie.etat
	jeu.hud.maj(e, false)
	var modales: Modales = jeu.modales
	jeu.ouvrir_banque("pel", -2.0)
	await sc.delai(1.5)
	var fiche := _textes_de(modales.courant)
	modales.banque.call("_afficher_automatique", "pel")
	await sc.delai(1.0)
	var auto := _textes_de(modales.courant)
	var mini_m := Format.entier(Versements.minimum("pel", e), e.ab_courant())
	var mini_a := Format.entier(Produits.f(Produits.suivre_rampe(float(Versements.params()["pel_min_annuel_F"]), e)), e.ab_courant())
	var tout := " ".join(PackedStringArray(auto))
	var ok: bool = tout.contains(mini_m) and tout.contains(mini_a) and not tout.contains("3 600") and not tout.contains("300 F") and " ".join(PackedStringArray(fiche)).contains(mini_m)
	print("UI pel_1977 mensuel=%s annuel=%s en_dur_absent=%s incoherences=%d" % [mini_m, mini_a, "oui" if ok else "non", 0 if ok else 1])
	print("UI pel_1977 textes_auto=%s fiche_plancher=%s" % [str(auto.filter(func(s: String) -> bool: return s.contains(" F"))), str(fiche.filter(func(s: String) -> bool: return s.contains("minimum")))])
	_mesurer("pel_1977", modales.courant)
	Donnees.fermer_pour_test()


func _textes_de(racine: Node) -> Array:
	var out: Array = []
	if racine != null:
		for l: Label in racine.find_children("*", "Label", true, false):
			out.append(l.text)
	return out


## Lot 13 (mineure 12-F) : la frise d'une partie de 84 mois (chapitre 1977 seul).
func _frise_84(jeu: Node) -> void:
	sc.partir_de_la_rue("frise_84")
	Donnees.ouvrir_pour_test(["1977"])
	Donnees.restreindre_pour_test(["1977"])
	jeu.call("nouvelle_partie", jeu.call("_config", "1977"))
	jeu.call("demarrer_direct", 0)
	await sc.delai(0.8)
	var hud: Hud = jeu.hud
	Partie.changer_vitesse(0)
	hud.maj(Partie.etat, false)
	hud.basculer_panneau(true)
	await sc.delai(0.8)
	var fr := hud.frise
	var mois := fr.m_fin - fr.m_debut + 1
	print("UI frise_84 mois=%d coupures=%d incoherences=%d" % [mois, fr.coupures.size(), 0 if mois == 84 else 1])
	_mesurer("frise_84", hud)
	Donnees.fermer_pour_test()

var _n_photo := 0


## Enregistre l'écran sous captures/chapitre_<id>_<NN>_<nom>[_tel].png et imprime une ligne (nom, date de jeu).
func _photo(id: String, nom: String, e: EtatPartie, ab := -1) -> void:
	_n_photo += 1
	var fichier := "chapitre_%s_%02d_%s%s.png" % [id, _n_photo, nom, "_tel" if Ecran.compact() else ""]
	await sc.get_tree().process_frame
	sc.get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://captures/" + fichier))
	print("UI chapitre capture=%s date=%s" % [fichier, Dates.texte(ab if ab >= 0 else e.ab_courant())])


## Lot 11 : événement de revenu subi : licenciement (− 30 % pendant 9 mois) = vrai courrier ; augmentation (+ 4 %, définitive) = vraie NOTIFICATION
## (sans pause, comme dans le jeu) ; vrais textes de 1989 (la date de fin d'effet et le papier vert / rouge suivent le contenu « revenu »).
func _courrier_revenu(etape: String, jeu: Node) -> void:
	var modales: Modales = jeu.modales
	sc.partir_de_la_rue(etape)
	jeu.set("_ignorer_modales", true)
	Partie.nouvelle_partie(Donnees.config_chapitre("1989", 5))
	jeu.set("_ignorer_modales", false)
	Donnees.regler_chapitre("1989")
	modales.donnees_demo = Donnees.infos_chapitre()
	var e := Partie.etat
	var licenciement := etape == "courrier_licenciement"
	e.calendrier.append({"m": e.m, "type": "licenciement" if licenciement else "augmentation", "M": 0.0,
		"pct": -30.0 if licenciement else 4.0, "duree": 9 if licenciement else -1, "force": true})
	var notifs: Array = []
	e._declencher_vie(e.calendrier.size() - 1, notifs)
	if not licenciement:
		# Recette lot 11 (M7) : dans le jeu, l'augmentation est une NOTIFICATION (sans pause) : on montre la vraie notification, pas un courrier.
		Partie.changer_vitesse(0)
		for n: Dictionary in notifs:
			jeu.hud.notifier(n, e.ab_courant())
		print("UI courrier_revenu etape=%s notifications=%d modale=%s titre=%s" % [etape, notifs.size(), str(e.modale.get("kind", "aucune")), str(notifs[0].get("titre", "")) if not notifs.is_empty() else ""])
		await sc.delai(1.2)
		_mesurer(etape, jeu.hud)
		return
	if e.modale.is_empty() and not e.file.is_empty():
		e.modale = e.file.pop_front()
	var c := e.contenu_modale()
	print("UI courrier_revenu etape=%s effet=%s revenu=%s titre=%s" % [etape, str(c.get("effet", "")), str(c.get("revenu", {})), str(c.get("titre", ""))])
	modales.courrier(c, Vector2(400, 300), e)
	await sc.delai(1.6)
	_mesurer(etape, modales.courant)


## Lot 11 (I8) : parcours d'un chapitre (--chapitre=<id>, défaut 1984), avec ses vraies données et sa graine_test. Une partie jouée de
## bout en bout par le joueur automatique fournit les contenus (cartes, vitrine, projets, passage, bilan) ; chaque écran est montré
## par les vraies modales ; une ligne « UI chapitre capture=… date=… » par image.
func _parcours_chapitre(jeu: Node) -> void:
	var modales: Modales = jeu.modales
	var id := ScenariosCapture.option("chapitre")
	if id == "":
		id = "1984"
	var infos := Donnees.charger_dans(id, "chapitre")
	var graine := int(infos.get("graine_test", 5))
	var chaps: Array = Donnees.chapitres(true)
	var idx := -1
	for k in chaps.size():
		if str(chaps[k]["id"]) == id:
			idx = k
	var fin_chapitre := Dates.lire(str(chaps[idx]["fin"])) if idx >= 0 else 0
	sc.partir_de_la_rue("chapitre")
	_n_photo = 0
	# 1. Intro (vraie nouvelle partie du chapitre)
	jeu.set("_ignorer_modales", true)
	Partie.nouvelle_partie(_config_chapitre(id, graine))
	jeu.set("_ignorer_modales", false)
	Donnees.regler_chapitre(id)
	modales.donnees_demo = Donnees.infos_chapitre()
	modales.intro(Partie.etat)
	await sc.delai(1.4)
	await _photo(id, "intro", Partie.etat)
	_mesurer("chapitre_intro", modales.courant)
	modales.fermer("fermer")
	await sc.delai(0.4)
	# 2. Partie jouée (graine_test) : on garde les premiers contenus de chaque sorte
	var e := EtatPartie.new()
	e.demarrer(_config_chapitre(id, graine))
	var cartes: Array = []
	var projets: Array = []
	var vitrine := {}
	var gardes := 0
	var carnet_fait := false
	while e.fin == "" and gardes < 600:
		gardes += 1
		while not e.modale.is_empty():
			var c0 := e.contenu_modale()
			var genre := str(c0.get("kind", ""))
			if genre == "carte" and cartes.size() < 2:
				cartes.append(c0)
			elif genre == "projet" and projets.size() < 2 and (projets.is_empty() or str(projets[0].get("etape", "")) != str(c0.get("etape", ""))):
				projets.append(c0)
			elif genre == "marche" and (vitrine.is_empty() or (c0.has("courbe") and not vitrine.has("courbe"))):
				vitrine = c0
			e.resolution_auto()
		if not carnet_fait and fin_chapitre > 0 and e.ab_courant() >= fin_chapitre - 1:
			carnet_fait = true
			jeu.hud.maj(e, false)
			Partie.bloquee = true
			modales.ouvrir_banque(e, "livret", -2.0)
			await sc.delai(3.0)
			await _photo(id, "carnet", e)
			var gc := modales.courant.find_child("GrilleCarnet", true, false) as GridContainer if is_instance_valid(modales.courant) else null
			if gc != null:
				print("UI chapitre carnet tuiles=%s" % str(gc.get_children().map(func(c: Control) -> String: return "%s:%dx%d" % [c.name, int(c.size.x), int(c.size.y)])))
			_mesurer("chapitre_carnet", modales.courant)
			modales.fermer("fermer")
			await sc.delai(0.4)
		e.avancer()
	Donnees.regler_chapitre(id)
	modales.donnees_demo = Donnees.infos_chapitre()
	# 3. Premières cartes du foyer, projets, vitrine
	for c: Dictionary in cartes:
		modales.carte(c, Vector2(-1, -1))
		await sc.delai(1.2)
		await _photo(id, "carte_" + str(c.get("id", "")), e, int(c.get("ab", -1)))
		_mesurer("chapitre_carte", modales.courant)
		modales.fermer("fermer")
		await sc.delai(0.4)
	for c: Dictionary in projets:
		modales.projet(c, Vector2(-1, -1))
		await sc.delai(1.2)
		await _photo(id, "projet_" + str(c.get("etape", "")), e, int(c.get("ab", -1)))
		_mesurer("chapitre_projet", modales.courant)
		modales.fermer("fermer")
		await sc.delai(0.4)
	if vitrine.is_empty():
		print("UI chapitre vitrine=aucune")
	else:
		modales.journal(vitrine, Vector2(-1, -1), false)
		await sc.delai(1.4)
		await _photo(id, "vitrine", e, int(vitrine.get("ab", -1)))
		_mesurer("chapitre_vitrine", modales.courant)
		modales.fermer("fermer")
		await sc.delai(0.4)
	# 4. Carte de passage : partie venue du chapitre précédent
	if idx > 0:
		var prec := str(chaps[idx - 1]["id"])
		var p := EtatPartie.new()
		p.demarrer(_config_chapitre(prec, int(Donnees.charger_dans(prec, "chapitre").get("graine_test", 5))))
		var passage := {}
		var g2 := 0
		while p.fin == "" and g2 < 600 and passage.is_empty():
			g2 += 1
			while not p.modale.is_empty():
				var c1 := p.contenu_modale()
				if str(c1.get("kind", "")) == "passage" and passage.is_empty():
					passage = c1
				p.resolution_auto()
			p.avancer()
		Donnees.regler_chapitre(id)
		modales.donnees_demo = Donnees.infos_chapitre()
		if passage.is_empty():
			print("UI chapitre passage=aucune")
		else:
			modales.passage(passage, Vector2(-1, -1))
			await sc.delai(1.4)
			await _photo(id, "passage", p, int(passage.get("ab", -1)))
			_mesurer("chapitre_passage", modales.courant)
			modales.fermer("fermer")
			await sc.delai(0.4)
	else:
		print("UI chapitre passage=aucune (premier chapitre)")
	# « Mon foyer » (pictos d'humeur du proche, phrase de cause) sur la partie jouée
	modales.foyer(e)
	await sc.delai(1.4)
	await _photo(id, "foyer", e)
	_mesurer("chapitre_foyer", modales.courant)
	modales.fermer("fermer")
	await sc.delai(0.4)
	# 5. Bilan de fin (record isolé)
	var b := Bilan.calculer(e)
	var chemin := "user://capture_chapitre_%d.sav" % OS.get_process_id()
	Records.effacer(chemin)
	b["record"] = Records.enregistrer(b, "capture", chemin, "2026-12-09")
	Records.effacer(chemin)
	Partie.chemin_records = chemin
	modales.dernier_bilan = b
	modales.fin_demo(e)
	await sc.delai(1.8)
	await _photo(id, "bilan", e)
	await controler_onglets("chapitre_bilan", modales)
	print("UI chapitre total=%d id=%s graine=%d" % [_n_photo, id, graine])


## Configuration d'une partie au début d'un chapitre, tout allumé (comme les parties de recette).
func _config_chapitre(id: String, graine: int) -> Dictionary:
	var cfg := Donnees.config_chapitre(id, graine)
	cfg["banquier"] = true
	cfg["rue"] = true
	cfg["cartes"] = true
	cfg["projets"] = true
	return cfg


func _hud(jeu: Node) -> void:
	var hud: Hud = jeu.hud
	var echelle := sc.get_viewport().get_final_transform().get_scale().x
	# Trois notifications (une par source), panneau ouvert puis fermé
	var a := Partie.etat.ab_courant()
	for s: String in ["maison", "banque", "media"]:
		hud.notifier({"source": s, "titre": "Essai " + s, "texte": "Notification de contrôle du HUD.", "montant": 120.0, "persistant": true}, a)
	await sc.delai(0.8)
	var etats := []
	for ouvert: bool in [true, false]:
		hud.basculer_panneau(ouvert)
		await sc.delai(0.5)
		var r := hud.b_historique.get_global_rect()
		var recouvert := false
		var autres: Array = [hud.panneau, hud.languette] + Array(hud.notifs.get_children())
		for c: Control in autres:
			if c.is_visible_in_tree() and c.get_global_rect().intersects(r):
				recouvert = true
		etats.append(recouvert)
		print("UI historique hauteur=%d largeur=%d recouvert=%s panneau=%s" % [roundi(r.size.y * echelle), roundi(r.size.x * echelle), "oui" if recouvert else "non", "ouvert" if ouvert else "ferme"])
	# A6 (recette PX1) : aucun bouton du HUD ne garde les flèches pour la navigation au clavier
	var focalisables := 0
	for n in hud.find_children("*", "BaseButton", true, false):
		if (n as BaseButton).focus_mode != Control.FOCUS_NONE:
			focalisables += 1
	var proprio := sc.get_viewport().gui_get_focus_owner()
	print("UI focus hud_focalisables=%d focus=%s" % [focalisables, "aucun" if proprio == null else String(proprio.name)])
	# C2 : panneau « Mon argent » ouvert, après la fin de l'animation de bascule : borné par la frise, rien de coupé
	hud.basculer_panneau(true)
	await sc.delai(0.8)
	_panneau(hud)
	hud.basculer_panneau(not Ecran.compact())
	await sc.delai(0.6)
	# On retire les notifications de contrôle avant la capture
	for c in hud.notifs.get_children():
		c.queue_free()
	hud.point_banque(false)
	await sc.delai(0.6)
	_mesurer("hud", hud)
	# C4 : barre haute en pause puis pendant un saut (le saut est arrêté avant la capture)
	var e := Partie.etat
	var format := "%dx%d%s" % [sc.get_window().size.x, sc.get_window().size.y, " tel" if Ecran.telephone_simule else ""]
	Partie.changer_vitesse(0)
	await sc.delai(0.3)
	print("UI barre format=%s etat=pause %s" % [format, hud.etat_barre()])
	StrategieTest.jouer_mois(e, true)
	if not e.modale.is_empty():
		e.resolution_auto()
	# M7 : à 0,1 s par mois le saut peut déjà être fini après 0,4 s (arrêt proche) : on observe l'état deux images après
	# l'appui, et le signal saut_change dit si le saut a bien été lancé
	var lance := [false]
	var surveille := func(actif: bool) -> void:
		if actif:
			lance[0] = true
	Partie.saut_change.connect(surveille)
	jeu.demander_saut()
	await sc.get_tree().process_frame
	await sc.get_tree().process_frame
	var barre := hud.etat_barre()
	var en_saut := Partie.saut_actif
	Partie.saut_change.disconnect(surveille)
	print("UI barre format=%s etat=%s %s" % [format, "saut" if (en_saut or lance[0]) else "SAUT_IMPOSSIBLE", barre])
	if Partie.saut_actif:
		jeu.demander_saut()
	Partie.changer_vitesse(0)
	await sc.delai(0.4)


## « UI panneau … » : bas du panneau ≤ haut de la frise − 6, aucun enfant visible hors du cadre (CA-C2).
func _panneau(hud: Hud) -> void:
	var rp := hud.panneau.get_global_rect()
	var frise_y := hud.bas.get_global_rect().position.y
	var coupe := hud.panneau_coupe()
	for n in hud.panneau.find_children("*", "Control", true, false):
		var c := n as Control
		if c.is_visible_in_tree() and c.size.x > 0.0 and not rp.grow(1.0).encloses(c.get_global_rect()):
			coupe = true
	print("UI panneau ouvert=%s bas=%d frise=%d recouvre=%s contenu_coupe=%s rect=%s rect_libre=%s" % ["oui" if hud.panneau.is_visible_in_tree() else "non",
		roundi(rp.end.y), roundi(frise_y), "oui" if rp.end.y > frise_y - 6.0 + 0.5 else "non", "oui" if coupe else "non", str(rp), str(hud.rect_libre())])


# =====================================================================
# Planche des polices du jeu (CA-I8)
# =====================================================================

func _polices_jeu() -> void:
	sc.partir_de_la_rue("polices_jeu")
	var calque := CanvasLayer.new()
	calque.layer = 20
	sc.add_child(calque)
	var p := PanelContainer.new()
	p.theme = Style.theme()
	p.add_theme_stylebox_override("panel", Style.panneau())
	p.position = Vector2(30, 30)
	calque.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var lignes := [
		["Pixelify 28 · titres", Style.capitales(), 28], ["Pixelify 48 · " + ACCENTS, Style.manchette(), 48],
		["Atkinson 24 · " + ACCENTS, Style.ui(), 24], ["Atkinson 20 gras · " + ACCENTS, Style.ui_gras(), 20],
		["Chiffres : 0123456789 · 81 862 F · −4 284 F · +612 F", Style.chiffres(), 32], ["Doto · INDICE 1 018", Style.led(), 28],
		["Petites capitales · COMPTE COURANT · PATRIMOINE", Style.petites_capitales(), 18],
	]
	for l: Array in lignes:
		v.add_child(Style.label(str(l[0]), int(l[2]), l[1] as Font))
	await sc.delai(0.5)
	var manque_p := PolicesPixel.manquants(PolicesPixel.PIXELIFY, ACCENTS.replace(" ", ""))
	var manque_a := PolicesPixel.manquants(PolicesPixel.ATKINSON, ACCENTS.replace(" ", ""))
	print("UI polices_jeu pixelify_manquants=« %s » atkinson_manquants=« %s » tnum_atkinson=%s systemfont=0" % [manque_p, manque_a, "oui" if PolicesPixel.tnum_atkinson() else "non"])
