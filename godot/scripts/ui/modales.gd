class_name Modales
extends Control
## Les papiers et cartes posés devant la ville (calque 5) : journal (04 §3.5), courrier (04 §3.6),
## carte de présentation du banquier (13 §1), fenêtre Banque (13 §2), fin de démonstration (13 §4.3),
## confirmation, panneaux d'information, historique des pop-ups.
## Chaque modale émet choix_fait(genre, id) à sa fermeture.
##
## Façade (lot PX2, T9) : l'état commun, le fond assombri, la fermeture, le clavier et l'API publique ;
## chaque écran est construit par un morceau (RefCounted, référence « m » vers cette façade) :
## ModaleJournal, ModaleCourrier, ModaleBanquier, ModaleReleveFin, ModaleSimples, ModaleHistorique ;
## outils communs (boutons papier, filets, flèches, croix, pictogrammes) : ModaleOutils.

signal choix_fait(genre: String, id: String)
signal carte_rangee                 # carte de dilemme : rangement terminé (bulle d'humeur différée, lot 04)

var fond: ColorRect
var courant: Control = null
var genre_courant := ""
var compact := false
var banque: PanneauBanque = null
var donnees_demo: Dictionary = {}
var historique_filtre := ""
var historique_defilement := 0
# État partagé avec les morceaux
var boutons_actifs := true          # journal : les choix ne répondent qu'après l'arrivée de la page
var choix_journal: Array = []       # journal : ids des choix (touches 1, 2, 3)
var choix_exterieur := "plus_tard"  # carte du banquier : id d'un clic à côté ou d'Échap
var parler := 0.0                   # carte du banquier : temps de parole restant (bouche du portrait)
var portrait: Portrait = null
var carte_en_cours := false         # carte de dilemme affichée (de carte() à la fin du rangement)

var _journal: ModaleJournal   # lu par les captures (tableau du Lundi noir)
var _courrier: ModaleCourrier
var _banquier: ModaleBanquier
var _releve_fin: ModaleReleveFin
var _simples: ModaleSimples
var _historique: ModaleHistorique
var _carte: ModaleCarte
var _foyer: ModaleFoyer
var _projet: ModaleProjet
var _gazette: ModaleGazette
var _titres: ModaleTitres
var _intro: ModaleIntro
var _passage: ModalePassage
var _depart: ChoixDepart
var _objectif: ChoixObjectif
var dernier_bilan: Dictionary = {}   # bilan de la dernière fin de partie (Partie.partie_finie), lu par l'écran de fin


func _init() -> void:
	_journal = ModaleJournal.new(self)
	_courrier = ModaleCourrier.new(self)
	_banquier = ModaleBanquier.new(self)
	_releve_fin = ModaleReleveFin.new(self)
	_simples = ModaleSimples.new(self)
	_historique = ModaleHistorique.new(self)
	_carte = ModaleCarte.new(self)
	_foyer = ModaleFoyer.new(self)
	_projet = ModaleProjet.new(self)
	_gazette = ModaleGazette.new(self)
	_titres = ModaleTitres.new(self)
	_intro = ModaleIntro.new(self)
	_passage = ModalePassage.new(self)
	_depart = ChoixDepart.new(self)
	_objectif = ChoixObjectif.new(self)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Style.theme()
	fond = ColorRect.new()
	fond.color = Color(Style.ENCRE, 0.0)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fond.gui_input.connect(_on_fond)
	add_child(fond)
	get_tree().node_added.connect(_garde_cible)
	Partie.partie_finie.connect(func(b: Dictionary) -> void: dernier_bilan = b)


## Garde-fou des fenêtres (PX2 §2.3) : tout bouton posé sous les modales (fenêtre Banque comprise) a
## un côté d'au moins Style.cible_min() ; Pixelify sous 28 px devient des petites capitales Atkinson.
func _garde_cible(n: Node) -> void:
	var b := n as Button
	if b == null or not is_ancestor_of(b):
		return
	var c := Style.cible_min()
	b.custom_minimum_size = Vector2(maxf(b.custom_minimum_size.x, c), maxf(b.custom_minimum_size.y, c))
	Style.garder_police(b)   # chiffres en Atkinson, Pixelify jamais sous 28 px


# =====================================================================
# API publique (appelée par principal.gd, Sequences, les tests et les captures)
# =====================================================================

## lecture_choix : relecture depuis l'historique (pas de décision : le choix fait, et FERMER).
func journal(c: Dictionary, depart: Vector2, spectaculaire: bool, lecture_choix := "") -> void:
	await _journal.ouvrir(c, depart, spectaculaire, lecture_choix)


