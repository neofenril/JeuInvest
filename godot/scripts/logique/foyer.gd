class_name Foyer
extends RefCounted
## P2 « Les dilemmes du foyer » et l'humeur de Sylvie (docs/15 §2 ; lot 03, partie 03-foyer : D11 à D14).
## Fonctions statiques sur une partie (comme Cadence), sans nœud. Données : data/foyer.json. L'état vit dans
## EtatPartie.foyer (sauvegardé) ; etat_partie.gd ne contient que les points d'appel.
##
## - Éteint par défaut (D11) : foyer.actif est lu au démarrage (config.cartes, sinon foyer.json > actif) et gardé dans
##   la sauvegarde. Éteint, aucun créneau ne s'ouvre ; l'humeur existe quand même (naissance, érosion), invisible.
## - Humeur cachée de min à max ; 3 états visibles (0 contente, 1 neutre, 2 fâchée : codage de ville.regler_humeur_sylvie) ;
##   notification « humeur » (bulle) seulement quand l'état visible change.
## - Créneaux (D14) : la carte du créneau entre dans e.file (kind « carte », rang 6 de Cadence) au mois préféré, ou
##   plus tôt dans la fenêtre si le mois préféré est déjà connu comme bloqué (interruption datée connue à p − 1, p
##   ou p + 1 : le mois le plus tardif non bloqué avant p) ; elle y reste tant qu'elle ne passe pas (R-CADENCE,
##   anticipation) et la fenêtre finie, le créneau est abandonné. La carte réelle est choisie chaque mois tant
##   qu'elle attend : C00 si Sylvie est fâchée (2 fois au plus, jamais sur deux créneaux de suite ni sur un créneau
##   fixe), sinon la candidate tirée au démarrage, sinon une remplaçante ; aucune carte jouable (enfant requis, ou
##   aucun choix payable) : abandon.
## - Paiement : compte courant puis Livret A ; un choix plus cher que compte + Livret A est désactivé et refusé.
## - R-MIROIR : cartes « conso » et « revenu » recopiées chez les témoins le même mois, du même montant (un témoin
##   peut passer en négatif) ; « placement » (escargots) non ; l'effet sur le salaire est commun (salaire_base).
## - Hasard : candidates tirées au démarrage avec la graine de vie décalée (aucun tirage existant ne change).

const EPS := 0.005
const DECALAGE_GRAINE := 2000003
const PICTOS := {1: "contente", 0: "neutre", -1: "fachee"}
const CHOIX_AUCUN := "aucun"   # lot 04 (D1) : sortie d'une carte dont aucun choix n'est payable


static func donnees() -> Dictionary:
	return Donnees.charger("foyer")


static func carte(id: String) -> Dictionary:
	return donnees()["cartes"].get(id, {})


# =====================================================================
# État
# =====================================================================

## État de départ (appelé par EtatPartie.demarrer, après le calendrier).
static func etat_initial(e: EtatPartie, config: Dictionary) -> Dictionary:
	var d := donnees()
	var f := {"actif": bool(config.get("cartes", d.get("actif", false))), "humeur": int(d["humeur"]["depart"]),
		"creneaux": {}, "c00": 0, "escargots": {}, "salaire": {}, "salaires": [], "jouees": [], "derniere_cause": "",
		"revenus": []}   # lot 11 : écarts de revenu subis (evenements_vie.json, effet « revenu ») ; ancien statut / metier / annees_tendues : ignorés
	if f["actif"]:
		f["creneaux"] = _tirer_creneaux(e)
	return f


## Candidates tirées au démarrage (graine de vie décalée, un tirage par créneau : séquence stable). Une carte
## déjà tirée par un créneau précédent n'est plus candidate ; les autres candidates servent de remplaçantes.
static func _tirer_creneaux(e: EtatPartie, decalage := 0) -> Dictionary:
	var rng := Hasard.new(e.graine_vie + DECALAGE_GRAINE + decalage)
	var out := {}
	var tirees := []
	for cr: Dictionary in donnees()["creneaux"]:
		var u := rng.u()
		var cand: Array = (cr["candidates"] as Array).duplicate()
		if cr.has("si_projet") and _projet_choisi(e, str(cr["si_projet"])):
			cand.append_array(cr.get("candidates_si_projet", []))
		var dispo := cand.filter(func(x: Variant) -> bool: return not tirees.has(x))
		if dispo.is_empty():
			dispo = cand
		var id: String = dispo[int(u * dispo.size())]
		tirees.append(id)
		var autres := dispo.filter(func(x: Variant) -> bool: return x != id)
		out[cr["id"]] = {"etat": "attente", "carte": id, "remplacantes": autres, "jouee": "", "m": -1, "abandon": ""}
	return out


## Les cartes s'ouvrent-elles dans cette partie ? (drapeau de la partie et démo avec le banquier, donc Cadence)
static func actif(e: EtatPartie) -> bool:
	return bool(e.foyer.get("actif", false)) and e.banquier_actif()


