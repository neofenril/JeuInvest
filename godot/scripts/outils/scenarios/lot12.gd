extends RefCounted
## Étapes de capture du lot 12 (interface, I1 à I5) : canal de frais EN AGENCE / EN LIGNE, fiche du tracker, famille « actions
## individuelles », or, titres nommés retirés de la vente, banquier daté (Mme Morel), prix du journal daté, relevé par canal.
## Les chapitres 1994 et 1999 sont ouverts pour le processus de capture seulement (Donnees.ouvrir_pour_test) ; les contenus que les
## équipes A et B écriront (ordre du carnet, tracker, relais du banquier, prix datés) sont FABRIQUÉS ici, dans le cache des données du
## processus : rien n'est écrit dans data/. Les lignes « UI lot12 … » sont lues par la série et par la recette.

const ETAPES := ["banque_canal", "banque_canal_vente", "banque_ordre_1995", "fiche_tracker", "carnet_1995", "fiche_or", "ordre_or",
	"ordre_or_vente", "fiche_actions", "titre_retire", "banquier_2002", "journal_2002", "releve_canaux", "repartition_or"]

const ORDRE_FABRIQUE := ["livret", "pel", "sicav_monetaire", "emprunt", "av", "sicav", "pea", "actions", "or", "etf_cac40", "courtage_en_ligne"]
const TRACKER := {
	"nom": "Tracker CAC 40", "court": "Tracker CAC 40", "type": "sicav", "famille": "sicav", "courtage": true, "pea": true, "entree": 0, "gestion": 0.25,
	"notes": {"rendement": 3, "risque": 3, "dispo": 2, "fisc": 2},
	"mots": {"rendement": "espéré*", "risque": "élevé", "dispo": "en 2 jours", "fisc": "sur les gains"},
	"frais": "0,25 % par an · courtage à l'achat et à la vente", "indice": "Un fonds qui copie l'indice",
	"definition": "Un fonds coté qui copie le CAC 40, à frais réduits. Aucune garantie : il monte et baisse avec l'indice.", "naissance": "2001-01",
	"hypothese": {"texte": "Exemple : 10 000 € pendant 20 ans, même marché à 7 % par an. Fonds classique (3 % d'entrée, 2 % par an) : ≈ 25 700 €. Tracker (0,25 % par an) : ≈ 36 700 €.",
		"barres": [{"nom": "Fonds classique", "texte": "≈ 25 700 €", "valeur": 25700.0, "produit": false}, {"nom": "Tracker", "texte": "≈ 36 700 €", "valeur": 36700.0, "produit": true}]},
}

var sc: ScenariosCapture


