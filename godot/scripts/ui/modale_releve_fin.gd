class_name ModaleReleveFin
extends RefCounted
## Morceau de Modales (T9) : le relevé de décembre (13 §3.4, détail des frais) et l'écran de fin de partie
## (13 §4.3 ; lot 14 : quatre onglets, l'essentiel, les titres, la rue et le foyer, les comptes).

const Onglets := preload("res://scripts/ui/onglets_fin.gd")

var m: Modales
var bilan_force: Dictionary = {}   # captures : champs du bilan fabriqués, fusionnés sur le bilan réel
var infos_fin: Dictionary = {}     # contrôles : titre, pourquoi, record, projets, humeur, onglets, onglet
var onglets: VBoxContainer = null  # OngletsFin de l'écran de fin ouvert (tests et captures)


func _init(modales: Modales) -> void:
	m = modales


## Relevé de décembre ouvert depuis sa notification (13 §3.4) : les 3 piles avec les vrais chiffres du joueur.
func releve(n: Dictionary, a: int) -> void:
	m.compact = Ecran.compact()
	var compact := m.compact
	m.genre_courant = "info"
	m.assombrir(0.45)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Style.panneau(18))
	var largeur := minf(1100.0, m.get_viewport_rect().size.x - 60.0)
	p.custom_minimum_size = Vector2(largeur, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8 if compact else 12)
	p.add_child(v)
	v.add_child(Style.label(str(n.get("titre", "")).to_upper() + " · " + Noms.banquier_brut(a), 22, Style.capitales(), Style.TEXTE_2))
	var l := Style.label(str(n.get("texte", "")), 20 if compact else 24, Style.ui(), Style.TEXTE)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = largeur - 40.0
	v.add_child(l)
	var frais := float(n.get("frais_total", 0.0))
	if frais > 0.0:
		var manque := float(n.get("manque", 0.0))
		v.add_child(Style.label("CE QUE LES FRAIS ONT COÛTÉ DEPUIS LE DÉBUT", 18, Style.capitales(), Style.TEXTE_2))
		var g := GridContainer.new()
		g.name = "GrilleFrais"
		g.columns = 2
		for ligne in lignes_frais(frais, manque, a):
			var t := Style.label(str(ligne[0]), 22, Style.ui(), Style.TEXTE_2)
			t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			g.add_child(t)
			var lv := Style.label(str(ligne[1]), 22, Style.chiffres(), Style.CUIVRE)
			lv.name = str(ligne[2])
			g.add_child(lv)
		v.add_child(g)
		# Lot 12 (I1) : « dont en agence … · en ligne … » quand des frais en ligne existent (relevé de la partie en cours seulement : même total)
		var etat_vivant: EtatPartie = Partie.etat
		var canaux := ""
		if etat_vivant != null and absf(etat_vivant.frais_payes() - frais) < 0.01:
			canaux = texte_canaux(frais, float(etat_vivant.frais_par_canal.get(Frais.EN_LIGNE, 0.0)), a)
		if canaux != "":
			var lc := Style.label(canaux, 20, Style.ui_gras(), Style.CUIVRE)
			lc.name = "FraisCanaux"
			v.add_child(lc)
		v.add_child(Style.label("Les frais paient un service (le gérant, l'agent de change, l'assureur) : c'est un prix, pas une faute.", 18, Style.ui(), Style.TEXTE_2))
	var ok := Style.bouton("FERMER")
	ok.pressed.connect(m.fermer.bind("fermer"))
	v.add_child(ok)
	m.poser(p)
	m.fixer_largeurs(p)
	await m.centrer(p)


## Lignes de la grille des frais : [libellé, montant affiché, nom du nœud]. D6 (m9) : le total est la
## somme des valeurs affichées (chaque terme arrondi à l'unité comme `Format.entier`), pour que
## « 417 F + 42 F » donne « 459 F » à l'écran, même si le total exact (458,2 F) s'arrondit à 458.
static func lignes_frais(frais: float, manque: float, a: int) -> Array:
	var dev := Format.devise(a)
	var total := Format.vers_euros(arrondi_affiche(frais, a) + arrondi_affiche(manque, a), dev)
	return [["Frais payés (entrée, courtage, gestion)", Format.entier(frais, a), "Frais"],
		["Gains que cet argent aurait produits", Format.entier(manque, a), "Manque"],
		["Total", Format.entier(total, a), "Total"]]


## Lot 12 (I1) : « dont en agence 600 F · en ligne 260 F » ; "" sans frais en ligne. Les deux montants affichés s'additionnent au total affiché.
static func texte_canaux(frais: float, en_ligne: float, a: int) -> String:
	if en_ligne <= 0.004 or frais <= 0.0:
		return ""
	var dev := Format.devise(a)
	var l := arrondi_affiche(en_ligne, a)
	var agence := arrondi_affiche(frais, a) - l
	return "dont en agence %s · en ligne %s" % [Format.entier(Format.vers_euros(agence, dev), a), Format.entier(Format.vers_euros(l, dev), a)]


## Valeur (dans la devise de la date a) que `Format.entier` affiche pour ce montant : même arrondi
## (« %.0f » sur la valeur absolue, signe remis), pour additionner exactement ce que le joueur lit.
static func arrondi_affiche(eur: float, a: int) -> float:
	var v := Format.en_devise(eur, Format.devise(a))
	var r := float("%.0f" % absf(v))
	return -r if v < 0.0 else r


## Écran de fin à 4 barres (lot 06, 05-I R7 ; docs/24 §2.6, lot_06 A7) quand la rue est allumée : classement_rue() ;
## barres de Vous (ambre), Tata (couleur de sa courbe, soulignée référence), Tonton et Jean-Mi (zinc clair) ;
## valeur négative : pas de barre ; rang en pastille neutre « 2e DE LA RUE SUR 4 » ; réplique du voisin le plus proche (replique_rue).
## `fab_rue` : classement fabriqué (captures et tests) ; `infos_rue` : ce que l'écran affiche (lu par les captures et les tests).
var fab_rue: Array = []
var infos_rue := {}
var barres_fin: Barres = null     # les 4 barres de la rue (onglet 3) ; null si la rue est éteinte
var barres_tata: Barres = null    # VOUS / TATA LIVRET (onglet 1)