## Bascule de chapitre (lot 10a bis) : les créneaux du nouveau chapitre sont tirés avec une graine propre au chapitre (aucun tirage
## de 1984 ne bouge), l'humeur, les cartes jouées et les effets de salaire continuent ; créneaux conditionnels (si_jouee / sauf_jouee :
## promotion CNAM de la continuité de Gérard, docs/47 §6).
static func changer_chapitre(e: EtatPartie, nouveau: String) -> void:
	if not bool(e.foyer.get("actif", false)):
		return
	var tires := _tirer_creneaux(e, 7919 * int(nouveau))
	var jouees: Array = e.foyer.get("jouees", [])
	var cond := {}
	for cr: Dictionary in donnees()["creneaux"]:
		for cle in ["si_jouee", "sauf_jouee"]:
			if cr.has(cle):
				var ok := false
				for j: Dictionary in jouees:
					ok = ok or (str(j["id"]) == str(cr[cle]["carte"]) and str(j["choix"]) == str(cr[cle]["choix"]))
				cond[str(cr["id"])] = ok if cle == "si_jouee" else not ok
	for k in tires:
		if not e.foyer["creneaux"].has(k) and bool(cond.get(k, true)):   # créneau conditionnel (si_jouee) : absent si la condition est fausse
			e.foyer["creneaux"][k] = tires[k]
	_programmer_promotion(e, nouveau)


## Promotion (docs/47 §6, chapitre.json > continuite.promotion ; lot 11 D3 : événement subi, plus de carte H16) : si la carte de
## formation du chapitre précédent a été prise (choix a), salaire + pct et notification (sans choix) au mois tiré dans la fenêtre ;
## sinon une bulle sans conséquence. Programmée à la bascule de chapitre (changer_chapitre).
static func _programmer_promotion(e: EtatPartie, nouveau: String) -> void:
	var p: Dictionary = Donnees.infos_chapitre(nouveau).get("continuite", {}).get("promotion", {})
	if p.is_empty() or e.foyer.has("promotion"):
		return
	var pris := false
	for j: Dictionary in e.foyer.get("jouees", []):
		if str(j["id"]) == str(p["si_carte"]) and str(j["choix"]) == "a":
			pris = true
	var rng := Hasard.new(e.graine_vie * 13 + 5)
	var deb := _mois_de(e, str(p["fenetre"][0]))
	var fin := _mois_de(e, str(p["fenetre"][1]))
	e.foyer["promotion"] = {"m": deb + int(rng.u() * float(fin - deb + 1)), "pris": pris, "fait": false}


## Notification de la promotion (ou de la bulle de remplacement) au mois tiré.
static func promotion_du_mois(e: EtatPartie, notifs: Array) -> void:
	var pr: Dictionary = e.foyer.get("promotion", {})
	if pr.is_empty() or bool(pr.get("fait", false)) or e.m < int(pr["m"]):
		return
	pr["fait"] = true
	var p: Dictionary = Donnees.infos_chapitre(e.chapitre).get("continuite", {}).get("promotion", {})
	if p.is_empty():
		return
	if not bool(pr["pris"]):
		notifs.append({"type": "voisin", "source": "rue", "cls": "neutre", "titre": "Mme Lopez", "texte": str(p.get("sinon_bulle", ""))})
		return
	# Promotion : le salaire monte dès le mois suivant (effet commun au joueur et aux témoins : R-MIROIR), notification sans pause
	ajouter_effet_salaire(e, {"pct": float(p["salaire_pct"]), "des_rel": 1})
	var pct := float(p["salaire_pct"])
	var pct_txt := (str(int(pct)) if is_equal_approx(pct, floorf(pct)) else Format.nombre(pct, 1)) + Format.ESPACE + "%"
	notifs.append({"type": "vie", "source": "maison", "cls": "gain", "picto": "billet", "montant": 0.0, "titre": str(p.get("titre", "Une promotion")),
		"texte": str(p["texte"]) + " " + Format.gabarit(str(p.get("gain", "Votre salaire augmente de {pct}.")), {"pct": pct_txt})})


## Après le rechargement d'une sauvegarde : une sauvegarde sans champ foyer (0.4 et avant) reste sans cartes (D11).
static func apres_chargement(e: EtatPartie, avait_foyer: bool) -> void:
	if not avait_foyer:
		e.foyer["actif"] = false
		e.foyer["creneaux"] = {}


## Lot 04 (D1) : réponse d'un ordre débiteur du joueur refusé pendant une carte ou un projet (rien ne bouge).
static func refus_ordre() -> Dictionary:
	return {"ok": false, "refus": "carte", "msg": str(donnees().get("ordre_refuse", "Réglez d'abord la carte du foyer."))}


# =====================================================================
# Projets (lot 04, D6) : conditions réelles, vraies seulement projets allumés (Projets)
# =====================================================================

## Le projet 2 (ou 1) choisi est-il l'option id (« P2A ») ?
static func _projet_choisi(e: EtatPartie, id: String) -> bool:
	return Projets.option_choisie(e, id)


## Une échéance de projet tombe-t-elle au mois absolu ab ?
static func _echeance_projet_en(e: EtatPartie, ab: int) -> bool:
	return Projets.echeance_en(e, ab - e.mk.ab_debut)