## Petits journaux qui jaillissent du média (effet 2, décor) avant le journal principal.
func journaux_volants(depart: Vector2, n: int) -> void:
	_journal.volants(depart, n)


## lecture_choix / ab_lecture : relecture depuis l'historique (le choix fait et la date d'alors, FERMER).
func courrier(c: Dictionary, depart: Vector2, e: EtatPartie, lecture_choix := "", ab_lecture := -1) -> void:
	await _courrier.ouvrir(c, depart, e, lecture_choix, ab_lecture)


## c : Banquier.contenu (kind « banquier »). lecture : relecture depuis le carnet (un seul bouton Fermer).
func presentation(c: Dictionary, depart: Vector2, lecture := false, bandeau := "") -> void:
	await _banquier.ouvrir(c, depart, lecture, bandeau)


func ouvrir_banque(e: EtatPartie, produit: String, montant: float, depart := Vector2(-1, -1)) -> void:
	compact = Ecran.compact()
	genre_courant = "banque"
	assombrir(0.4)
	banque = PanneauBanque.new()
	add_child(banque)
	banque.construire(e, produit, montant)
	banque.fermer_demande.connect(func() -> void: fermer("fermer"))
	courant = banque
	banque.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(banque):
		return
	banque.visible = true
	banque.reset_size()
	var t := get_viewport_rect().size
	var cible := Vector2((t.x - banque.size.x) / 2.0, maxf(6.0, (t.y - banque.size.y) / 2.0))
	banque.position = cible
	banque.pivot_offset = banque.size / 2.0
	# La colonne de droite change de contenu (fiche, ordre, CHAQUE MOIS) : la fenêtre reste dans l'écran
	banque.resized.connect(_recentrer_banque)
	if not Juice.animations_reduites:
		banque.scale = Vector2(0.7, 0.7)
		banque.modulate.a = 0.0
		if depart.x >= 0.0:
			banque.pivot_offset = depart - cible
		var tw := banque.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(banque, "scale", Vector2.ONE, 0.3)
		tw.tween_property(banque, "modulate:a", 1.0, 0.2)


func _recentrer_banque() -> void:
	if banque == null or not is_instance_valid(banque) or courant != banque:
		return
	var t := get_viewport_rect().size
	banque.position = Vector2((t.x - banque.size.x) / 2.0, maxf(6.0, (t.y - banque.size.y) / 2.0)).round()
	banque.pivot_offset = banque.size / 2.0


func confirmer(titre: String, texte: String, oui: String, non: String) -> void:
	await _simples.confirmer(titre, texte, oui, non)


## Carte de dilemme du foyer (lot 04, contrat §4.3) : vole de depart ((-1, -1) : sur place) et se déplie ;
## émet choix_fait("carte", id) au toucher d'un choix non désactivé (ou touche 1 / 2), et RESTE affichée.
func carte(c: Dictionary, depart: Vector2) -> void:
	await _carte.ouvrir(c, depart)


## Coroutine : tampon « CHOISI », conséquence 0,8 s (un toucher passe), rangement vers arrivee ((-1, -1) : fondu).
func conclure_carte(r: Dictionary, arrivee: Vector2) -> void:
	await _carte.conclure(r, arrivee)


## Relecture d'une carte depuis l'historique (lecture seule).
func carte_lecture(h: Dictionary, a: int) -> void:
	await _carte.lecture(h, a)


## Projet du foyer (lot 05, 04-I ; contrat lot_05 §4.2) : carte de choix (étape « choix ») ou « Le jour J » (étape « echeance »).
## Émet choix_fait("projet", id) au toucher d'un choix actif (ou touches 1 à 4) et RESTE affichée ; « realiser_en_vendant »
## passe d'abord par un écran de confirmation dans la carte. Ni Échap ni clic extérieur (sauf Échap = RETOUR dans la confirmation).
func projet(c: Dictionary, depart: Vector2) -> void:
	await _projet.ouvrir(c, depart)


## Coroutine : tampon « CHOISI », conséquence 0,8 s (un toucher passe), disparition.
func conclure_projet(r: Dictionary, arrivee: Vector2) -> void:
	await _projet.conclure(r, arrivee)


func etat_projet() -> ModaleProjet:
	return _projet