func jouer(etape: String) -> void:
	var jeu := sc.jeu
	var modales: Modales = jeu.modales
	var chapitre := "1994"
	var mois := "1999-03"
	match etape:
		"banque_ordre_1995", "carnet_1995", "titre_retire":
			mois = "1995-06"
		"fiche_tracker", "banquier_2002", "journal_2002", "releve_canaux":
			chapitre = "1999"
			mois = "2001-06" if etape == "fiche_tracker" else ("2002-03" if etape != "releve_canaux" else "2002-12")
	var e := await _partie(jeu, chapitre, mois)
	var a := e.ab_courant()
	match etape:
		"banque_canal", "banque_ordre_1995":
			jeu.ouvrir_banque("actions", Produits.f(3000.0))
			await sc.delai(2.5)
			_lire_canal(modales, e, "actions")
		"banque_canal_vente":
			e.acheter(e.joueur, "actions", Produits.f(6000.0))
			jeu.ouvrir_banque("actions", -2.0)
			await sc.delai(1.5)
			modales.banque.call("_afficher_ordre", "actions", "b", Produits.f(2500.0))
			await sc.delai(1.5)
			_lire_canal(modales, e, "actions")
		"fiche_tracker":
			jeu.ouvrir_banque("etf_cac40", -2.0)
			await sc.delai(2.5)
			print("UI lot12 tracker nom=« %s » pea=%s mention=%s hypothese=%s" % [_texte(modales.courant, "NomProduit"), _oui(modales.courant, "EligiblePea"), _oui(modales.courant, "MentionPedagogique"), _oui(modales.courant, "CadreHypothese")])
		"carnet_1995":
			jeu.ouvrir_banque("actions", -2.0)
			await sc.delai(3.0)
			_lire_carnet(modales, e)
		"fiche_or", "ordre_or", "ordre_or_vente":
			if etape == "ordre_or_vente":
				e.acheter(e.joueur, "or", Produits.f(4000.0))
				jeu.ouvrir_banque("or", -2.0)
				await sc.delai(1.5)
				modales.banque.call("_afficher_ordre", "or", "b", Produits.f(2000.0))
			elif etape == "ordre_or":
				jeu.ouvrir_banque("or", Produits.f(2000.0))
			else:
				e.acheter(e.joueur, "or", Produits.f(3000.0))
				jeu.ouvrir_banque("or", -2.0)
			await sc.delai(2.5)
			print("UI lot12 or nom=« %s » canal=%s taxe=%s rendement_masque=%s" % [_texte(modales.courant, "NomProduit"), _oui(modales.courant, "CanalFrais"), _texte(modales.courant, "TaxeOr"), "oui" if not _contient(modales.courant, "Rendement") else "non"])
		"fiche_actions":
			jeu.ouvrir_banque("actions", -2.0)
			await sc.delai(2.5)
			print("UI lot12 actions nom=« %s » exemples=« %s »" % [_texte(modales.courant, "NomProduit"), _texte(modales.courant, "Exemples")])
		"titre_retire":
			jeu.ouvrir_banque("elf", -2.0)
			await sc.delai(2.5)
			var vendre := modales.courant.find_child("BoutonVendre", true, false) as Button if is_instance_valid(modales.courant) else null
			print("UI lot12 titre_retire acheter=%s vendre=%s chaque_mois=%s message=%s" % [_oui(modales.courant, "BoutonAcheter"), "oui" if vendre != null and not vendre.disabled else "non", _oui(modales.courant, "BoutonChaqueMois"), _texte(modales.courant, "VenteSeule")])
		"banquier_2002":
			# Relais de Mme Morel : si le chapitre 1999 ne pose pas encore banquier.relais (équipe B), le simuler en mémoire, sans écrire dans data/
			var bq: Dictionary = Donnees.infos_chapitre("1999").get("banquier", {})
			if bq.is_empty() or not bq.has("relais"):
				bq["relais"] = {"d": "2002-03", "nom": "MME MOREL", "portrait": "morel"}
				Donnees.infos_chapitre("1999")["banquier"] = bq
			var id := str((Banquier.donnees()["presentations"] as Dictionary).keys()[0])
			var c := Banquier.contenu(e, id)
			modales.presentation(c, Vector2(-1, -1), true)
			await sc.delai(2.5)
			print("UI lot12 banquier date=%s nom=« %s » identite=%s prefixe=%s" % [Dates.texte(a), Noms.banquier(a), str(Banquier.identite(a)), Portrait.prefixe(a)])
		"journal_2002":
			var c2 := {"kind": "journal", "ab": a, "date_journal": Dates.texte(a), "titre": "La bulle a éclaté", "sobre": true,
				"texte": "Internet, télécoms, médias : la nouvelle économie a fondu. Fin septembre, l'indice est à 2 780 points, moins de la moitié de son niveau de l'été 2000.",
				"courbe": [{"mois": "2000-08", "valeur": 6625.0}, {"mois": "2001-09", "valeur": 4080.0}, {"mois": "2002-09", "valeur": 2780.0}], "mention": "Fins de mois seulement : entre deux, la Bourse a fait des allers-retours.",
				"impact": {"indice_pct": -0.2}, "choix": [{"id": "garder", "titre": "Je garde", "sous": "Attendre"}, {"id": "vendre", "titre": "Je vends", "sous": "Tout vendre"}]}
			modales.journal(c2, Vector2(-1, -1), true)
			await sc.delai(2.0)
			print("UI lot12 journal prix=« %s » attendu=« %s » secousse=non" % [_texte_prix(modales.courant), Donnees.prix_journal(a)])
		"releve_canaux":
			e.frais_par_canal = {Frais.RESEAU: Produits.f(600.0), Frais.EN_LIGNE: Produits.f(260.0)}
			e.stats["frais"] = Produits.f(860.0)
			var n := {"titre": "Relevé 2002", "texte": "Votre épargne vous a rapporté 410 F d'intérêts cette année.", "frais_total": e.frais_payes(), "manque": Produits.f(300.0)}
			modales.releve(n, a)
			await sc.delai(1.5)
			print("UI lot12 releve canaux=« %s » attendu=« %s »" % [_texte(modales.courant, "FraisCanaux"), ModaleReleveFin.texte_canaux(e.frais_payes(), float(e.frais_par_canal[Frais.EN_LIGNE]), a)])
		"repartition_or":
			e.acheter(e.joueur, "or", Produits.f(5000.0))
			e.acheter(e.joueur, "actions", Produits.f(5000.0))
			jeu.hud.maj(e, false)
			jeu.hud.basculer_panneau(true)
			await sc.delai(1.5)
			var parts: Dictionary = jeu.hud.repart.parts
			print("UI lot12 repartition or=%d%% actions=%d%% sicav=%d%%" % [roundi(float(parts["or"]) * 100.0), roundi(float(parts["action"]) * 100.0), roundi(float(parts["sicav"]) * 100.0)])
	if is_instance_valid(modales.courant) and etape != "repartition_or":
		var mesure: RefCounted = load("res://scripts/outils/scenarios/interface.gd").new()
		mesure.set("sc", sc)
		mesure.call("_mesurer", etape, modales.courant)
		print("UI polices pixelify_min=%d atkinson_min=%d chiffres_pixelify=%d" % [int(mesure.get("_pix_min")), int(mesure.get("_atk_min")), int(mesure.get("_chiffres_pixelify"))])


