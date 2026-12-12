class_name PanneauBanque
extends PanelContainer
## La fenêtre Banque (13 §2) : à gauche le carnet du banquier (compte courant en bandeau, grille 3 × 3 des
## 9 produits de la démo, 4 états), à droite la fiche du produit choisi, puis son formulaire d'ordre, puis
## l'encart des frais (F01, 13 §3.3) à la première souscription avec frais. On ne superpose jamais deux
## fenêtres : la colonne de droite change de contenu. Le temps est en pause pendant l'ouverture.

signal fermer_demande
signal ordre_passe(position_ecran: Vector2, montant: float, achat: bool, frais: float)
signal relire(id_presentation: String)
signal historique_demande   # l'historique des pop-ups, filtré sur la banque (remplace l'ancien onglet Messages)

var e: EtatPartie
var produit := ""
var mode := "a"           # a : déposer, acheter, verser, prêter, ouvrir ; b : retirer, vendre, racheter, clôturer
var montant := 0.0
var compact := false

var _cartes: Dictionary = {}
var _droite: VBoxContainer
var _l_decouverts: Label
var _jauge: Control
var _l_cc: Label
var _b_messages: Button
var _l_titre: Label
var _l_projet: Label          # lot 05 (P2)
var _v_racine: VBoxContainer
var _ligne_cachee := false      # formulaire d'ordre au téléphone : la ligne de l'en-tête est cachée
var ligne_fab := ""              # ligne fabriquée (captures et tests, jamais en jeu)
# Formulaire d'ordre
var _l_montant: Label
var _ligne_montant: Control
var _slider: HSlider
var _recap: GridContainer
var _l_alerte: Label
var _bande_frais: PanelContainer
var _b_ok: Button
var _b_mode_a: Button
var _b_mode_b: Button
var _mensuel := 0.0
var _maj_en_cours := false
var _largeur_droite := 780.0
var message_enveloppe := ""        # résultat du dernier ordre PEA / SCPI refusé, affiché en tête de la fiche (PanneauEnveloppes)
const CARNET_PLEIN := 9            # jusqu'à 9 produits : grille 3 × 3 complète (silhouettes comprises)
# Lot 12 (I1) : canal de frais (EN AGENCE / EN LIGNE) de l'ordre en cours ; "" quand aucun sélecteur n'est affiché
var _canal := ""
var _ligne_canal: HBoxContainer
var _boutons_canal: Dictionary = {}     # canal -> {"bouton": Button, "frais": Label, "ligne": Label ou null}
static var _dernier_canal := ""         # canal du dernier ordre passé de la partie (défaut du sélecteur suivant)
static var _dernier_pour := 0           # identité de la partie qui l'a posé (une autre partie repart du défaut)
const NOM_CANAL := {"reseau": "EN AGENCE", "en_ligne": "EN LIGNE"}
const SOUS_CANAL := {"reseau": "avec un conseiller", "en_ligne": "sans conseiller"}
## Mention pédagogique de la fiche d'un fonds coté (docs/52 §4) ; la clé `mention` du catalogue la remplace si elle existe.
const MENTION_TRACKER := "Il copie le CAC 40 au lieu de choisir des actions : frais minimes, et le résultat de l'indice, ni mieux ni moins bien."


## T15 : colonne de droite (fiche, ordre, CHAQUE MOIS) et bouton de validation de l'ordre (null hors
## formulaire), pour les tests et les captures (à la place de _droite / _b_ok).
func zone_droite() -> Control:
	return _droite


func bouton_valider() -> Button:
	return _b_ok if is_instance_valid(_b_ok) else null


func construire(etat: EtatPartie, id: String, montant_initial: float) -> void:
	e = etat
	compact = Ecran.compact()
	theme = Style.theme()
	add_theme_stylebox_override("panel", Style.panneau(20))
	var t := Ecran.taille()
	custom_minimum_size = Vector2(minf(1760.0, t.x - 30.0), 0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6 if compact else 12)
	_v_racine = v
	add_child(v)
	# En-tête : titre, produits découverts, messages, croix
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 16)
	_l_titre = Style.label("", 22 if compact else 24, Style.capitales(), Style.TEXTE)
	_l_titre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tete.add_child(_l_titre)
	_l_decouverts = Style.label("", 20, Style.ui(), Style.TEXTE_2)
	_l_decouverts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tete.add_child(_l_decouverts)
	_jauge = Control.new()
	_jauge.custom_minimum_size = Vector2(120 if compact else 180, 14)
	_jauge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_jauge.draw.connect(_dessiner_jauge)
	tete.add_child(_jauge)
	var pause := Style.label("" if compact else "le temps est en pause", 20, Style.ui(), Style.GEL)
	pause.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pause.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pause.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tete.add_child(pause)
	_b_messages = Button.new()
	_b_messages.name = "Historique"
	_b_messages.custom_minimum_size = Vector2(0, 84)
	_b_messages.focus_mode = Control.FOCUS_NONE
	CadresPixel.habiller_bouton(_b_messages, "secondaire", "historique")
	_b_messages.add_theme_constant_override("h_separation", 9)
	_b_messages.pressed.connect(func() -> void: historique_demande.emit())
	tete.add_child(_b_messages)
	var x := Button.new()
	x.name = "Croix"
	x.custom_minimum_size = Vector2(84, 84)
	x.focus_mode = Control.FOCUS_NONE
	CadresPixel.habiller_bouton(x, "secondaire")
	x.icon = CadresPixel.texture("croix", CadresPixel.ECHELLE, {"encre": "creme"})
	x.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	x.pressed.connect(func() -> void: fermer_demande.emit())
	tete.add_child(x)
	v.add_child(tete)
	# Lot 05 (04-I, P2) : ligne du projet en cours, sous l'en-tête (cachée sans projet)
	_l_projet = Style.label("", 20, Style.ui_gras(), Style.ACCENT)
	_l_projet.name = "LigneProjetGuichet"
	_l_projet.visible = false
	v.add_child(_l_projet)
	# Corps : carnet à gauche, fiche ou ordre à droite
	var corps := HBoxContainer.new()
	corps.add_theme_constant_override("separation", 18 if compact else 28)
	v.add_child(corps)
	var gauche := VBoxContainer.new()
	gauche.add_theme_constant_override("separation", 6 if compact else 10)
	corps.add_child(gauche)
	var bandeau := PanelContainer.new()
	bandeau.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bandeau.add_theme_stylebox_override("panel", CadresPixel.style_marges("plaquette", 15, 6, 15, 6))
	var hb := HBoxContainer.new()
	hb.add_child(Style.label("COMPTE COURANT", 18, Style.capitales(), Style.TEXTE_2))
	_l_cc = Style.label("", 22, Style.chiffres(), Style.TEXTE)
	_l_cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l_cc.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hb.add_child(_l_cc)
	bandeau.add_child(hb)
	gauche.add_child(bandeau)
	# Au-delà de 9 produits (chapitre 1989 : jusqu'à 13) : grille de 4 colonnes au PC, défilement vertical au
	# téléphone, produits vus seulement (lot 10b, D4) ; jusqu'à 9 : grille 3 × 3 avec silhouettes, comme avant.
	var ordre := ordre_courant()
	var grand := ordre.size() > CARNET_PLEIN
	var colonnes := 4 if grand and not compact else 3
	var grille := GridContainer.new()
	grille.name = "GrilleCarnet"
	grille.columns = colonnes
	grille.add_theme_constant_override("h_separation", 8 if compact else 12)
	grille.add_theme_constant_override("v_separation", 8 if compact else 12)
	for pid in ordre:
		if grand and not Banquier.presente(e, pid):
			continue
		var c := CarteProduit.new()
		c.pid = pid
		c.compacte = compact
		c.touchee.connect(_on_carte)
		grille.add_child(c)
		_cartes[pid] = c
	var largeur_grille := colonnes * (140.0 if compact else 170.0) + (colonnes - 1) * (8.0 if compact else 12.0)
	if grand and compact:
		# Téléphone : la fenêtre garde la hauteur de 3 rangées, le reste défile (nœud « Defilant », glisser du doigt)
		var defile := ScrollContainer.new()
		defile.name = "Defilant"
		defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		defile.custom_minimum_size = Vector2(largeur_grille + 14.0, 3.0 * 116.0 + 2.0 * 8.0)
		defile.add_child(grille)
		gauche.add_child(defile)
		largeur_grille += 14.0
	else:
		gauche.add_child(grille)
	_droite = VBoxContainer.new()
	_droite.add_theme_constant_override("separation", 6 if compact else 10)
	_droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	corps.add_child(_droite)
	_largeur_droite = custom_minimum_size.x - 40.0 - largeur_grille - (18.0 if compact else 28.0)
	# Pied : la simplification historique (A40)
	var pied := Style.label("Simplifié : en %d, le Livret A s'ouvrait à la Caisse d'épargne ou à la Poste ; la banque de la rue regroupe ici tous les guichets." % Noms.annee_depart_chapitre(),16 if compact else 18, Style.ui(), Color(Style.TEXTE_2, 0.85))
	pied.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pied.custom_minimum_size.x = custom_minimum_size.x - 40.0
	pied.visible = not compact   # téléphone : la fenêtre tient dans la hauteur (cibles de 48 dp)
	v.add_child(pied)
	_maj_carnet()
	var depart := id if id != "" else _premier_produit()
	# montant_initial <= -1.5 : fiche seule (consultation, ou Banquier.OUVRIR_FICHE pour un produit sans formulaire d'ordre, N2)
	if id != "" and Banquier.presente(e, id) and montant_initial > -1.5:
		_choisir(depart)
		_afficher_ordre(depart, "a", montant_initial)
	else:
		_choisir(depart)
	_reveler_nouveaux()