## Une interruption datée au mois mm ferait-elle perdre toute sa fenêtre à un créneau de carte encore à venir ?
## (utilisé pour placer le report d'un projet : D2 / R-CADENCE, les cartes ne doivent pas être sacrifiées sans besoin)
static func fenetre_condamnee(e: EtatPartie, mm: int) -> bool:
	if not actif(e):
		return false
	if Projets.choix_condamne(e, mm):
		return true
	for cr: Dictionary in donnees()["creneaux"]:
		var s: Dictionary = e.foyer["creneaux"].get(str(cr["id"]), {})
		if s.is_empty() or not (s["etat"] in ["attente", "en_file"]):
			continue
		var deb := maxi(e.m, _deb(e, cr))
		var fin := _fin(e, cr)
		var touche := false
		var libre := false
		for x in range(deb, fin + 1):
			if absi(x - mm) <= 1:
				touche = true
			else:
				libre = true
		if touche and not libre:
			return true
	return false


# =====================================================================
# Humeur
# =====================================================================

## 0 contente, 1 neutre, 2 fâchée.
static func humeur_visible(e: EtatPartie) -> int:
	return visible_de(int(e.foyer.get("humeur", 0)))


static func visible_de(h: int) -> int:
	var p: Dictionary = donnees()["humeur"]
	if h >= int(p["contente"]):
		return 0
	if h <= int(p["fachee"]):
		return 2
	return 1


static func _cle_visible(v: int) -> String:
	return ["contente", "neutre", "fachee"][v]


static func humeur_phrase(e: EtatPartie) -> String:
	return str(donnees()["phrases"][_cle_visible(humeur_visible(e))])


## Règle la valeur cachée (bornée) ; notification (bulle) si l'état visible change et que les cartes sont allumées.
static func _regler_humeur(e: EtatPartie, valeur: int, cause: String, notifs: Array) -> void:
	var p: Dictionary = donnees()["humeur"]
	var avant := humeur_visible(e)
	e.foyer["humeur"] = clampi(valeur, int(p["min"]), int(p["max"]))
	if cause != "":
		# Recette lot 11 (A1 bis) : rendue à l'enregistrement (la ligne « Cause » de « Mon foyer » l'affichait avec « {e_p} »)
		e.foyer["derniere_cause"] = str(e.rendre(cause))
	var apres := humeur_visible(e)
	if apres == avant or not actif(e):
		return
	var t: Dictionary = donnees()["notif_humeur"]
	var titre := str(t[_cle_visible(apres)])
	if apres == 1 and avant == 0:
		titre = str(t["neutre_depuis_contente"])
	# Lot 10d (A1) : gabarits ({Proche}, {e_p}…) rendus à l'émission (la bulle de la maison affiche le titre tel quel).
	notifs.append({"type": "humeur", "source": "maison", "cls": "neutre", "humeur": apres, "titre": str(e.rendre(titre)),
		"texte": str(e.rendre(str(e.foyer.get("derniere_cause", "")) if cause != "" else humeur_phrase(e) + ".")), "bulle": true})


## Naissance : humeur + naissance (appelé par EtatPartie._declencher_vie).
static func apres_naissance(e: EtatPartie, notifs: Array) -> void:
	_regler_humeur(e, int(e.foyer.get("humeur", 0)) + int(donnees()["humeur"]["naissance"]), str(donnees()["cause_naissance"]), notifs)


# =====================================================================
# Début du mois
# =====================================================================

## Salaire : effet d'une carte (C07 : + 4 % dès 01/1988), appliqué une fois au mois prévu, juste après
## l'indexation de janvier. Commun au joueur et aux témoins (salaire_base est partagé : R-MIROIR).
static func ajuster_salaire(e: EtatPartie) -> void:
	# Ancien format (un seul effet, sauvegardes de 0.6.x et de main) : lu tel quel.
	var s: Dictionary = e.foyer.get("salaire", {})
	if not s.is_empty() and not bool(s.get("applique", false)) and e.m >= int(s["m_des"]):
		e.salaire_base *= 1.0 + float(s["pct"]) / 100.0
		s["applique"] = true
	# Liste d'effets (lot 10a, M6) : { pct, m_des, m_jusqua (-1 = définitif), applique, retire }. Un effet à durée
	# (jusqua) est annulé exactement (division par le même facteur) au premier mois qui suit sa fin.
	for x: Dictionary in e.foyer.get("salaires", []):
		if not bool(x.get("applique", false)) and e.m >= int(x["m_des"]):
			e.salaire_base *= 1.0 + float(x["pct"]) / 100.0
			x["applique"] = true
		if bool(x.get("applique", false)) and not bool(x.get("retire", false)) and int(x.get("m_jusqua", -1)) >= 0 and e.m > int(x["m_jusqua"]):
			e.salaire_base /= 1.0 + float(x["pct"]) / 100.0
			x["retire"] = true


## Ajoute l'effet de salaire d'un choix : { pct, des | des_rel, jusqua? } (des : AAAA-MM ; des_rel : mois après la carte ;
## jusqua : AAAA-MM, dernier mois de l'effet, ou jusqua_rel : durée en mois depuis son début).
static func ajouter_effet_salaire(e: EtatPartie, eff: Dictionary) -> void:
	var m_des := _mois_de(e, str(eff["des"])) if eff.has("des") else e.m + int(eff.get("des_rel", 0))
	var m_jusqua := -1
	if eff.has("jusqua"):
		m_jusqua = _mois_de(e, str(eff["jusqua"]))
	elif eff.has("jusqua_rel"):
		m_jusqua = m_des + int(eff["jusqua_rel"]) - 1
	var liste: Array = e.foyer.get("salaires", [])
	liste.append({"pct": float(eff["pct"]), "m_des": m_des, "m_jusqua": m_jusqua, "applique": false, "retire": false})
	e.foyer["salaires"] = liste


