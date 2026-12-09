extends Node
## Lot 11, recette A1 : « {Proche} fait la tête · Faire profil bas » s'affichait dans « Mon foyer » (CARTES DU FOYER) : le titre de la carte
## était enregistré non rendu dans foyer.jouees. Balayage de jetons « {x} » sur les cartes jouées (données et lignes de « Mon foyer »),
## les projets et les historiques, pour Gérard, Christine et une joueuse d'essai, avec plusieurs politiques de cartes.

var GRAINES := Donnees.echelle(25, 12)   # niveau branche : 12 graines (H00 reste jouee au moins une fois)
const POLITIQUES := ["depenser", "epargner", "alterner"]

var _ok := 0
var _ko := 0
var _rx := RegEx.create_from_string("\\{[A-Za-zÀ-ÿ_0-9]+\\}")


func _ready() -> void:
	_balayage()
	_ancienne_sauvegarde()
	Donnees.regler_chapitre("")
	print("")
	print("=== test_jetons_foyer : %d OK, %d KO ===" % [_ok, _ko])
	get_tree().quit(1 if _ko > 0 else 0)


func verifier(nom: String, ok: bool, detail: String = "") -> void:
	if ok:
		_ok += 1
		print("OK  ", nom)
	else:
		_ko += 1
		print("KO  ", nom, "  ", detail)


func _config(qui: String, g: int) -> Dictionary:
	var c := Donnees.config_chapitre("1989" if qui == "christine" else "1984", g)
	c["banquier"] = true
	c["cartes"] = true
	c["projets"] = true
	c["rue"] = true
	if qui == "joueuse":
		c["sexe"] = "f"
		c["prenom"] = "Sylvie"
		c["proche"] = {"prenom": "Gérard", "sexe": "h", "lien": "conjoint"}
	return c


func _jetons(v: Variant, chemin: String, out: Array) -> void:
	if v is String:
		for m in _rx.search_all(v):
			out.append("%s %s" % [chemin, m.get_string()])
	elif v is Dictionary:
		for k in v:
			if str(k) == "legende_renforce":   # rempli par l'interface avec la mise (modale_gazette)
				continue
			_jetons(v[k], chemin + "." + str(k), out)
	elif v is Array:
		for i in (v as Array).size():
			_jetons(v[i], chemin + "[%d]" % i, out)


func _balayage() -> void:
	for qui in ["gerard", "christine", "joueuse"]:
		var trouves := []
		var h00 := 0
		var cartes := 0
		for g in range(1, GRAINES + 1):
			var e := EtatPartie.new()
			e.demarrer(_config(qui, g))
			var prof := StrategieTest.profil_reference(g)
			prof["cartes"] = POLITIQUES[g % POLITIQUES.size()]
			var garde := 0
			while e.fin == "" and garde < 400:
				garde += 1
				StrategieTest.jouer_mois_profil(e, prof)
				e.avancer()
				# « Mon foyer » ouvert chaque mois : ses lignes de cartes et son projet en cours
				for j: Dictionary in e.cartes_jouees():
					_jetons(ModaleFoyer.texte_carte(j, e.ab_de(int(j.get("m", e.m)))), "mon_foyer", trouves)
				_jetons(e.projet_en_cours(), "projet_en_cours", trouves)
				# cause de l'humeur (ligne « Cause » de « Mon foyer ») et phrase d'humeur : recette lot 11, 2e jeton vu en partie (« Il m'a choisi{e_p} tout de suite ! »)
				_jetons(e.derniere_cause_humeur(), "cause_humeur", trouves)
				_jetons(e.humeur_phrase(), "humeur_phrase", trouves)
			var jouees := e.cartes_jouees()
			cartes += jouees.size()
			for j: Dictionary in jouees:
				if str(j["id"]) == "H00":
					h00 += 1
			_jetons(jouees, "cartes_jouees", trouves)
			_jetons(e.foyer.get("jouees", []), "foyer.jouees", trouves)
			_jetons(e.projets_passes(), "projets_passes", trouves)
			_jetons(e.historique, "historique", trouves)
			if not trouves.is_empty():
				break
		verifier("%s : 0 jeton dans les cartes jouées, « Mon foyer », projets et historique (%d graines, %d cartes, H00 jouée %d fois)" % [qui, GRAINES, cartes, h00], trouves.is_empty(), str(trouves.slice(0, 5)))
		if qui != "joueuse":
			verifier("%s : la carte H00 (« {Proche} fait la tête ») a été jouée au moins une fois" % qui, h00 > 0)


## Une sauvegarde d'avant le correctif porte un titre non rendu : la lecture le rend.
func _ancienne_sauvegarde() -> void:
	var e := EtatPartie.new()
	e.demarrer(_config("gerard", 3))
	(e.foyer["jouees"] as Array).append({"id": "H00", "creneau": "", "titre": "{Proche} fait la tête", "choix": "a", "libelle": "Faire profil bas",
		"montant": 0.0, "humeur_effet": 0, "picto": "neutre", "m": e.m, "ab": e.ab_courant()})
	var t := ModaleFoyer.texte_carte(e.cartes_jouees().back(), e.ab_courant())
	verifier("ancienne sauvegarde : « Sylvie fait la tête · Faire profil bas »", t == "Sylvie fait la tête · Faire profil bas", t)