## Produits du carnet à la date jouée (lot 12, I3) : l'ordre du chapitre, sans série cachée ; un titre dont la `fin` est passée n'y reste
## que si le joueur le détient (tuile « détenu », VENDRE seul) ; un titre détenu qui n'est plus dans l'ordre du chapitre (1994 et
## après) y est ajouté à la fin. Avant 1994 : exactement l'ordre du chapitre.
func ordre_courant() -> Array:
	var a := e.ab_courant()
	var res: Array = []
	for pid: String in Banquier.ordre_carnet():
		if Produits.cache(pid):
			continue
		if not Produits.achetable(pid, a) and not _detient(pid):
			continue
		res.append(pid)
	var lignes: Array = e.joueur.lignes.keys()
	lignes.append_array((e.joueur.pea.get("lignes", {}) as Dictionary).keys())
	for pid: String in lignes:
		if not res.has(pid) and not Produits.cache(pid) and not Produits.achetable(pid, a) and str(Donnees.produit(pid).get("type", "")) == "action":
			res.append(pid)
	return res


## Le joueur détient ce produit, en compte-titres ou dans son PEA.
func _detient(pid: String) -> bool:
	return Banquier.detenu(e, pid) or (e.joueur.pea.get("lignes", {}) as Dictionary).has(pid)


func _premier_produit() -> String:
	for pid in ordre_courant():
		if Banquier.etat_carte(e, pid) == "nouveau":
			return pid
	for pid in ordre_courant():
		if Banquier.presente(e, pid):
			return pid
	return "livret"


func _reveler_nouveaux() -> void:
	var reveles: Array = e.banque.get("reveles", [])
	var k := 0
	for pid in ordre_courant():
		if Banquier.presente(e, pid) and not reveles.has(pid):
			reveles.append(pid)
			_cartes[pid].call_deferred("reveler", 0.25 + 0.15 * k)
			k += 1
	e.banque["reveles"] = reveles


# =====================================================================
# Carnet
# =====================================================================

func _maj_carnet() -> void:
	var a := e.ab_courant()
	_l_titre.text = "LA BANQUE · " + Dates.texte(a).to_upper()
	_l_decouverts.text = "Produits découverts : %d sur %d" % [_nb_decouverts(), ordre_courant().size()]
	_l_cc.text = Format.entier(e.joueur.cc, a) + " · 0 %"
	_l_projet.text = ligne_projet()
	_l_projet.visible = _l_projet.text != "" and not _ligne_cachee
	if compact and _v_racine != null:
		# Téléphone : la ligne du projet prend une rangée ; les écarts se resserrent pour que la fenêtre tienne dans 648 px
		_v_racine.add_theme_constant_override("separation", 2 if _l_projet.visible else 6)
	_b_messages.text = "HISTORIQUE"
	_jauge.queue_redraw()
	for pid in _cartes:
		var c: CarteProduit = _cartes[pid]
		var info := Banquier.info_produit(pid)
		# Lot 12 (I3) : un titre nommé retiré de la vente (fin passée) disparaît une fois vendu en entier
		c.visible = Produits.achetable(pid, a) or _detient(pid)
		if not c.visible:
			continue
		c.etat = Banquier.etat_carte(e, pid)
		c.nom = Produits.court(pid, a)   # lot 12 (I5) : nom daté (Elf devient TotalFinaElf en 2000)
		c.couleur = couleur_produit(pid)
		c.picto = picto_produit(pid)
		c.indice = str(info.get("indice", ""))
		c.cadenas = false
		c.calendrier = Versements.actif(e, pid)
		# Lot 10b (D5) : la tuile d'une SCPI affiche sa valeur de REVENTE, celle d'un PEA sa valeur ; sinon l'état commun
		if c.etat in ["presente", "nouveau"] and ((info.get("type", "") == "scpi" and Enveloppes.parts(e.joueur) >= 1.0) or (info.get("type", "") == "pea" and Enveloppes.a_pea(e.joueur))):
			c.etat = "detenu"
			if info.get("type", "") == "scpi":
				c.ligne1 = Format.entier(Enveloppes.valeur_scpi(e.joueur, a), a)
				c.ligne2 = "%d part%s" % [int(Enveloppes.parts(e.joueur)), "s" if Enveloppes.parts(e.joueur) >= 2.0 else ""]
			else:
				c.ligne1 = Format.entier(Enveloppes.valeur_pea(e, e.joueur), a)
				c.ligne2 = "enveloppe"
		match c.etat:
			"detenu":
				if info.get("type", "") in ["scpi", "pea"] and c.ligne1 != "":
					c.cadenas = false
					c.choisie = pid == produit
					c.queue_redraw()
					continue
				c.ligne1 = Format.entier(Banquier.valeur(e, pid), a)
				c.ligne2 = _sous_titre(pid)
				c.cadenas = pid == "pel" or (pid == "av" and e.m - int(e.joueur.av["ouvert_m"]) < 72)
			"presente", "nouveau":
				var p := mois_presentation(e, pid)
				c.ligne1 = "présentée en" if p >= 0 else "présentée"
				c.ligne2 = Dates.texte_court(e.ab_de(p)) if p >= 0 else ""
		c.choisie = pid == produit
		c.queue_redraw()


func _nb_decouverts() -> int:
	var n := 0
	for pid: String in ordre_courant():
		if Banquier.presente(e, pid):
			n += 1
	return n


## Couleur de famille du carnet ; la famille que le chapitre ne décrit pas (or, canal) prend celle de Style.CATEGORIES.
static func couleur_produit(pid: String) -> Color:
	var fam := str(Banquier.info_produit(pid).get("famille", "cc"))
	if not (Banquier.donnees().get("familles", {}) as Dictionary).has(fam) and Style.CATEGORIES.has(fam):
		return Style.CATEGORIES[fam]
	return Banquier.couleur(pid)


## Pictogramme de la tuile (icones.txt) : lingot (or), deux courbes (fonds coté), écran et souris (courtage en ligne) ; "" sinon.
static func picto_produit(pid: String) -> String:
	var info := Banquier.info_produit(pid)
	if str(info.get("famille", "")) == "or":
		return "lingot"
	if str(info.get("type", "")) == "canal":
		return "courtage_en_ligne"
	if est_fonds_cote(pid):
		return "tracker"
	return ""


## Fonds négocié en Bourse (type SICAV à courtage) : le tracker CAC 40.
static func est_fonds_cote(pid: String) -> bool:
	var info := Banquier.info_produit(pid)
	return str(info.get("type", "")) == "sicav" and bool(info.get("courtage", false))


## Mois (indice de partie) où le produit a été présenté, -1 si inconnu. Lot 11 (I1) : la présentation est cherchée dans les
## données de TOUS les chapitres (un produit présenté en 1984 n'est plus dans la banque de 1989) et par la liste `produits`
## (une présentation peut en porter plusieurs) ; jamais le mois courant.
static func mois_presentation(e: EtatPartie, pid: String) -> int:
	var presentes: Dictionary = e.banque.get("presentes", {})
	if presentes.has("R_" + pid):
		return int(presentes["R_" + pid])
	var ids: Array = [Banquier.presentation_de(pid)]
	for c: Dictionary in Donnees.chapitres(true):
		var liste: Variant = Donnees.charger_dans(str(c["id"]), "banque").get("presentations", [])
		if liste is Dictionary:
			for id in liste:
				var q: Dictionary = liste[id]
				if (q.get("produits", [q.get("produit", "")]) as Array).has(pid):
					ids.append(str(id))
		elif liste is Array:
			for q: Dictionary in liste:
				if (q.get("produits", [q.get("produit", "")]) as Array).has(pid):
					ids.append(str(q.get("id", "")))
	for id in ids:
		if presentes.has(str(id)):
			return int(presentes[str(id)])
	return -1