## Écart de revenu subi (lot 11, evenements_vie.json > types, effet « revenu » : licenciement, chômage partiel, baisse, augmentation),
## en euros par mois, signé, au mois m (défaut : le mois courant) : somme des effets { pct, m_des, m_jusqua } actifs × salaire de base.
## Il va ENTIÈREMENT à l'épargne possible (le train de vie ne suit pas) : epargne_du_mois() = salaire - dépenses + ecart_revenu.
## Fonction pure du mois : aucun drapeau « appliqué », donc aucune dérive, et le revenu revient exactement au salaire de la table à
## la fin de la durée. Même champ (foyer["revenus"]) que le pilote carrière du lot 10c : une sauvegarde 0.7 garde son revenu acquis.
static func ecart_revenu(e: EtatPartie, m := -999) -> float:
	var mm := e.m if m == -999 else m
	var pct := 0.0
	for x: Dictionary in e.foyer.get("revenus", []):
		if mm >= int(x["m_des"]) and (int(x["m_jusqua"]) < 0 or mm <= int(x["m_jusqua"])):
			pct += float(x["pct"])
	return e.salaire_base * pct / 100.0


## Ajoute un effet de revenu : { pct, des | des_rel (mois après le déclenchement), jusqua | jusqua_rel (durée en mois depuis son début),
## id (type d'événement), texte_fin (notification au retour du salaire) }.
static func ajouter_effet_revenu(e: EtatPartie, eff: Dictionary) -> void:
	var m_des := _mois_de(e, str(eff["des"])) if eff.has("des") else e.m + int(eff.get("des_rel", 0))
	var m_jusqua := -1
	if eff.has("jusqua"):
		m_jusqua = _mois_de(e, str(eff["jusqua"]))
	elif eff.has("jusqua_rel"):
		m_jusqua = m_des + int(eff["jusqua_rel"]) - 1
	var liste: Array = e.foyer.get("revenus", [])
	var x := {"pct": float(eff["pct"]), "m_des": m_des, "m_jusqua": m_jusqua}
	if eff.has("id"):
		x["id"] = str(eff["id"])
	if str(eff.get("texte_fin", "")) != "" and m_jusqua >= 0:
		x["texte_fin"] = str(eff["texte_fin"])
		if str(eff.get("titre_fin", "")) != "":
			x["titre_fin"] = str(eff["titre_fin"])
	liste.append(x)
	e.foyer["revenus"] = liste


## Un effet de revenu négatif À DURÉE est-il actif au mois m ? (au plus un à la fois : lot 11 J2 ; une baisse permanente est un
## changement de niveau, pas un effet « actif »)
static func revenu_negatif_actif(e: EtatPartie, m: int) -> bool:
	for x: Dictionary in e.foyer.get("revenus", []):
		if float(x["pct"]) < 0.0 and int(x["m_jusqua"]) >= 0 and str(x.get("id", "")) != "" and m >= int(x["m_des"]) and m <= int(x["m_jusqua"]):
			return true
	return false


## Notification « retour du salaire » : une fois, au premier mois qui suit la fin d'un effet à durée qui porte un texte_fin.
static func fins_de_revenu(e: EtatPartie, notifs: Array) -> void:
	for x: Dictionary in e.foyer.get("revenus", []):
		if x.has("texte_fin") and not bool(x.get("fin_dite", false)) and int(x["m_jusqua"]) >= 0 and e.m > int(x["m_jusqua"]):
			x["fin_dite"] = true
			notifs.append({"type": "vie", "source": "maison", "cls": "gain", "picto": "billet", "montant": 0.0,
				"titre": str(x.get("titre_fin", "Le salaire est revenu")), "texte": str(x["texte_fin"])})


## Métier du joueur (lu dans le profil : forme selon le sexe du joueur).
static func metier(e: EtatPartie) -> String:
	var paire: Array = e.sal["profils"].get(e.profil, {}).get("metier", [])
	if paire.is_empty():
		return ""
	var f: bool = str(Gabarits.contexte(e)["joueur"]["sexe"]) == "f"
	return str(paire[mini(1 if f else 0, paire.size() - 1)])

## Usure de l'humeur chaque 1er janvier, issue des escargots. Appelé à l'entrée dans le mois (hors premier mois).
## Usure (D15) : erosion_positive pas vers 0 si l'humeur est positive, erosion_negative (0 : aucun) si elle est
## négative ; une humeur négative ne remonte que par un choix, la naissance ou la réconciliation (C00).
static func debut_mois(e: EtatPartie, notifs: Array) -> void:
	promotion_du_mois(e, notifs)
	VieLourde.rentrees_du_mois(e, notifs)   # lot 13 : assurance-vie, succession ou vente de la maison après un décès
	fins_de_revenu(e, notifs)
	if Dates.mois(e.ab_courant()) == 1:
		var h := int(e.foyer.get("humeur", 0))
		var p: Dictionary = donnees()["humeur"]
		var pas := int(p["erosion_positive"]) if h > 0 else int(p["erosion_negative"])
		if h != 0 and pas > 0:
			_regler_humeur(e, h - signi(h) * mini(pas, absi(h)), "", notifs)
	var esc: Dictionary = e.foyer.get("escargots", {})
	if not esc.is_empty() and not bool(esc.get("fait", false)) and e.m >= int(esc["m_issue"]):
		var d: Dictionary = donnees()["escargots"]
		var a := e.ab_courant()
		var rendu := float(esc["rendu"])
		e.joueur.cc += rendu
		esc["fait"] = true
		notifs.append({"type": "escargots", "source": "maison", "cls": "perte", "persistant": true,
			"montant": rendu, "titre": str(d["titre"]),
			"texte": Format.gabarit(str(d["texte"]), {"rendu": Format.entier(rendu, a), "prete": Format.entier(float(esc["prete"]), a)})})