func _bloc_rue(bloc: VBoxContainer, barres: Barres, classement: Array, compact: bool, a: int, larg: float) -> void:
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 12)
	var lt := Style.label("LA RUE : VOUS ET VOS VOISINS", 24 if compact else 20, Style.capitales(), Style.TEXTE_2)
	lt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lt.clip_text = true
	lt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lt.custom_minimum_size.x = 60
	tete.add_child(lt)
	var rang := BlocRue._rang_de(classement)
	var pc := PanelContainer.new()
	pc.name = "PastilleRang"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_border_width_all(3)
	sb.border_color = Style.TEXTE_2
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	pc.add_theme_stylebox_override("panel", sb)
	var lr := Style.label("%s DE LA RUE SUR %d" % [BlocRue.rang_texte(rang), classement.size()], 28 if not compact else 26, Style.ui_gras(), Style.TEXTE)
	lr.name = "TexteRang"
	pc.add_child(lr)
	tete.add_child(pc)
	bloc.add_child(tete)
	var lignes: Array = []
	var ref := -1
	for i in classement.size():
		var l: Dictionary = classement[i]
		var id := str(l.get("id", ""))
		var col: Color = Style.ACCENT if bool(l.get("vous", false)) else (Courbe.COULEUR_REF if id == "livret" else PalettePixel.couleur("zinc_clair"))
		lignes.append(["%d %s" % [int(l.get("rang", 0)), str(l.get("nom", "")).to_upper()], float(l.get("patrimoine", 0.0)) / Format.TAUX_EURO, col])
		if bool(l.get("reference", false)):
			ref = i
	barres.taille_libelle = 26 if compact else 20
	barres.taille_valeur = 28 if compact else 24
	barres.largeur_libelle = 250.0 if not compact else 330.0
	barres.ligne_reference = ref
	barres.custom_minimum_size = Vector2(larg, 4.0 * (60.0 if compact else 52.0))
	barres.regler(lignes, a)
	barres_fin = barres


## Bilan de la fin : celui de Partie.partie_finie (avec le record écrit), sinon calculé ; bilan_force (captures) fusionné dessus.
func _bilan(e: EtatPartie) -> Dictionary:
	var b: Dictionary = m.dernier_bilan.duplicate(true) if not m.dernier_bilan.is_empty() else Bilan.calculer(e)
	if not b.has("record"):
		b["record"] = {"ecrit": false, "hors_record": not bool(b.get("record_possible", false)), "nouveau": false, "nouveau_titre": false}
	b.merge(bilan_force.duplicate(true), true)
	return b


## « + 12 % » / « − 3 % » (entier, signe) ; « 0 % » sans signe.
static func pct_texte(x: float) -> String:
	var n := roundi(x)
	if n == 0:
		return "0 %"
	return ("+ %d %%" % n) if n > 0 else ("− %d %%" % absi(n))


## Fin de partie (docs/29 §1, lot 14) : un en-tête fixe, quatre onglets (un onglet sans contenu est absent), les boutons toujours visibles.
## Onglet 1 : patrimoine, VOUS / TATA LIVRET, record, verdict de l'objectif, phrase ; jamais de défilement. Les autres onglets
## défilent au téléphone seulement, si besoin.
func fin_demo(e: EtatPartie) -> void:
	infos_rue = {}
	infos_fin = {}
	infos_objectif = {}
	barres_fin = null
	barres_tata = null
	onglets = null
	m.compact = Ecran.compact()
	var compact := m.compact
	m.genre_courant = "fin"
	m.assombrir(0.65)
	var a := e.ab_courant()
	var b := _bilan(e)
	var titre_b: Dictionary = b.get("titre", {})
	var rec: Dictionary = b.get("record", {})
	var pct := float(b.get("ecart_tata_pct", 0.0))
	var vue := m.get_viewport_rect().size
	var p := PanelContainer.new()
	var sf := Style.panneau(22)
	sf.content_margin_left = 20 if compact else 40
	sf.content_margin_right = 20 if compact else 40
	sf.content_margin_top = 8 if compact else 24
	sf.content_margin_bottom = 8 if compact else 24
	p.add_theme_stylebox_override("panel", sf)
	var largeur := (vue.x - 24.0) if compact else minf(1500.0, vue.x - 60.0)   # téléphone : toute la largeur libre
	# Hauteur fixe : les onglets ne bougent pas quand on passe de l'un à l'autre
	p.custom_minimum_size = Vector2(largeur, (vue.y - 12.0) if compact else minf(940.0, vue.y - 24.0))
	var interieur := largeur - (40.0 if compact else 80.0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6 if compact else 12)
	p.add_child(v)
	# En-tête : Atkinson gras (il contient un chiffre : jamais Pixelify)
	var duree := _duree(b)
	var titre := Style.label("%s · %s DE LA VIE DE %s" % [Dates.texte(a).to_upper(), duree.to_upper(), e.prenom().to_upper()], 28 if compact else 36, Style.ui_gras(), Style.ACCENT)
	titre.name = "TitreFin"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titre)

	var classement: Array = fab_rue if not fab_rue.is_empty() else (e.classement_rue() if e.has_method("classement_rue") else [])
	var titres: Array = b.get("titres", [])
	var multi := titres.size() > 1 and not bool(rec.get("hors_record", false))
	var rec2 := _record_de_partie(b, rec) if multi else {}
	var val := Style.label(Format.montant(0.0, a), 72 if compact else 96, Style.chiffres(), Style.TEXTE)
	val.name = "Patrimoine"
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var o := Onglets.new()
	onglets = o
	v.add_child(o)
	var utile := interieur - (24.0 if compact else 0.0)   # téléphone : la barre de défilement prend 24 px
	o.ajouter("essentiel", "ESSENTIEL" if compact else "L'ESSENTIEL", _page_essentiel(e, a, b, val, rec, rec2, pct, interieur, compact), false, false, compact)
	if not titre_b.is_empty():
		var nouveau_titre := bool(rec.get("nouveau_titre", false)) or not (rec.get("nouveaux_titres", []) as Array).is_empty()
		o.ajouter("titres", "TITRES" if compact else "VOS TITRES", _page_titres(b, rec, compact, utile), compact, nouveau_titre, compact)
	var page_rue := _page_rue_foyer(e, a, b, classement, compact, utile)
	if page_rue != null:
		var nom_rue := ("RUE · FOYER" if compact else "LA RUE ET LE FOYER") if not classement.is_empty() else ("FOYER" if compact else "LE FOYER")
		o.ajouter("rue_foyer", nom_rue, page_rue, compact, false, compact)
	o.ajouter("comptes", "COMPTES" if compact else "VOS COMPTES", _page_comptes(e, a, duree, compact, utile), compact, false, compact)

	var boutons := HBoxContainer.new()
	boutons.name = "BoutonsFin"
	boutons.add_theme_constant_override("separation", 16)
	var rejouer := Style.bouton("REJOUER AUTREMENT", true, 72 if compact else 80)
	rejouer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rejouer.pressed.connect(m.fermer.bind("rejouer"))
	var quitter := Style.bouton("QUITTER", false, 72 if compact else 80)
	quitter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quitter.pressed.connect(m.fermer.bind("quitter"))
	boutons.add_child(rejouer)
	boutons.add_child(quitter)
	v.add_child(boutons)

	infos_fin["titre"] = str(titre_b.get("nom", ""))
	infos_fin["pourquoi"] = not titre_b.is_empty() and str(titre_b.get("pourquoi", "")) != ""
	infos_fin["record"] = _etat_record(rec)
	if multi:
		infos_fin["records"] = [_etat_record(rec), _etat_record(rec2)]
	infos_fin["plaques"] = maxi(1, titres.size()) if not titre_b.is_empty() else 0
	infos_fin["projets"] = "%d/%d" % [int((b.get("projets", {}) as Dictionary).get("realises", 0)), int((b.get("projets", {}) as Dictionary).get("total", 0))]
	infos_fin["humeur"] = int(b.get("humeur_fin", 1))
	infos_fin["collection"] = bool(rec.get("nouveau_titre", false))
	infos_fin["pct"] = pct_texte(pct)
	infos_fin["onglets"] = o.ids.duplicate()
	o.actif = func() -> bool: return m.courant == p
	var vues := {}   # onglets déjà ouverts : leurs animations ne se rejouent pas
	o.change.connect(func(id: String) -> void:
		infos_fin["onglet"] = id
		if vues.has(id):
			return
		vues[id] = true
		if id == "rue_foyer" and barres_fin != null:
			barres_fin.animer(0.15))
	o.montrer("essentiel")

	m.poser(p)
	await m.centrer(p)
	if not is_instance_valid(p):
		return
	p.scale = Vector2(0.85, 0.85)
	p.modulate.a = 0.0
	var tw := p.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "scale", Vector2.ONE, 0.4)
	tw.tween_property(p, "modulate:a", 1.0, 0.25)
	Juice.rouler(val, 0.0, e.patrimoine(e.joueur), func(x: float) -> String: return Format.montant(x, a), 1.5, Style.GAIN)
	if barres_tata != null:
		barres_tata.animer(0.6)