func _sous_titre(pid: String) -> String:
	var a := e.ab_courant()
	match pid:
		"livret":
			return Banquier.taux_txt(Marche.taux_livret(a)) + " %"
		"pel":
			return Banquier.texte_taux_pel(e, true)
		"emprunt":
			return Banquier.taux_txt(float(e.joueur.emprunts[0]["taux"])) + " % fixe"
		"av":
			return Banquier.taux_txt(Produits.taux_av(Dates.annee(a))) + " % cette année"
	var pv := e.plus_value_latente(e.joueur, pid)
	return Format.montant(pv, a, false, true)   # signe + / − (pas de ▲ ▼ : absents des polices embarquées)


func _on_carte(pid: String) -> void:
	_choisir(pid)


func _choisir(pid: String) -> void:
	produit = pid
	if Banquier.presente(e, pid):
		Banquier.marquer_vu(e, pid)
		_afficher_fiche(pid)
	else:
		_afficher_silhouette(pid)
	_maj_carnet()


func _vider() -> void:
	for c in _droite.get_children():
		_droite.remove_child(c)
		c.queue_free()


func _texte(t: String, taille: int, police: Font = null, couleur := Style.TEXTE) -> Label:
	var l := Style.label(t, taille, police if police != null else Style.ui(), couleur)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = _largeur_droite
	return l


# =====================================================================
# Fiche d'un produit (13 §2.2)
# =====================================================================

func _afficher_silhouette(pid: String) -> void:
	_vider()
	_droite.add_child(_texte("À DÉCOUVRIR", 20, Style.capitales(), Style.TEXTE_2))
	_droite.add_child(_texte(str(Banquier.info_produit(pid).get("indice", "")), 30, Style.ui_gras()))
	_droite.add_child(_texte(Noms.banquier(e.ab_courant()) + " vous en parlera le moment venu.", 24, Style.ui(), Style.TEXTE_2))


## Relit la fiche du produit (après un ordre PEA / SCPI) et le carnet.
func rafraichir_fiche(pid: String) -> void:
	_afficher_fiche(pid)
	_maj_carnet()


func _afficher_fiche(pid: String) -> void:
	_vider()
	_ligne_projet_en_tete(true)
	var a := e.ab_courant()
	var info := Banquier.info_produit(pid)
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 12)
	var barre := ColorRect.new()
	barre.color = couleur_produit(pid)
	barre.custom_minimum_size = Vector2(8, 40)
	tete.add_child(barre)
	var nom := Style.label(Produits.nom(pid, a), 26 if compact else 30, Style.ui_gras())   # lot 12 (I5) : nom daté
	nom.name = "NomProduit"
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tete.add_child(nom)
	var id_pres := Banquier.presentation_de(pid)
	var p := int(e.banque["presentes"].get(id_pres, -1))
	if p < 0:
		p = mois_presentation(e, pid)
	if p < 0:
		p = e.m
	# Lot 12 : « Relire » seulement si la présentation existe dans les données (un titre présenté en 1984 n'est plus dans la banque de 1994)
	if (Banquier.donnees()["presentations"] as Dictionary).has(id_pres) or id_pres.begins_with("R_"):
		var relire_b := Button.new()
		relire_b.text = "Relire la présentation"
		relire_b.flat = true
		relire_b.custom_minimum_size = Vector2(0, 56)
		relire_b.add_theme_color_override("font_color", Style.ACCENT)
		relire_b.add_theme_font_size_override("font_size", 20)
		relire_b.pressed.connect(func() -> void: relire.emit(id_pres))
		tete.add_child(relire_b)
	_droite.add_child(tete)
	if compact and PanneauEnveloppes.gere(str(info.get("type", ""))):
		# Téléphone (648 px) : PEA, SCPI et PEP vont droit à l'essentiel (la définition et les 4 critères restent au PC)
		PanneauEnveloppes.completer(self, pid, str(info.get("type", "")))
		return
	_droite.add_child(_texte("Présenté par %s en %s. %s" % [Noms.banquier(e.ab_de(p)), Dates.texte(e.ab_de(p)), Noms.definition(info)], 18 if compact else 20, Style.ui(), Style.TEXTE_2))
	# Lot 12 (I3) : la famille « actions individuelles » donne des exemples en sous-texte, jamais un détail par valeur
	var exemples: Array = info.get("exemples", [])
	if not exemples.is_empty():
		var lex := _texte("Par exemple : " + ", ".join(PackedStringArray(exemples)) + "…", 18 if compact else 20, Style.ui(), Style.TEXTE_2)
		lex.name = "Exemples"
		_droite.add_child(lex)
	var vente_seule := not Produits.achetable(pid, a)
	if vente_seule:
		var lvs := _texte("N'est plus proposé à l'achat : vous pouvez seulement le vendre.", 18 if compact else 20, Style.ui_gras(), Style.ALERTE)
		lvs.name = "VenteSeule"
		_droite.add_child(lvs)
	# Les 4 critères et les frais, en valeur absolue (pas de comparaison ici)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 0 if compact else 4)
	var v := Banquier.variables(e)
	var notes := Banquier.notes(pid, Dates.annee(a))
	var mots: Dictionary = info.get("mots", {})
	var est_or := Produits.est_or(pid)
	for c in Banquier.CRITERES:
		if est_or and c[0] == "rendement":
			continue   # lot 12 (I4) : l'or ne rapporte aucun revenu, la fiche n'a pas de critère « revenus »
		g.add_child(Style.label(c[1], 20, Style.ui(), Style.TEXTE_2))
		g.add_child(Pastilles.creer(int(notes.get(c[0], 0)), couleur_produit(pid)))
		g.add_child(Style.label(Format.gabarit(str(mots.get(c[0], "")), v), 20, Style.ui(), Style.TEXTE))
	g.add_child(Style.label("Frais", 20, Style.ui(), Style.TEXTE_2))
	g.add_child(Control.new())
	g.add_child(Style.label(str(info.get("frais", "")), 20, Style.ui_gras(), Style.CUIVRE))
	_droite.add_child(g)
	if int(notes.get("risque", 1)) >= 2 and not est_or:
		_droite.add_child(_texte("* espéré, jamais garanti ; le passé ne prédit rien.", 16, Style.ui(), Style.TEXTE_2))
	_extras_fiche(pid, info, a)
	# Lot 10b (I8) : PEA, SCPI (vente différée) et PEP (message) ont leur propre bas de fiche
	if PanneauEnveloppes.gere(str(info.get("type", ""))):
		PanneauEnveloppes.completer(self, pid, str(info.get("type", "")))
		return
	_droite.add_child(_texte(_vous_avez(pid), 22 if compact else 24, Style.chiffres()))
	var div := texte_dividendes(e, pid)
	if div != "":
		var ld := _texte(div, 20 if compact else 22, Style.chiffres(), Style.GAIN)
		ld.name = "Dividendes"
		_droite.add_child(ld)
	var auto := _ligne_automatique(pid)
	if auto != "":
		_droite.add_child(_texte(auto, 18 if compact else 20, Style.ui_gras(), Style.GEL))
	var boutons := HBoxContainer.new()
	boutons.add_theme_constant_override("separation", 12)
	var libelles := _libelles_modes(pid)
	if not vente_seule:
		var ba := Style.bouton(libelles[0], true, 72 if compact else 80)
		ba.name = "BoutonAcheter"
		ba.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ba.pressed.connect(_afficher_ordre.bind(pid, "a", -1.0))
		boutons.add_child(ba)
	var bb := Style.bouton(libelles[1], vente_seule, 72 if compact else 80)
	bb.name = "BoutonVendre"
	bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bb.disabled = not Banquier.detenu(e, pid)
	bb.pressed.connect(_afficher_ordre.bind(pid, "b", -1.0))
	boutons.add_child(bb)
	# Versement automatique mensuel (11 §8, VP10) : sur chaque produit, même non éligible (la vue explique pourquoi) ; plus rien à programmer sur un titre retiré
	if not vente_seule:
		var bc := Style.bouton("CHAQUE MOIS", false, 72 if compact else 80)
		bc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bc.pressed.connect(_afficher_automatique.bind(pid))
		bc.name = "BoutonChaqueMois"
		boutons.add_child(bc)
	_droite.add_child(boutons)


## Planchers du PEL à l'échelle de la rampe de salaire d'un départ 1977 (Produits.suivre_rampe), en devise de la date (lot 13, recette A1).
## Le texte des données écrit les planchers du plein salaire (« au moins 300 F par mois, 3 600 F par an ») : ils sont remplacés par ceux de la partie (rampe 1977).
func _texte_pel_a_l_echelle(texte: String) -> String:
	var re := RegEx.new()
	re.compile("au moins [^,]+ par mois, [^.]+ par an")
	return re.sub(texte, "au moins %s par mois, %s par an" % [_pel_mensuel_min_txt(), _pel_annuel_min_txt()])