# =====================================================================
# Créneaux (avant le choix de Cadence, chaque mois)
# =====================================================================

static func _mois_de(e: EtatPartie, d: String) -> int:
	return Dates.lire(d) - e.mk.ab_debut

## Lot 13 (M7) : un créneau « relatif_naissance » [a, b] s'ouvre de a à b mois après la naissance du calendrier (préféré : le milieu) ;
## sans naissance au calendrier, sa fenêtre datée s'applique.
static func _naissance_m(e: EtatPartie) -> int:
	for ev: Dictionary in e.calendrier:
		if str(ev["type"]) == "naissance":
			return int(ev["m"])
	return -1


static func _relatif(e: EtatPartie, cr: Dictionary) -> bool:
	return cr.has("relatif_naissance") and _naissance_m(e) >= 0


static func _deb(e: EtatPartie, cr: Dictionary) -> int:
	return _naissance_m(e) + int(cr["relatif_naissance"][0]) if _relatif(e, cr) else _mois_de(e, str(cr["fenetre"][0]))


static func _fin(e: EtatPartie, cr: Dictionary) -> int:
	return _naissance_m(e) + int(cr["relatif_naissance"][1]) if _relatif(e, cr) else _mois_de(e, str(cr["fenetre"][1]))


static func _pref(e: EtatPartie, cr: Dictionary) -> int:
	return _naissance_m(e) + (int(cr["relatif_naissance"][0]) + int(cr["relatif_naissance"][1])) / 2 if _relatif(e, cr) else _mois_de(e, str(cr["prefere"]))


## Interruption datée connue à mm − 1, mm ou mm + 1 (le créneau ne pourrait pas partir à mm). Lot 04 (D2) : les
## événements de vie aléatoires déjà tirés comptent aussi (carte → vie : un coup dur garde sa pause, mais la carte
## glisse d'abord ailleurs). strict faux : le mois mm + 1 ne compte que pour les interruptions datées « classiques »
## (repli quand toute la fenêtre est bloquée : mieux vaut « carte puis coup dur » qu'une carte abandonnée).
static func _bloque(e: EtatPartie, mm: int, strict := true) -> bool:
	if Cadence.date_connue_carte(e, mm - 1) or Cadence.date_connue_carte(e, mm):
		return true
	return Cadence.date_connue_carte(e, mm + 1) if strict else Cadence.date_connue(e, mm + 1)


## Mois à partir duquel la carte du créneau attend dans la file (D14).
static func _depart(e: EtatPartie, cr: Dictionary) -> int:
	var deb := _deb(e, cr)
	var p := _pref(e, cr)
	for strict in [true, false]:
		if not _bloque(e, p, strict):
			return p
		for mm in range(p - 1, deb - 1, -1):
			if not _bloque(e, mm, strict):
				return mm
	return p

static func _item_en_file(e: EtatPartie, sid: String) -> Dictionary:
	for it: Dictionary in e.file:
		if it.get("kind", "") == "carte" and str(it.get("creneau", "")) == sid:
			return it
	return {}


## Met à jour la file : créneaux qui s'ouvrent, carte réelle de chaque créneau en attente, abandons.
static func preparer(e: EtatPartie) -> void:
	if not actif(e):
		return
	var etats: Dictionary = e.foyer["creneaux"]
	for cr: Dictionary in donnees()["creneaux"]:
		var sid := str(cr["id"])
		var s: Dictionary = etats.get(sid, {})
		if s.is_empty() or s["etat"] in ["joue", "abandonne"]:
			continue
		var fin := _fin(e, cr)
		var it := _item_en_file(e, sid)
		if s["etat"] == "attente":
			if cr.has("sauf_echeance_projet") and _echeance_projet_en(e, Dates.lire(cr["sauf_echeance_projet"])):
				s["etat"] = "abandonne"
				s["abandon"] = "projet"
				continue
			if e.m > fin:
				s["etat"] = "abandonne"
				s["abandon"] = "fenetre"
				continue
			if e.m < _deb(e, cr) or e.m < _depart(e, cr):
				continue
			it = {"kind": "carte", "id": "", "creneau": sid, "m": e.m, "prio": 6, "source": "maison", "fin_fenetre": fin, "fixe": bool(cr.get("fixe", false))}
			e.file.append(it)
			s["etat"] = "en_file"
		elif it.is_empty():
			continue   # ouverte (modale en cours)
		if e.m > fin:
			e.file.erase(it)
			s["etat"] = "abandonne"
			s["abandon"] = "fenetre"
			continue
		var id := _carte_pour(e, cr, s)
		if id == "":
			e.file.erase(it)
			s["etat"] = "abandonne"
			s["abandon"] = "non_payable"
			continue
		it["id"] = id



