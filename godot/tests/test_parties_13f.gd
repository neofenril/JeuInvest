extends SceneTree
## Lot 13-F : les six départs (1977, 1984, 1989, 1994, 1999, 2004) jouent de bout en bout jusqu'au bilan final, tous chapitres
## ouverts comme dans le jeu. Chaque partie : fin « fin » à la dernière décembre du chemin, aucun jeton {…} non résolu dans les
## fenêtres vues (modale de chaque mois, notifications, historique, cartes jouées, bilan et titres), « Lefranc » absent après 03/2002,
## sauvegarde relue à l'identique (au milieu et à la fin). Les erreurs de script se lisent dans la sortie (tests.ps1 les compte).

var _ok := 0
var _ko := 0
var _graines := Donnees.echelle(3, 2)
var _rx := RegEx.create_from_string("\\{[A-Za-zÀ-ÿ_0-9]+\\}")


func _initialize() -> void:
	Donnees.fermer_pour_test()
	verifier("Les six chapitres sont ouverts dans le jeu (sans aide de test)", Donnees.chapitres().size() == 6 and Donnees.derniere_annee() == 2008 and Donnees.premiere_annee() == 1977)
	for chap in ["1977", "1984", "1989", "1994", "1999", "2004"]:
		_depart(chap)
	print("")
	print("=== test_parties_13f : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, ("  [" + detail + "]") if detail != "" else "")


func _cfg(chap: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre(chap, g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	return c


func _scanner(v: Variant, chemin: String, jetons: Array, lefranc: Array, apres_relais: bool) -> void:
	if v is String:
		for m in _rx.search_all(v):
			if m.get_string() != "{mise}":   # rempli par l'interface au moment d'afficher la gazette
				jetons.append("%s %s" % [chemin, m.get_string()])
		for motif in ["[[", "{\"", "Array", "Dictionary", "<null>"]:   # lot 13-F (A3) : tableau ou dictionnaire brut affiché
			if (v as String).contains(motif):
				jetons.append("%s brut « %s » : %s" % [chemin, motif, (v as String).left(60)])
		if apres_relais and ((v as String).contains("Lefranc") or (v as String).contains("LEFRANC")) and not (v as String).contains("retraite"):
			lefranc.append("%s : %s" % [chemin, (v as String).left(70)])
	elif v is Dictionary:
		for k in v:
			if str(k) == "legende_renforce":
				continue
			_scanner(v[k], chemin + "." + str(k), jetons, lefranc, apres_relais)
	elif v is Array:
		for i in (v as Array).size():
			_scanner(v[i], chemin + "[%d]" % i, jetons, lefranc, apres_relais)


func _depart(chap: String) -> void:
	var fins := 0
	var relus := 0
	var jetons: Array = []
	var lefranc: Array = []
	var mois_total := 0
	var fin_attendue := Dates.ab(2008, 12)
	var dates_ok := true
	for g in range(1, _graines + 1):
		var e := EtatPartie.new()
		e.demarrer(_cfg(chap, g))
		var prof := StrategieTest.profil_reference(g)
		var passif := g == _graines
		var garde := 0
		var chemin := "user://test_parties13f_%d.sav" % OS.get_process_id()
		var relu_milieu := true
		while e.fin == "" and garde < 600:
			garde += 1
			var relais := e.ab_courant() >= Dates.ab(2002, 3)
			if not e.modale.is_empty():
				var cm: Dictionary = e.contenu_modale()
				_scanner(cm, "g%d %s modale" % [g, Dates.texte(e.ab_courant())], jetons, lefranc, relais)
				if str(cm.get("kind", "")) == "banquier" and (cm.get("ticket", []) as Array).is_empty():   # bloc « AVEC VOTRE ARGENT » jamais vide
					jetons.append("g%d %s carte du banquier %s : ticket vide" % [g, Dates.texte(e.ab_courant()), str(cm.get("id", ""))])
			if passif:
				StrategieTest.jouer_mois(e, false)
			else:
				StrategieTest.jouer_mois_profil(e, prof)
			var res: Dictionary = e.avancer()
			_scanner(res.get("notifs", []), "g%d %s notifs" % [g, Dates.texte(e.ab_courant())], jetons, lefranc, e.ab_courant() >= Dates.ab(2002, 3))
			if garde == 90 and e.modale.is_empty():   # sauvegarde relue au milieu du chemin
				Sauvegarde.ecrire(e, {}, chemin)
				var c2 := Sauvegarde.charger(Sauvegarde.lire(chemin))
				relu_milieu = c2 != null and var_to_str(c2.vers_dict()) == var_to_str(e.vers_dict())
		mois_total += garde
		if e.fin == "fin":
			fins += 1
		if e.ab_courant() != fin_attendue:
			dates_ok = false
		Sauvegarde.ecrire(e, {}, chemin)
		var cf := Sauvegarde.charger(Sauvegarde.lire(chemin))
		if cf != null and var_to_str(cf.vers_dict()) == var_to_str(e.vers_dict()) and relu_milieu:
			relus += 1
		if FileAccess.file_exists(chemin):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
		_scanner(e.historique, "g%d historique" % g, jetons, lefranc, false)   # les entrées antérieures au relais ne sont pas fautives
		var apres: Array = []
		for h: Dictionary in e.historique:
			if e.ab_de(int(h.get("m", 0))) >= Dates.ab(2002, 3):
				apres.append(h)
		_scanner(apres, "g%d historique d'après 03/2002" % g, [], lefranc, true)
		_scanner(e.cartes_jouees(), "g%d cartes_jouees" % g, jetons, lefranc, false)
		_scanner(e.projets_passes(), "g%d projets_passes" % g, jetons, lefranc, false)
		_scanner(Bilan.calculer(e), "g%d bilan" % g, jetons, lefranc, true)
		_scanner(Titres.calculer(e), "g%d titres" % g, jetons, lefranc, true)
	verifier("Départ %s : %d parties jusqu'au bilan final (fin « fin » en 12/2008, %d mois joués), sauvegarde relue à l'identique" % [chap, _graines, mois_total], fins == _graines and dates_ok and relus == _graines, "fins=%d dates=%s relus=%d" % [fins, str(dates_ok), relus])
	verifier("Départ %s : aucun jeton {…} non résolu (modales, notifications, historique, cartes, projets, bilan, titres)" % chap, jetons.is_empty(), str(jetons.slice(0, 5)))
	verifier("Départ %s : aucun « Lefranc » affiché après le relais de 03/2002" % chap, lefranc.is_empty(), str(lefranc.slice(0, 4)))