func _pel_mensuel_min_txt() -> String:
	return Format.entier(Versements.minimum("pel", e), e.ab_courant())


func _pel_annuel_min_txt() -> String:
	return Format.entier(Produits.f(Produits.suivre_rampe(float(Versements.params()["pel_min_annuel_F"]), e)), e.ab_courant())


## Lot 12 : éléments propres à la fiche de l'or (taxe forfaitaire à la vente) et du fonds coté (« tracker » : éligibilité au PEA, mention
## pédagogique sous les critères, cadre « hypothèse » si le catalogue en fournit un). Rien pour les autres produits.
func _extras_fiche(pid: String, info: Dictionary, a: int) -> void:
	if pid == "pel":
		var lpl := _texte("Versement minimum du plan : %s par mois, %s par an." % [_pel_mensuel_min_txt(), _pel_annuel_min_txt()], 18 if compact else 20, Style.ui(), Style.TEXTE_2)
		lpl.name = "PlancherPel"
		_droite.add_child(lpl)
		return
	if Produits.est_or(pid):
		var tx := Marche.taxe_metaux(a)
		var lt := _texte("Taxe forfaitaire à la vente : %s %% du prix de vente, même sans gain." % Format.nombre(tx, 0 if absf(tx - roundf(tx)) < 0.005 else 1), 18 if compact else 20, Style.ui_gras(), Style.CUIVRE)
		lt.name = "TaxeOr"
		_droite.add_child(lt)
		return
	if not est_fonds_cote(pid):
		return
	if compact:
		_droite.add_theme_constant_override("separation", 3)   # fiche d'un fonds coté (PEA + mention en plus) : tient dans 648 px sans dépasser
	if bool(e.param_fonds(pid, "pea", false)):
		var lp := _texte("Éligible au PEA", 18 if compact else 20, Style.ui(), Style.TEXTE_2)
		lp.name = "EligiblePea"
		_droite.add_child(lp)
	var hb := HBoxContainer.new()
	hb.name = "MentionPedagogique"
	hb.add_theme_constant_override("separation", 8)
	var q := CadresPixel.icone("point_interrogation", {}, 2)
	q.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hb.add_child(q)
	var lm := Style.label(str(info.get("mention", MENTION_TRACKER)), 18 if compact else 20, Style.ui(), Style.TEXTE)
	lm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lm.custom_minimum_size.x = _largeur_droite - 30.0
	hb.add_child(lm)
	_droite.add_child(hb)
	var hyp: Variant = info.get("hypothese", null)
	if hyp is Dictionary and not compact:   # téléphone (648 px) : la mention seule, le cadre reste dans la présentation
		_droite.add_child(CadreHypothese.new().construire(hyp as Dictionary, compact, _largeur_droite))


## Lot 03 (I6) : ligne des dividendes de la fiche d'une action détenue ; "" pour les autres produits ou une
## action non détenue. Jamais de rendement prévisionnel.
## Vrai si `Banquier` définit la fonction statique « nom » (appel dynamique : elle peut venir d'une branche non fusionnée).
## Montre ou cache la ligne du projet de l'en-tête (sans projet, elle reste cachée) ; écarts resserrés au téléphone.
func _ligne_projet_en_tete(montrer: bool) -> void:
	if _l_projet == null:
		return
	var avant := _l_projet.visible
	_ligne_cachee = not montrer
	_l_projet.visible = montrer and _l_projet.text != ""
	if compact and _v_racine != null:
		_v_racine.add_theme_constant_override("separation", 2 if _l_projet.visible else 6)
	if avant != _l_projet.visible:
		reset_size.call_deferred()   # la fenêtre rapetisse avec son contenu (sinon elle garde la hauteur de la rangée disparue)


## Ligne du guichet (lot 05, P2) : ligne_projet_guichet() du moteur quand un projet est en cours, "" sinon (ou si le moteur ne la fournit pas).
func ligne_projet() -> String:
	if ligne_fab != "":
		return ligne_fab
	if e != null and e.has_method("ligne_projet_guichet"):
		return str(e.call("ligne_projet_guichet"))
	return ""


static func banquier_a(nom: String) -> bool:
	for m: Dictionary in (load("res://scripts/logique/banquier.gd") as GDScript).get_script_method_list():
		if str(m["name"]) == nom:
			return true
	return false


static func texte_dividendes(e: EtatPartie, pid: String) -> String:
	# Lot 04 (I6) : la logique de 03-R fournit le texte (Peugeot sans dividende, etc.) ; repli tant qu'elle n'est pas fusionnée
	if banquier_a("texte_fiche_dividende"):
		return str(load("res://scripts/logique/banquier.gd").call("texte_fiche_dividende", e, pid))
	var mois := e.mois_dividende(pid)
	if mois <= 0 or not Banquier.detenu(e, pid):
		return ""
	var recus := e.dividendes_recus(pid)
	if recus > 0.0:
		return "Dividendes reçus : " + Format.entier(recus, e.ab_courant())
	return "Dividende versé chaque année en " + Dates.MOIS[mois - 1]


func _vous_avez(pid: String) -> String:
	var a := e.ab_courant()
	var w := e.joueur
	if not Banquier.detenu(e, pid):
		return "Vous avez : rien pour l'instant."
	match pid:
		"livret":
			return "Vous avez : %s (plafond %s)." % [Format.montant(w.livret, a), Format.montant(Marche.plafond_livret(a), a)]
		"pel":
			return "Vous avez : %s à %s · %s par mois · 4 ans en %s." % [Format.montant(w.valeur_pel(), a), Banquier.texte_taux_pel(e),
				Format.entier(float(w.pel["mensuel"]), a), Dates.texte(e.ab_de(int(w.pel["ouvert_m"]) + 48))]
		"emprunt":
			var t: Array = []
			for tr in w.emprunts:
				t.append("%s à %s %%" % [Format.montant(float(tr["nominal"]), a), Banquier.taux_txt(float(tr["taux"]))])
			return "Vous avez prêté : " + ", ".join(PackedStringArray(t)) + "."
		"av":
			var d := Produits.devis_rachat_av(e, w, 0.0, true)
			return "Vous avez : %s · sans impôt sur les gains à partir de %s." % [Format.montant(w.valeur_av(), a), Dates.texte(int(d["exoneration_ab"]))]
	var q := w.qte(pid)
	var pr := e.produit(pid)
	var quantite := ("%d actions" % int(round(q))) if pr.get("type", "") == "action" else ("%s parts" % Format.nombre(q, 2))
	if Produits.est_or(pid):   # lot 12 (I4) : la série de l'or est un prix par once
		quantite = "%s once%s" % [Format.nombre(q, 2), "s" if q >= 2.0 else ""]
	return "Vous avez : %s = %s (%s)." % [quantite, Format.montant(e.valeur_ligne(w, pid), a), Format.montant(e.plus_value_latente(w, pid), a, false, true)]


## État du versement automatique en une ligne (VP11), "" s'il n'y en a pas.
func _ligne_automatique(pid: String) -> String:
	var a := e.ab_courant()
	var p := Versements.plan(e, pid)
	if p.is_empty():
		return ""
	var t := "Chaque mois, automatiquement : %s" % Format.entier(float(p["montant"]), a)
	match str(p.get("suspendu", "")):
		"refus":
			t += " · suspendu (compte insuffisant)"
		"plafond":
			t += " · suspendu (Livret A plein)"
	return t


# =====================================================================
# Versement automatique mensuel (11 §8, VP10) : réglage dans la colonne de droite
# =====================================================================