## Carte réelle du créneau ce mois-ci ("" : aucune jouable).
static func _carte_pour(e: EtatPartie, cr: Dictionary, s: Dictionary) -> String:
	var c00: Dictionary = donnees()["c00"]
	if humeur_visible(e) == 2 and int(e.foyer.get("c00", 0)) < int(c00["max"]) and not bool(cr.get("fixe", false)) \
			and not _precedent_c00(e, str(cr["id"])):
		return str(c00["carte"])
	var liste := [str(s["carte"])]
	for x in s.get("remplacantes", []):
		liste.append(str(x))
	if cr.has("si_projet") and _projet_choisi(e, str(cr["si_projet"])):
		liste = _candidates_si_projet(e, cr)
	for id: String in liste:
		var c := carte(id)
		if c.is_empty() or (bool(c.get("requiert_enfant", false)) and e.enfants <= 0):
			continue
		if _payable(e, c, "a") or _payable(e, c, "b"):
			return id
	return ""


## S7 quand le projet 2 est P2A (docs/15 §2.4) : « l'autre » de C09 / C10, c'est-à-dire les candidates_si_projet
## pas encore jouées, celle tirée par un autre créneau en dernier.
static func _candidates_si_projet(e: EtatPartie, cr: Dictionary) -> Array:
	var jouees := (e.foyer.get("jouees", []) as Array).map(func(x: Dictionary) -> String: return str(x["id"]))
	var tirees := []
	for sid: String in e.foyer.get("creneaux", {}):
		if sid != str(cr["id"]):
			tirees.append(str(e.foyer["creneaux"][sid].get("carte", "")))
	var out := []
	var apres := []
	for x in cr.get("candidates_si_projet", []):
		if jouees.has(str(x)):
			continue
		if tirees.has(str(x)):
			apres.append(str(x))
		else:
			out.append(str(x))
	return out + apres


## Le créneau joué juste avant (dans l'ordre des créneaux) était-il C00 ?
static func _precedent_c00(e: EtatPartie, sid: String) -> bool:
	var prec: Dictionary = {}
	for cr: Dictionary in donnees()["creneaux"]:
		if str(cr["id"]) == sid:
			break
		var s: Dictionary = e.foyer["creneaux"].get(str(cr["id"]), {})
		if s.get("etat", "") == "joue":
			prec = s
	return str(prec.get("jouee", "")) == str(donnees()["c00"]["carte"])


# =====================================================================
# Choix d'une carte
# =====================================================================

## Prix du choix en euros (≥ 0), variante jumeaux comprise.
static func prix(e: EtatPartie, c: Dictionary, k: String) -> float:
	var ch: Dictionary = c[k]
	var f := float(ch["prix_F"])
	if ch.has("prix_jumeaux_F") and Banquier.jumeaux(e):
		f = float(ch["prix_jumeaux_F"])
	return Produits.f(f)


## Montant signé du choix (dépense < 0, revenu > 0).
static func montant(e: EtatPartie, c: Dictionary, k: String) -> float:
	var p := prix(e, c, k)
	return p if str(c[k]["sens"]) == "revenu" else -p


## Argent mobilisable pour une carte : compte courant + Livret A.
static func disponible(e: EtatPartie) -> float:
	return e.joueur.cc + e.joueur.livret


static func _payable(e: EtatPartie, c: Dictionary, k: String) -> bool:
	return montant(e, c, k) >= 0.0 or -montant(e, c, k) <= disponible(e) + EPS


static func _picto(h: Variant) -> String:
	if h is String:
		return "contente"   # « zero » : la réconciliation
	return str(PICTOS.get(clampi(int(h), -1, 1), "neutre"))


## Gabarits d'un texte de carte : {prix_a}, {prix_b}, {prenoms} et les valeurs propres à la carte (« gabarits » :
## { "promesse": "30 % » }), pour qu'aucun chiffre ne soit écrit dans les textes (lot 04, D3).
static func _remplir(e: EtatPartie, t: String, c: Dictionary) -> String:
	var a := e.ab_courant()
	var vals := {"prix_a": Format.entier(prix(e, c, "a"), a), "prix_b": Format.entier(prix(e, c, "b"), a),
		"prenoms": Banquier.prenoms_enfants(e)}
	var propres: Dictionary = c.get("gabarits", {})
	for k in propres:
		var v: Variant = propres[k]
		# valeur par profil (lot 10c) : { "technicien": "…", "christine": "…", "defaut": "…" }, sans genre en dur (jetons {e})
		vals[k] = str((v as Dictionary).get(e.profil, (v as Dictionary).get("defaut", ""))) if v is Dictionary else str(v)
	return Format.gabarit(t, vals)


static func texte_carte(e: EtatPartie, c: Dictionary) -> String:
	var t := str(c.get("texte_jumeaux", c["texte"])) if Banquier.jumeaux(e) else str(c["texte"])
	return _remplir(e, t, c)