## Onglet 1 « L'essentiel » : rien d'autre que le patrimoine, l'écart face à Tata Livret, le record de partie, le verdict de l'objectif, la phrase.
func _page_essentiel(e: EtatPartie, a: int, b: Dictionary, val: Label, rec: Dictionary, rec2: Dictionary, pct: float, interieur: float, compact: bool) -> Control:
	var v := VBoxContainer.new()
	v.name = "PageEssentiel"
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6 if compact else 18)
	var patr := e.patrimoine(e.joueur)
	var tete := VBoxContainer.new()
	tete.add_theme_constant_override("separation", 0)
	tete.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var leg := Style.label("VOTRE PATRIMOINE", 24 if compact else 22, Style.capitales(), Style.TEXTE_2)
	leg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tete.add_child(leg)
	tete.add_child(val)
	var larg_comparaison := minf(900.0, interieur - 480.0) if compact else minf(1000.0, interieur - 120.0)
	var comparaison := _bloc_comparaison_livret(e, a, pct, larg_comparaison)
	comparaison.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	comparaison.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var barres := Barres.new()
	barres.name = "BarresTata"
	barres.taille_libelle = 26 if compact else 22
	barres.taille_valeur = 28 if compact else 26
	barres.largeur_libelle = 210.0
	barres.custom_minimum_size = Vector2(minf(1000.0, interieur), 84 if compact else 130)
	barres.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	barres.regler([["VOUS", patr, Style.ACCENT], ["TATA LIVRET", e.patrimoine(e.temoins["livret"]), Courbe.COULEUR_REF]], a)
	barres_tata = barres
	var avec_titre := VBoxContainer.new()
	avec_titre.add_theme_constant_override("separation", 0 if compact else 6)
	var lt := Style.label("VOUS ET TATA LIVRET (TOUT AU LIVRET A)", 24 if compact else 20, Style.capitales(), Style.TEXTE_2)
	lt.name = "TitreBarresTata"
	lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avec_titre.add_child(lt)
	avec_titre.add_child(barres)
	if compact:
		var rang := HBoxContainer.new()
		rang.alignment = BoxContainer.ALIGNMENT_CENTER
		rang.add_theme_constant_override("separation", 32)
		rang.add_child(tete)
		rang.add_child(comparaison)
		v.add_child(rang)
		v.add_child(avec_titre)
	else:
		v.add_child(tete)
		v.add_child(avec_titre)
		v.add_child(comparaison)
	# Record de partie : avec plusieurs chapitres, la ligne du record de partie (celui de chapitre est sous sa plaque, onglet des titres)
	var larg_record := minf(1200.0, interieur)
	if not rec2.is_empty():
		var bloc := VBoxContainer.new()
		bloc.name = "LignesRecords"
		bloc.add_theme_constant_override("separation", 2)
		var lp := Style.label("RECORD DE PARTIE · %d-%d" % [int(b.get("annee_depart", 0)), int(b.get("annee_fin", 0))], 24 if compact else 20, Style.capitales(), Style.TEXTE_2)
		lp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bloc.add_child(lp)
		var l2 := _ligne_record(rec2, compact, larg_record, false)
		if l2 != null:
			bloc.add_child(l2)
		v.add_child(bloc)
	else:
		var l1 := _ligne_record(rec, compact, larg_record, false)
		if l1 != null:
			v.add_child(l1)
	var verdict := _verdict_objectif(b.get("objectif", {}), compact)
	if verdict != null:
		v.add_child(verdict)
	var phrase := Style.label(_phrase_synthese(e, a), 26 if compact else 28, Style.ui(), Style.TEXTE)
	phrase.name = "PhraseSynthese"
	phrase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phrase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phrase.custom_minimum_size.x = interieur
	v.add_child(phrase)
	return v