func _afficher_automatique(pid: String, textes: Array = []) -> void:
	produit = pid
	_vider()
	var a := e.ab_courant()
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 12)
	var retour := Button.new()
	retour.text = "‹ Fiche"
	retour.custom_minimum_size = Vector2(120, 56)
	retour.add_theme_font_size_override("font_size", 20)
	retour.pressed.connect(_afficher_fiche.bind(pid))
	tete.add_child(retour)
	var nom := Style.label(Produits.nom(pid, a), 24 if compact else 28, Style.ui_gras())
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tete.add_child(nom)
	_droite.add_child(tete)
	_droite.add_child(_texte("VERSEMENT AUTOMATIQUE · LE 1ER DU MOIS, JUSTE APRÈS LA PAYE", 18 if compact else 20, Style.capitales(), Style.GEL))
	if not Versements.reglable(pid):
		_droite.add_child(_texte(Versements.texte_non_eligible(pid), 22 if compact else 24, Style.ui(), Style.TEXTE))
		return
	if pid == "pel" and e.joueur.pel.is_empty():
		_droite.add_child(_texte("Le versement mensuel du PEL se choisit à son ouverture (au moins %s par mois, %s par an)." % [_pel_mensuel_min_txt(), _pel_annuel_min_txt()], 22 if compact else 24, Style.ui(), Style.TEXTE))
		return
	var p := Versements.plan(e, pid)
	var etat_txt := "Aucun versement automatique pour l'instant."
	if not p.is_empty():
		etat_txt = _ligne_automatique(pid) + "."
	_droite.add_child(_texte(etat_txt, 22 if compact else 24, Style.chiffres(), Style.TEXTE))
	if pid == "pel":
		_droite.add_child(_texte(_texte_pel_a_l_echelle(Versements.texte_non_eligible("pel")), 18 if compact else 20, Style.ui(), Style.TEXTE_2))
	# Montants proposés (VP10) : un toucher programme ou modifie le plan, effet le mois suivant
	var lp := HBoxContainer.new()
	lp.add_theme_constant_override("separation", 8)
	var gp := ButtonGroup.new()
	for v in Versements.montants(pid, e):
		var b := Button.new()
		b.text = Format.entier(float(v), a)
		b.toggle_mode = true
		b.button_group = gp
		b.theme_type_variation = "BoutonBascule"
		b.custom_minimum_size = Vector2(0, 64 if compact else 72)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_pressed_no_signal(not p.is_empty() and absf(float(p["montant"]) - float(v)) < 0.01)
		b.pressed.connect(_regler_automatique.bind(pid, float(v)))
		lp.add_child(b)
	_droite.add_child(lp)
	var fp := Versements.frais_pct(pid)
	if fp > 0.0:
		_droite.add_child(_texte("Frais d'entrée : %s %% sur chaque versement." % Format.nombre(fp, 0), 18 if compact else 20, Style.ui_gras(), Style.CUIVRE))
	if pid != "pel" and not p.is_empty():
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		if str(p.get("suspendu", "")) != "":
			var re := Style.bouton("RÉACTIVER", true, 64 if compact else 72)
			re.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			re.pressed.connect(_reactiver_automatique.bind(pid))
			hb.add_child(re)
		var ar := Style.bouton("ARRÊTER", false, 64 if compact else 72)
		ar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ar.pressed.connect(_arreter_automatique.bind(pid))
		hb.add_child(ar)
		_droite.add_child(hb)
	for t in textes:
		_droite.add_child(_texte("« %s »" % str(t), 18 if compact else 20, Style.ui(), Style.TEXTE))
	if textes.is_empty() and pid == "pel":
		_droite.add_child(_texte("Effet le mois suivant. Si le compte ne suffit pas, le versement est reporté. À chaque anniversaire, le PEL doit avoir reçu %s dans l'année : le manque est prélevé si le compte le permet, sinon le plan est clos." % _pel_annuel_min_txt(), 16 if compact else 18, Style.ui(), Style.TEXTE_2))
	elif textes.is_empty():
		_droite.add_child(_texte("Effet le mois suivant. Jamais de découvert : si le compte ne suffit pas, le versement n'est pas fait (suspendu après 3 refus de suite)." + (" " + str(Versements.params()["simplifie_sicav"]) if pid == "sicav" else ""), 16 if compact else 18, Style.ui(), Style.TEXTE_2))
	_maj_carnet()


func _regler_automatique(pid: String, v: float) -> void:
	var r := Partie.programmer_versement(pid, v)
	if not r.get("ok", false):
		_afficher_automatique(pid, [str(r.get("msg", ""))])
		return
	_afficher_automatique(pid, r.get("textes", []))


func _arreter_automatique(pid: String) -> void:
	Partie.arreter_versement(pid)
	_afficher_automatique(pid)


func _reactiver_automatique(pid: String) -> void:
	var r := Partie.reactiver_versement(pid)
	_afficher_automatique(pid, [] if r.get("ok", false) else [str(r.get("msg", ""))])


func _libelles_modes(pid: String) -> Array:
	match Banquier.info_produit(pid).get("type", ""):
		"livret":
			return ["DÉPOSER", "RETIRER"]
		"pel":
			return ["VERSER" if not e.joueur.pel.is_empty() else "OUVRIR UN PEL", "CLÔTURER"]
		"emprunt":
			return ["PRÊTER", "REVENDRE"]
		"av":
			return ["VERSER", "RETIRER"]
	return ["ACHETER", "VENDRE"]


func _type() -> String:
	return str(Banquier.info_produit(produit).get("type", ""))


# =====================================================================
# Formulaire d'ordre (04 §3.4, repris de l'ancien marché)
# =====================================================================

func _afficher_ordre(pid: String, m: String, montant_initial := -1.0) -> void:
	produit = pid
	var a := e.ab_courant()
	var vente_seule := not Produits.achetable(pid, a)   # lot 12 (I3) : titre retiré de la vente (fin passée) : on ne peut que le vendre
	if vente_seule:
		m = "b"
	mode = m
	_vider()
	_ligne_canal = null
	_boutons_canal = {}
	_canal = ""
	_ligne_projet_en_tete(false)   # le formulaire a sa propre ligne (PC) ; au téléphone il occupe les 648 px : la ligne reste dans la fiche et le carnet
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 12)
	var retour := Button.new()
	retour.text = "‹ Fiche"
	retour.custom_minimum_size = Vector2(120, 56)
	retour.add_theme_font_size_override("font_size", 20)
	retour.pressed.connect(_afficher_fiche.bind(pid))
	tete.add_child(retour)
	var nom := Style.label(Produits.nom(pid, a), 24 if compact else 28, Style.ui_gras())
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tete.add_child(nom)
	tete.add_child(_info_prix(a))
	_droite.add_child(tete)
	if not compact and ligne_projet() != "":
		var lpo := Style.label(ligne_projet(), 20, Style.ui_gras(), Style.ACCENT)
		lpo.name = "LigneProjetOrdre"
		_droite.add_child(lpo)
	var libelles := _libelles_modes(pid)
	var modes := HBoxContainer.new()
	modes.add_theme_constant_override("separation", 8)
	var gm := ButtonGroup.new()
	_b_mode_a = _bouton_mode(gm, libelles[0], "a")
	_b_mode_b = _bouton_mode(gm, libelles[1], "b")
	_b_mode_b.disabled = not Banquier.detenu(e, pid)
	_b_mode_a.visible = not vente_seule
	modes.add_child(_b_mode_a)
	modes.add_child(_b_mode_b)
	if compact:
		# Téléphone (lot_px2 §9.1 C4) : « ‹ Fiche », ACHETER et VENDRE sur une ligne ; le nom reste lisible
		# sur la carte choisie du carnet et le prix dans le récapitulatif : la fenêtre tient dans 648 px.
		for n in tete.get_children():
			if n is Label:
				n.visible = false
		modes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tete.add_child(modes)
	else:
		_droite.add_child(modes)
	_b_mode_a.set_pressed_no_signal(m == "a")
	_b_mode_b.set_pressed_no_signal(m == "b")
	var cloture := _type() == "pel" and m == "b"
	var lm := HBoxContainer.new()
	lm.add_child(Style.label("MONTANT", 20, Style.capitales(), Style.TEXTE_2))
	_l_montant = Style.label("", 40 if not compact else 34, Style.chiffres())
	_l_montant.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_l_montant.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lm.add_child(_l_montant)
	_ligne_montant = lm
	_droite.add_child(lm)
	_slider = HSlider.new()
	_slider.custom_minimum_size = Vector2(0, 44)
	_slider.step = 0.0
	_slider.value_changed.connect(_on_slider)
	_droite.add_child(_slider)
	var rapides := HBoxContainer.new()
	rapides.add_theme_constant_override("separation", 8)
	for k in [[0.10, "10 %"], [0.25, "25 %"], [0.5, "50 %"], [1.0, "Tout"]]:
		var r := Button.new()
		r.text = k[1]
		r.custom_minimum_size = Vector2(0, 60 if compact else 72)
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.pressed.connect(_part.bind(float(k[0])))
		rapides.add_child(r)
	_droite.add_child(rapides)
	if compact:
		# Téléphone : montant et parts rapides sur une seule ligne (la fenêtre tient dans 720 px)
		_droite.remove_child(rapides)
		lm.get_child(0).visible = false
		_l_montant.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_l_montant.custom_minimum_size.x = 240
		rapides.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lm.add_theme_constant_override("separation", 12)
		lm.add_child(rapides)
	lm.visible = not cloture
	_slider.visible = not cloture
	rapides.visible = not cloture
	# PEL : versement mensuel choisi à l'ouverture
	if _type() == "pel" and m == "a" and e.joueur.pel.is_empty():
		var lp := HBoxContainer.new()
		lp.add_theme_constant_override("separation", 8)
		lp.add_child(Style.label("PUIS PAR MOIS", 18, Style.capitales(), Style.TEXTE_2))
		var gp := ButtonGroup.new()
		var choix_mens: Array = Produits.params()["pel"]["mensuels_F"]
		_mensuel = Produits.f(Produits.suivre_rampe(float(choix_mens[1]), e))   # lot 13 : rampe de salaire d'un départ 1977
		for mf in choix_mens:
			var b := Button.new()
			var mens_v := Produits.f(Produits.suivre_rampe(float(mf), e))
			b.text = Format.montant(mens_v, a)
			b.toggle_mode = true
			b.button_group = gp
			b.theme_type_variation = "BoutonBascule"
			b.custom_minimum_size = Vector2(0, 56)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.set_pressed_no_signal(absf(mens_v - _mensuel) < 0.01)
			b.pressed.connect(_choisir_mensuel.bind(mens_v))
			lp.add_child(b)
		_droite.add_child(lp)
	# Lot 12 (I1) : choix du canal de frais (EN AGENCE / EN LIGNE) quand le courtage en ligne est ouvert, pour une action ou un fonds coté
	if _a_canal():
		_canal = _canal_initial()
		_construire_canal(a)
		_droite.add_child(_ligne_canal)
	_recap = GridContainer.new()
	_recap.columns = 2
	_recap.add_theme_constant_override("v_separation", 0)
	_droite.add_child(_recap)
	_bande_frais = PanelContainer.new()
	_bande_frais.add_theme_stylebox_override("panel", Style.pastille(Style.CUIVRE, 12, 6))
	_bande_frais.visible = false
	_droite.add_child(_bande_frais)
	_l_alerte = _texte("", 18 if compact else 20, Style.ui_gras(), Style.ALERTE)
	_droite.add_child(_l_alerte)
	_b_ok = Style.bouton("", true, 72 if compact else 80)
	_b_ok.pressed.connect(_confirmer)
	_droite.add_child(_b_ok)
	var maxi := _maximum()
	_slider.max_value = maxf(0.01, maxi)
	var v0 := montant_initial if montant_initial >= 0.0 else maxi * 0.25
	_regler_montant(minf(v0, maxi))
	_maj_carnet()