## Contenu de la modale « carte » ouverte (contrat du lot 03 §5.3 bis).
static func contenu(e: EtatPartie) -> Dictionary:
	var it := e.modale
	var id := str(it.get("id", ""))
	var c := carte(id)
	var a := e.ab_courant()
	var dispo := disponible(e)
	var ch := []
	for k in ["a", "b"]:
		var mt := montant(e, c, k)
		var desactive := not _payable(e, c, k)
		var manque := maxf(0.0, -mt - dispo) if desactive else 0.0
		var sous := Format.ecart(mt, a)
		if desactive:
			sous = Format.gabarit(str(donnees()["manque"]), {"x": Format.entier(manque, a)})
		var h: Variant = c[k]["humeur"]
		var entree := {"id": k, "titre": str(c[k]["libelle"]), "montant": mt, "humeur": h if h is String else int(h),
			"picto": _picto(h), "desactive": desactive, "manque": manque, "sous": sous}
		ch.append(entree)
	var sortie := {"kind": "carte", "source": str(it.get("source", "maison")), "date": Dates.texte(a, true), "ab": a, "id": id,
		"creneau": str(it.get("creneau", "")), "titre": str(c["titre"]), "texte": texte_carte(e, c), "type": str(c["type"]),
		"disponible": dispo, "choix": ch}
	return sortie


## « aucun » (lot 04, D1) n'est accepté que si aucun des deux choix n'est payable.
static func choix_valide(e: EtatPartie, choix_id: String) -> bool:
	var c := carte(str(e.modale.get("id", "")))
	if c.is_empty():
		return false
	if choix_id == CHOIX_AUCUN:
		return not _payable(e, c, "a") and not _payable(e, c, "b")
	return choix_id in ["a", "b"] and _payable(e, c, choix_id)


## Choix par défaut (resolution_auto) : le moins cher payable (le plus grand montant signé).
static func choix_auto(e: EtatPartie) -> String:
	return choix_politique(e, "epargner")


## Politiques de test (StrategieTest) : depenser (le plus cher payable), epargner (le moins cher), alterner.
static func choix_politique(e: EtatPartie, politique: String) -> String:
	var c := carte(str(e.modale.get("id", "")))
	if politique == "alterner":
		politique = "depenser" if (e.foyer.get("jouees", []) as Array).size() % 2 == 0 else "epargner"
	var ma := montant(e, c, "a")
	var mb := montant(e, c, "b")
	var pa := _payable(e, c, "a")
	var pb := _payable(e, c, "b")
	if not pa and not pb:
		return CHOIX_AUCUN   # filet (D1) : « Pas les moyens ce mois-ci »
	if not pa:
		return "b"
	if not pb:
		return "a"
	if politique == "depenser":
		return "a" if ma <= mb else "b"
	return "a" if ma > mb else "b"


## Ligne de conséquence (D13).
static func consequence(e: EtatPartie, c: Dictionary, k: String) -> String:
	var mt := montant(e, c, k)
	var a := e.ab_courant()
	if str(c["type"]) == "conso" and mt < -EPS:
		var taux := Marche.taux_livret(a)
		var vf := -mt * pow(1.0 + taux / 100.0, float(e.m_fin - e.m) / 12.0)
		return Format.gabarit(str(donnees()["consequence_depense"]), {"taux": Banquier.taux_txt(taux), "montant": Format.entier(-mt, a),
			"vf": Format.entier(vf, a), "annee": str(Dates.annee(e.ab_de(e.m_fin)))})
	# Lot 04 (D4, docs/23 G1.3) : un revenu montre la somme reçue puis la réplique ; sinon la réplique de Sylvie
	if str(c[k]["sens"]) == "revenu" and mt > EPS and c[k].has("replique"):
		var gab := str(donnees().get("gabarits", {}).get("consequence_revenu", ""))
		if gab == "":
			return str(c[k]["replique"])
		return Format.gabarit(gab, {"montant": Format.entier(mt, a), "replique": str(c[k]["replique"])})
	if c[k].has("replique"):
		return str(c[k]["replique"])
	return _remplir(e, str(c["pourquoi"]), c)