## « Le krach, un an après » (lot 06, contrat lot_05 §4.3) : fiche de la Gazette à 3 barres ; émet choix_fait("gazette", "ok") et RESTE affichée ;
## ni Échap ni clic extérieur ; touche 1 ou Entrée.
func gazette(c: Dictionary, depart: Vector2) -> void:
	await _gazette.ouvrir(c, depart)


## Relecture d'« un an après » depuis l'historique (lecture seule : FERMER, Échap et clic extérieur ferment).
func gazette_lecture(c: Dictionary) -> void:
	await _gazette.ouvrir(c, Vector2(-1, -1), true)


## Coroutine : la fiche disparaît par fondu (≤ 0,2 s).
func conclure_gazette(r: Dictionary, arrivee: Vector2) -> void:
	await _gazette.conclure(r, arrivee)


func etat_fin() -> ModaleReleveFin:
	return _releve_fin


func etat_gazette() -> ModaleGazette:
	return _gazette


## « Mon foyer » (lot 04, docs/17 §4.4) : lecture seule ; ferme avec « fermer », ou « extra » (historique MA MAISON).
func foyer(e: EtatPartie, depart := Vector2(-1, -1), fab := {}) -> void:
	await _foyer.ouvrir(e, depart, fab)


func etat_foyer() -> ModaleFoyer:
	return _foyer


## État de la carte affichée (tests et captures) : phase, refus, boutons.
func etat_carte() -> ModaleCarte:
	return _carte


## Relevé de décembre ouvert depuis sa notification (13 §3.4) : les 3 piles avec les vrais chiffres du joueur.
func releve(n: Dictionary, a: int) -> void:
	await _releve_fin.releve(n, a)


## Pop-up de début de nouvelle partie (texte : data/intro.json). Émet choix_fait("intro", "commencer").
func intro(e: EtatPartie) -> void:
	await _intro.ouvrir(e)


func etat_intro() -> ModaleIntro:
	return _intro


## Carte de passage de chapitre (lot 10b, I5 ; docs/40 §1.2.3, version A) : émet choix_fait("passage", "continuer") ; ni Échap ni clic extérieur.
func passage(c: Dictionary, depart: Vector2) -> void:
	await _passage.ouvrir(c, depart)


func etat_passage() -> ModalePassage:
	return _passage


## Choix du départ (lot 10b, I9 ; D6) : cartes = ChoixDepart.cartes() ; émet choix_fait("depart", id du chapitre) ou « retour ».
func choix_depart(cartes: Array) -> void:
	await _depart.ouvrir(cartes)


func etat_depart() -> ChoixDepart:
	return _depart


## Écran de choix de l'objectif (lot 12, objectif-I ; docs/52 §1) : trois cartes, CHOISIR. Émet choix_fait("objectif", id) ; ni Échap ni clic extérieur.
func objectif(e: EtatPartie) -> void:
	await _objectif.ouvrir(e)


func etat_objectif() -> ChoixObjectif:
	return _objectif


## Collection des titres d'époque (lecture seule ; Échap, clic extérieur et FERMER la ferment).
func titres(records: Dictionary, tous: Array, par_chapitre: Array = []) -> void:
	await _titres.ouvrir(records, tous, par_chapitre)


func etat_titres() -> ModaleTitres:
	return _titres


func fin_demo(e: EtatPartie) -> void:
	await _releve_fin.fin_demo(e)


## extra : libellé d'un second bouton (ferme avec l'id « extra »), "" pour aucun.
func info(titre: String, lignes: Array, depart := Vector2(-1, -1), extra := "") -> void:
	await _simples.info(titre, lignes, depart, extra)


func menu() -> void:
	await _simples.menu()


## Historique des pop-ups (filtre "" | maison | banque | media) ; toucher une ligne ferme avec « ouvrir:<i> ».
func historique(e: EtatPartie, filtre := "", defilement := 0) -> void:
	await _historique.ouvrir(e, filtre, defilement)


## Relecture d'une notification de l'historique (message du banquier, nouvelle, petit courrier…).
func lecture_notification(h: Dictionary, a: int) -> void:
	await _historique.lecture_notification(h, a)


## Ouvre la relecture de l'entrée i de l'historique telle qu'elle est apparue (chiffres d'alors), sans rejouer
## la décision. Faux si l'indice n'existe pas ; sinon la fermeture émet choix_fait comme toute modale.
func relire_historique(e: EtatPartie, i: int) -> bool:
	return _historique.relire(e, i)


func ouverte() -> bool:
	return courant != null