# =====================================================================
# Canal de frais (lot 12, I1, docs/52 §3)
# =====================================================================

## Le sélecteur existe si le courtage en ligne est ouvert (`canaux_ouverts()`) et si le produit paie un courtage : une action, un fonds coté.
func _a_canal() -> bool:
	if e.canaux_ouverts().size() <= 1:
		return false
	var pr := e.produit(produit)
	return _type() == "action" or (_type() == "sicav" and bool(e.param_fonds(produit, "courtage", false)) and not pr.is_empty())


## Canal choisi à passer au moteur : "" tant qu'aucun sélecteur n'est affiché (comportement d'avant 1998, identique).
func _canal_arg() -> String:
	return _canal if is_instance_valid(_ligne_canal) else ""


## Défaut : celui du dernier ordre de la partie s'il est encore ouvert, sinon `canal_defaut()` (aucun canal n'est mis en avant).
func _canal_initial() -> String:
	if _dernier_pour != e.get_instance_id():
		_dernier_canal = ""
		_dernier_pour = e.get_instance_id()
	if _dernier_canal != "" and e.canaux_ouverts().has(_dernier_canal):
		return _dernier_canal
	return e.canal_defaut()


func _construire_canal(a: int) -> void:
	_ligne_canal = HBoxContainer.new()
	_ligne_canal.name = "CanalFrais"
	_ligne_canal.add_theme_constant_override("separation", 10)
	var groupe := ButtonGroup.new()
	for c: String in [Frais.RESEAU, Frais.EN_LIGNE]:
		var b := Button.new()
		b.name = "Canal_" + c
		b.toggle_mode = true
		b.button_group = groupe
		b.theme_type_variation = "BoutonBascule"
		b.custom_minimum_size = Vector2(0, 60 if compact else 104)   # 88 dans la maquette : trois lignes Atkinson 20 / 24 / 20 + bordures ne tiennent qu'à 104
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.set_meta("cible", true)
		# Contenu : titre en petites capitales, « Frais : … » en cuivre, sous-ligne (téléphone : une seule ligne, sans sous-ligne)
		var contenu: BoxContainer = HBoxContainer.new() if compact else VBoxContainer.new()
		contenu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		contenu.alignment = BoxContainer.ALIGNMENT_CENTER
		contenu.mouse_filter = Control.MOUSE_FILTER_IGNORE
		contenu.add_theme_constant_override("separation", 10 if compact else 0)
		var titre := Style.label(str(NOM_CANAL[c]), 20 if compact else 20, Style.ui_gras() if compact else Style.petites_capitales(), Style.TEXTE)
		var frais := Style.label("", 22 if compact else 24, Style.ui_gras(), Style.CUIVRE)
		for l: Label in [titre, frais]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			contenu.add_child(l)
		var sous: Label = null
		if not compact:
			sous = Style.label(str(SOUS_CANAL[c]), 20, Style.ui(), Style.TEXTE_2)
			sous.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sous.mouse_filter = Control.MOUSE_FILTER_IGNORE
			contenu.add_child(sous)
		b.add_child(contenu)
		b.pressed.connect(_choisir_canal.bind(c))
		_ligne_canal.add_child(b)
		_boutons_canal[c] = {"bouton": b, "titre": titre, "frais": frais, "sous": sous}
	_maj_canal(a)


func _choisir_canal(c: String) -> void:
	_canal = c
	_rafraichir()


## Frais du devis courant pour chaque canal (écart lisible d'un coup d'œil, sans « économisez ») ; le bouton choisi passe en nuit sur ambre.
func _maj_canal(a: int) -> void:
	if not is_instance_valid(_ligne_canal):
		return
	var achat := mode == "a"
	var tout := montant >= _detenu() - 0.01
	for c: String in _boutons_canal:
		var d: Dictionary = _boutons_canal[c]
		var f := -1.0
		if achat:
			var dq := e.devis_achat(produit, montant, c)
			f = float(dq["frais"]) if dq["ok"] else e.devis_frais(produit, montant, c)
		else:
			var dv := e.devis_vente(e.joueur, produit, montant, tout, c)
			f = float(dv["frais"]) if dv["ok"] else e.devis_frais(produit, montant, c)
		var choisi := c == _canal
		var b: Button = d["bouton"]
		b.set_pressed_no_signal(choisi)
		var somme := Format.montant(f, a, true) if f > 0.0 else "–"
		(d["frais"] as Label).text = ("· " + somme) if compact else ("Frais : " + somme)   # téléphone : « EN AGENCE · 24 F » sur une ligne
		var encre := Style.ENCRE_ACCENT
		(d["titre"] as Label).add_theme_color_override("font_color", encre if choisi else Style.TEXTE)
		(d["frais"] as Label).add_theme_color_override("font_color", encre if choisi else Style.CUIVRE)
		if d["sous"] != null:
			(d["sous"] as Label).add_theme_color_override("font_color", encre if choisi else Style.TEXTE_2)


func _choisir_mensuel(v: float) -> void:
	_mensuel = v
	_rafraichir()


func _info_prix(a: int) -> Label:
	var t := ""
	match _type():
		"livret":
			t = "%s %% · plafond %s" % [Banquier.taux_txt(Marche.taux_livret(a)), Format.montant(Marche.plafond_livret(a), a)]
		"pel":
			t = Banquier.texte_taux_pel(e)
		"emprunt":
			t = "%s %% sur 10 ans" % Banquier.taux_txt(Produits.taux_emprunt(Dates.annee(a)))
		"av":
			t = "%s %% l'an dernier" % Banquier.taux_txt(Produits.taux_av(Dates.annee(a) - 1))
		_:
			var p := e.cours(produit)
			var p0 := e.cours(produit, e.m - 1)
			# N2 : sans cours du jour (produit sans série de prix), aucun prix affiché ; un cours réel passe toujours
			if not (is_nan(p) or is_inf(p)):
				t = Format.montant(p, a, true) + (" l'action" if _type() == "action" else (" l'once" if Produits.est_or(produit) else " la part"))
				if e.en_offre(produit):
					t += " · offre publique"
				elif not is_nan(p0) and p0 > 0.0:
					t += " · " + Format.pct(p / p0 - 1.0) + " ce mois"
	var l := Style.label(t, 20, Style.chiffres(), Style.TEXTE_2)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l


func _bouton_mode(groupe: ButtonGroup, texte: String, m: String) -> Button:
	var o := Button.new()
	o.text = texte
	o.toggle_mode = true
	o.button_group = groupe
	o.theme_type_variation = "BoutonBascule"
	o.custom_minimum_size = Vector2(0, 60 if compact else 72)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.pressed.connect(func() -> void: _afficher_ordre(produit, m, -1.0))
	return o


func _detenu() -> float:
	match _type():
		"livret":
			return e.joueur.livret
		"pel":
			return e.joueur.valeur_pel()
		"emprunt":
			return e.joueur.valeur_emprunts()
		"av":
			return e.joueur.valeur_av() + float(e.joueur.av.get("courus", 0.0))
	return e.valeur_ligne(e.joueur, produit)