## Partie réelle du chapitre `id` jouée jusqu'à `mois`, puis les contenus des équipes A et B fabriqués dans le cache du processus.
func _partie(jeu: Node, id: String, mois: String) -> EtatPartie:
	Donnees.ouvrir_pour_test(["1994", "1999"])
	sc.partir_de_la_rue("lot12")
	jeu.set("_ignorer_modales", true)
	var cfg := Donnees.config_chapitre(id, int(Donnees.infos_chapitre(id).get("graine_test", 5)))
	cfg["banquier"] = true
	Partie.nouvelle_partie(cfg)
	jeu.set("_ignorer_modales", false)
	Donnees.regler_chapitre(id)
	jeu.modales.donnees_demo = Donnees.infos_chapitre()
	var e := Partie.etat
	StrategieTest.aller_a(e, Dates.lire(mois), true)
	while not e.modale.is_empty():
		e.resolution_auto()
	e.file.clear()
	_fabriquer(e)
	sc.rafraichir_apres_saut()
	Partie.bloquee = true
	return e


func _fabriquer(e: EtatPartie) -> void:
	var b := Donnees.charger("banque")
	b["ordre_carnet"] = ORDRE_FABRIQUE.duplicate()
	var cat := Donnees.charger("produits")
	cat["etf_cac40"] = TRACKER.duplicate(true)
	var vus := Banquier.produits_vus(e)
	for pid in ["actions", "or", "etf_cac40", "courtage_en_ligne", "pea", "sicav_monetaire"]:
		if not vus.has(pid):
			vus.append(pid)
		e.banque["presentes"]["R_" + pid] = maxi(e.m_depart, e.m - 2)
	# Mme Morel dès mars 2002, prix du journal en euros dès janvier 2002 (ce que B écrira dans chapitre.json)
	var ch := Donnees.infos_chapitre("1999")
	var bq: Dictionary = ch.get("banquier", {})
	bq["relais"] = {"d": "2002-03", "nom": "MME MOREL", "portrait": "morel"}
	ch["banquier"] = bq
	var jr: Dictionary = ch.get("journal", {})
	jr["prix"] = "7 F"
	jr["prix_dates"] = [["2002-01", "1,10 €"]]
	ch["journal"] = jr
	# Titres détenus en 1995 : Elf (nommé, retiré de la vente le 31/12/1993) acquis avant la fin, posé directement ; actions et or : vrais ordres
	if e.ab_courant() >= Dates.lire("1994-01") and e.ab_courant() < Dates.lire("1996-01"):
		var cours := e.cours("elf")
		if not is_nan(cours) and not e.joueur.lignes.has("elf"):
			e.joueur.lignes["elf"] = {"qte": 14.0, "cout": 14.0 * cours * 0.9, "depuis": e.m_depart, "qte_ombre": 14.0}
		e.joueur.cc += Produits.f(40000.0)
		e.acheter(e.joueur, "actions", Produits.f(5000.0))
		e.acheter(e.joueur, "or", Produits.f(3000.0))
	elif e.ab_courant() >= Dates.lire("1998-06"):
		e.joueur.cc += Produits.f(40000.0)
		e.acheter(e.joueur, "or", Produits.f(2000.0))
	else:
		e.joueur.cc += Produits.f(20000.0)