## Record de partie (rangé par année de fin) d'une partie qui traverse plusieurs chapitres (lot 10b I7 ; docs/40 §3).
func _record_de_partie(b: Dictionary, rec: Dictionary) -> Dictionary:
	var chap := str(b.get("chapitre_depart", ""))
	var stock: Dictionary = Records.lire(Partie.chemin_records)
	var parties: Dictionary = ((stock.get("chapitres", {}) as Dictionary).get(chap, {}) as Dictionary).get("records_partie", {})
	var rp: Dictionary = parties.get(str(int(b.get("annee_fin", 0))), b.get("record_partie", {}))
	return {"hors_record": false, "nouveau": bool(rec.get("nouveau_partie", false)), "record": rp, "ancien": {}, "sans_suffixe": true}


## Onglet 2 « Vos titres » : une plaque par chapitre traversé, avec son « pourquoi » ; le record de chapitre sous la plaque du chapitre de départ.
func _page_titres(b: Dictionary, rec: Dictionary, compact: bool, largeur: float) -> Control:
	var titres: Array = b.get("titres", [])
	var unique := titres.size() <= 1
	var n := 1 if unique else titres.size()
	var colonnes := 1
	if n > 1:
		colonnes = 2 if (compact or n == 2 or n == 4) else 3
	var ecart := 14.0
	var l_une := minf(1100.0, largeur) if n == 1 else floorf((largeur - ecart * (colonnes - 1)) / colonnes)
	var centre := VBoxContainer.new()
	centre.name = "PageTitres"
	centre.alignment = BoxContainer.ALIGNMENT_CENTER
	var grille := GridContainer.new()
	grille.name = "PlaquesTitres"
	grille.columns = colonnes
	grille.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grille.add_theme_constant_override("h_separation", int(ecart))
	grille.add_theme_constant_override("v_separation", 10)
	centre.add_child(grille)
	if unique:
		var seule := _plaque(b["titre"], l_une, compact, colonnes, "", bool(rec.get("nouveau_titre", false)))
		seule.name = "PlaqueTitre"
		grille.add_child(seule)
		return centre
	var nouveaux: Array = rec.get("nouveaux_titres", [])
	var depart := str(b.get("chapitre_depart", ""))
	var rang_depart := 0
	for i in titres.size():
		if str((titres[i] as Dictionary).get("chapitre", "")) == depart:
			rang_depart = i
	for i in titres.size():
		var t: Dictionary = titres[i]
		var est_nouveau := false
		for nv: Dictionary in nouveaux:
			if str(nv.get("id", "")) == str(t.get("id", "")) and str(nv.get("chapitre", "")) == str(t.get("chapitre", "")):
				est_nouveau = true
		var pl := _plaque(t, l_une, compact, colonnes, Noms.annees_chapitre(str(t.get("chapitre", ""))), est_nouveau)
		pl.name = "PlaqueTitre_%s" % str(t.get("chapitre", ""))
		if i == rang_depart and not bool(rec.get("hors_record", false)):
			var col := pl.find_child("ColPlaque", true, false) as Control
			var ligne := _ligne_record(rec, compact, l_une - 54.0, true)
			if ligne != null:
				var leg := Style.label("RECORD DE CHAPITRE · " + Noms.annees_chapitre(depart), 24 if compact else 20, Style.capitales(), Style.TEXTE_2)
				leg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				leg.custom_minimum_size.x = l_une - 54.0
				col.add_child(leg)
				col.add_child(ligne)
		grille.add_child(pl)
	return centre


## Plaque d'un titre d'époque : « VOTRE TITRE D'ÉPOQUE · années », nom, « pourquoi », « NOUVEAU DANS LA COLLECTION ».
func _plaque(t: Dictionary, largeur: float, compact: bool, colonnes: int, annees: String, nouveau: bool) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = "PlaqueTitre"
	pc.add_theme_stylebox_override("panel", Style.carte())
	pc.custom_minimum_size.x = largeur
	var col_w := largeur - 36.0 - 18.0
	var col := VBoxContainer.new()
	col.name = "ColPlaque"
	col.add_theme_constant_override("separation", 4)
	col.custom_minimum_size.x = col_w
	pc.add_child(col)
	var l1 := Style.label("VOTRE TITRE D'ÉPOQUE" + ((" · " + annees) if annees != "" else ""), 24 if compact else 20, Style.capitales(), Style.ACCENT)
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l1.custom_minimum_size.x = col_w
	col.add_child(l1)
	var taille_nom := 48 if (colonnes == 1 and not compact) else (32 if colonnes == 3 else (34 if compact else 40))
	if colonnes == 1 and compact:
		taille_nom = 40
	var nom := Style.label(str(t.get("nom", "")).to_upper(), taille_nom, Style.neon(), Style.TEXTE)
	nom.name = "NomTitre"
	nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nom.custom_minimum_size.x = col_w
	col.add_child(nom)
	var pq := Style.label("« %s »" % str(t.get("pourquoi", "")), 26 if (colonnes == 1) else (24 if (compact or colonnes == 2) else 22), Style.ui(), Style.TEXTE)
	pq.name = "PourquoiTitre"
	pq.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pq.custom_minimum_size.x = col_w
	col.add_child(pq)
	if nouveau:
		var nv := PanelContainer.new()
		nv.name = "NouveauCollection"
		nv.add_theme_stylebox_override("panel", _plaque_ambre(4))
		nv.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		nv.add_child(Style.label("NOUVEAU DANS LA COLLECTION", 24 if compact else 20, Style.capitales(), Style.ENCRE))
		col.add_child(nv)
	return pc