func _maximum() -> float:
	if mode == "b":
		return _detenu()
	if _type() == "livret":
		return maxf(0.0, minf(e.joueur.cc, e.place_livret(e.joueur)))
	return maxf(0.0, e.joueur.cc)


func _part(k: float) -> void:
	_regler_montant(_maximum() * k)


func _on_slider(v: float) -> void:
	if not _maj_en_cours:
		_regler_montant(v)


## Arrondi à 10 F près (sauf « Tout ») ; actions : montant calé sur ce qui est réellement investi.
func _regler_montant(v: float) -> void:
	var maxi := _maximum()
	var f := v * Format.TAUX_EURO
	if v < maxi - 0.01:
		f = floor(f / 10.0) * 10.0
	montant = minf(maxi, f / Format.TAUX_EURO)
	if _type() == "action":
		if mode == "a":
			var d := e.devis_achat(produit, montant, _canal_arg())
			if d["ok"]:
				montant = minf(maxi, float(d["total"]))
		else:
			var dv := e.devis_vente(e.joueur, produit, montant, montant >= _detenu() - 0.01, _canal_arg())
			if dv["ok"]:
				montant = minf(maxi, float(dv["brut"]))
	_maj_en_cours = true
	_slider.value = montant
	_maj_en_cours = false
	_rafraichir()


func _ligne(titre: String, valeur: String, couleur := Style.TEXTE) -> void:
	var t := Style.label(titre, 20 if compact else 22, Style.ui(), Style.TEXTE_2)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recap.add_child(t)
	var v := Style.label(valeur, 20 if compact else 22, Style.chiffres(), couleur)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_recap.add_child(v)


func _rafraichir() -> void:
	var a := e.ab_courant()
	_l_montant.text = Format.montant(montant, a)
	for c in _recap.get_children():
		_recap.remove_child(c)
		c.queue_free()
	for c in _bande_frais.get_children():
		_bande_frais.remove_child(c)
		c.queue_free()
	_bande_frais.visible = false
	_l_alerte.text = ""
	_l_alerte.add_theme_color_override("font_color", Style.ALERTE)
	var ok := montant > 0.005
	var texte_ok := ""
	var reste := e.joueur.cc
	var achat := mode == "a"
	match _type():
		"livret":
			if achat:
				reste -= montant
				_ligne("Sans frais ni impôt", "")
				texte_ok = "DÉPOSER " + Format.montant(montant, a)
			else:
				reste += montant
				texte_ok = "RETIRER " + Format.montant(montant, a)
		"pel":
			if achat:
				_ligne("Taux garanti", Banquier.texte_taux_pel(e))
				if e.joueur.pel.is_empty():
					_ligne("Puis chaque mois, automatiquement", Format.montant(_mensuel, a))
					ok = ok and montant >= Versements.minimum("pel", e) - 0.005
					texte_ok = "OUVRIR AVEC " + Format.montant(montant, a)
				else:
					texte_ok = "VERSER " + Format.montant(montant, a)
				reste -= montant
				_l_alerte.text = "Bloqué : un retrait ferme le plan ; avant 4 ans, la prime de l'État est perdue."
			else:
				var d := Produits.devis_cloture_pel(e, e.joueur)
				ok = d["ok"]
				if ok:
					_ligne("Vous récupérez", Format.montant(d["recu"], a))
					if d["anticipee"]:
						_ligne("Intérêts perdus (avant 4 ans)", Format.MOINS + Format.montant(d["penalite"], a), Style.ALERTE)
						_l_alerte.text = "Le plan aura 4 ans en %s : avant, il est clos au taux réduit, sans la prime." % Dates.texte(int(d["echeance_ab"]))
					reste += float(d["recu"])
					texte_ok = "CLÔTURER LE PEL"
		"emprunt":
			if achat:
				var te := Produits.taux_emprunt(Dates.annee(a))
				_ligne("Taux fixe pendant 10 ans", Banquier.taux_txt(te) + " %")
				_ligne("Coupon chaque année, après 16 % d'impôt", Format.montant(montant * te / 100.0 * 0.84, a))
				reste -= montant
				texte_ok = "PRÊTER " + Format.montant(montant, a)
			else:
				var dv := Produits.devis_vente_emprunt(e, e.joueur, montant, montant >= _detenu() - 0.01)
				ok = dv["ok"]
				if ok:
					_ligne("Revendu au prix d'achat", Format.montant(dv["nominal"], a))
					_ligne("Intérêts courus, après impôt", Format.montant(float(dv["couru"]) - float(dv["impot"]), a, false, true))
					reste += float(dv["recu"])
					texte_ok = "REVENDRE POUR " + Format.montant(dv["recu"], a)
		"av":
			if achat:
				var fr := montant * float(Produits.params()["av"]["entree"]) / 100.0
				_ligne("Frais d'entrée (4 %)", Format.montant(fr, a, true), Style.CUIVRE)
				_ligne("Placé sur le contrat", Format.montant(montant - fr, a))
				reste -= montant
				texte_ok = "VERSER " + Format.montant(montant, a)
			else:
				var dr := Produits.devis_rachat_av(e, e.joueur, montant, montant >= _detenu() - 0.01)
				ok = dr["ok"]
				if ok:
					_ligne("Dont gains", Format.montant(dr["gains"], a))
					_ligne("Impôt sur les gains (%s %%)" % Format.nombre(dr["taux"], 0), Format.MOINS + Format.montant(dr["impot"], a))
					_l_alerte.text = "Impôt sur les gains retirés : %s %% (contrat de %s). 0 %% à partir de %s." % [Format.nombre(dr["taux"], 0), Dates.duree(int(dr["age"])), Dates.texte(int(dr["exoneration_ab"]))]
					reste += float(dr["recu"])
					texte_ok = "RETIRER POUR " + Format.montant(dr["recu"], a)
		_:
			if achat:
				var d := e.devis_achat(produit, montant, _canal_arg())
				if d["ok"]:
					var avec_canal := is_instance_valid(_ligne_canal)   # lot 12 (I1) : les frais sont alors lus dans le bouton du canal choisi
					if _type() == "action":
						_ligne("%d actions × %s" % [int(d["qte"]), Format.montant(d["prix"], a, true)], Format.montant(d["brut"], a))
						if not avec_canal:
							_ligne("Frais de courtage" if not d.get("offre", false) else "Sans courtage (offre publique)", Format.montant(d["frais"], a, true), Style.CUIVRE)
						_avertir_frais(float(d["frais"]), float(d["total"]), a)
					elif Produits.est_or(produit):
						_ligne("Placé en or", Format.montant(d["brut"], a))
						_ligne("Frais d'entrée (%s %%)" % _pct_txt(float(e.param_fonds(produit, "entree", 0.0))), Format.montant(d["frais"], a, true), Style.CUIVRE)
					elif est_fonds_cote(produit):
						_ligne("Placé dans le fonds", Format.montant(d["brut"], a))
						if not avec_canal:
							_ligne("Frais de courtage", Format.montant(d["frais"], a, true), Style.CUIVRE)
					else:
						_ligne("Placé dans la SICAV", Format.montant(d["brut"], a))
						_ligne("Frais d'entrée (%s %%)" % _pct_txt(float(e.param_fonds(produit, "entree", float(e.regles["sicav"]["entree"])))), Format.montant(d["frais"], a, true), Style.CUIVRE)
					reste -= float(d["total"])
					texte_ok = "ACHETER POUR " + Format.montant(d["total"], a)
				else:
					ok = false
					_ligne(str(d["msg"]) if montant > 0.005 else "Choisissez un montant.", "")
					texte_ok = "ACHETER"
			else:
				var dv := e.devis_vente(e.joueur, produit, montant, montant >= _detenu() - 0.01, _canal_arg())
				if dv["ok"]:
					_ligne("Vous vendez", Format.montant(dv["brut"], a))
					if float(dv["frais"]) > 0.0 and not is_instance_valid(_ligne_canal):
						_ligne("Frais de courtage", Format.MOINS + Format.montant(dv["frais"], a, true), Style.CUIVRE)
					_ligne("Plus-value", Format.montant(dv["pv"], a, false, true), Style.GAIN if float(dv["pv"]) >= 0.0 else Style.PERTE)
					if Produits.est_or(produit):   # lot 12 (I4) : taxe forfaitaire sur le prix de vente, due même sans gain
						_ligne("Taxe forfaitaire sur le prix (%s %%)" % _pct_txt(float(dv["taux"])), Format.MOINS + Format.montant(dv["impot"], a))
					else:
						_ligne("Impôt sur la plus-value (%s %%)" % Format.nombre(dv["taux"], 0), Format.MOINS + Format.montant(dv["impot"], a))
					texte_ok = "VENDRE POUR " + Format.montant(dv["recu"], a)
					reste += float(dv["recu"])
				else:
					ok = false
					texte_ok = "VENDRE"
	_ligne("Reste sur le compte", Format.montant(reste, a))
	# Garde-fou non bloquant : coussin sous 3 mois
	var dep := float(e.depenses()["total"])
	var livret_apres := e.joueur.livret
	if _type() == "livret":
		livret_apres += montant if achat else -montant
	var coussin := (maxf(0.0, reste) + livret_apres) / dep
	if ok and achat and coussin < 3.0 and _l_alerte.text == "":
		_l_alerte.text = "Attention : votre coussin de sécurité passerait à %s mois de dépenses." % Format.nombre(coussin, 1)
	_b_ok.text = texte_ok
	_b_ok.disabled = not ok
	_maj_canal(a)


