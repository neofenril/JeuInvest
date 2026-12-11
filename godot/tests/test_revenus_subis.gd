extends SceneTree
## Lot 11 : plus aucun choix de carrière (J1, CA-J1) et événements de revenu subis de 1989-1993 (J2, CA-J2).
## Valeurs de docs/49 §1 (certitude C). Mesures imprimées : lignes « MESURE ».

var _ok := 0
var _ko := 0
## Seuils officiels (lot_13_fin.md, arbitrage 2, point 3) du déplacement de l'écart face à Tata Livret, en points de pourcentage, par événement de revenu.
const SEUIL_POINTS := {"chomage_partiel": 0.25, "licenciement": 0.75, "augmentation": 0.75, "baisse_salaires": 1.0}
const TYPES :=["licenciement", "chomage_partiel", "baisse_salaires", "augmentation"]
var NB_FREQ := Donnees.echelle(3000, 1000)   # événements rares (1 % à 4 % par an) : 1 000 graines donnent ± 25 % de bruit statistique (niveau branche : tolérance élargie)
var NB_PARTIES := Donnees.echelle(200, 12)   # niveau branche (tests.ps1 -Niveau branche) : 12 parties ; les vérifications sont exactes, pas statistiques


func _initialize() -> void:
	Donnees.restreindre_pour_test(["1984", "1989"])   # lot 12-F : mesure du chemin 1984 -> 1993 ; 1994 et 1999 sont ouverts dans le jeu
	Donnees.regler_chapitre("")
	_donnees()
	_phase("promotion", _promotion)
	_phase("sauvegarde", _sauvegarde_07)
	_phase("frequences", _frequences)
	_phase("effet", _effet)
	_phase("parties", _parties)
	_phase("miroir", _miroir)
	print("")
	print("=== test_revenus_subis : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _phase(nom: String, f: Callable) -> void:
	var t0 := Time.get_ticks_msec()
	f.call()
	print("MESURE duree %s : %.1f s" % [nom, (Time.get_ticks_msec() - t0) / 1000.0])


func _config(qui: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre("1984" if qui == "gerard" else "1989", g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


func _regler_strategie() -> void:
	StrategieTest.politique_cartes = "epargner"
	StrategieTest.politique_projets = "moins_cher"
	StrategieTest.politique_echeance = "auto"
	StrategieTest.strategie = ""


## Joue un mois (modale résolue par l'auto-résolution) puis avance ; renvoie les notifications du mois suivant.
func _mois(e: EtatPartie, actif := false) -> Array:
	StrategieTest.jouer_mois(e, actif)
	var essais := 0
	while not e.modale.is_empty() and essais < 6:
		essais += 1
		e.resolution_auto()
	var r := e.avancer()
	return r.get("notifs", [])


func _fin(e: EtatPartie, garde_max := 400) -> void:
	var garde := 0
	while e.fin == "" and garde < garde_max:
		garde += 1
		_mois(e)


func _modale_revenu(e: EtatPartie) -> bool:
	return str(e.modale.get("kind", "")) == "vie" and str(e.contenu_modale().get("effet", "")) == "revenu"


func _forcer(e: EtatPartie, type: String, dans: int, pct: float, duree: int) -> void:
	e.calendrier.append({"m": e.m + dans, "type": type, "M": 0.0, "pct": pct, "duree": duree})


# ---------------------------------------------------------------------
# CA-J1 : plus de carrière à choix
# ---------------------------------------------------------------------

func _donnees() -> void:
	var propres := true
	var vus := []
	for c: Dictionary in Donnees.chapitres(true):
		var fo := Donnees.charger_dans(str(c["id"]), "foyer")
		for id in fo.get("cartes", {}):
			var carte: Dictionary = fo["cartes"][id]
			for k in ["a", "b"]:
				if carte.has(k):
					for cle in ["revenu", "statut", "metier"]:
						if (carte[k] as Dictionary).has(cle):
							propres = false
							vus.append("%s/%s.%s.%s" % [str(c["id"]), id, k, cle])
			if carte.has("carriere") or carte.has("moment_carriere"):
				propres = false
				vus.append("%s/%s" % [str(c["id"]), id])
		for cr: Dictionary in fo.get("creneaux", []):
			if cr.has("carriere"):
				propres = false
				vus.append("creneau " + str(cr["id"]))
	verifier("CA-J1 : aucune carte d'aucun chapitre n'a de choix portant revenu, statut ou metier, ni drapeau de carrière", propres, str(vus))
	var f89 := Donnees.charger_dans("1989", "foyer")
	var ids := (f89["creneaux"] as Array).map(func(x: Dictionary) -> String: return str(x["id"]))
	verifier("CA-J1 : K4, K5, H16 et les créneaux T2, T5, T11 n'existent plus (1989)",
		not f89["cartes"].has("K4") and not f89["cartes"].has("K5") and not f89["cartes"].has("H16") and not ids.has("T2") and not ids.has("T5") and not ids.has("T11"), str(ids))
	verifier("CA-J1 : les cartes de formation restent (H17 en 1989, C07 en 1984)", f89["cartes"].has("H17") and Donnees.charger_dans("1984", "foyer")["cartes"].has("C07"))
	var e := EtatPartie.new()
	e.demarrer(_config("christine", 1))
	var vide := not e.foyer.has("statut") and not e.foyer.has("annees_tendues") and not e.foyer.has("metier") and not e.has_method("statut_carriere")
	verifier("CA-J1 : plus de statut, d'années tendues ni de métier changé dans l'état du foyer ; metier() lu dans le profil", vide and e.metier() != "")


## La promotion de 1990 : notification sans choix si C07 = a, jamais sinon (200 parties de chaque).
func _promotion() -> void:
	_regler_strategie()
	var avec_ok := 0
	var avec_modale := 0
	var sans_promo := 0
	var salaire_ok := 0
	for g in range(1, NB_PARTIES + 1):
		for pris in [true, false]:
			var e := EtatPartie.new()
			e.demarrer(_config("gerard", g))
			if pris:
				(e.foyer["jouees"] as Array).append({"id": "C07", "creneau": "", "titre": "", "choix": "a", "libelle": "", "montant": 0.0, "humeur_effet": 0, "picto": "neutre", "m": e.m, "ab": e.ab_courant()})
			var promos := 0
			var carte_h16 := false
			var garde := 0
			while e.fin == "" and garde < 400:
				garde += 1
				if str(e.modale.get("id", "")) == "H16":
					carte_h16 = true
				var notifs := _mois(e)
				for n: Dictionary in notifs:
					if str(n.get("titre", "")) == "Une promotion":
						promos += 1
						var annee := Dates.annee(e.ab_courant())
						if annee != 1990:
							promos += 100
			if pris:
				avec_ok += 1 if promos == 1 else 0
				avec_modale += 1 if carte_h16 else 0
				salaire_ok += 1 if (e.foyer["salaires"] as Array).any(func(x: Dictionary) -> bool: return float(x["pct"]) == 6.0 and bool(x["applique"])) else 0
			else:
				sans_promo += 1 if promos == 0 else 0
	verifier("CA-J1 : promotion de 1990 (C07 = a) : exactement une notification en 1990 dans %d parties sur %d, aucune carte H16" % [avec_ok, NB_PARTIES], avec_ok == NB_PARTIES and avec_modale == 0)
	verifier("CA-J1 : la promotion ajoute + 6 %% au salaire (effet appliqué, %d / %d)" % [salaire_ok, NB_PARTIES], salaire_ok == NB_PARTIES)
	verifier("CA-J1 : sans C07 = a, aucune promotion (%d / %d)" % [sans_promo, NB_PARTIES], sans_promo == NB_PARTIES)
	


## La sauvegarde 0.7 de Gérard en 06/1990 avec K4 acceptée se recharge, garde son revenu acquis (+ 2,5 % net) et finit en 12/1993.
func _sauvegarde_07() -> void:
	var d := Sauvegarde.lire("res://tests/donnees/sauvegardes/sauvegarde_07_1990_k4.sav")
	var e := Sauvegarde.charger(d)
	verifier("CA-J1 : la sauvegarde 0.7 « K4 acceptée » (06/1990) se recharge", e != null)
	if e == null:
		return
	var ecart := Foyer.ecart_revenu(e)
	verifier("CA-J1 : son revenu acquis est conservé (+ 2,5 % du salaire)", absf(ecart - e.salaire_base * 0.025) < 0.01 and ecart > 0.0, str(ecart))
	_fin(e)
	verifier("CA-J1 : elle finit en 12/1993 sans erreur", e.fin == "fin" and Dates.annee(e.ab_courant()) == 1993, "%s %s" % [e.fin, Dates.texte(e.ab_courant())])
	verifier("CA-J1 : son revenu acquis court toujours à la fin", Foyer.ecart_revenu(e) > 0.0)


# ---------------------------------------------------------------------
# CA-J2 : fréquences
# ---------------------------------------------------------------------

func _frequences() -> void:
	var t89: Dictionary = Donnees.charger_dans("1989", "evenements_vie")["types"]
	var compte := {}
	for id in TYPES:
		compte[id] = 0
	var gerard := {}
	for id in TYPES:
		gerard[id] = 0
	var avant_1989 := 0
	var rec: Array = Donnees.series().get("recessions", [])
	for g in range(1, NB_FREQ + 1):
		var e := EtatPartie.new()
		e.demarrer(_config("christine", g))
		for ev: Dictionary in e.calendrier:
			if compte.has(str(ev["type"])):
				compte[str(ev["type"])] += 1
		var f := EtatPartie.new()
		f.demarrer(_config("gerard", g))
		for ev: Dictionary in f.calendrier:
			if compte.has(str(ev["type"])):
				avant_1989 += 1
	var attendu := {}
	var total := true
	var ligne := ""
	for id in TYPES:
		var t: Dictionary = t89[id]
		var s := 0.0
		for annee in range(1989, 1994):   # 1989-01 est le mois de départ (aucun événement) : 11 mois sur 12 la première année
			var f := float(t["freq_recession"]) if rec.has(annee) else float(t["freq"])
			s += f * (11.0 / 12.0 if annee == 1989 else 1.0)
		attendu[id] = s * NB_FREQ
		var ecart: float = absf(float(compte[id]) - float(attendu[id])) / float(attendu[id])
		total = total and ecart <= Donnees.echelle_reelle(0.20, 0.50)
		ligne += "%s %d (attendu %.0f, écart %.0f %%)  " % [id, compte[id], attendu[id], 100.0 * ecart]
	print("MESURE fréquences sur %d parties de Christine 1989-1993 : %s" % [NB_FREQ, ligne])
	verifier("CA-J2 : fréquences mesurées à ± 20 % de la donnée (± 50 % au niveau branche ; récession 1993 comprise)", total, ligne)
	verifier("CA-J2 : aucun de ces types au départ d'une partie de Gérard en 1984 (calendrier 1984-1988 inchangé)", avant_1989 == 0, str(avant_1989))


# ---------------------------------------------------------------------
# CA-J2 : effet, retour exact, pause, texte, sauvegarde
# ---------------------------------------------------------------------

func _effet() -> void:
	_regler_strategie()
	var e := EtatPartie.new()
	e.demarrer(_config("christine", 4))
	e.calendrier = e.calendrier.filter(func(ev: Dictionary) -> bool: return not TYPES.has(str(ev["type"])))
	var base_epargne := 0.0
	var m0 := e.m
	_forcer(e, "licenciement", 3, -30.0, 8)
	var trouve_modale := false
	var effet_ok := true
	var retour_ok := true
	var texte_ok := false
	var notif_fin := false
	var sauve_ok := true
	var garde := 0
	while e.fin == "" and e.m < m0 + 20 and garde < 60:
		garde += 1
		if _modale_revenu(e):
			trouve_modale = true
			var c := e.contenu_modale()
			var mots := str(c["texte"]).replace(Format.ESPACE, " ").split(" ", false).size()
			texte_ok = not str(c["texte"]).contains("{") and mots <= 30 and float(c["impact"]) < 0.0 and c["revenu"]["jusqua"] == m0 + 3 + 8 and c["choix"][0]["id"] == "ok"
		var avant := e.epargne_du_mois()
		var rel := e.m - m0
		var base := e.salaire_base - float(e.depenses()["total"])
		if rel >= 4 and rel <= 11:   # mois 4 à 11 : -30 % pendant 8 mois (dès le mois suivant le déclenchement)
			effet_ok = effet_ok and absf(avant - (base - 0.30 * e.salaire_base)) < 0.01
		if rel >= 12:
			retour_ok = retour_ok and avant == base and Foyer.ecart_revenu(e) == 0.0
		if rel == 7:   # sauvegarde au milieu de l'effet
			var f := EtatPartie.depuis_dict(e.vers_dict())
			sauve_ok = f != null and absf(f.epargne_du_mois() - avant) < 0.001
		var notifs := _mois(e)
		for n: Dictionary in notifs:
			if str(n.get("titre", "")) == "Un nouvel emploi":
				notif_fin = true
	verifier("CA-J2 : licenciement forcé : modale courrier à pause, texte rendu (≤ 30 mots, sans jeton), impact négatif, un seul bouton OK", trouve_modale and texte_ok)
	verifier("CA-J2 : revenu - 30 % pendant 8 mois exactement (épargne = salaire - dépenses - 30 % du salaire)", effet_ok)
	verifier("CA-J2 : à la fin de la durée, le revenu revient exactement au salaire de la table (écart 0, bit à bit)", retour_ok)
	verifier("CA-J2 : notification « retour du salaire » à la fin de l'effet", notif_fin)
	verifier("CA-J2 : sauvegarde au milieu de l'effet relue à l'identique", sauve_ok)
	# augmentation : notification sans pause, champ revenu
	var f := EtatPartie.new()
	f.demarrer(_config("christine", 5))
	f.calendrier = f.calendrier.filter(func(ev: Dictionary) -> bool: return not TYPES.has(str(ev["type"])))
	_forcer(f, "augmentation", 2, 3.5, -1)
	var n_aug := {}
	var modale_aug := false
	var salaire0 := f.salaire_base
	for i in 4:
		if _modale_revenu(f):
			modale_aug = true
		for n: Dictionary in _mois(f):
			if n.has("revenu") and str(n.get("titre", "")) == "Une augmentation":
				n_aug = n
	verifier("CA-J2 : augmentation = notification sans pause, avec revenu {pct, jusqua -1}",
		not n_aug.is_empty() and not modale_aug and absf(float(n_aug["revenu"]["pct"]) - 3.5) < 0.001 and int(n_aug["revenu"]["jusqua"]) == -1, str(n_aug))
	verifier("CA-J2 : augmentation permanente : + 3,5 % du salaire en plus dans l'épargne", absf(Foyer.ecart_revenu(f) - 0.035 * f.salaire_base) < 0.01 and f.salaire_base >= salaire0)
	# deux licenciements qui se chevauchent : le second est ignoré
	var g := EtatPartie.new()
	g.demarrer(_config("christine", 6))
	g.calendrier = g.calendrier.filter(func(ev: Dictionary) -> bool: return not TYPES.has(str(ev["type"])))
	_forcer(g, "licenciement", 2, -30.0, 10)
	_forcer(g, "chomage_partiel", 6, -20.0, 4)
	for i in 14:
		_mois(g)
	var negatifs := (g.foyer["revenus"] as Array).filter(func(x: Dictionary) -> bool: return float(x["pct"]) < 0.0)
	verifier("CA-J2 : un chômage partiel pendant un licenciement est ignoré (un seul effet négatif)", negatifs.size() == 1, str(negatifs))


# ---------------------------------------------------------------------
# CA-J2 : parties complètes
# ---------------------------------------------------------------------

func _parties() -> void:
	_regler_strategie()
	var deux := 0
	var faillites := 0
	var events := {}
	for t in TYPES:
		events[t] = 0
	var pauses := 0
	var fins_ok := 0
	var n := 0
	for qui in ["gerard", "christine"]:
		for g in range(1, NB_PARTIES + 1):
			var e := EtatPartie.new()
			e.demarrer(_config(qui, g))
			var garde := 0
			while e.fin == "" and garde < 400:
				garde += 1
				var actifs := 0
				for x: Dictionary in e.foyer.get("revenus", []):
					if float(x["pct"]) < 0.0 and str(x.get("id", "")) != "" and int(x["m_jusqua"]) >= 0 and e.m >= int(x["m_des"]) and e.m <= int(x["m_jusqua"]):
						actifs += 1
				if actifs > 1:
					deux += 1
				if _modale_revenu(e):
					pauses += 1
				_mois(e, qui == "gerard" and g % 2 == 0)
			if e.fin == "faillite":
				faillites += 1
			n += 1
			for ev: Dictionary in e.calendrier:
				if events.has(str(ev["type"])) and ev.get("declenche", false) and not ev.get("ignore", false):
					events[str(ev["type"])] += 1
			fins_ok += 1 if e.fin == "fin" or e.fin == "faillite" else 0
	print("MESURE %d parties (Gérard 1984-1993 passif/actif, Christine 1989-1993) : événements de revenu déclenchés %s, modales de revenu %d, faillites %d" % [n, str(events), pauses, faillites])
	verifier("CA-J2 : jamais deux effets négatifs à durée actifs en même temps (%d parties)" % n, deux == 0, str(deux))
	verifier("CA-J2 : toutes les parties vont au bout, sans erreur", fins_ok == n)
	verifier("CA-J2 : aucune faillite due aux événements de revenu (passif et actif confondus)", faillites == 0, str(faillites))


## R-MIROIR : deux parties identiques sauf un événement de revenu forcé (licenciement, chômage partiel, baisse, augmentation). Le revenu change pour tous les
## portefeuilles (épargne du mois commune). Lot 13 vie (lot_13_fin.md V6) : on isole le miroir de la RÉACTION du joueur : tous les portefeuilles reçoivent un coussin de
## 10 000 F au départ (sans lui, le joueur de test paie le jour J d'un projet en puisant dans son Livret A, 3 677 F pour g3 : il perd alors l'intérêt de ces francs, ce que
## Tonton Matelas ne fait pas ; ce n'est pas un défaut du miroir). Trois contrôles :
##  1. l'écart face à Tonton Matelas ne bouge pas, au centime, pour les 4 événements ;
##  2. l'écart en francs face à Tata Livret ne bouge que de l'intérêt du Livret A que Tata ne perçoit pas sur l'épargne manquante (identité exacte, au centime) ;
##  3. l'écart en POINTS face à Tata bouge de 0,25 point au plus pour le chômage partiel (-20 % pendant 4 mois, l'événement le plus fréquent après la prime), la valeur mesurée
##     des trois autres est imprimée : l'écart en points est le rapport (joueur - Tata) / Tata, qui varie arithmétiquement avec le montant perdu (jusqu'à 1 point pour une
##     perte de 24 000 F), à intérêt identique au centime.
func _miroir() -> void:
	_regler_strategie()
	var lignes := []
	var ok_matelas := true
	var ok_euro := true
	var ok_pct := true
	var nb_cas := 0
	var meme_signe := 0
	var cas :=[["licenciement", -30.0, 9], ["chomage_partiel", -20.0, 4], ["baisse_salaires", -4.0, -1], ["augmentation", 3.0, -1]]
	for c in cas:
		var pires := 0.0
		for g in [3, 8, 11, 15, 19]:
			var res := []
			for force in [false, true]:
				var e := EtatPartie.new()
				e.demarrer(_config("christine", g))
				e.recevoir_tous(Produits.f(10000.0))
				e.calendrier = e.calendrier.filter(func(ev: Dictionary) -> bool: return not TYPES.has(str(ev["type"])))
				if force:
					_forcer(e, str(c[0]), 6, float(c[1]), int(c[2]))
				_fin(e)
				var tata: Portefeuille = e.temoins["livret"]
				res.append({"matelas": e.patrimoine(e.joueur) - e.patrimoine(e.temoins["matelas"]), "pct": 100.0 * Titres.ecart_tata(e), "fin": e.fin,
					"ecart": e.patrimoine(e.joueur) - e.patrimoine(tata), "interets_tata": tata.interets_total})
			var dm := absf(float(res[0]["matelas"]) - float(res[1]["matelas"]))
			var d_ecart: float = float(res[1]["ecart"]) - float(res[0]["ecart"])
			var d_int: float = float(res[0]["interets_tata"]) - float(res[1]["interets_tata"])   # intérêts que Tata ne perçoit pas
			var dp := absf(float(res[0]["pct"]) - float(res[1]["pct"]))
			pires = maxf(pires, dp)
			lignes.append("%s g%d : écart face à Matelas %.2f F -> %.2f F ; face à Tata %.2f F -> %.2f F (intérêts non perçus par Tata %.2f F) ; %.2f -> %.2f %% (%.2f point)" % [str(c[0]), g,
				float(res[0]["matelas"]) * 6.55957, float(res[1]["matelas"]) * 6.55957, float(res[0]["ecart"]) * 6.55957, float(res[1]["ecart"]) * 6.55957, d_int * 6.55957,
				float(res[0]["pct"]), float(res[1]["pct"]), dp])
			ok_matelas = ok_matelas and res[0]["fin"] == "fin" and res[1]["fin"] == "fin" and dm * 6.55957 < 0.01
			ok_euro = ok_euro and absf(d_ecart - d_int) * 6.55957 < 0.01
			ok_pct = ok_pct and dp <= float(SEUIL_POINTS[str(c[0])])   # arbitrage 2 (lot_13_fin.md) : seuil par événement
			nb_cas += 1
			if (float(res[0]["ecart"]) >= 0.0) == (float(res[1]["ecart"]) >= 0.0):
				meme_signe += 1
		lignes.append("  -> %s : plus grand déplacement de l'écart face à Tata = %.2f point" % [str(c[0]), pires])
	print("MESURE R-MIROIR (joueur passif, coussin de 10 000 F, événement forcé au mois 6) :\n  " + "\n  ".join(lignes))
	verifier("CA-J2 R-MIROIR : l'écart joueur - Tonton Matelas ne bouge pas (licenciement, chômage partiel, baisse, augmentation ; au centime)", ok_matelas, str(lignes))
	verifier("CA-J2 R-MIROIR : l'écart en francs face à Tata Livret ne bouge que de l'intérêt du Livret A non perçu par Tata (identité exacte, au centime, 4 événements)", ok_euro, str(lignes))
	verifier("CA-J2 R-MIROIR : l'écart en points face à Tata Livret bouge de 0,25 point au plus (chômage partiel), 0,75 (licenciement, augmentation), 1,0 (baisse des salaires) ; seuils officiels, arbitrage 2 de lot_13_fin.md ; mesures imprimées", ok_pct, str(lignes))
	verifier("CA-J2 R-MIROIR : le signe de l'écart face à Tata Livret ne change jamais (%d / %d cas)" % [meme_signe, nb_cas], meme_signe == nb_cas and nb_cas == 20, "%d / %d" % [meme_signe, nb_cas])

func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