func fermer(id := "") -> void:
	if courant == null:
		return
	var p := courant
	var g := genre_courant
	courant = null
	genre_courant = ""
	assombrir(0.0)
	# Enveloppe encore en vol (courrier fermé avant d'être posé, T16) : elle disparaît avec lui.
	if p.has_meta("enveloppe"):
		var env: Node = (p.get_meta("enveloppe") as WeakRef).get_ref()
		if env != null:
			env.queue_free()
	var t := p.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_property(p, "position:y", p.position.y + 120.0, 0.3)
	t.tween_property(p, "rotation", p.rotation + deg_to_rad(8.0), 0.3)
	t.tween_property(p, "modulate:a", 0.0, 0.3)
	t.chain().tween_callback(p.queue_free)
	choix_fait.emit(g, id)


## Choix d'un journal (bouton, touche 1-3, Échap) ; appelé aussi par les captures et la recette.
func _on_choix_journal(id: String) -> void:
	_journal.choisir(id)


# =====================================================================
# Outils communs aux morceaux
# =====================================================================

func assombrir(a: float) -> void:
	fond.mouse_filter = Control.MOUSE_FILTER_STOP if a > 0.0 else Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(fond, "color:a", a, 0.2)


## Pose la feuille construite : elle devient la modale courante.
func poser(p: Control) -> void:
	add_child(p)
	courant = p


## Les libellés à retour à la ligne d'une colonne pleine largeur reçoivent une largeur explicite :
## sans elle, leur hauteur minimale est calculée pour une largeur nulle (panneau démesuré).
func fixer_largeurs(p: PanelContainer) -> void:
	var sb := p.get_theme_stylebox("panel")
	var largeur := p.custom_minimum_size.x - sb.content_margin_left - sb.content_margin_right
	for n in p.find_children("*", "Label", true, false):
		var l := n as Label
		if l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.custom_minimum_size.x <= 0.0 and l.get_parent() is VBoxContainer:
			l.custom_minimum_size.x = largeur
		elif l.autowrap_mode != TextServer.AUTOWRAP_OFF and l.custom_minimum_size.x <= 0.0:
			l.custom_minimum_size.x = largeur * 0.6


## Attend la mise en page (les libellés à retour à la ligne ne se mesurent qu'après), puis centre.
func centrer(p: Control) -> void:
	p.mouse_filter = Control.MOUSE_FILTER_STOP   # un clic sur la feuille elle-même ne la ferme pas
	p.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(p):
		return
	p.visible = true
	p.reset_size()
	var t := get_viewport_rect().size
	# Trop haute pour l'écran (téléphone, lot_px2 §9.1 C4) : seul le corps marqué « Defilant » défile,
	# les boutons d'action restent visibles hors de la zone qui défile.
	var dispo := t.y - 12.0
	if p.size.y > dispo:
		var z := p.find_child("Defilant", true, false) as Control
		if z != null and not (z.get_parent() is ScrollContainer):
			var trop := p.size.y - dispo
			var defile := ScrollContainer.new()
			defile.name = "DefilementCorps"
			defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			defile.custom_minimum_size = Vector2(z.size.x, maxf(96.0, z.size.y - trop))
			defile.size_flags_horizontal = z.size_flags_horizontal
			var parent := z.get_parent()
			var indice := z.get_index()
			parent.remove_child(z)
			defile.add_child(z)
			parent.add_child(defile)
			parent.move_child(defile, indice)
			await get_tree().process_frame
			if not is_instance_valid(p):
				return
			p.reset_size()
			# Les libellés se sont resserrés une fois la largeur fixée : la fenêtre est maintenant plus basse que l'écran, la zone qui défile reprend la place libre
			var libre := dispo - p.size.y
			var manque := z.get_combined_minimum_size().y - defile.custom_minimum_size.y
			if libre > 8.0 and manque > 0.0:
				defile.custom_minimum_size.y += minf(libre, manque)
				p.reset_size()
	p.position = ((t - p.size) / 2.0).max(Vector2(0, 6))
	p.pivot_offset = p.size / 2.0


## Entrée simple (relectures) : la feuille grossit légèrement en apparaissant.
func apparaitre(p: Control) -> void:
	if Juice.animations_reduites:
		return
	p.pivot_offset = p.size / 2.0
	p.scale = Vector2(0.92, 0.92)
	p.modulate.a = 0.0
	var tw := p.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "scale", Vector2.ONE, 0.25)
	tw.tween_property(p, "modulate:a", 1.0, 0.15)


# =====================================================================
# Fond, frémissement, bouche du portrait, clavier
# =====================================================================