## 7 ou 7,5 : un pourcentage sans décimale inutile.
static func _pct_txt(x: float) -> String:
	return Format.nombre(x, 0 if absf(x - roundf(x)) < 0.005 else 1)


## Avertissement F03 (13 §3.4) : un ordre d'actions dont les frais dépassent 2 % du montant.
func _avertir_frais(frais: float, total: float, a: int) -> void:
	if total <= 0.0 or frais / total <= float(Banquier.donnees()["frais_pedagogie"]["seuil_alerte"]):
		return
	var part := frais / total
	var hausse := (1.0 + part) / (1.0 - part) - 1.0
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var l := Style.label("Petit ordre, gros frais : %s, soit %s. L'action devra monter d'environ %s avant de vous rapporter 1 F." % [
		Format.montant(frais, a, true), Format.pct(part, 1).trim_prefix("+"), Format.pct(hausse, 1).trim_prefix("+")], 18, Style.ui_gras(), Style.CUIVRE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = _largeur_droite - 260.0
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var seuil: float = float(Marche.frais(a)["min"]) / float(Banquier.donnees()["frais_pedagogie"]["seuil_alerte"])
	if e.joueur.cc >= float(seuil):
		var g := Button.new()
		g.text = "Grouper : " + Format.montant(float(seuil), a)
		g.custom_minimum_size = Vector2(220, 56)
		g.add_theme_font_size_override("font_size", 18)
		g.pressed.connect(_regler_montant.bind(float(seuil)))
		h.add_child(g)
	_bande_frais.add_child(h)
	_bande_frais.visible = true


func _confirmer() -> void:
	var r: Dictionary
	var achat := mode == "a"
	var tout := montant >= _detenu() - 0.01
	var frais := 0.0
	var type := _type()
	match type:
		"livret":
			r = Partie.deposer_livret(montant) if achat else Partie.retirer_livret(montant)
		"pel":
			if achat:
				r = Partie.ouvrir_pel(montant, _mensuel) if e.joueur.pel.is_empty() else Partie.verser_pel(montant)
			else:
				r = Partie.cloturer_pel()
		"emprunt":
			r = Partie.acheter_emprunt(montant) if achat else Partie.vendre_emprunt(montant, tout)
		"av":
			r = Partie.verser_av(montant) if achat else Partie.racheter_av(montant, tout)
			if achat:
				frais = float(r.get("frais", 0.0))
		_:
			r = Partie.acheter(produit, montant, "", _canal_arg()) if achat else Partie.vendre(produit, montant, tout, "", _canal_arg())
			frais = float(r.get("frais", 0.0))
	if not r.get("ok", false):
		Juice.secouer(0.15)
		var x0 := _ligne_montant.position.x
		var t := _ligne_montant.create_tween()
		for k in 4:
			t.tween_property(_ligne_montant, "position:x", x0 + (10.0 if k % 2 == 0 else -10.0), 0.04)
		t.tween_property(_ligne_montant, "position:x", x0, 0.04)
		_l_alerte.text = str(r.get("msg", "Ordre refusé."))
		_l_alerte.add_theme_color_override("font_color", Style.PERTE)
		return
	if is_instance_valid(_ligne_canal):
		_dernier_canal = _canal   # lot 12 (I1) : le prochain ordre propose d'abord ce canal
	ordre_passe.emit(_b_ok.get_global_rect().get_center(), montant, achat, frais)
	var texte_fait := "C'EST FAIT !"
	if type in ["sicav", "action"]:
		texte_fait = "ACHETÉ !" if achat else "VENDU !"
	var vert := Style.boite(Style.GAIN, 16, 28, 14)
	_b_ok.add_theme_stylebox_override("normal", vert)
	_b_ok.add_theme_stylebox_override("disabled", vert)
	_b_ok.add_theme_stylebox_override("hover", vert)
	_b_ok.text = texte_fait
	_b_ok.disabled = true
	Juice.pop(_b_ok)
	_maj_carnet()
	# Première souscription d'un produit avec frais : la confirmation s'agrandit (F01)
	if achat and frais > 0.0 and type in ["sicav", "action", "av"] and not Produits.est_or(produit) and not est_fonds_cote(produit) and not bool(e.banque.get("f01_vu", false)):   # lot 12 : l'encart compare des fonds à frais annuels, pas l'or ni un fonds coté
		e.banque["f01_vu"] = true
		var montant_total := float(r.get("total", r.get("montant", montant)))
		var t2 := create_tween()
		t2.tween_interval(0.7)
		t2.tween_callback(_afficher_f01.bind(type, montant_total, frais))
		return
	var t3 := create_tween()
	t3.tween_interval(1.1)
	t3.tween_callback(_afficher_fiche.bind(produit))


# =====================================================================
# Encart des frais (F01, 13 §3.3)
# =====================================================================

func _afficher_f01(type: String, montant_total: float, frais: float) -> void:
	_vider()
	var a := e.ab_courant()
	var nom := Produits.nom(produit, a)
	var tete := HBoxContainer.new()
	var l1 := Style.label("C'EST FAIT : %s · %s" % [Format.montant(montant_total, a), nom], 20 if compact else 22, Style.ui_gras(), Style.GAIN)
	l1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tete.add_child(l1)
	tete.add_child(Style.label("Frais payés tout de suite : " + Format.montant(frais, a, true), 20 if compact else 22, Style.chiffres(), Style.CUIVRE))
	_droite.add_child(tete)
	var phrase := "« Un mot sur les frais, dont on parle trop peu. Voici vos %s dans 20 ans, si le placement rapportait 7 %% par an avant frais (une hypothèse, pas une promesse). »" % Format.entier(montant_total, a)
	_droite.add_child(_texte(phrase, 18 if compact else 22, Style.ui(), Style.TEXTE))
	var piles := Piles.new()
	piles.compacte = compact
	piles.custom_minimum_size = Vector2(_largeur_droite, 230 if compact else 330)
	var p := Banquier.piles(type, montant_total, a, frais)
	var titre2: String = {"sicav": "CETTE SICAV", "av": "CE CONTRAT", "action": "CET ORDRE"}.get(type, "CE PRODUIT")
	var detail2: String = {"sicav": "2 % + 1,5 %/an", "av": "4 % à l'entrée", "action": "courtage " + Format.entier(frais, a)}.get(type, "")
	_droite.add_child(piles)
	piles.regler(p, a, ["SANS FRAIS", titre2, p["nom3"]], ["", detail2, p["detail3"]])
	var bas := HBoxContainer.new()
	bas.add_theme_constant_override("separation", 12)
	var l2 := _texte("Les pièces en pointillé : des gains qui n'ont jamais existé. Un frais annuel se prend chaque année sur tout le capital, gains compris.", 16 if compact else 18, Style.ui(), Style.TEXTE_2)
	l2.custom_minimum_size.x = _largeur_droite - 230.0
	l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bas.add_child(l2)
	var ok := Style.bouton("COMPRIS", true, 64 if compact else 72)
	ok.custom_minimum_size.x = 210
	ok.pressed.connect(_afficher_fiche.bind(produit))
	bas.add_child(ok)
	_droite.add_child(bas)


# =====================================================================
# Dessins
# =====================================================================

func _dessiner_jauge() -> void:
	var r := Rect2(Vector2.ZERO, _jauge.size)
	Dessin.arrondi(_jauge, r, Style.FILET, 7)
	var k := float(_nb_decouverts()) / float(maxi(1, ordre_courant().size()))
	if k > 0.0:
		Dessin.arrondi(_jauge, Rect2(r.position, Vector2(maxf(14.0, r.size.x * k), r.size.y)), Style.ACCENT, 7)


func _dessiner_croix(b: Button) -> void:
	var m := b.size / 2.0
	b.draw_line(m + Vector2(-12, -12), m + Vector2(12, 12), Style.TEXTE, 4.0, true)
	b.draw_line(m + Vector2(12, -12), m + Vector2(-12, 12), Style.TEXTE, 4.0, true)