## Onglet 3 « La rue et le foyer » : classement et réplique ; foyer (portrait, humeur, deuil, projets) ; bloc de l'objectif.
## null si la partie n'a ni rue, ni foyer, ni objectif.
func _page_rue_foyer(e: EtatPartie, a: int, b: Dictionary, classement: Array, compact: bool, largeur: float) -> Control:
	var deux_colonnes := not compact and not classement.is_empty()
	var gauche := floorf(largeur * 0.56) if deux_colonnes else minf(1100.0, largeur)
	var droite := largeur - gauche - 32.0 if deux_colonnes else gauche
	var foyer := _bloc_foyer(e, b, compact, droite)
	var objectif := _bloc_objectif(b.get("objectif", {}), compact, gauche)
	var rue: VBoxContainer = null
	if not classement.is_empty():
		rue = VBoxContainer.new()
		rue.name = "BlocRueFin"
		rue.add_theme_constant_override("separation", 6)
		var barres := Barres.new()
		_bloc_rue(rue, barres, classement, compact, a, gauche)
		rue.add_child(barres)
		var rep: Dictionary = Quartier.replique_rue(classement)
		if not rep.is_empty() and str(rep.get("texte", "")) != "":
			var hr := HBoxContainer.new()
			hr.name = "RepliqueRue"
			hr.add_theme_constant_override("separation", 9)
			hr.add_child(BlocRue.pastille(str(rep.get("qui", "")), str({"jeanmi": "J", "livret": "T", "matelas": "M"}.get(str(rep.get("qui", "")), str(rep.get("nom", "?")).left(1))), 30.0))
			var lr := Style.label("%s : « %s »" % [str(rep["nom"]), str(rep["texte"])], 26 if compact else 22, Style.ui(), Style.TEXTE)
			lr.name = "TexteReplique"
			lr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lr.custom_minimum_size.x = gauche - 50.0
			hr.add_child(lr)
			rue.add_child(hr)
		infos_rue.merge({"rang": BlocRue._rang_de(classement), "total": classement.size(), "replique": not rep.is_empty()}, true)
	if rue == null and foyer == null and objectif == null:
		return null
	if deux_colonnes:
		var h := HBoxContainer.new()
		h.name = "PageRueFoyer"
		h.add_theme_constant_override("separation", 32)
		var cg := VBoxContainer.new()
		cg.add_theme_constant_override("separation", 20)
		cg.custom_minimum_size.x = gauche
		cg.add_child(rue)
		if objectif != null:
			cg.add_child(objectif)
		h.add_child(cg)
		if foyer != null:
			foyer.custom_minimum_size.x = droite
			foyer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			h.add_child(foyer)
		return h
	var v := VBoxContainer.new()
	v.name = "PageRueFoyer"
	v.add_theme_constant_override("separation", 14)
	for c: Control in [rue, foyer, objectif]:
		if c != null:
			c.custom_minimum_size.x = gauche
			c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			v.add_child(c)
	return v


## Onglet 4 « Vos comptes » : courbe de la partie, frais payés et gains manqués, argent mis de côté, produits, exemple à 20 ans.
func _page_comptes(e: EtatPartie, a: int, duree: String, compact: bool, largeur: float) -> Control:
	var v := VBoxContainer.new()
	v.name = "PageComptes"
	v.add_theme_constant_override("separation", 10 if compact else 16)
	# Marge à gauche : la première année de l'axe est centrée sur le début de la courbe, sans marge elle était rognée
	var courbe := MarginContainer.new()
	courbe.name = "CadreCourbe"
	courbe.add_theme_constant_override("margin_left", 24)
	var bloc_courbe := _courbe_cinq_ans(e, duree, 168.0 if compact else 240.0, not compact)
	courbe.size_flags_vertical = bloc_courbe.size_flags_vertical
	courbe.add_child(bloc_courbe)
	var chiffres := VBoxContainer.new()
	chiffres.name = "BlocComptes"
	chiffres.add_theme_constant_override("separation", 8)
	var taille := 26 if compact else 24
	var frais := e.frais_payes()
	var lf := Style.label("Frais payés : %s  ·  Tata Livret : %s" % [Format.entier(frais, a), Format.entier(0.0, a)], taille, Style.chiffres(), Style.CUIVRE)
	lf.name = "FraisPayes"
	chiffres.add_child(lf)
	if frais > 0.005:
		var lm := Style.label("Gains que cet argent aurait produits : %s" % Format.entier(e.manque_a_gagner(), a), taille, Style.chiffres(), Style.CUIVRE)
		lm.name = "GainsManques"
		chiffres.add_child(lm)
	var mis := Style.label("Argent mis de côté en %s : " % duree + Format.montant(e.epargne_nette, a), taille, Style.ui(), Style.TEXTE)
	mis.name = "ArgentMisDeCote"
	chiffres.add_child(mis)
	var utilises: Array = e.stats.get("utilises", [])
	var au_carnet := Banquier.carnet(e).size()   # lot 14 : tout produit détenu ou présenté reste au carnet, quel que soit le chapitre
	var lprod := Style.label("Produits découverts %d/%d · utilisés %d/%d" % [Banquier.nb_decouverts(e), au_carnet, utilises.size(), au_carnet], taille, Style.ui(), Style.TEXTE)
	lprod.name = "ProduitsDecouverts"
	chiffres.add_child(lprod)
	var exemple: Label = null
	if frais <= 0.005:
		var ex := Banquier.piles("sicav", Produits.f(10000.0), a)
		exemple = Style.label("Exemple : %s placés 20 ans à 7\u00A0%% par an (une hypothèse, pas une promesse) : %s sans frais, %s avec une SICAV à 2\u00A0%% + 1,5\u00A0%%\u2060/\u2060an, %s avec une plus chargée." % [
			Format.entier(Produits.f(10000.0), a), Format.entier(ex["sans"], a), Format.entier(ex["produit"], a), Format.entier(ex["charge"], a)], 24 if compact else 22, Style.ui(), Style.TEXTE_2)
		exemple.name = "ExempleVingtAns"
		exemple.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		exemple.custom_minimum_size.x = largeur
	if compact:
		v.add_child(chiffres)
		if exemple != null:
			v.add_child(exemple)
		v.add_child(courbe)
	else:
		v.add_child(courbe)
		v.add_child(chiffres)
		if exemple != null:
			v.add_child(exemple)
	return v


## Bloc complet « VOTRE OBJECTIF » (lot 12, objectif-I ; docs/52 §5, docs/48 §4.3) : picto, nom, verdict en pastille (mêmes glyphes que le
## curseur : ✓ atteint, ~ en partie, ! manqué), « n mois sur total en bonne direction » (toit : une étape par chapitre vécu), phrase du bilan.
## `ob` = bilan["objectif"] (Objectifs.bilan) ; {} ou absent : aucun bloc.
const ZONES_VERDICT := {"atteint": "vert", "en_partie": "orange", "manque": "rouge"}
const MOTS_VERDICT := {"atteint": "ATTEINT", "en_partie": "EN PARTIE", "manque": "MANQUÉ"}
const MOTS_ETAPE := {"atteinte": "atteint", "manquee": "manqué", "ecartee": "écarté"}
var infos_objectif := {}   # contrôles : ce que le bloc affiche