func _lire_canal(modales: Modales, e: EtatPartie, pid: String) -> void:
	var racine: Node = modales.courant if is_instance_valid(modales.courant) else null
	var ligne := racine.find_child("CanalFrais", true, false) as HBoxContainer if racine != null else null
	var m: float = modales.banque.montant if modales.banque != null else 0.0
	var vente: bool = modales.banque != null and modales.banque.mode == "b"
	if ligne == null:
		print("UI lot12 canal visible=non canaux=%d" % e.canaux_ouverts().size())
		return
	var textes: Array = []
	for c: Button in ligne.get_children():
		var ls := c.find_children("*", "Label", true, false)
		textes.append(" ".join(ls.map(func(l: Label) -> String: return l.text)))
	var ag := _frais(e, pid, m, Frais.RESEAU, vente)
	var en := _frais(e, pid, m, Frais.EN_LIGNE, vente)
	print("UI lot12 canal visible=oui boutons=%d agence=%s ligne=%s attendu_agence=%s attendu_ligne=%s" % [ligne.get_child_count(), str(textes[0]), str(textes[1]), Format.montant(ag, e.ab_courant(), true), Format.montant(en, e.ab_courant(), true)])
	var recap_frais := racine.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text.begins_with("Frais de courtage"))
	print("UI lot12 canal ligne_frais_recap=%s" % ("non" if recap_frais.is_empty() else "oui"))


func _frais(e: EtatPartie, pid: String, m: float, canal: String, vente: bool) -> float:
	if vente:
		return float(e.devis_vente(e.joueur, pid, m, false, canal)["frais"])
	return float(e.devis_achat(pid, m, canal)["frais"])


func _lire_carnet(modales: Modales, e: EtatPartie) -> void:
	var g := modales.courant.find_child("GrilleCarnet", true, false) as GridContainer if is_instance_valid(modales.courant) else null
	var vues: Array = []
	if g != null:
		for c in g.get_children():
			var t := c as CarteProduit
			if t != null and t.visible:
				vues.append("%s:%s:%s" % [t.pid, t.etat, t.nom])
	print("UI lot12 carnet tuiles=%d %s" % [vues.size(), str(vues)])


func _texte(racine: Node, nom: String) -> String:
	var n := racine.find_child(nom, true, false) if is_instance_valid(racine) else null
	if n is Label:
		return (n as Label).text
	if n != null:
		return " ".join(n.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))
	return "(absent)"


func _oui(racine: Node, nom: String) -> String:
	return "oui" if is_instance_valid(racine) and racine.find_child(nom, true, false) != null else "non"


func _contient(racine: Node, mot: String) -> bool:
	if not is_instance_valid(racine):
		return false
	for l: Label in racine.find_children("*", "Label", true, false):
		if l.text == mot:
			return true
	return false


func _texte_prix(racine: Node) -> String:
	if not is_instance_valid(racine):
		return "(absent)"
	for l: Label in racine.find_children("*", "Label", true, false):
		if l.text.ends_with("€") or l.text.ends_with("F"):
			return l.text
	return "(absent)"