## Résout la carte ouverte : paiement, R-MIROIR, humeur, effets (salaire, escargots), historique.
## vu : contenu affiché (complété de la conséquence et du montant pour l'historique).
static func resoudre(e: EtatPartie, choix_id: String, vu: Dictionary) -> Dictionary:
	var it := e.modale
	var id := str(it.get("id", ""))
	var c := carte(id)
	var a := e.ab_courant()
	if choix_id == CHOIX_AUCUN:
		return _resoudre_aucun(e, c, vu)
	var mt := montant(e, c, choix_id)
	var notifs := []
	# Paiement : compte courant puis Livret A
	e.joueur.cc += mt
	if e.joueur.cc < 0.0 and e.joueur.livret > 0.0 and mt < 0.0:
		e.retirer_livret(e.joueur, minf(e.joueur.livret, -e.joueur.cc))
	# R-MIROIR : la même dépense (ou rentrée) chez les témoins, sauf un placement
	if str(c["type"]) != "placement" and absf(mt) > 0.0:
		for k in e.temoins:
			e.temoins[k].cc += mt
		e._compter_epargne(mt, a)
	var ch: Dictionary = c[choix_id]
	if ch.has("salaire"):
		var effets: Variant = ch["salaire"]
		for eff: Dictionary in (effets if effets is Array else [effets]):
			ajouter_effet_salaire(e, eff)

	var esc: Dictionary = donnees()["escargots"]
	if id == str(esc["carte"]) and choix_id == str(esc["choix"]):
		e.foyer["escargots"] = {"m_pret": e.m, "m_issue": e.m + int(esc["delai"]), "prete": -mt, "rendu": Produits.f(float(esc["rendu_F"])), "fait": false}
	if id == str(donnees()["c00"]["carte"]):
		e.foyer["c00"] = int(e.foyer.get("c00", 0)) + 1
	# Humeur
	var avant := humeur_visible(e)
	var h: Variant = ch["humeur"]
	var cause := str(ch.get("replique", ch["libelle"]))
	if h is String:
		_regler_humeur(e, 0, cause, notifs)
	elif int(h) != 0:
		_regler_humeur(e, int(e.foyer.get("humeur", 0)) + int(h), cause, notifs)
	var cons := consequence(e, c, choix_id)
	var s: Dictionary = e.foyer["creneaux"].get(str(it.get("creneau", "")), {})
	if not s.is_empty():
		s["etat"] = "joue"
		s["jouee"] = id
		s["m"] = e.m
	# Recette lot 11 (A1) : titre et libellé rendus à l'enregistrement (« {Proche} fait la tête » s'affichait tel quel dans « Mon foyer »)
	(e.foyer["jouees"] as Array).append({"id": id, "creneau": str(it.get("creneau", "")), "titre": str(e.rendre(str(c["titre"]))), "choix": choix_id,
		"libelle": str(e.rendre(str(ch["libelle"]))), "montant": mt, "humeur_effet": h if h is String else int(h), "picto": _picto(h), "m": e.m, "ab": a})
	e._enregistrer_hist()
	vu["consequence"] = cons
	vu["montant_choisi"] = mt
	return {"choix": choix_id, "kind": "carte", "montant": mt, "consequence": cons, "humeur_avant": avant,
		"humeur_apres": humeur_visible(e), "notifs": notifs}


## Filet (lot 04, D1) : aucun choix payable (disponible tombé sous les deux prix) : la carte se ferme sans rien
## payer ni changer l'humeur ; elle compte comme jouée (choix « aucun »).
static func _resoudre_aucun(e: EtatPartie, c: Dictionary, vu: Dictionary) -> Dictionary:
	var it := e.modale
	var h := humeur_visible(e)
	var cons := str(donnees().get("pas_les_moyens", "Pas les moyens ce mois-ci."))
	var s: Dictionary = e.foyer["creneaux"].get(str(it.get("creneau", "")), {})
	if not s.is_empty():
		s["etat"] = "joue"
		s["jouee"] = str(it.get("id", ""))
		s["m"] = e.m
	(e.foyer["jouees"] as Array).append({"id": str(it.get("id", "")), "creneau": str(it.get("creneau", "")), "titre": str(e.rendre(str(c.get("titre", "")))),
		"choix": CHOIX_AUCUN, "libelle": cons.trim_suffix("."), "montant": 0.0, "humeur_effet": 0, "picto": "neutre", "m": e.m, "ab": e.ab_courant()})
	vu["consequence"] = cons
	vu["montant_choisi"] = 0.0
	vu["choix_libelle"] = cons.trim_suffix(".")
	return {"choix": CHOIX_AUCUN, "kind": "carte", "montant": 0.0, "consequence": cons, "humeur_avant": h, "humeur_apres": h, "notifs": []}


## Entrée d'historique d'une carte (appelé par EtatPartie._historiser_modale) : montant du choix, ligne de conséquence.
static func completer_historique(entree: Dictionary, c: Dictionary) -> void:
	# Lot 10d (M6) : jamais « 0 F » pour une carte sans montant
	var mt := float(c.get("montant_choisi", 0.0))
	entree["montant"] = mt
	entree["a_montant"] = absf(mt) > EPS
	entree["resume"] = EtatPartie.resume_texte(str(c.get("consequence", "")))
	if c.has("choix_libelle"):
		entree["choix"] = str(c["choix_libelle"])


# =====================================================================
# Lecture (vague 3)
# =====================================================================

## Cartes jouées, de la plus ancienne à la plus récente (copie).
static func cartes_jouees(e: EtatPartie) -> Array:
	# Rendu aussi à la lecture : les sauvegardes d'avant le correctif (lot 11, A1) portent des titres non rendus.
	var out: Array = []
	for j: Dictionary in (e.foyer.get("jouees", []) as Array):
		var d: Dictionary = j.duplicate(true)
		d["titre"] = str(e.rendre(str(d.get("titre", ""))))
		d["libelle"] = str(e.rendre(str(d.get("libelle", ""))))
		out.append(d)
	return out


## Montant d'une carte jouée tel qu'il s'écrit dans une ligne (« Mon foyer », relecture) : la somme signée, sinon "" (jamais « 0 F »).
## j : un élément de cartes_jouees().
static func montant_joue_txt(j: Dictionary, a: int) -> String:
	var mt := float(j.get("montant", 0.0))
	return Format.ecart(mt, a) if absf(mt) > EPS else ""


## Résumé des créneaux (tests et compte rendu) : { Sid: { etat, carte (tirée), jouee, m, abandon } }.
static func creneaux(e: EtatPartie) -> Dictionary:
	return (e.foyer.get("creneaux", {}) as Dictionary).duplicate(true)