## Pastille du verdict : glyphe + mot en capitales, contour et texte de la couleur de la zone (jamais la couleur seule).
func _pastille_verdict(verdict: String, compact: bool, nom_pastille := "Verdict", nom_mot := "MotVerdict") -> PanelContainer:
	var zone: String = str(ZONES_VERDICT.get(verdict, "orange"))
	var coul := ObjectifUi.couleur(zone)
	var pastille := PanelContainer.new()
	pastille.name = nom_pastille
	pastille.add_theme_stylebox_override("panel", Style.pastille(coul, 999, 6))
	pastille.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 9)
	var g := ObjectifUi.glyphe(zone)
	if g != null:
		g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ph.add_child(g)
	var lv := Style.label(str(MOTS_VERDICT.get(verdict, "")), 24 if compact else 22, Style.ui_gras(), coul)
	lv.name = nom_mot
	ph.add_child(lv)
	pastille.add_child(ph)
	return pastille


## Verdict de l'objectif sur une ligne (onglet 1) ; null sans objectif.
func _verdict_objectif(ob: Dictionary, compact: bool) -> Control:
	if ob.is_empty():
		return null
	var h := HBoxContainer.new()
	h.name = "VerdictObjectif"
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	var l := Style.label("VOTRE OBJECTIF : " + str(ob.get("nom", "")).to_upper(), 26 if compact else 28, Style.ui_gras(), Style.TEXTE)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	h.add_child(_pastille_verdict(str(ob.get("verdict", "")), compact, "VerdictCourt", "MotVerdictCourt"))
	return h


func _bloc_objectif(ob: Dictionary, compact: bool, largeur: float) -> Control:
	infos_objectif = {}
	if ob.is_empty():
		return null
	var cadre := VBoxContainer.new()
	cadre.name = "BlocObjectif"
	cadre.add_theme_constant_override("separation", 4)
	var titre := Style.label("VOTRE OBJECTIF", 24 if compact else 20, Style.capitales(), Style.TEXTE_2)
	titre.name = "TitreObjectif"
	cadre.add_child(titre)
	var tete := HBoxContainer.new()
	tete.name = "TeteObjectif"
	tete.add_theme_constant_override("separation", 12)
	var id := str(ob.get("id", ""))
	var pic := CadresPixel.icone(ObjectifUi.nom_picto(id, not compact), {}, 3 if not compact else 2)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tete.add_child(pic)
	var nom := Style.label(str(ob.get("nom", "")).to_upper(), 28, Style.neon(), Style.TEXTE)
	nom.name = "NomObjectif"
	nom.clip_text = true
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tete.add_child(nom)
	tete.add_child(_pastille_verdict(str(ob.get("verdict", "")), compact))
	cadre.add_child(tete)
	# Ligne des mois (ou des étapes pour « toit »)
	var l2 := ""
	if id == "toit":
		var morceaux: Array = []
		for x: Dictionary in ob.get("etapes", []):
			morceaux.append("Apport %d : %s" % [int(x.get("annee", 0)), str(MOTS_ETAPE.get(str(x.get("etat", "")), ""))])
		l2 = " · ".join(PackedStringArray(morceaux))
	else:
		l2 = "%d mois sur %d en bonne direction." % [int(ob.get("mois_vert", 0)), int(ob.get("mois_comptes", 0))]
	var taille := 24 if compact else 22
	var ll2 := Style.label(l2, taille, Style.chiffres(), Style.TEXTE)
	ll2.name = "MoisObjectif"
	ll2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ll2.custom_minimum_size.x = largeur
	var lph := Style.label(str(ob.get("phrase", "")), taille, Style.ui(), Style.TEXTE_2 if not compact else Style.TEXTE)
	lph.name = "PhraseObjectif"
	lph.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lph.custom_minimum_size.x = largeur
	cadre.add_child(ll2)
	cadre.add_child(lph)
	infos_objectif = {"id": id, "verdict": str(ob.get("verdict", "")), "mot": str(MOTS_VERDICT.get(str(ob.get("verdict", "")), "")), "mois": l2, "phrase": str(ob.get("phrase", "")), "serre": false, "compact": compact}
	return cadre


## Durée jouée en lettres (« cinq ans », « dix ans ») d'après les années du bilan ; cinq ans sans ces champs.
func _duree(b: Dictionary) -> String:
	if not b.has("annee_depart") or not b.has("annee_fin"):
		return "cinq ans"
	return Noms.duree_texte(int(b["annee_fin"]) - int(b["annee_depart"]) + 1)


## Le foyer : portrait du proche (humeur de fin), phrase d'humeur, deuil récent, projets réalisés, une ligne par projet.
## null s'il n'y a rien à dire.
func _bloc_foyer(e: EtatPartie, b: Dictionary, compact: bool, largeur: float) -> Control:
	var proj: Dictionary = b.get("projets", {})
	var total := int(proj.get("total", 0))
	var realises := int(proj.get("realises", 0))
	var visage: Control = null
	if e.has_method("cartes_actives") and e.cartes_actives():
		visage = CadresPixel.icone(Noms.portrait_proche(e) + ModaleCarte.nom_humeur(int(b.get("humeur_fin", e.humeur_visible()))), {}, 2 if compact else 3)
		visage.name = "VisageSylvie"
		visage.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		infos_rue["visage"] = true
	var humeur := str(b.get("humeur_phrase", ""))
	var deuil := e.has_method("signes_rue") and bool(e.signes_rue().get("deuil", false))
	if visage == null and humeur == "" and total <= 0 and not deuil:
		return null
	var pc := PanelContainer.new()
	pc.name = "BlocFoyer"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_border_width_all(3)
	sb.border_color = PalettePixel.couleur("zinc_clair")
	sb.set_content_margin_all(12)
	pc.add_theme_stylebox_override("panel", sb)
	var pile := VBoxContainer.new()
	pile.add_theme_constant_override("separation", 8)
	pc.add_child(pile)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	pile.add_child(h)
	if visage != null:
		h.add_child(visage)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(col)
	col.add_child(Style.label("LE FOYER", 24 if compact else 20, Style.capitales(), Style.TEXTE_2))
	var larg_texte := largeur - 24.0 - (120.0 if visage != null else 0.0) - 12.0
	var taille := 26 if compact else 22
	if humeur != "":
		var lh := Style.label(humeur, taille, Style.ui(), Style.TEXTE)
		lh.name = "HumeurFin"
		lh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lh.custom_minimum_size.x = larg_texte
		col.add_child(lh)
	if deuil:
		var ld := Style.label("Un deuil dans la famille cette année.", taille, Style.ui(), Style.TEXTE)
		ld.name = "DeuilFoyer"
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ld.custom_minimum_size.x = larg_texte
		col.add_child(ld)
	if total > 0:
		var lpj := Style.label("Projets : %d sur %d réalisé%s" % [realises, total, "" if realises <= 1 else "s"], taille, Style.ui_gras(), Style.TEXTE)
		lpj.name = "ProjetsRealises"
		col.add_child(lpj)
		infos_rue["projets"] = realises
	var liste := _liste_projets(b, 24 if compact else 22, largeur - 30.0)
	if liste != null:
		pile.add_child(liste)
	return pc