## Clic ou toucher en dehors de la modale (sur le fond assombri) : ferme les pop-ups de consultation
## comme leur croix ou leur bouton Fermer. Le journal, le courrier et la fin exigent un choix
## explicite (sinon on esquiverait la décision) : la feuille frémit pour le rappeler.
## Le toucher arrive ici en clic émulé (emulate_mouse_from_touch, réglage par défaut).
func _on_fond(event: InputEvent) -> void:
	var b := event as InputEventMouseButton
	if b == null or not b.pressed or b.button_index != MOUSE_BUTTON_LEFT or courant == null:
		return
	fond.accept_event()
	match genre_courant:
		"appel":
			fermer(choix_exterieur)
		"info", "historique", "titres":
			fermer("fermer")
		"menu":
			fermer("reprendre")
		"confirmer":
			fermer("non")
		"depart":
			fermer("retour")
		"banque":
			banque.fermer_demande.emit()
		"gazette":
			_fremir(courant)   # ni Échap ni clic extérieur : la fiche attend J'AI COMPRIS
		"carte", "projet":
			var objet_f: ModaleCarte = _projet if genre_courant == "projet" else _carte
			if objet_f.phase == "conclusion":
				objet_f.passer()
			else:
				_fremir(courant)
		_:
			_fremir(courant)


func _fremir(p: Control) -> void:
	if Juice.animations_reduites or p.has_meta("fremit") or (genre_courant == "journal" and not boutons_actifs):
		return
	p.set_meta("fremit", true)
	var r0 := p.rotation
	var t := p.create_tween()
	for k in 4:
		t.tween_property(p, "rotation", r0 + deg_to_rad(1.2 if k % 2 == 0 else -1.2), 0.05)
	t.tween_property(p, "rotation", r0, 0.05)
	t.tween_callback(func() -> void: p.remove_meta("fremit"))


func _process(delta: float) -> void:
	if portrait != null and is_instance_valid(portrait):
		parler = maxf(0.0, parler - delta)
		portrait.bouche = (0.5 + 0.5 * sin(Time.get_ticks_msec() / 45.0)) if parler > 0.0 else 0.0
		portrait.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or courant == null:
		return
	if genre_courant == "intro":
		if k.keycode == KEY_1 or k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
			fermer("commencer")
			get_viewport().set_input_as_handled()
		return
	if genre_courant == "passage":
		if k.keycode == KEY_1 or k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
			fermer("continuer")
			get_viewport().set_input_as_handled()
		return
	if genre_courant == "objectif":
		if _objectif.touche(k.keycode):
			get_viewport().set_input_as_handled()
		return
	if genre_courant == "depart":
		if k.keycode == KEY_ESCAPE:
			fermer("retour")
			get_viewport().set_input_as_handled()
		elif k.keycode >= KEY_1 and k.keycode <= KEY_9:   # lot 13 : grille de départ, jusqu'à 9 chapitres
			_depart.choisir_rang(k.keycode - KEY_1)
			get_viewport().set_input_as_handled()
		return
	if genre_courant == "gazette":
		if k.keycode == KEY_1 or k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
			_gazette.choisir("ok")
			get_viewport().set_input_as_handled()
	elif genre_courant == "carte" or genre_courant == "projet":
		var objet: ModaleCarte = _projet if genre_courant == "projet" else _carte
		var nc := k.keycode - KEY_1
		if nc >= 0 and nc < 4 and (genre_courant == "projet" or nc < 2):
			objet.choisir_rang(nc)
			get_viewport().set_input_as_handled()
		elif k.keycode == KEY_ESCAPE and genre_courant == "projet" and _projet.en_confirmation:
			_projet.echap()
			get_viewport().set_input_as_handled()
	elif genre_courant == "journal" and boutons_actifs:
		var n := k.keycode - KEY_1
		if n >= 0 and n < choix_journal.size():
			_on_choix_journal(choix_journal[n])
			get_viewport().set_input_as_handled()
		elif k.keycode == KEY_ESCAPE:
			_on_choix_journal("rien" if choix_journal.has("rien") else "ecart")
			get_viewport().set_input_as_handled()
	elif k.keycode == KEY_ESCAPE and genre_courant in ["appel", "info", "menu", "banque", "confirmer", "historique", "titres"]:
		if genre_courant == "banque":
			banque.fermer_demande.emit()
		else:
			fermer({"appel": choix_exterieur, "confirmer": "non", "menu": "reprendre"}.get(genre_courant, "fermer"))
		get_viewport().set_input_as_handled()