## Pastille pleine ambre (texte encre) : récompense, jamais une cible.
static func _plaque_ambre(marge_v: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Style.ACCENT
	sb.content_margin_left = 15
	sb.content_margin_right = 15
	sb.content_margin_top = marge_v
	sb.content_margin_bottom = marge_v
	return sb


## Une ligne par projet : nom court et état en mots (réalisé, reporté, abandonné), jamais par la couleur seule ; la ligne passe à la ligne dans `largeur`.
func _liste_projets(b: Dictionary, taille: int, largeur: float) -> Control:
	var proj: Dictionary = b.get("projets", {})
	var liste: Array = proj.get("liste", [])
	if liste.is_empty():
		return null
	var col := VBoxContainer.new()
	col.name = "ListeProjets"
	var nb_nom := {}   # un même projet repris dans une autre période (« Les Antilles » deux fois) : numéroté "(1/2)", jamais deux lignes identiques
	for it0: Dictionary in liste:
		nb_nom[str(it0.get("nom", ""))] = int(nb_nom.get(str(it0.get("nom", "")), 0)) + 1
	var vu_nom := {}
	for it: Dictionary in liste:
		var etat := str(it.get("etat", ""))
		var mot := "réalisé" if etat.begins_with("realise") else ("abandonné" if etat.begins_with("abandon") else "pas réalisé")
		var nom_p := str(it.get("nom", ""))
		vu_nom[nom_p] = int(vu_nom.get(nom_p, 0)) + 1
		if int(nb_nom[nom_p]) > 1:
			nom_p += " (%d/%d)" % [int(vu_nom[nom_p]), int(nb_nom[nom_p])]
		var l := Style.label("%s : %s" % [nom_p, mot], taille, Style.ui(), Style.TEXTE)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = largeur
		col.add_child(l)
	return col


func _etat_record(rec: Dictionary) -> String:
	if bool(rec.get("hors_record", false)):
		return "hors"
	if bool(rec.get("nouveau", false)):
		return "nouveau"
	if not (rec.get("record", {}) as Dictionary).is_empty():
		return "ancien"
	return "aucun"


## Ligne du record (docs/29 §1.4), états exclusifs ; null quand il n'y a rien à dire. `vertical` : colonne étroite
## (sous une plaque de titre), la pastille au-dessus du texte ; sinon une ligne centrée.
func _ligne_record(rec: Dictionary, compact: bool, larg: float, vertical: bool) -> Control:
	var etat := _etat_record(rec)
	if etat == "aucun":
		return null
	var r: Dictionary = rec.get("record", {})
	var h: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new()
	h.name = "LigneRecord"
	h.add_theme_constant_override("separation", 6 if vertical else 12)
	h.alignment = BoxContainer.ALIGNMENT_BEGIN if vertical else BoxContainer.ALIGNMENT_CENTER
	var t := 28 if compact else 26
	if vertical:
		t = 24 if compact else 22
	if etat == "hors":
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		sb.set_border_width_all(3)
		sb.border_color = PalettePixel.couleur("zinc_clair")
		sb.set_content_margin_all(8)
		pc.add_theme_stylebox_override("panel", sb)
		var lh := Style.label("Partie rejouée depuis une sauvegarde : hors record", 26 if compact else 22, Style.ui(), Style.TEXTE)
		lh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lh.custom_minimum_size.x = _largeur_texte(lh, larg - 40.0)
		pc.add_child(lh)
		h.add_child(pc)
		return h
	var x := float(r.get("ecart_pct", 0.0))
	var positif := roundi(x) > 0
	var c := Style.TEXTE
	if etat == "nouveau":
		var nv := PanelContainer.new()
		nv.name = "NouveauRecord"
		nv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nv.add_theme_stylebox_override("panel", _plaque_ambre(6))
		nv.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		nv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nv.add_child(Style.label("NOUVEAU RECORD !", 28, Style.neon(), Style.ENCRE))
		h.add_child(nv)
	else:
		c = Style.TEXTE_2
		var lv := Style.label("Votre record :", t - 2, Style.ui(), Style.TEXTE_2)
		lv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(lv)
	var cible := HBoxContainer.new()
	cible.add_theme_constant_override("separation", 8)
	h.add_child(cible)
	var fleche: Control = null
	if roundi(x) != 0:
		fleche = ModaleOutils.fleche(positif, c)
		cible.add_child(fleche)
	var texte := "%s face à Tata Livret" % pct_texte(x)
	if etat == "nouveau":
		var ancien: Dictionary = rec.get("ancien", {})
		if ancien.is_empty():
			if not bool(rec.get("sans_suffixe", false)):
				texte += " · votre premier résultat enregistré"
		else:
			texte += " (ancien : %s)" % pct_texte(float(ancien.get("ecart_pct", 0.0)))
	else:
		var tn := str(r.get("titre_nom", ""))
		if int(r.get("rang", 0)) > 0:
			texte += " (%s de la rue%s)" % [BlocRue.rang_texte(int(r["rang"])), (", " + tn) if tn != "" else ""]
		elif tn != "":
			texte += " (%s)" % tn
	var l := Style.label(texte, t - (2 if etat != "nouveau" else 0), Style.ui_gras() if etat == "nouveau" else Style.ui(), c)
	l.name = "TexteRecord"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var place := larg - 50.0 if vertical else larg - 370.0
	l.custom_minimum_size.x = _largeur_texte(l, place)
	cible.add_child(l)
	return h


## Largeur d'un libellé à retour à la ligne : celle de son texte, bornée par `place` (pour pouvoir le centrer).
static func _largeur_texte(l: Label, place: float) -> float:
	var police := l.get_theme_font("font")
	var taille := l.get_theme_font_size("font_size")
	return minf(place, ceilf(police.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x) + 6.0)


## « Cinq ans en un coup d'œil » : la courbe du joueur et celle de Tata Livret. `etire` (PC) : la courbe prend la hauteur qui reste.
func _courbe_cinq_ans(e: EtatPartie, duree: String, haut: float, etire: bool) -> VBoxContainer:
	var bloc := VBoxContainer.new()
	bloc.name = "BlocCourbe"
	bloc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var titre := Style.label("%s EN UN COUP D'ŒIL" % duree.to_upper(), 24 if m.compact else 20, Style.capitales(), Style.TEXTE_2)
	var leg := HBoxContainer.new()
	leg.name = "LegendeCourbe"
	leg.add_theme_constant_override("separation", 18)
	var tete := HBoxContainer.new()
	titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tete.add_child(titre)
	tete.add_child(leg)
	bloc.add_child(tete)
	var courbe := Courbe.new()
	courbe.name = "CourbeFin"
	courbe.custom_minimum_size = Vector2(0, haut)
	if etire:
		bloc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		courbe.size_flags_vertical = Control.SIZE_EXPAND_FILL
	courbe.total_mois = e.m_fin - e.m_depart
	var vals: Array = e.hist["j"].slice(e.m_depart, e.m + 1)
	var ref: Array = e.hist["livret"].slice(e.m_depart, e.m + 1)
	courbe.regler(vals, [], e.ab_de(e.m_depart), 0.0, ref)
	courbe.ecart_impose = _ecart_vu(e, e.ab_courant())
	bloc.add_child(courbe)
	leg.add_child(Style.label("— Vous", 24 if m.compact else 20, Style.ui(), Style.ACCENT))
	leg.add_child(Style.label("— Tata Livret", 24 if m.compact else 20, Style.ui(), Courbe.COULEUR_REF))
	return bloc


## Écart avec Tata Livret tel qu'écrit à l'écran (euros) : différence des deux montants AFFICHÉS, chacun arrondi à l'unité dans la devise
## de la date, pour que VOUS − TATA LIVRET tombe juste (lot 14, m2).
static func ecart_affiche(vous: float, tata: float, a: int) -> float:
	return Format.vers_euros(arrondi_affiche(vous, a) - arrondi_affiche(tata, a), Format.devise(a))


func _ecart_vu(e: EtatPartie, a: int) -> float:
	return ecart_affiche(e.patrimoine(e.joueur), e.patrimoine(e.temoins["livret"]), a)


## Une seule phrase de synthèse, choisie par règle, jamais de reproche (13 §4.3).
func _phrase_synthese(e: EtatPartie, a: int) -> String:
	var ecart := _ecart_vu(e, a)
	var x := Format.ecart(absf(ecart), a).trim_prefix("+")
	if Format.en_devise(ecart, Format.devise(a)) >= 0.5:
		var an_krach := Noms.annee_krach_traverse(e)
		if an_krach > 0:
			return "« Vos placements ont fait mieux que le Livret A de %s, krach de %d compris. »" % [x, an_krach]
		return "« Vos placements ont fait mieux que le Livret A de %s. »" % x
	if Format.en_devise(ecart, Format.devise(a)) <= -0.5:
		return texte_perte(x, e.frais_payes(), Noms.krach_traverse(e))
	return "« Vous avez fait comme Tata Livret : sûr et sans frais. Et si vous essayiez autre chose ? »"


## Lot 11 (I3) : la cause n'est citée que si elle a existé (frais payés > 0, krach traversé), sinon une phrase de repli.
static func texte_perte(x: String, frais: float, krach: bool) -> String:
	var cause := ""
	if frais > 0.004 and krach:
		cause = " Les frais et le krach sont passés par là"
	elif frais > 0.004:
		cause = " Les frais sont passés par là"
	elif krach:
		cause = " Le krach est passé par là"
	if cause == "":
		return "« Cette fois, le Livret A a fait mieux de %s : rejouez pour voir ce qui change. »" % x
	return "« Cette fois, le Livret A a fait mieux de %s.%s : rejouez pour voir ce qui change. »" % [x, cause]


## Fin de démo (12 §3.5) : une seule comparaison, avec « tout au Livret A » (Tata Livret).
func _bloc_comparaison_livret(e: EtatPartie, a: int, pct := 0.0, larg := 400.0) -> PanelContainer:
	var ecart := _ecart_vu(e, a)
	var sens := 0
	if Format.en_devise(ecart, Format.devise(a)) >= 0.5:
		sens = 1
	elif Format.en_devise(ecart, Format.devise(a)) <= -0.5:
		sens = -1
	var c := Style.GAIN if sens > 0 else (Style.PERTE if sens < 0 else Style.TEXTE_2)
	var p := PanelContainer.new()
	p.name = "ComparaisonTata"
	p.add_theme_stylebox_override("panel", Style.pastille(c, 14, 8))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 12)
	if sens != 0:
		h.add_child(ModaleOutils.fleche(sens > 0, c))
	var verdict := "VOUS : à égalité avec Tata Livret"
	if sens > 0:
		verdict = "VOUS : %s de plus que Tata Livret (%s)" % [Format.ecart(ecart, a).trim_prefix("+"), pct_texte(pct)]
	elif sens < 0:
		verdict = "VOUS : %s de moins que Tata Livret (%s)" % [Format.ecart(-ecart, a).trim_prefix("+"), pct_texte(pct)]
	var lv := Style.label(verdict, 28, Style.chiffres(), c)
	lv.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lv.custom_minimum_size.x = _largeur_texte(lv, larg)
	h.add_child(lv)
	p.add_child(h)
	return p
