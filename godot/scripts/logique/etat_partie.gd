class_name EtatPartie
extends RefCounted
## Moteur d'une partie : état, déroulé d'un mois (03 §3.3), ordres, événements, témoins.
## Port de jeu/js/moteur.js, réduit au périmètre de la démo. Aucune dépendance aux nœuds.
## Montants internes en euros courants. m = index du mois dans la période (0 = janvier 1978 en P1).
##
## Chaque notification et chaque modale porte une « source » (maison | banque | media) : le bâtiment
## de la ville que l'interface anime.
##
## Démo V2 (config « banquier ») : les produits n'existent pour le joueur qu'après leur présentation par
## M. Lefranc (Banquier), la cadence des interruptions suit 13 §5.3, la naissance et l'héritage sont scriptés.

const EPS := 0.005
const VERSION_ETAT := 3          # 2 : historique, versements automatiques ; 3 (lot 02) : flux du mois, cadence V3, migration douce
const HISTORIQUE_MAX := 1200   # limite de l'historique conservé (lot 10a : une partie de 10 ans en produit ~150, mesuré par test_bascule ; marge x8)

## Émis quand le mois courant entre dans un autre chapitre (lot 09, D2) ; jamais avec les données réelles du lot 09.
signal chapitre_change(ancien: String, nouveau: String)

# --- Configuration ---
var id_periode := "P1"
var chapitre := ""                # chapitre actif (recalculé à chaque entrée de mois, jamais sauvegardé) ; config["chapitre"] = chapitre de départ
var profil := "jeune"
var graine_vie := 1
var sans_vie := false
var config_depart: Dictionary = {}
var naissances_aleatoires := true
var naissance_scriptee: Dictionary = {}   # { d: "AAAA-MM", jumeaux_proba }

# --- Données ---
var mk: Marche
var per: Dictionary
var regles: Dictionary
var sal: Dictionary
var vie: Dictionary

# --- État ---
var m := 0
var m_depart := 0
var m_fin := 179
var salaire_base := 0.0
var joueur := Portefeuille.new()
var temoins: Dictionary = {}      # "matelas" | "livret" | "indice" -> Portefeuille
var calendrier: Array = []        # événements de vie tirés au départ : { m, type, M, montant, resolu… }
var file: Array = []              # modales en attente : { kind, id | idx, m, prio, source, … }
var modale: Dictionary = {}       # modale ouverte ({} si aucune)
var choix: Array = []             # choix faits face aux événements de marché
var panique: Array = []           # fenêtres de 3 mois après un événement « - »
var epargne_nette := 0.0          # = patrimoine de Tonton Matelas
var bag_mis := 0.0                # baguettes mises de côté (objectif « battre l'inflation »)
var decouvert_mois := 0
var enfants := 0                  # chaque enfant ajoute une part du salaire aux dépenses (03 §6.2)
var fin := ""                     # "" | "fin" | "faillite" | "abandon"
var hist: Dictionary = {}         # séries mensuelles : j, mis, matelas, livret, indice
var stats: Dictionary = {}
var journal: Array = []
var banque: Dictionary = {"actif": false}   # état du banquier (Banquier.etat_initial) en démo V2
## Historique des pop-ups (retour du joueur du 27/10/2026), du plus ancien au plus récent : chaque
## notification et chaque modale résolue, avec le contenu complet pour la relecture (voir _historiser).
var historique: Array = []
## Flux du dernier changement de mois (P4, docs/15 §1.1) : revenus (intérêts acquis, coupons, dividendes) et
## frais (gestion, versements automatiques) du joueur. Voir flux_du_mois().
var flux_mois: Dictionary = {}
## Vrai pendant le saut « jusqu'au prochain courrier » (réglé par l'autoload Partie, jamais sauvegardé) :
## les entrées d'historique créées pendant ce temps sont « non lues ».
var saut_en_cours := false
## P2 « Les dilemmes du foyer » (lot 03-foyer) : humeur de Sylvie, créneaux, cartes jouées. Règles : Foyer (foyer.gd).
var foyer: Dictionary = {}
## P1 « Les projets du foyer » (lot 04) : réglage, état des deux projets, apports gardés. Règles : Projets (projets.gd).
var projets: Dictionary = {}
## P3 « La rue » (lot 05-L) : Jean-Mi (témoin « jeanmi », état de son plan en francs), état du quartier (notifications,
## passages vus, réglage actif), instantané du krach. Règles : Quartier (quartier.gd) et Krach (krach.gd).
var jeanmi: Dictionary = {}
var quartier: Dictionary = {}
var instantane_k: Dictionary = {}
## Lot 07-L : titre d'époque et record. stats_titre = mesures de la partie (Titres.stats_initiales) ; retours = nombre de
## retours en arrière du joueur (sauvegarde manuelle, lot SV : toujours 0 avant) ; une partie avec retours ne bat pas le record.
var stats_titre: Dictionary = {}
## Lot 11 J3 : frais payés par le joueur selon le canal de courtage ({reseau, en_ligne}, en euros), sauvegardé.
var frais_par_canal: Dictionary = {}
## Lot 12 O1 : état du curseur d'objectif (Objectifs.etat_initial) ; {} sans objectif choisi. L'objectif lui-même est config_depart["objectif"].
var objectif_etat: Dictionary = {}
var retours := 0
## Lot 10a (M3) : bilan de chaque chapitre déjà terminé { id : { titre: {id, nom, pourquoi, ordre}, ecart_pct, rang, annee_fin, patrimoine } },
## pris au changement de chapitre (avec les données et les paramètres du chapitre qui se termine). Sauvegardé.
var chapitres_bilan: Dictionary = {}
## Chapitre de départ de la partie (config["chapitre"], à défaut le chapitre par défaut de l'index).
var chapitre_depart: String:
	get:
		return str(config_depart.get("chapitre", Donnees.index().get("chapitre_defaut", "")))


# =====================================================================
# Création
# =====================================================================

## config : { periode, profil, graine_vie, sans_vie, debut: "AAAA-MM", fin: "AAAA-MM", cc_depart, livret_depart,
## banquier: bool, naissance: { d, jumeaux_proba }, naissances_aleatoires: bool }.
## debut / fin permettent de jouer une tranche de la période. Renvoie le résultat du premier mois.
func demarrer(config: Dictionary = {}) -> Dictionary:
	_configurer(config)
	m = m_depart
	enfants = (config.get("enfants_initiaux", []) as Array).filter(func(x: Variant) -> bool: return bool((x as Dictionary).get("a_charge", true))).size()   # lot 13 (M9) : « a_charge: false » = enfant adulte, indépendant : aucun poids sur le budget   # lot 10a bis : enfants déjà nés du profil (Christine : 2)
	salaire_base = valeur_table(profil, Dates.annee(ab_courant())) * _coef_rampe(ab_courant())
	temoins ={"matelas": Portefeuille.new(), "livret": Portefeuille.new(), "indice": Portefeuille.new(), "jeanmi": Portefeuille.new()}
	for k in ["j", "mis", "matelas", "livret", "indice", "jeanmi"]:
		var serie := []
		serie.resize(mk.nb_mois())
		serie.fill(0.0)
		hist[k] = serie
	stats = {"ordres": 0, "frais": 0.0, "impots": 0.0, "agios": 0.0, "paniques": [], "ventes_forcees": [],
		"somme_part_cc": 0.0, "somme_part_livret": 0.0, "nb_mois": 0, "faillite_m": -1, "utilises": [],
		"dividendes": {}, "dividende_vu": false}
	banque = Banquier.etat_initial() if bool(config.get("banquier", false)) else {"actif": false}
	calendrier = _tirer_calendrier()
	foyer = Foyer.etat_initial(self, config)
	projets = Projets.etat_initial(self, config)
	jeanmi = Quartier.jeanmi_initial()
	quartier = Quartier.quartier_initial()
	quartier["actif"] = bool(config.get("rue", Donnees.charger("rue").get("actif", false)))
	quartier["evts"] = []
	instantane_k = {}
	stats_titre = Titres.stats_initiales()
	frais_par_canal = {Frais.RESEAU: 0.0, Frais.EN_LIGNE: 0.0}
	chapitres_bilan = {}
	retours = 0
	objectif_etat = Objectifs.etat_initial(self) if Objectifs.actif(self) else {}   # objectif fourni par la configuration (tests) : sans entrée d'historique
	# État de départ garni (démonstration) : le joueur a un compte et un livret ; les témoins reçoivent
	# le même capital en argent (03 §7.8) et le placent selon leur règle. Compté comme épargne.
	var cc0 := float(config.get("cc_depart", 0.0))
	var livret0 := float(config.get("livret_depart", 0.0))
	if cc0 + livret0 > 0.0:
		joueur.cc += cc0
		joueur.livret += livret0
		for k in temoins:
			temoins[k].cc += cc0 + livret0
		_compter_epargne(cc0 + livret0, ab_courant())
	flux_mois = _flux_vide()
	var res := _entrer_mois(true)
	_historiser_notifs(res["notifs"], m)
	res["flux"] = flux_du_mois()
	return res


## Lit la configuration et charge les données (aussi utilisé au rechargement d'une sauvegarde).
func _configurer(config: Dictionary) -> void:
	config_depart = config.duplicate(true)
	id_periode = config.get("periode", "P1")
	profil = config.get("profil", "jeune")
	graine_vie = int(config.get("graine_vie", 1))
	sans_vie = bool(config.get("sans_vie", false))
	naissances_aleatoires = bool(config.get("naissances_aleatoires", true))
	naissance_scriptee = config.get("naissance", {})
	mk = Marche.pour_periode(id_periode)
	per = mk.periode
	var ab_debut_jeu := Dates.lire(config["debut"]) if config.has("debut") else mk.ab_debut
	var chap := Donnees.chapitre_de(ab_debut_jeu)
	chapitre = chap if chap != "" else str(config.get("chapitre", Donnees.index().get("chapitre_defaut", "")))
	Donnees.regler_chapitre(chapitre)
	regles = Donnees.regles()
	sal = Donnees.salaires()
	vie = Donnees.vie()
	m_depart = Dates.lire(config["debut"]) - mk.ab_debut if config.has("debut") else 0
	m_fin = Dates.lire(config["fin"]) - mk.ab_debut if config.has("fin") else mk.nb_mois() - 1
	var m_max := mk.nb_mois() - 1
	if config.has("chapitre") and Donnees.derniere_annee() > 0:   # partie par chapitres : fin à la dernière année implémentée (D3)
		m_fin = mini(m_fin, Dates.ab(Donnees.derniere_annee(), 12) - mk.ab_debut)
	m_depart = clampi(m_depart, 0, m_max)
	m_fin = clampi(m_fin, m_depart, m_max)


func banquier_actif() -> bool:
	return bool(banque.get("actif", false))


# =====================================================================
# Accès de base
# =====================================================================

func ab_courant() -> int:
	return mk.ab_debut + m


func ab_de(mois: int) -> int:
	return mk.ab_debut + mois


func cours(id: String, mois: int = -999) -> float:
	return mk.cours(id, m if mois == -999 else mois)


func indice(mois: int = -999) -> float:
	return mk.valeur_indice(m if mois == -999 else mois)


func produit(id: String) -> Dictionary:
	if id == "livret":
		return {"id": "livret", "type": "livret", "nom": "Livret A", "court": "Livret A"}
	if id == "cc":
		return {"id": "cc", "type": "cc", "nom": "Compte courant", "court": "Compte courant"}
	if id in ["pel", "emprunt", "av"]:
		var info := Banquier.info_produit(id).duplicate()
		info["id"] = id
		return info
	return mk.infos.get(id, {})


## L'offre publique d'un produit (Saint-Gobain, 11/1986) est-elle ouverte à la date courante ?
func en_offre(id: String) -> bool:
	var o: Dictionary = produit(id).get("offre", {})
	if o.is_empty():
		return false
	for d in o.get("mois", []):
		if Dates.lire(d) == ab_courant():
			return true
	return false


## Produits proposés au joueur à la date courante. Démo V2 : seulement ceux que M. Lefranc a présentés.
func produits_achetables() -> Array:
	var out := []
	if banquier_actif():
		for id in Banquier.ordre_carnet():
			if Banquier.presente(self, id) and (id in ["livret", "pel", "emprunt", "av"] or (mk.disponible(id, ab_courant()) and Produits.achetable(id, ab_courant()))):
				out.append(id)
		return out
	for id in per.get("achetables", ["livret"]):
		if id == "livret" or mk.disponible(id, ab_courant()):
			out.append(id)
	return out


func tous() -> Array:
	return [joueur, temoins["matelas"], temoins["livret"], temoins["indice"], temoins["jeanmi"]]


func prenom() -> String:
	var pn: Dictionary = sal["profils"][profil]["prenoms"]
	return str(config_depart.get("prenom", pn.get(id_periode, pn.get("P1", ""))))   # lot 13 : la période dérivée P0 (chapitre 1977) a les prénoms de P1


func journaliser(texte: String) -> void:
	_journaliser(texte)


## Argent reçu par tous (héritage) : la même vie pour le joueur et les témoins.
func recevoir_tous(montant: float) -> void:
	for w in tous():
		w.cc += montant
	_compter_epargne(montant, ab_courant())
	_enregistrer_hist()


# =====================================================================
# Salaires et dépenses
# =====================================================================

## Valeur de la table des salaires (colonne champ) à l'année x, en euros, interpolée géométriquement.
func valeur_table(champ: String, x: float) -> float:
	var t: Array = sal["table"]
	var v := func(r: Dictionary) -> float: return Format.vers_euros(float(r[champ]), r["devise"])
	if x <= float(t[0]["annee"]):
		return v.call(t[0])
	for i in range(t.size() - 1):
		var a0 := float(t[i]["annee"])
		var a1 := float(t[i + 1]["annee"])
		if x >= a0 and x <= a1:
			var v0: float = v.call(t[i])
			var v1: float = v.call(t[i + 1])
			return v0 * pow(v1 / v0, (x - a0) / (a1 - a0))
	return v.call(t[t.size() - 1])


## Coefficient de rampe de salaire à la date courante (1,0 hors départ 1977) : les planchers du PEL le suivent (Produits.suivre_rampe).
func coef_salaire() -> float:
	return _coef_rampe(ab_courant())


## Rampe de salaire d'un chapitre (lot 13, M-S1 ; config.rampe_salaire = { "depart": 0.55, "fin": "1984-01" }) : coefficient du salaire
## du profil, linéaire par mois du début de la partie (valeur « depart ») au mois « fin » (1,0 exactement), puis 1,0. Sans clé : 1,0.
## Le salaire (et celui des témoins : salaire_base est partagé) vaut table × coefficient ; les événements de vie le multiplient comme avant.
func _coef_rampe(a: int) -> float:
	var r: Dictionary = config_depart.get("rampe_salaire", {})
	if r.is_empty():
		return 1.0
	var a0 := m_depart + mk.ab_debut
	var a1 := Dates.lire(str(r["fin"]))
	if a >= a1 or a1 <= a0:
		return 1.0
	var c0 := float(r["depart"])
	return c0 + (1.0 - c0) * float(maxi(a, a0) - a0) / float(a1 - a0)


## Hausse des prix sur 12 mois à la date courante, en % (lot 13 : bloc des prix de l'interface, seuil 5 %).
func inflation_12_mois() -> float:
	return Marche.inflation_12_mois(ab_courant())


func smn(annee: int) -> float:
	return valeur_table("smn", annee)


func _params_depenses(annee: int) -> Dictionary:
	var p: Dictionary = sal["depenses"][0]
	for d in sal["depenses"]:
		if int(d["de"]) <= annee:
			p = d
	return p


## Dépenses du mois (03 §5.2) : { loyer, vie, enfants, total }. La vie courante comprend le coût des enfants.
func depenses(a: int = -1) -> Dictionary:
	if a < 0:
		a = ab_courant()
	var p := _params_depenses(Dates.annee(a))
	var part_loyer := (float(p["loyer"]) + float(sal["ajustLoyer"][profil])) / 100.0
	var loyer := salaire_base * part_loyer
	var cout_enfants := enfants * cout_mensuel_enfant()
	var vie_courante := salaire_base * (1.0 - float(p["epargne"][profil]) / 100.0 - part_loyer) + cout_enfants
	return {"loyer": loyer, "vie": vie_courante, "enfants": cout_enfants, "total": loyer + vie_courante}


## Coût mensuel d'un enfant (part du salaire, allocations déduites : 03 §6.2).
func cout_mensuel_enfant() -> float:
	return salaire_base * float(vie.get("naissance", {}).get("cout_mensuel_par_enfant", 0.09))


## Épargne possible du mois : salaire - dépenses + écart de revenu subi (lot 11 : licenciement, chômage partiel, baisse, augmentation ;
## il ne change pas le train de vie).
func epargne_du_mois() -> float:
	return salaire_base - float(depenses()["total"]) + Foyer.ecart_revenu(self)


## Métier du joueur (lu dans le profil).
func metier() -> String:
	return Foyer.metier(self)


## Part du salaire qu'il reste possible d'épargner (A21), avec nb enfants à l'année donnée.
func part_epargne(annee: int, nb_enfants: int) -> float:
	var p := _params_depenses(annee)
	return (float(p["epargne"][profil]) - nb_enfants * float(vie["naissance"]["cout_mensuel_par_enfant"]) * 100.0) / 100.0


# =====================================================================
# Valorisation
# =====================================================================

func valeur_ligne(w: Portefeuille, id: String, mois: int = -999) -> float:
	var p := cours(id, mois)
	return 0.0 if is_nan(p) else w.qte(id) * p


func valeur_risquee(w: Portefeuille, mois: int = -999) -> float:
	var s := 0.0
	for id in w.lignes:
		if produit(id).get("monetaire", false):
			continue   # une SICAV monétaire n'est pas un placement risqué (lot 10a bis)
		s += valeur_ligne(w, id, mois)
	return s


## Valeur de la bourse du joueur pour le krach et le Sang-froid (lot 12, M3/M4) : valeur_risquee SANS l'or (qui n'est ni une action ni une SICAV
## pour la modale du krach, la vente « tout vendre » et les ventes de panique ; l'or reste dans valeur_risquee et le patrimoine).
func valeur_bourse(w: Portefeuille, mois: int = -999) -> float:
	var s := 0.0
	for id in w.lignes:
		if produit(id).get("monetaire", false) or Produits.est_or(str(id)):
			continue
		s += valeur_ligne(w, id, mois)
	return s


func patrimoine(w: Portefeuille, mois: int = -999) -> float:
	var enveloppes := 0.0
	if not w.pea.is_empty() or not w.scpi.is_empty():   # lot 10a : PEA (espèces et titres) et parts de SCPI à leur valeur de revente
		enveloppes = Enveloppes.valeur_pea(self, w, mois) + Enveloppes.valeur_scpi(w, ab_de(mois) if mois != -999 else ab_courant())
	return w.cc + w.livret + valeur_risquee(w, mois) + w.valeur_epargne() + Projets.apport(self, w) + enveloppes


## Enveloppe qui porte la ligne du joueur : "pea" si le PEA la détient, sinon "" (compte-titres).
func enveloppe(id_ligne: String) -> String:
	return "pea" if (joueur.pea.get("lignes", {}) as Dictionary).has(id_ligne) else ""


## Ventes différées du joueur (SCPI) : [{produit, parts, m_ordre, m_execution, estime}].
func ventes_differees() -> Array:
	return joueur.ventes_differees.duplicate(true)


func ouvrir_pea() -> bool:
	return bool(Enveloppes.ouvrir_pea(self, joueur)["ok"])


func vendre_scpi(parts: int) -> bool:
	return bool(_decision(Enveloppes.vendre_scpi(self, joueur, parts))["ok"])


func annuler_vente_differee(index: int) -> bool:
	return Enveloppes.annuler_vente(joueur, index)


## Plus-value latente d'une ligne (valeur − coût de revient, frais d'achat compris).
func plus_value_latente(w: Portefeuille, id: String) -> float:
	return valeur_ligne(w, id) - w.cout(id)


func _compter_epargne(flux: float, a: int) -> void:
	epargne_nette += flux
	bag_mis += flux / Marche.baguette(a)


## Écart entre le patrimoine du joueur et celui de Tata Livret (03 §7.8) : la même vie (salaire,
## dépenses, coups durs), mais tout sur le compte courant et le Livret A, dans la limite du plafond.
## Positif : les choix du joueur ont fait mieux que « tout au Livret A ». mois = -999 : maintenant.
## Les courriers en attente sont comptés comme déjà payés (ou encaissés) : les témoins, eux, règlent
## tout de suite ; sans cela l'écart sauterait le temps d'ouvrir la lettre.
func ecart_livret(mois: int = -999) -> float:
	if mois == -999 or mois == m:
		return patrimoine(joueur) + vie_en_attente() - patrimoine(temoins["livret"])
	return float(hist["j"][mois]) - float(hist["livret"][mois])


## Somme signée des événements de vie déclenchés mais pas encore réglés par le joueur (courriers ouverts
## ou en file) : négative pour une facture, positive pour une prime.
func vie_en_attente() -> float:
	var s := 0.0
	for e in calendrier:
		if e.get("declenche", false) and not e.get("resolu", false) and e["type"] != "naissance":
			s += float(e.get("montant", 0.0)) * (1.0 if _type_vie(e["type"])["effet"] == "gain" else -1.0)
	return s


# =====================================================================
# Jumeau sans frais (11 §5.2, formule 7)
# =====================================================================

## Paramètre facultatif d'un fonds (lot 11 J4 : entree, gestion, courtage, pea) : sur le produit de la période de marché, sinon dans le catalogue.
func param_fonds(id: String, cle: String, defaut: Variant) -> Variant:
	var pr := produit(id)
	if pr.has(cle):
		return pr[cle]
	return Donnees.produit(id).get(cle, defaut)


## Frais de gestion annuels d'un fonds (%) : champ « gestion » du produit (lot 11 J4), sinon regles.json > sicav > gestion.
func gestion_de(id: String) -> float:
	return float(param_fonds(id, "gestion", regles["sicav"]["gestion"]))


## Facteur cumulé des frais de gestion du fonds jusqu'à la fin du mois (case m + 1 de la VL).
func _facteur_gestion(mois: int, id := "sicav") -> float:
	return pow(1.0 - gestion_de(id) / 100.0 / 12.0, mois + 1)


## Cours « sans frais » : la SICAV sans ses frais de gestion ; une action à son cours.
func cours_sans_frais(id: String, mois: int = -999) -> float:
	var mm := m if mois == -999 else mois
	var p := cours(id, mm)
	if produit(id).get("type", "") == "sicav":
		return p / _facteur_gestion(mm, id)
	return p


func valeur_ombre_ligne(w: Portefeuille, id: String) -> float:
	if not w.lignes.has(id):
		return 0.0
	var p := cours_sans_frais(id)
	return 0.0 if is_nan(p) else float(w.lignes[id].get("qte_ombre", w.lignes[id]["qte"])) * p


## Ce que les frais ont coûté depuis le début : frais payés plus les gains qu'ils auraient produits.
func cout_frais_total(w: Portefeuille) -> float:
	var s := w.ombre_realise
	for id in w.lignes:
		s += valeur_ombre_ligne(w, id) - valeur_ligne(w, id)
	if not w.av.is_empty():
		s += float(w.av["ombre"]) + float(w.av["ombre_courus"]) - float(w.av["valeur"]) - float(w.av["courus"])
	return s


func frais_payes() -> float:
	return float(stats.get("frais", 0.0))


func manque_a_gagner() -> float:
	return maxf(0.0, cout_frais_total(joueur) - frais_payes())


func _noter_frais(w: Portefeuille, frais: float, canal := "") -> void:
	if w != joueur or frais <= 0.0:
		return
	stats["frais"] += frais
	var c := _canal(canal)
	frais_par_canal[c] = float(frais_par_canal.get(c, 0.0)) + frais
	if banquier_actif():
		banque["frais_annee"] = float(banque.get("frais_annee", 0.0)) + frais


func _noter_utilise(id: String) -> void:
	var u: Array = stats.get("utilises", [])
	if not u.has(id):
		u.append(id)
	stats["utilises"] = u


# =====================================================================
# Ordres : achat
# =====================================================================

## Canaux de courtage ouverts (lot 11 J3) : le réseau toujours ; « en_ligne » après la présentation du produit courtage_en_ligne.
func canaux_ouverts() -> Array:
	var l := [Frais.RESEAU]
	if Banquier.presente(self, Frais.PRODUIT_EN_LIGNE):
		l.append(Frais.EN_LIGNE)
	return l


func canal_defaut() -> String:
	return Frais.RESEAU


## Canal effectivement utilisé : "" = défaut ; un canal pas encore ouvert ou inconnu donne "" (ordre refusé, voir _refus_canal).
func _canal(canal: String) -> String:
	return canal_defaut() if canal == "" else canal


func _refus_canal(canal: String) -> Dictionary:
	if canal == "" or canaux_ouverts().has(canal):
		return {}
	return {"ok": false, "refus": "canal", "msg": "Ce canal de courtage n'est pas encore ouvert : le banquier ne vous l'a pas présenté."}


## Frais d'un ordre de montant brut « montant » (euros) sur le produit id : courtage du canal pour une action ou un fonds à courtage,
## droits d'entrée pour une SICAV classique, 0 sinon.
func devis_frais(id: String, montant: float, canal := "") -> float:
	var pr := produit(id)
	var a := ab_courant()
	match str(pr.get("type", "")):
		"action":
			return 0.0 if en_offre(id) else Frais.courtage(a, montant, _canal(canal))
		"sicav":
			if bool(param_fonds(id, "courtage", false)):
				return Frais.courtage(a, montant, _canal(canal))
			return maxf(0.0, montant) * float(param_fonds(id, "entree", regles["sicav"]["entree"])) / 100.0
	return 0.0

## Devis d'achat pour un budget (frais compris) : { ok, id, prix, qte, brut, frais, total, msg }.
func devis_achat(id: String, budget: float, canal := "") -> Dictionary:
	var pr := produit(id)
	var a := ab_courant()
	var p := cours(id)
	var d := {"ok": false, "id": id, "prix": p, "qte": 0.0, "brut": 0.0, "frais": 0.0, "total": 0.0, "msg": ""}
	var refus := _refus_canal(canal)
	if not refus.is_empty():
		d["msg"] = refus["msg"]
		d["refus"] = "canal"
		return d
	canal = _canal(canal)
	d["canal"] = canal
	if pr.is_empty() or is_nan(p) or not mk.disponible(id, a):
		d["msg"] = "Produit indisponible."
		return d
	if not Produits.achetable(id, a):   # titre nommé après sa « fin » (lot 12 S2) ou série cachée : on peut le vendre, plus l'acheter
		d["msg"] = "%s n'est plus proposé à l'achat : vous pouvez seulement le vendre." % Produits.nom(id, a)
		d["refus"] = "retire"
		return d
	budget = maxf(0.0, budget)
	match pr["type"]:
		"sicav":
			if budget < 1.0:
				d["msg"] = "Montant trop faible."
				return d
			if bool(param_fonds(id, "courtage", false)):   # fonds négocié en bourse (ETF) : courtage du canal au lieu de droits d'entrée
				var bar := Frais.bareme(a, canal)
				var brut_c := budget / (1.0 + float(bar["taux"]) / 100.0)
				d["frais"] = budget - brut_c
				if float(d["frais"]) < float(bar["min"]):
					d["frais"] = float(bar["min"])
					brut_c = budget - float(bar["min"])
				if brut_c < 1.0:
					d["msg"] = "Montant trop faible."
					return d
				d["brut"] = brut_c
			else:
				d["frais"] = budget * float(param_fonds(id, "entree", regles["sicav"]["entree"])) / 100.0
				d["brut"] = budget - float(d["frais"])
			d["qte"] = float(d["brut"]) / p
		"action":
			var offre := en_offre(id)
			var f := Frais.bareme(a, canal)
			var taux := 0.0 if offre else float(f["taux"]) / 100.0
			var q := int(floor(budget / (p * (1.0 + taux))))
			while q > 0 and q * p + (0.0 if offre else Frais.courtage(a, q * p, canal)) > budget + 1e-9:
				q -= 1
			if q <= 0:
				d["msg"] = "Il faut au moins %s pour une action%s." % [Format.montant(p + (0.0 if offre else Frais.courtage(a, p, canal)), a, true), "" if offre else " (frais compris)"]
				return d
			d["qte"] = float(q)
			d["brut"] = q * p
			d["frais"] = 0.0 if offre else Frais.courtage(a, q * p, canal)
			d["offre"] = offre
		_:
			d["msg"] = "Ce produit ne s'achète pas ainsi."
			return d
	d["total"] = float(d["brut"]) + float(d["frais"])
	d["ok"] = true
	return d


func acheter(w: Portefeuille, id: String, budget: float, enveloppe := "", canal := "") -> Dictionary:
	if w == joueur and ordres_bloques():
		return Foyer.refus_ordre()
	var refus := _refus_canal(canal)
	if not refus.is_empty():
		return refus
	if enveloppe == "pea":
		return _decision(Enveloppes.acheter_pea(self, w, id, budget, canal), w)
	if id == "scpi":
		return _decision(Enveloppes.acheter_scpi(self, w, budget), w)
	var d := devis_achat(id, budget, canal)
	if not d["ok"]:
		return d
	w.cc -= float(d["total"])
	if not w.lignes.has(id):
		w.lignes[id] = {"qte": 0.0, "cout": 0.0, "depuis": m, "qte_ombre": 0.0}
	w.lignes[id]["qte"] += float(d["qte"])
	w.lignes[id]["cout"] += float(d["total"])
	w.lignes[id]["qte_ombre"] = float(w.lignes[id].get("qte_ombre", 0.0)) + float(d["total"]) / cours_sans_frais(id)
	w.frais += float(d["frais"])
	if w == joueur:
		stats["ordres"] += 1
		_noter_frais(w, float(d["frais"]), canal)
		_noter_utilise(id)
		if produit(id).get("type", "") == "action" and not bool(quartier.get("achat_action_vu", false)):
			quartier["achat_action_vu"] = true
			noter_evt_rue("achat_action")
		_enregistrer_hist()
		_decision(d)
	return d


# =====================================================================
# Ordres : vente
# =====================================================================

## Devis de vente : { ok, id, prix, qte, brut, frais, pv, taux, impot, recu, perf, msg }.
## Plus-value = vente nette de frais − prix de revient moyen ; impôt au taux du compte-titres (03 §7.4).
func devis_vente(w: Portefeuille, id: String, montant: float, tout := false, canal := "") -> Dictionary:
	var pr := produit(id)
	var a := ab_courant()
	var p := cours(id)
	var d := {"ok": false, "id": id, "prix": p, "qte": 0.0, "brut": 0.0, "frais": 0.0, "pv": 0.0,
		"taux": 0.0, "impot": 0.0, "recu": 0.0, "perf": 0.0, "msg": ""}
	var refus := _refus_canal(canal)
	if not refus.is_empty():
		d["msg"] = refus["msg"]
		d["refus"] = "canal"
		return d
	canal = _canal(canal)
	d["canal"] = canal
	var detenu := w.qte(id)
	if detenu <= 0.0 or is_nan(p):
		d["msg"] = "Vous ne détenez pas ce produit."
		return d
	var q: float
	if tout:
		q = detenu
	elif pr["type"] == "action":
		q = minf(detenu, ceilf(maxf(0.0, montant) / p - 1e-9))
	else:
		q = minf(detenu, maxf(0.0, montant) / p)
	if q <= 0.0:
		d["msg"] = "Indiquez un montant."
		return d
	if detenu - q < 1e-6:
		q = detenu
	d["qte"] = q
	d["brut"] = q * p
	if pr["type"] == "action" or (pr["type"] == "sicav" and bool(param_fonds(id, "courtage", false))):
		d["frais"] = Frais.courtage(a, float(d["brut"]), canal)
	var net: float = float(d["brut"]) - float(d["frais"])
	var cout_part := w.cout(id) * q / detenu
	d["pv"] = net - cout_part
	if str(pr.get("suit", "")) == "or":   # lot 12 S3 : l'or paie une taxe forfaitaire sur le PRIX de vente, pas l'impôt sur la plus-value
		d["taux"] = Marche.taxe_metaux(a)
		d["impot"] = maxf(0.0, float(d["brut"])) * float(d["taux"]) / 100.0
	else:
		d["taux"] = float(Marche.impot(a)["cto"])
		d["impot"] = maxf(0.0, float(d["pv"])) * float(d["taux"]) / 100.0
	d["recu"] = net - float(d["impot"])
	d["perf"] = float(d["brut"]) / cout_part - 1.0 if cout_part > 0.0 else 0.0
	d["ok"] = true
	return d


## forcee : vente pour payer un coup dur (ne compte pas comme une panique).
func vendre(w: Portefeuille, id: String, montant: float, tout := false, forcee := false, enveloppe := "", canal := "") -> Dictionary:
	var refus := _refus_canal(canal)
	if not refus.is_empty():
		return refus
	if enveloppe == "pea":
		var rp := Enveloppes.vendre_pea(self, w, id, montant, tout, canal)
		return rp if forcee else _decision(rp, w)
	var d := devis_vente(w, id, montant, tout, canal)
	if not d["ok"]:
		return d
	var l: Dictionary = w.lignes[id]
	var frac: float = float(d["qte"]) / float(l["qte"])
	var cout_part: float = float(l["cout"]) * frac
	# Jumeau sans frais : la part vendue de l'ombre, au cours sans frais, sans courtage
	var ombre_vendue := frac * float(l.get("qte_ombre", l["qte"])) * cours_sans_frais(id)
	w.ombre_realise += ombre_vendue - (float(d["brut"]) - float(d["frais"]))
	l["qte_ombre"] = float(l.get("qte_ombre", l["qte"])) * (1.0 - frac)
	l["qte"] -= float(d["qte"])
	l["cout"] -= cout_part
	if float(l["qte"]) < 1e-9:
		w.lignes.erase(id)
	w.cc += float(d["recu"])
	w.frais += float(d["frais"])
	w.impots += float(d["impot"])
	if w == joueur:
		stats["ordres"] += 1
		_noter_frais(w, float(d["frais"]), canal)
		stats["impots"] += float(d["impot"])
		if forcee:
			stats["ventes_forcees"].append({"m": m, "id": id, "perf": d["perf"]})
		else:
			_noter_vente_panique(float(d["brut"]))
			Titres.noter_vente(self, id, float(d["brut"]))
		_enregistrer_hist()
		if not forcee:
			_decision(d)
	return d


## Vend toutes les lignes risquées (actions, SICAV) : { lignes, brut, frais, impot, recu }.
func devis_vente_totale(w: Portefeuille) -> Dictionary:
	var r := {"lignes": [], "brut": 0.0, "frais": 0.0, "impot": 0.0, "recu": 0.0}
	for id in w.lignes:
		if Produits.est_or(str(id)):   # « tout vendre » au krach ne vend pas l'or (lot 12 G1)
			continue
		var d := devis_vente(w, id, 0.0, true)
		if d["ok"]:
			r["lignes"].append(d)
			for k in ["brut", "frais", "impot", "recu"]:
				r[k] += float(d[k])
	return r


func vente_totale(w: Portefeuille) -> Dictionary:
	var r := devis_vente_totale(w)
	for d in r["lignes"]:
		vendre(w, d["id"], 0.0, true)
	return r


# =====================================================================
# Livret A
# =====================================================================

## Dépôt refusé au-delà du plafond daté (03 §7.3) : { ok, montant, refus, max, msg }.
func deposer_livret(w: Portefeuille, montant: float) -> Dictionary:
	if w == joueur and ordres_bloques():
		return Foyer.refus_ordre()
	var a := ab_courant()
	var plaf := Marche.plafond_livret(a)
	montant = maxf(0.0, montant)
	if montant <= 0.0:
		return {"ok": false, "msg": "Indiquez un montant."}
	if w.livret + montant > plaf + EPS:
		var reste := maxf(0.0, plaf - w.livret)
		return {"ok": false, "refus": "plafond", "max": reste,
			"msg": "Refusé : le Livret A est plafonné à %s. Vous pouvez encore déposer %s." % [Format.montant(plaf, a), Format.montant(reste, a)]}
	w.cc -= montant
	w.livret += montant
	if w == joueur:
		_noter_utilise("livret")
		_enregistrer_hist()
		_decision({"ok": true})
	return {"ok": true, "montant": montant}


func retirer_livret(w: Portefeuille, montant: float) -> Dictionary:
	montant = minf(maxf(0.0, montant), w.livret)
	if montant <= 0.0:
		return {"ok": false, "msg": "Rien à retirer."}
	w.livret -= montant
	w.cc += montant
	if w == joueur:
		_enregistrer_hist()
		_decision({"ok": true})
	return {"ok": true, "montant": montant}


func place_livret(w: Portefeuille) -> float:
	return maxf(0.0, Marche.plafond_livret(ab_courant()) - w.livret)


# =====================================================================
# PEL, emprunt d'État, assurance-vie (démo V2) : ordres du joueur
# =====================================================================

func ouvrir_pel(depot: float, mensuel: float) -> Dictionary:
	if ordres_bloques():
		return Foyer.refus_ordre()
	var r := Produits.ouvrir_pel(self, joueur, depot, mensuel)
	return _apres_ordre(r, "pel")


func verser_pel(montant: float) -> Dictionary:
	if ordres_bloques():
		return Foyer.refus_ordre()
	return _apres_ordre(Produits.verser_pel(self, joueur, montant), "pel")


func cloturer_pel() -> Dictionary:
	return _apres_ordre(Produits.cloturer_pel(self, joueur), "")


func acheter_emprunt(montant: float) -> Dictionary:
	if ordres_bloques():
		return Foyer.refus_ordre()
	return _apres_ordre(Produits.acheter_emprunt(self, joueur, montant), "emprunt")


func vendre_emprunt(montant: float, tout := false) -> Dictionary:
	var r := Produits.vendre_emprunt(self, joueur, montant, tout)
	if r.get("ok", false):
		stats["impots"] += float(r["impot"])
	return _apres_ordre(r, "")


func verser_av(montant: float) -> Dictionary:
	if ordres_bloques():
		return Foyer.refus_ordre()
	var r := Produits.verser_av(self, joueur, montant)
	if r.get("ok", false):
		_noter_frais(joueur, float(r["frais"]))
	return _apres_ordre(r, "av")


func racheter_av(montant: float, tout := false) -> Dictionary:
	var r := Produits.racheter_av(self, joueur, montant, tout)
	if r.get("ok", false):
		stats["impots"] += float(r["impot"])
	return _apres_ordre(r, "")


func _apres_ordre(r: Dictionary, utilise: String) -> Dictionary:
	if r.get("ok", false):
		stats["ordres"] += 1
		if utilise != "":
			_noter_utilise(utilise)
		_enregistrer_hist()
		_decision(r)
	return r


## Lot 12 O1 : décision du joueur (ordre accepté) = le curseur d'objectif se recalcule tout de suite. Sans effet sans objectif,
## pendant un changement de mois (versements automatiques) ou une vente forcée (_silence_objectif).
var _silence_objectif := 0


func _decision(r: Dictionary, w: Portefeuille = null) -> Dictionary:
	if bool(r.get("ok", false)) and _silence_objectif == 0 and (w == null or w == joueur):
		Objectifs.apres_decision(self)
	return r


# =====================================================================
# Le temps
# =====================================================================

## Passe au mois suivant. Renvoie { notifs, modale, fin, m }. Ne fait rien si une modale est ouverte.
## res["flux"] : flux du changement de mois (voir flux_du_mois).
func avancer() -> Dictionary:
	if fin != "" or not modale.is_empty():
		return {"notifs": [], "modale": modale, "fin": fin, "m": m, "flux": _flux_vide()}
	flux_mois = _flux_vide()
	var notifs := []
	_fin_de_mois(notifs)
	_historiser_notifs(notifs, m)
	if m >= m_fin:
		_allouer_temoins()
		_enregistrer_hist()
		fin = "fin"
		return {"notifs": notifs, "modale": {}, "fin": fin, "m": m, "flux": flux_du_mois()}
	m += 1
	var res := _entrer_mois(false)
	_historiser_notifs(res["notifs"], m)
	res["notifs"] = notifs + res["notifs"]
	res["flux"] = flux_du_mois()
	return res


# =====================================================================
# Flux du mois (P4 « Le mois utile », docs/15 §1.1)
# =====================================================================
# Un changement de mois = la fin du mois écoulé (intérêts acquis, frais de gestion) puis l'entrée dans le
# nouveau (coupons, versements automatiques). Les variations de cours n'en font pas partie. Joueur seulement.
# { revenus, frais (euros, ≥ 0), lignes: [{ id, nom, genre (interets | coupon | dividende | frais |
#   frais_versement), montant (≥ 0), verse_en_decembre }] }. verse_en_decembre : intérêts acquis ce mois-ci
# mais crédités au 31/12 (Livret A, PEL, assurance-vie, hors décembre).
# Lot 03 : une ligne « dividende » par titre au mois de détachement (montant net d'impôt, voir _verser_dividendes).

const GENRES_REVENUS := ["interets", "coupon", "dividende"]


static func _flux_vide() -> Dictionary:
	return {"revenus": 0.0, "frais": 0.0, "lignes": []}


## Même contenu que res["flux"] du dernier changement de mois (copie).
func flux_du_mois() -> Dictionary:
	if flux_mois.is_empty():
		return _flux_vide()
	return flux_mois.duplicate(true)


## Compte un mouvement du mois du joueur (appelé par le moteur, Produits et Versements).
func noter_flux(genre: String, id: String, montant: float, verse_en_decembre := false) -> void:
	if montant <= 0.0:
		return
	if flux_mois.is_empty():
		flux_mois = _flux_vide()
	var revenu := GENRES_REVENUS.has(genre)
	flux_mois["revenus" if revenu else "frais"] = float(flux_mois["revenus" if revenu else "frais"]) + montant
	for l: Dictionary in flux_mois["lignes"]:
		if l["id"] == id and l["genre"] == genre:
			l["montant"] = float(l["montant"]) + montant
			return
	flux_mois["lignes"].append({"id": id, "nom": nom_ligne(id), "genre": genre, "montant": montant,
		"verse_en_decembre": verse_en_decembre})


## Nom court d'une ligne (« Livret A », « SICAV », « Elf »).
func nom_ligne(id: String) -> String:
	return Produits.court(id, ab_courant())   # nom daté (lot 12 D7) ; livret, cc : catalogue ; id inconnu : l'id


func abandonner() -> void:
	if fin == "":
		fin = "abandon"


## Intérêts du Livret A sur le solde de fin de mois, crédités au 31/12 (03 §7.3) ; PEL et assurance-vie
## de même ; frais de gestion de la SICAV (déjà dans la valeur liquidative) comptés dans les frais payés.
func _fin_de_mois(notifs: Array) -> void:
	var a := ab_courant()
	var decembre := Dates.mois(a) == 12
	var t := Marche.taux_livret(a) / 100.0 / 12.0
	var interets_joueur := 0.0
	noter_flux("interets", "livret", joueur.livret * t, not decembre)
	for w in tous():
		w.livret_int += w.livret * t
		if decembre:
			var i: float = w.livret_int
			w.livret += i
			w.interets_total += i
			w.livret_int = 0.0
			if w == joueur:
				interets_joueur = i
	for id in joueur.lignes:
		if produit(id).get("type", "") == "sicav" and not produit(id).get("monetaire", false):
			var g := gestion_de(id) / 100.0 / 12.0   # frais du fonds (lot 12 : l'or n'en a pas) ; SICAV classique : regles.json, comme avant
			if g <= 0.0:
				continue
			var gestion := valeur_ligne(joueur, id) * g / (1.0 - g)
			_noter_frais(joueur, gestion)
			noter_flux("frais", id, gestion)
	var credite := Produits.fin_de_mois(self, joueur)
	if banquier_actif():
		banque["interets_annee"] = float(banque.get("interets_annee", 0.0)) + interets_joueur + credite
		if decembre:
			_enregistrer_hist()
			notifs.append(Banquier.releve(self))
	elif interets_joueur > EPS:
		notifs.append({"type": "interets", "source": "banque", "cls": "gain", "montant": interets_joueur,
			"titre": "Intérêts du Livret A",
			"texte": "Les intérêts de l'année %d sont versés sur votre livret : %s." % [Dates.annee(a), Format.montant(interets_joueur, a, false, true)]})


## Ordre de traitement d'un mois (03 §3.3), réduit au périmètre de la démo.
## Rendu central des gabarits de genre et de prénom (lot 10a bis, tâche 3) : toute chaîne de v (dictionnaires et tableaux parcourus) passe
## par Gabarits.rendre avec le contexte de la partie. Les chaînes sans accolade sont rendues telles quelles.
func rendre(v: Variant) -> Variant:
	return _rendre_v(v, Gabarits.contexte(self))


static func _rendre_v(v: Variant, ctx: Dictionary) -> Variant:
	if v is String:
		return Gabarits.rendre(v, ctx)
	if v is Dictionary:
		var d: Dictionary = (v as Dictionary).duplicate()
		for k in d:
			d[k] = _rendre_v(d[k], ctx)
		return d
	if v is Array:
		var a: Array = (v as Array).duplicate()
		for i in a.size():
			a[i] = _rendre_v(a[i], ctx)
		return a
	return v


func _entrer_mois(initial: bool) -> Dictionary:
	_silence_objectif += 1   # versements automatiques et autres ordres internes du mois : pas des décisions du joueur
	var res := _entrer_mois_brut(initial)
	_silence_objectif -= 1
	res["notifs"] = rendre(res["notifs"])
	return res


func _entrer_mois_brut(initial: bool) -> Dictionary:
	var a := ab_courant()
	var y := Dates.annee(a)
	var res := {"notifs": [], "modale": {}, "fin": "", "m": m}
	var notifs: Array = res["notifs"]
	if not initial:
		_suivre_chapitre(true)

	# 2-3. Salaire (indexé en janvier) et dépenses, pour le joueur et les 3 témoins
	if not initial and Dates.mois(a) == 1:
		if config_depart.has("rampe_salaire"):
			salaire_base *= valeur_table(profil, y) / valeur_table(profil, y - 1)   # lot 13 (M-S1) : avec une rampe, le salaire suit la colonne du profil (et non le SMIC) : il arrive EXACTEMENT sur la table à la fin de la rampe
		else:
			salaire_base *= smn(y) / smn(y - 1)
	if not initial and config_depart.has("rampe_salaire"):
		salaire_base *= _coef_rampe(a) / _coef_rampe(a - 1)
	Foyer.ajuster_salaire(self)
	var flux := epargne_du_mois()
	for w in tous():
		w.cc += flux
	_compter_epargne(flux, a)
	if initial and profil == "heritier":
		# Simplification du socle : le capital de départ est versé en argent (pas d'« actions de grand-père »).
		var capital := valeur_table("capital", y)
		for w in tous():
			w.cc += capital
		_compter_epargne(capital, a)

	# P2 : érosion de l'humeur en janvier, issue des escargots
	if not initial:
		Foyer.debut_mois(self, notifs)

	# 6. Agios et faillite (joueur seulement : les témoins n'en ont pas, A23)
	if joueur.cc < -EPS:
		var ag := -joueur.cc * Marche.taux_agios(a) / 100.0 / 12.0
		joueur.cc -= ag
		joueur.agios += ag
		stats["agios"] += ag
	var seuil := -float(regles["decouvertTolereM"]) * salaire_base
	if joueur.cc < seuil - EPS:
		decouvert_mois += 1
		notifs.append({"type": "decouvert", "source": "banque", "cls": "perte",
			"titre": "Découvert : %d mois sur %d" % [decouvert_mois, int(regles["failliteMois"])],
			"texte": "Votre compte dépasse le découvert autorisé. Au bout de %d mois, c'est la faillite." % int(regles["failliteMois"])})
	else:
		decouvert_mois = 0
	if decouvert_mois >= int(regles["failliteMois"]):
		fin = "faillite"
		res["fin"] = fin
		stats["faillite_m"] = m
		_allouer_temoins()
		_enregistrer_hist()
		return res

	# 7. Produits : versement du PEL, coupons (démo V2) ; sinon produits datés annoncés par la banque
	if banquier_actif():
		var coupons := Produits.entree_mois(self, joueur, notifs, true)
		banque["interets_annee"] = float(banque.get("interets_annee", 0.0)) + coupons
		Versements.executer(self, notifs)
	else:
		for pr in per["produits"]:
			if pr.has("dispo") and Dates.lire(pr["dispo"]) == a and per.get("achetables", []).has(pr["id"]):
				notifs.append({"type": "nouveau", "source": "banque", "cls": "neutre", "produit": pr["id"],
					"titre": "Nouveau · %d" % y, "texte": pr.get("texteNouveau", pr["nom"] + " est disponible.")})

	# Lot 10a : ventes différées de SCPI échues et loyers trimestriels (joueur seulement)
	if not joueur.scpi.is_empty() or not joueur.ventes_differees.is_empty():
		Enveloppes.entree_mois(self, joueur, notifs)

	# 5 (docs/03 §3.3). Dividendes des actions, après salaire, dépenses et versements (lot 03)
	_verser_dividendes(notifs)

	# 8. Événements de marché, de contexte, puis de vie
	for ev in evenements():
		if Dates.lire(ev["d"]) != a:
			continue
		_journaliser(ev["titre"])
		var source: String = ev.get("source", "media")
		if ev["type"] == "-silencieux":
			var ns := {"type": "silencieux", "source": source, "cls": "gain" if str(ev.get("gravite", "")) == "hausse" else "perte", "titre": ev["titre"], "texte": ev["texte"]}
			if ev.has("vitrine_etape"):
				ns["vitrine_etape"] = 1   # étape de vitrine sans pause (lot 10a)
			if bool(ev.get("sobre", false)):
				ns["sobre"] = true
			notifs.append(ns)
			continue
		if ev["type"] == "-":
			panique.append({"id": ev["id"], "m0": m, "fin": m + 2, "v0": valeur_bourse(joueur), "vendu": 0.0, "panique": false})
		file.append({"kind": "marche", "id": ev["id"], "m": m, "prio": 0, "source": source})
	for c in per.get("contexte", []):
		if Dates.lire(c["d"]) == a:
			notifs.append({"type": "info", "source": c.get("source", "media"), "cls": "neutre", "titre": c["titre"], "texte": c["texte"]})
			_journaliser(c["titre"])
	for idx in calendrier.size():
		if int(calendrier[idx]["m"]) == m:
			_declencher_vie(idx, notifs)

	# Banquier : messages, héritage, présentations à proposer
	if banquier_actif():
		Banquier.messages_du_mois(self, notifs)
		Banquier.verifier(self)

	# La rue : Jean-Mi vit son mois (calculé dans tous les cas, montré seulement si la rue est allumée)
	_pas_jeanmi()

	# Les témoins placent leur excédent
	_allouer_temoins()

	# 9. Rappel à 12 mois
	for c in choix:
		if int(c["m"]) + 12 == m:
			notifs.append({"type": "rappel", "source": "media", "cls": "neutre", "evt": c["id"],
				"titre": "Il y a un an…", "texte": texte_rappel(c)})

	_stats_mois()
	_enregistrer_hist()

	# P1 : rappel, choix et jour J des projets mis en file ; P2 : cartes de dilemme des créneaux ouverts (rien s'ils sont éteints)
	if modale.is_empty():
		Projets.preparer(self, notifs)
		_preparer_gazette()
		Foyer.preparer(self)

	# Au plus une modale par mois (démo : Cadence, R-CADENCE de docs/15 §0.1)
	if modale.is_empty() and not file.is_empty():
		if banquier_actif():
			modale = Cadence.choisir(self, notifs)
		else:
			file.sort_custom(_avant_dans_file)
			modale = file.pop_front()
		res["modale"] = modale
	if res["modale"].is_empty() and not modale.is_empty():
		res["modale"] = modale   # carte de passage de chapitre (lot 10a)
	_instantane_si_krach()   # lot 07-L : pris même rue éteinte (titres) ; instantane_krach() reste vide pour l'interface
	if rue_active():
		_notifs_rue(notifs, not modale.is_empty())
	Objectifs.fin_de_mois(self, notifs)   # lot 12 O1 : curseur d'objectif (rien sans objectif choisi)
	return res


static func _avant_dans_file(x: Dictionary, z: Dictionary) -> bool:
	if x["prio"] != z["prio"]:
		return x["prio"] < z["prio"]
	return x["m"] < z["m"]


# =====================================================================
# Dividendes des actions (lot 03 : docs/03 §7.4, docs/20, docs/21)
# =====================================================================
# Une fois par an, au mois de détachement du titre (mois_dividende), pour les actions détenues au début de ce
# mois (le versement a lieu à l'entrée dans le mois, avant tout ordre du joueur) : brut = valeur de la ligne
# au cours du mois × taux_dividende / 100 ; impôt au taux du compte-titres ; net crédité sur le compte
# courant ; aucun ajustement du cours (docs/20 B3). La SICAV a déjà ses dividendes dans sa valeur liquidative.
# Jumeau sans frais : il touche le dividende de ses parts « sans frais » (qte_ombre), l'écart va dans
# ombre_realise (sinon le manque à gagner oublierait les dividendes des sommes parties en frais).

## Mois de détachement du dividende d'un titre (1-12) ; 0 si ce n'est pas une action.
func mois_dividende(id: String) -> int:
	var p := produit(id)
	if p.get("type", "") != "action":
		return 0
	return int(p.get("moisDiv", regles.get("dividendes", {}).get("mois", 5)))


## Le titre ne verse rien l'année (de paiement) donnée (periode > divNul).
func dividende_nul(id: String, annee: int) -> bool:
	# Dividende nul implicite (lot 10a) : un titre qui n'est disponible qu'après le mois de détachement de l'année ne verse rien cette année-là.
	var dispo := str(produit(id).get("dispo", ""))
	if dispo != "" and Dates.lire(dispo) > Dates.ab(annee, mois_dividende(id)):
		return true
	for x in produit(id).get("divNul", []):
		if int(x) == annee:
			return true
	return false


## Rendement brut du dividende (%) d'un titre l'année donnée : rendement de marché + écart du titre, plancher 0 ;
## 0 pour une année de divNul ou pour un produit qui n'est pas une action.
func taux_dividende(id: String, annee: int) -> float:
	var p := produit(id)
	if p.get("type", "") != "action" or dividende_nul(id, annee):
		return 0.0
	return maxf(0.0, Marche.rdt_dividende(annee) + float(p.get("ecartDiv", 0.0)))


## Cumul net des dividendes reçus par le joueur depuis le début, pour un titre ("" = tous), euros internes.
func dividendes_recus(id := "") -> float:
	var d: Dictionary = stats.get("dividendes", {})
	if id != "":
		return float(d.get(id, 0.0))
	var s := 0.0
	for k in d:
		s += float(d[k])
	return s


## Verse les dividendes du mois à tous les portefeuilles ; notification du joueur (Banquier.notif_dividendes).
func _verser_dividendes(notifs: Array) -> void:
	var a := ab_courant()
	var annee := Dates.annee(a)
	var mo := Dates.mois(a)
	var taux_impot := float(Marche.impot(a)["cto"]) / 100.0
	var lignes_j := []
	var nuls := []
	var brut_j := 0.0
	var impot_j := 0.0
	for w: Portefeuille in tous():
		for id: String in w.lignes.keys():
			if mois_dividende(id) != mo or w.qte(id) <= 0.0:
				continue
			var t := taux_dividende(id, annee)
			var p := cours(id)
			if t <= 0.0 or is_nan(p):
				if w == joueur and dividende_nul(id, annee):
					nuls.append(id)
				continue
			var brut := w.qte(id) * p * t / 100.0
			var impot := brut * taux_impot
			var net := brut - impot
			w.cc += net
			w.impots += impot
			var qte_ombre := float(w.lignes[id].get("qte_ombre", w.qte(id)))
			w.ombre_realise += (qte_ombre - w.qte(id)) * cours_sans_frais(id) * t / 100.0 * (1.0 - taux_impot)
			if w == joueur:
				stats["impots"] += impot
				var cumul: Dictionary = stats.get("dividendes", {})
				cumul[id] = float(cumul.get(id, 0.0)) + net
				stats["dividendes"] = cumul
				noter_flux("dividende", id, net)
				lignes_j.append({"id": id, "nom": nom_ligne(id), "net": net})
				brut_j += brut
				impot_j += impot
	if not lignes_j.is_empty():
		var premier := not bool(stats.get("dividende_vu", false))
		stats["dividende_vu"] = true
		if banquier_actif():
			banque["dividendes_annee"] = float(banque.get("dividendes_annee", 0.0)) + brut_j - impot_j
		# 03-R (D1) : une seule notification par mois ; les titres sans dividende y sont nommés
		notifs.append(Banquier.notif_dividendes(self, lignes_j, brut_j, impot_j, premier, nuls))
		_enregistrer_hist()
	elif not nuls.is_empty():
		notifs.append(Banquier.notif_dividende_nul(self, nuls[0], nuls.slice(1)))


# =====================================================================
# Événements de vie
# =====================================================================

## Calendrier des 15 ans tiré au départ avec la graine de vie : il ne dépend pas des choix du joueur.
func _tirer_calendrier() -> Array:
	var cal := []
	if sans_vie:
		return cal
	var rng := Hasard.new(graine_vie)
	var types: Dictionary = vie["types"]
	var ids := _ids_vie_alea(types)
	for an in 15:
		var liste := []
		for id in ids:
			if rng.u() < float(types[id]["freq"]):
				liste.append(id)
		if liste.is_empty():
			var pool: Array = vie["pool"]
			liste.append(pool[int(rng.u() * pool.size())])
		for i in range(liste.size() - 1, 0, -1):
			var j := int(rng.u() * (i + 1))
			var tmp: Variant = liste[i]
			liste[i] = liste[j]
			liste[j] = tmp
		liste = liste.slice(0, int(vie["parAn"]["max"]))
		var mois_libres := range(1, 12) if an == 0 else range(12)
		for id in liste:
			var mo: int = mois_libres.pop_at(int(rng.u() * mois_libres.size()))
			var r1 := rng.u()
			rng.u()
			rng.u()  # toujours 3 tirages par événement : séquence stable
			var t: Dictionary = types[id]
			var e := {"m": an * 12 + mo, "type": id}
			var bornes: Array = t["coutM"] if t["effet"] == "cout" else t["gainM"]
			e["M"] = lerpf(float(bornes[0]), float(bornes[1]), r1)
			if not _hors_periode(t, int(e["m"])):   # lot 12 D4 : les tirages sont faits, l'événement hors de sa période est seulement écarté
				cal.append(e)
	# Coïncidence forcée : panne de voiture le mois suivant un événement « - » (après le 12e mois)
	var krachs := []
	for ev in evenements():
		if ev["type"] == "-" and Dates.lire(ev["d"]) - mk.ab_debut > int(vie["coincidenceApresMois"]):
			krachs.append(ev)
	if not krachs.is_empty() and types.has("voiture"):
		var ev: Dictionary = krachs[int(rng.u() * krachs.size())]
		var bornes: Array = types["voiture"]["coutM"]
		cal.append({"m": mini(mk.nb_mois() - 1, Dates.lire(ev["d"]) - mk.ab_debut + 1), "type": "voiture",
			"M": lerpf(float(bornes[0]), float(bornes[1]), rng.u()), "force": true})
	cal.append_array(_tirer_revenus(types, Hasard.new(graine_vie + 3000007), 0, mk.nb_mois() / 12 - 1, m_depart, m_fin))   # lot 11 : flux propre, aucun tirage existant ne bouge
	cal = _espacer_repetitions(cal)
	# Tranche de jeu : seuls les mois après le premier mois joué comptent
	cal = cal.filter(func(e: Dictionary) -> bool: return e["m"] > m_depart and e["m"] <= m_fin)
	if naissances_aleatoires:
		cal.append_array(_tirer_naissances(cal))
	if naissance_scriptee.has("d") or naissance_scriptee.has("fenetre"):   # lot 10a bis : une naissance sans date n'est pas une naissance scriptée
		var n := _naissance_de_scenario()
		if int(n["m"]) > m_depart and int(n["m"]) <= m_fin:
			cal.append(n)
	var chap0 := chapitre_depart
	for c: Dictionary in Donnees.chapitres(true):
		if str(c["id"]) == chap0:
			cal.append_array(VieLourde.tirer(self, m_depart + 1, mini(m_fin, Dates.lire(str(c["fin"])) - mk.ab_debut), chap0))   # lot 13 : décès d'un parent (flux propre)
	var mm := _tirer_mariage(cal)   # lot 10a : seulement si le chapitre définit evenements_vie.json > mariage
	if mm >= 0:
		cal.append({"m": mm, "type": "mariage", "M": 0.0, "force": true})
	cal.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return x["m"] < z["m"])
	return cal


## Relecture des événements de vie à la bascule de chapitre (lot 10a bis) : les événements aléatoires à venir tirés avec les paramètres
## de l'ancien chapitre sont remplacés par un tirage avec evenements_vie.json du nouveau, dans un flux propre (aucun tirage de
## l'ancien chapitre ne bouge) ; une panne forcée suit un événement de marché « - » du chapitre ; les événements déjà arrivés, les
## naissances et le mariage sont conservés (les indices de calendrier déjà utilisés ne changent pas : les anciens restent en tête).
func _relire_vie_chapitre() -> void:
	if sans_vie or not vie.has("types"):
		return
	var fin_chap := m_fin
	for c: Dictionary in Donnees.chapitres(true):
		if str(c["id"]) == chapitre:
			fin_chap = mini(m_fin, Dates.lire(str(c["fin"])) - mk.ab_debut)
	var types: Dictionary = vie["types"]
	var passes: Array = []
	var gardes: Array = []
	for ev: Dictionary in calendrier:
		var futur_alea := int(ev["m"]) >= m and not bool(ev.get("declenche", false)) and not bool(ev.get("force", false)) and str(ev["type"]) not in ["naissance", "mariage"]
		if futur_alea:
			continue
		if int(ev["m"]) < m or bool(ev.get("declenche", false)):
			passes.append(ev)
		else:
			gardes.append(ev)
	var rng := Hasard.new(graine_vie * 17 + 4001 * int(chapitre))
	var ids := _ids_vie_alea(types)
	var nouveaux: Array = []
	var an0 := m / 12
	var an1 := fin_chap / 12
	for an in range(an0, an1 + 1):
		var liste := []
		for id in ids:
			if rng.u() < float(types[id]["freq"]):
				liste.append(id)
		if liste.is_empty():
			var pool: Array = vie["pool"]
			liste.append(pool[int(rng.u() * pool.size())])
		for i in range(liste.size() - 1, 0, -1):
			var j := int(rng.u() * (i + 1))
			var tmp: Variant = liste[i]
			liste[i] = liste[j]
			liste[j] = tmp
		liste = liste.slice(0, int(vie["parAn"]["max"]))
		var mois_libres := range(12)
		for id in liste:
			var mo: int = mois_libres.pop_at(int(rng.u() * mois_libres.size()))
			var r1 := rng.u()
			rng.u()
			rng.u()
			var t: Dictionary = types[id]
			var bornes: Array = t["coutM"] if t["effet"] == "cout" else t["gainM"]
			var mg := an * 12 + mo
			if mg > m and mg <= fin_chap and not _hors_periode(t, mg):
				nouveaux.append({"m": mg, "type": id, "M": lerpf(float(bornes[0]), float(bornes[1]), r1)})
	nouveaux.append_array(VieLourde.tirer(self, m + 1, fin_chap, chapitre))   # lot 13 : décès d'un parent, au plus un par chapitre
	var krachs := []
	for ev in evenements():
		var mk_ev := Dates.lire(str(ev["d"])) - mk.ab_debut
		if ev["type"] == "-" and mk_ev > m and mk_ev <= fin_chap:
			krachs.append(ev)
	if not krachs.is_empty() and types.has("voiture"):
		var ev: Dictionary = krachs[int(rng.u() * krachs.size())]
		var bornes: Array = types["voiture"]["coutM"]
		nouveaux.append({"m": mini(fin_chap, Dates.lire(str(ev["d"])) - mk.ab_debut + 1), "type": "voiture",
			"M": lerpf(float(bornes[0]), float(bornes[1]), rng.u()), "force": true})
	nouveaux.append_array(_tirer_revenus(types, Hasard.new(graine_vie * 19 + 5003 * int(chapitre)), an0, an1, m, fin_chap))   # lot 11 : flux propre
	# écart entre deux événements du même type (déjà arrivés compris), sauf les forcés
	var ecart := int(vie.get("ecartRepetitionMois", 0))
	var tries := nouveaux.duplicate()
	tries.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return x["m"] < z["m"])
	var retenus: Array = []
	for x: Dictionary in tries:
		var trop := false
		if ecart > 0 and not bool(x.get("force", false)):
			for g: Dictionary in passes + retenus:
				if g["type"] == x["type"] and (bool(g.get("force", false)) or retenus.has(g) or passes.has(g)) and absi(int(g["m"]) - int(x["m"])) < ecart:
					trop = true
					break
		if not trop:
			retenus.append(x)
	# Lot 13 (C2) : l'espacement vaut pour le calendrier ENTIER. Une panne forcée (après le krach du chapitre) arrive dans les retenus après un tirage aléatoire du même mois
	# ou à moins de l'écart (le forcé n'est jamais comparé à ce qui le précède) : deuxième passe, le forcé est gardé, l'aléatoire en conflit est écarté. Aucun tirage.
	if ecart > 0:
		var finaux: Array = []
		for x: Dictionary in retenus:
			var conflit := false
			if not bool(x.get("force", false)):
				for g: Dictionary in passes + gardes + retenus + finaux:
					if g != x and g["type"] == x["type"] and bool(g.get("force", false)) and absi(int(g["m"]) - int(x["m"])) < ecart:
						conflit = true
						break
			else:
				# deux pannes forcées identiques le même mois (la coïncidence du krach est tirée au démarrage, puis relue à la bascule de chapitre) : une seule est gardée
				for g: Dictionary in passes + gardes + finaux:
					if g["type"] == x["type"] and bool(g.get("force", false)) and int(g["m"]) == int(x["m"]):
						conflit = true
						break
			if not conflit:
				finaux.append(x)
		retenus = finaux
	var suite: Array = gardes + retenus
	suite.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return x["m"] < z["m"])
	calendrier = passes + suite

## Types d'événements de vie tirés dans le flux principal : tous sauf ceux à effet « revenu » (flux propre, lot 11).
func _ids_vie_alea(types: Dictionary) -> Array:
	return types.keys().filter(func(k: Variant) -> bool: return str(types[k].get("effet", "")) != "revenu")


## Événements de revenu subis (lot 11 J2 ; evenements_vie.json > types, effet « revenu ») pour les années an0 à an1 (indices depuis
## le début de la période de marché), dans un flux aléatoire propre : 4 tirages par type et par année, toujours (séquence stable).
## Fréquence par an (freq, ou freq_recession les années de series.json > recessions), salariés seulement. Le mois est dans ]m_min, m_max].
## Chaque événement porte son écart (pct) et sa durée en mois (-1 = permanent).
func _tirer_revenus(types: Dictionary, rng: Hasard, an0: int, an1: int, m_min: int, m_max: int) -> Array:
	var out: Array = []
	var recessions: Array = Donnees.series().get("recessions", [])
	for an in range(an0, an1 + 1):
		var annee := Dates.annee(ab_de(an * 12))
		for id in types.keys():
			var t: Dictionary = types[id]
			if str(t.get("effet", "")) != "revenu":
				continue
			var u := rng.u()
			var u_mois := rng.u()
			var u_duree := rng.u()
			var u_pct := rng.u()
			if (t.get("conditions", []) as Array).has("salarie") and profil == "heritier":
				continue
			var freq := float(t["freq_recession"]) if recessions.has(annee) and t.has("freq_recession") else float(t["freq"])
			var mg := an * 12 + int(u_mois * 12.0)
			if u >= freq or mg <= m_min or mg > m_max or _hors_periode(t, mg):   # periode : lot 12 D4 (les 4 tirages sont déjà faits)
				continue
			var r: Dictionary = (t["revenu"] as Array)[0]
			var p: Variant = r["pct"]
			var pct := lerpf(float((p as Array)[0]), float((p as Array)[1]), u_pct) if p is Array else float(p)
			var duree := -1
			if not bool(r.get("permanent", false)) and r.has("duree"):
				var d: Array = r["duree"]
				duree = int(d[0]) + int(u_duree * float(int(d[1]) - int(d[0]) + 1))
			var ev := {"m": mg, "type": str(id), "M": 0.0, "pct": snappedf(pct, 0.1), "duree": duree}
			if r.has("indemnite_mois"):   # lot 12 : indemnité de licenciement, en mois de salaire, tirée du nombre u_duree DÉJÀ tiré (aucun tirage de plus)
				var im: Array = r["indemnite_mois"]
				ev["indemnite_mois"] = snappedf(lerpf(float(im[0]), float(im[1]), u_duree), 0.5)
			out.append(ev)
	return out


## Le mois mg (indice depuis le début de la période de marché) est-il hors de la `periode: [AAAA-MM, AAAA-MM]` du type d'événement de vie t
## (lot 12 D4 : gel des salaires 35 h de 1999 à 2002) ? Sans `periode`, jamais.
func _hors_periode(t: Dictionary, mg: int) -> bool:
	if not t.has("periode"):
		return false
	var p: Array = t["periode"]
	return mg < Dates.lire(str(p[0])) - mk.ab_debut or mg > Dates.lire(str(p[1])) - mk.ab_debut

## Pas deux fois le même événement aléatoire à moins de « ecartRepetitionMois » mois (evenements_vie.json) :
## les événements forcés (coïncidence après un krach) sont gardés, l'aléatoire trop proche est retiré.
## Aucun tirage supplémentaire : la suite des nombres aléatoires ne change pas.
func _espacer_repetitions(cal: Array) -> Array:
	var ecart := int(vie.get("ecartRepetitionMois", 0))
	if ecart <= 0:
		return cal
	var tri := cal.duplicate()
	tri.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return x["m"] < z["m"])
	var gardes: Array = tri.filter(func(x: Dictionary) -> bool: return x.get("force", false))
	for x: Dictionary in tri:
		if x.get("force", false):
			continue
		var trop_proche := false
		if bool(_type_vie(str(x["type"])).get("une_fois", false)):   # lot 13 : « une_fois » = au plus une occurrence dans la partie (service militaire)
			trop_proche = gardes.any(func(g: Dictionary) -> bool: return g["type"] == x["type"])
		for g: Dictionary in gardes:
			if g["type"] == x["type"] and absi(int(g["m"]) - int(x["m"])) < ecart:
				trop_proche = true
				break
		if not trop_proche:
			gardes.append(x)
	return gardes


## Mariage (lot 10a, M6 ; docs/47 §4.1) : mois du mariage, ou -1. Table de probabilités selon l'âge du joueur pour un couple non
## marié (profil : proche de lien « conjoint », config « marie » faux), fenêtre en mois depuis le début de la partie, jamais
## dans les 9 mois après une naissance, au plus un mariage. Flux propre (graine de vie décalée) : aucun tirage existant ne bouge.
## cal : événements déjà retenus (naissances comprises).
func _tirer_mariage(cal: Array, depuis := -1) -> int:
	var p: Dictionary = vie.get("mariage", {})
	if p.is_empty():
		return -1
	var proche: Dictionary = config_depart.get("proche", sal["profils"].get(profil, {}).get("proche", {}))
	if str(proche.get("lien", "conjoint")) != "conjoint" or bool(config_depart.get("marie", false)) or bool(config_depart.get("celibataire", false)):
		return -1
	var rng := Hasard.new(graine_vie + 2000003)
	var u_proba := rng.u()
	var u_mois := rng.u()
	var age := int(config_depart.get("age", sal["profils"].get(profil, {}).get("age", 30)))
	if depuis >= 0:   # bascule de chapitre : âge à ce mois (config « age » = âge au départ ; sinon âge du profil en janvier 1978 + mois écoulés)
		age = int(config_depart["age"]) + (depuis - m_depart) / 12 if config_depart.has("age") else int(sal["profils"].get(profil, {}).get("age", 30)) + depuis / 12
		if bool(foyer.get("marie", false)):
			return -1
	var proba := 0.0
	for t: Dictionary in p["table"]:
		if age <= int(t["age_max"]):
			proba = float(t["proba"])
			break
	if u_proba >= proba:
		return -1
	var base_m := m_depart if depuis < 0 else depuis
	var debut := base_m + int(p["fenetre"][0])
	var fin_f := mini(base_m + int(p["fenetre"][1]), m_fin)
	if fin_f < debut:
		return -1
	var mois := debut + int(u_mois * float(fin_f - debut + 1))
	var apres := int(p.get("apres_naissance_mois", 9))
	for k in range(mois, fin_f + 1):
		var libre := true
		for ev in cal:
			if ev["type"] == "naissance" and int(ev["m"]) <= k and k < int(ev["m"]) + apres:
				libre = false
		if libre:
			return k
	return -1


## Naissance scriptée de la démo (12 §3.2) : date fixe (ou tirée dans « fenetre » : lot 13), jumeaux tirés par la graine (1 fois sur 4 dans la
## démo, 12 R14). Le budget a été calibré pour rester positif : la règle « budget_positif_requis » du
## tirage aléatoire ne s'applique pas à l'événement scripté.
func _naissance_de_scenario() -> Dictionary:
	var rng := Hasard.new(graine_vie + 1000003)
	var u_jum := rng.u()
	var tirages := [rng.u(), rng.u(), rng.u(), rng.u()]
	var n := 2 if u_jum < float(naissance_scriptee.get("jumeaux_proba", 0.0)) else 1
	var mois_n: int
	if naissance_scriptee.has("fenetre"):
		# Lot 13 (M7) : date tirée dans la fenêtre (vie complète, docs/58 §5.3) ; tirage après les cinq précédents, le reste de la séquence ne bouge pas
		var d0 := Dates.lire(str(naissance_scriptee["fenetre"][0])) - mk.ab_debut
		var d1 := Dates.lire(str(naissance_scriptee["fenetre"][1])) - mk.ab_debut
		mois_n = d0 + mini(d1 - d0, int(rng.u() * float(d1 - d0 + 1)))
	else:
		mois_n = Dates.lire(naissance_scriptee["d"]) - mk.ab_debut
	var e := _nouvelle_naissance(mois_n, n, tirages)
	e["force"] = true
	e["scriptee"] = true
	return e


## Naissances (tirées avec une graine décalée : le calendrier des autres événements ne change pas).
## Une naissance par année au plus, si l'âge s'y prête, 2 enfants au maximum (03 §6.2) ; jumeaux possibles.
## cal : événements déjà retenus dans la tranche (leurs mois sont évités).
func _tirer_naissances(cal: Array) -> Array:
	var out := []
	var p: Dictionary = vie.get("naissance", {})
	if p.is_empty():
		return out
	var rng := Hasard.new(graine_vie + 1000003)
	var age0 := int(sal["profils"][profil].get("age", 25))
	var bornes_age: Array = p["age"]
	var max_enf := int(p["max_enfants"])
	var prevus := 0
	var pris := {}
	for e in cal:
		pris[int(e["m"])] = true
	for an in 15:
		# Toujours le même nombre de tirages par année : séquence stable
		var u_naiss := rng.u()
		var u_mois := rng.u()
		var u_jum := rng.u()
		var tirages := [rng.u(), rng.u(), rng.u(), rng.u()]
		var age := age0 + an
		if u_naiss >= float(p["freq"]) or prevus >= max_enf or age < int(bornes_age[0]) or age > int(bornes_age[1]):
			continue
		var n := 2 if u_jum < float(p["jumeaux_proba"]) and prevus + 2 <= max_enf else 1
		if bool(p.get("budget_positif_requis", false)) and _marge_budget(an, prevus + n) < 0.0:
			if n == 2 and _marge_budget(an, prevus + 1) >= 0.0:
				n = 1
			else:
				continue
		var libres := []
		for mo in range(1 if an == 0 else 0, 12):
			var mm := an * 12 + mo
			if not pris.has(mm) and mm > m_depart and mm <= m_fin:
				libres.append(mm)
		if libres.is_empty():
			continue
		var mois_n: int = libres[int(u_mois * libres.size())]
		pris[mois_n] = true
		out.append(_nouvelle_naissance(mois_n, n, tirages))
		prevus += n
	return out


## Épargne possible restante (en points de salaire) de l'année an à la fin de la période, avec nb enfants.
func _marge_budget(an: int, nb: int) -> float:
	var pire := INF
	var k_enfant := float(vie["naissance"]["cout_mensuel_par_enfant"]) * 100.0
	for k in range(an, 15):
		var p := _params_depenses(Dates.annee(mk.ab_debut) + k)
		pire = minf(pire, float(p["epargne"][profil]) - nb * k_enfant)
	return pire


## Événement « naissance » de n enfants (1 ou 2) au mois m. tirages : 4 nombres dans [0, 1[ (sexe et prénom).
func _nouvelle_naissance(mois_n: int, n: int, tirages: Array) -> Dictionary:
	var noms: Dictionary = vie["naissance"]["prenoms"]
	var prenoms := []
	var sexes := []
	for i in n:
		var sexe := "F" if float(tirages[2 * i]) < 0.5 else "G"
		var liste: Array = noms[sexe]
		var prenom_i: String = liste[int(float(tirages[2 * i + 1]) * liste.size())]
		if prenoms.has(prenom_i):
			prenom_i = liste[(liste.find(prenom_i) + 1) % liste.size()]
		prenoms.append(prenom_i)
		sexes.append(sexe)
	return {"m": mois_n, "type": "naissance", "M": 0.0, "n": n, "prenoms": prenoms, "sexes": sexes}


## Touche de débogage (F6 / F7) : une naissance tout de suite (jumeaux si demandé), en courrier.
## Renvoie la modale ouverte ({} si une autre modale est déjà en cours : la naissance attend son tour).
func forcer_naissance(jumeaux: bool) -> Dictionary:
	if fin != "":
		return {}
	var rng := Hasard.new(graine_vie * 31 + m * 7 + calendrier.size())
	var e := _nouvelle_naissance(m, 2 if jumeaux else 1, [rng.u(), rng.u(), rng.u(), rng.u()])
	e["force"] = true
	calendrier.append(e)
	_declencher_vie(calendrier.size() - 1, [])
	if modale.is_empty() and not file.is_empty():
		file.sort_custom(_avant_dans_file)
		modale = file.pop_front()
		if banquier_actif():
			Cadence.noter(self, modale)
		return modale
	return {}


## Paramètres d'un type d'événement de vie (la naissance a sa propre section).
func _type_vie(id: String) -> Dictionary:
	if id == "deces_parent":
		var p := VieLourde.params(self)
		return {"effet": "cout", "picto": str(p.get("picto", "coeur")), "source": "maison", "courrier": true, "titre": str(p.get("titre", "Un deuil")), "texte": ""}
	if id == "naissance":
		return vie["naissance"]
	if id == "mariage":
		return vie["mariage"]
	return vie["types"][id]


func texte_vie(e: Dictionary) -> String:
	var t := _type_vie(e["type"])
	if e["type"] == "deces_parent":
		return VieLourde.texte(self, e)
	if e["type"] == "mariage":
		return Gabarits.rendre(Format.gabarit(str(t["texte"]), {"annees": str(_annees_ensemble())}), Gabarits.contexte(self))
	if str(t.get("effet", "")) == "revenu":
		return Format.gabarit(str(t["texte"]), _vals_revenu(e))
	if e["type"] == "naissance":
		var prenoms: Array = e.get("prenoms", [])
		var noms := " et ".join(PackedStringArray(prenoms))
		var gabarit: String = t["texte_jumeaux"] if int(e.get("n", 1)) >= 2 else t["texte"]
		return Format.gabarit(gabarit, {"prenoms": noms, "cout": Format.entier(float(e.get("montant", 0.0)), ab_courant())})
	return Format.gabarit(t["texte"], {"montant": Format.entier(float(e.get("montant", 0.0)), ab_courant())})


## Valeurs des gabarits d'un événement de revenu : {pct} (« 30 % »), {duree} (« 8 mois », vide si permanent), {montant} (écart mensuel, en valeur absolue).
func _vals_revenu(e: Dictionary) -> Dictionary:
	var pct := absf(float(e.get("pct", 0.0)))
	var duree := int(e.get("duree", -1))
	return {"pct": (str(int(pct)) if is_equal_approx(pct, floorf(pct)) else Format.nombre(pct, 1)) + Format.ESPACE + "%",
		"duree": "%d mois" % duree if duree >= 0 else "", "montant": Format.entier(absf(float(e.get("impact", 0.0))), ab_courant()),
		"indemnite": Format.entier(float(e.get("indemnite", 0.0)), ab_courant())}

func titre_vie(e: Dictionary) -> String:
	var t := _type_vie(e["type"])
	if e["type"] == "naissance" and int(e.get("n", 1)) >= 2:
		return t["titre_jumeaux"]
	return t["titre"]


func _declencher_vie(idx: int, notifs: Array) -> void:
	var e: Dictionary = calendrier[idx]
	var t := _type_vie(e["type"])
	if str(t.get("effet", "")) == "mariage":
		# Lot 10a : le couple se marie (état civil) ; une carte « ok » (la fête, en carte de foyer, est du contenu du chapitre)
		foyer["marie"] = true
		foyer["mariage_m"] = m
		e["montant"] = 0.0
		e["declenche"] = true
		e["resolu"] = false
		_journaliser(str(t["titre"]))
		file.append({"kind": "vie", "idx": idx, "m": m, "prio": 1, "source": t.get("source", "maison"), "force": true})
		return
	if t.get("effet", "") == "naissance":
		# Les dépenses augmentent dès le mois suivant, pour le joueur comme pour les témoins (même vie)
		var n := int(e.get("n", 1))
		e["montant"] = n * cout_mensuel_enfant()
		e["depenses_avant"] = float(depenses()["total"])
		e["reste_avant"] = epargne_du_mois()
		enfants += n
		e["depenses_apres"] = float(depenses()["total"])
		e["reste_apres"] = epargne_du_mois()
		e["declenche"] = true
		e["resolu"] = false
		_journaliser(titre_vie(e))
		if banquier_actif() and int(banque.get("naissance_m", -1)) < 0:
			banque["naissance_m"] = m
		file.append({"kind": "vie", "idx": idx, "m": m, "prio": 1, "source": t.get("source", "maison"), "force": true})
		Foyer.apres_naissance(self, notifs)
		return
	if str(t.get("effet", "")) == "revenu":
		_declencher_revenu(idx, notifs)
		return
	var montant: float = float(e["M"]) * salaire_base
	e["montant"] = montant
	if bool(e.get("lourd", false)):
		VieLourde.apres_declenchement(self, e)   # lot 13 : état des parents, rentrées différées, note de transmission
	var seuil := float(regles["seuilCourrierM"]) * salaire_base
	_journaliser(t["titre"])
	var courrier := false
	# Les témoins paient ou encaissent tout de suite
	var signe := -1.0 if t["effet"] == "cout" else 1.0
	for k in temoins:
		temoins[k].cc += signe * montant
	_compter_epargne(signe * montant, ab_courant())
	if t.get("courrier", false):
		courrier = true
	elif t["effet"] == "cout":
		courrier = montant > seuil + EPS or joueur.cc < montant
	else:
		courrier = montant > seuil + EPS
	e["declenche"] = true
	if signe < 0.0:
		Objectifs.noter_coup_dur(self, "vie")
	if courrier:
		file.append({"kind": "vie", "idx": idx, "m": m, "prio": 1, "source": t.get("source", "maison"),
			"force": bool(e.get("force", false)), "decision": t["effet"] == "cout" and joueur.cc < montant})
	else:
		_vie_en_notification(idx, notifs)


## Événement de revenu subi (lot 11 J2) : l'écart de revenu (Foyer.ecart_revenu) s'applique dès le mois suivant, à tous les portefeuilles
## (R-MIROIR : l'écart est dans l'épargne du mois, commune). Au plus un effet négatif à durée à la fois : le suivant est ignoré en silence.
## Pause : « courrier » vrai = toujours une modale ; faux = notification ; absent = modale si la perte d'un an dépasse seuilCourrierM mois
## de salaire ou si le compte ne la couvre pas (sinon notification).
func _declencher_revenu(idx: int, notifs: Array) -> void:
	var e: Dictionary = calendrier[idx]
	var t := _type_vie(e["type"])
	var duree := int(e.get("duree", -1))
	var pct := float(e["pct"])
	e["montant"] = 0.0
	e["declenche"] = true
	if pct < 0.0 and duree >= 0 and Foyer.revenu_negatif_actif(self, m + 1):
		e["resolu"] = true
		e["ignore"] = true
		return
	e["impact"] = salaire_base * pct / 100.0
	if pct < 0.0:
		Objectifs.noter_coup_dur(self, "vie")
	var eff :={"pct": pct, "des_rel": 1, "id": str(e["type"])}
	if duree >= 0:
		eff["jusqua_rel"] = duree
		eff["texte_fin"] = str(t.get("texte_fin", ""))
		eff["titre_fin"] = str(t.get("titre_fin", ""))
	Foyer.ajouter_effet_revenu(self, eff)
	e["m_fin_effet"] = m + duree if duree >= 0 else -1
	if float(e.get("indemnite_mois", 0.0)) > 0.0:   # lot 12 : l'indemnité est versée une fois, ce mois-ci, au joueur et aux témoins (R-MIROIR)
		e["indemnite"] = salaire_base * float(e["indemnite_mois"])
		recevoir_tous(float(e["indemnite"]))
	_journaliser(t["titre"])
	var perte_an := absf(float(e["impact"])) * 12.0
	var courrier: bool
	if t.has("courrier"):
		courrier = bool(t["courrier"])
	else:
		courrier = perte_an > float(regles["seuilCourrierM"]) * salaire_base + EPS or (pct < 0.0 and joueur.cc < perte_an)
	if courrier:
		file.append({"kind": "vie", "idx": idx, "m": m, "prio": 1, "source": t.get("source", "maison"), "force": bool(t.get("courrier", false)), "decision": false})
	else:
		_vie_en_notification(idx, notifs)

## Un événement de vie réglé tout de suite, en simple notification (sans pause).
func _vie_en_notification(idx: int, notifs: Array) -> void:
	var e: Dictionary = calendrier[idx]
	var t := _type_vie(e["type"])
	if t["effet"] == "revenu":
		e["resolu"] = true
		_enregistrer_hist()
		notifs.append({"type": "vie", "source": t.get("source", "maison"), "cls": "gain" if float(e["pct"]) > 0.0 else "perte", "picto": t.get("picto", ""),
			"montant": 0.0, "evt_vie": idx, "titre": t["titre"], "texte": texte_vie(e), "revenu": {"pct": float(e["pct"]), "jusqua": int(e.get("m_fin_effet", -1)), "indemnite": float(e.get("indemnite", 0.0))}})
		return
	var signe := -1.0 if t["effet"] == "cout" else 1.0
	var montant := float(e["montant"])
	joueur.cc += signe * montant
	e["resolu"] = true
	_enregistrer_hist()
	notifs.append({"type": "vie", "source": t.get("source", "maison"), "cls": "gain" if signe > 0 else "perte",
		"picto": t.get("picto", ""), "montant": signe * montant, "evt_vie": idx,
		"titre": t["titre"], "texte": texte_vie(e)})


# =====================================================================
# Événements de marché
# =====================================================================

## Événements de marché de la période et vitrine du chapitre (lot 10a, C : `vitrine.json` générique). Une étape de vitrine devient
## un événement : avec pause (`pause` vrai) = modale « marche » de type « - » (courbe et mention dans la modale), sans pause =
## notification `vitrine_etape` (type « -silencieux »). Étape : { id, mois, pause, titre, texte, gravite?, lecon?, courbe?: [mois],
## mention?, date_journal?, source? } ; le texte est CALCULÉ sur la série : {indice} (fin de mois), {variation} (% depuis le mois
## précédent), {indice_avant}. Le chapitre 1984 n'a pas de vitrine.json : le krach de 1987 reste lu dans periode_p1.json + krach.json.
var _vitrines: Dictionary = {}


func evenements() -> Array:
	var base: Array = per.get("evenements", [])
	if not Donnees.existe("vitrine"):
		return base
	if not _vitrines.has(chapitre):
		var out: Array = []
		for et: Dictionary in Donnees.charger("vitrine").get("etapes", []):
			var ab := Dates.lire(str(et["mois"]))
			var i := ab - mk.ab_debut
			var serie_id := str(et.get("serie", ""))   # lot 13 (M1) : « serie » = id d'un produit du marché (ex. « or ») : {variation} et la courbe lisent ce cours, pas l'indice
			var v := mk.valeur_indice(i) if serie_id == "" else mk.cours(serie_id, i)
			var av := mk.valeur_indice(i - 1) if serie_id == "" else mk.cours(serie_id, i - 1)
			var vals := {"indice": Format.nombre(roundf(v), 0), "indice_avant": Format.nombre(roundf(av), 0),
				"variation": Format.nombre(absf((v / av - 1.0) * 100.0), 1)}
			var pause := bool(et.get("pause", false))
			var ev := {"id": "V:" + str(et["mois"]), "d": str(et["mois"]), "type": str(et.get("type", "-" if pause else "-silencieux")), "fenetre": 1, "gravite": str(et.get("gravite", "")),
				"source": str(et.get("source", "media")), "date_journal": str(et.get("date_journal", "")), "titre": str(et["titre"]),
				"texte": Format.gabarit(str(et["texte"]), vals), "lecon": str(et.get("lecon", "")), "vitrine_etape": 1 if not pause else 2}
			if et.has("courbe"):
				var c := []
				for mm in et["courbe"]:
					c.append({"mois": str(mm), "valeur": mk.valeur_indice(Dates.lire(str(mm)) - mk.ab_debut) if serie_id == "" else mk.cours(serie_id, Dates.lire(str(mm)) - mk.ab_debut)})
				ev["courbe"] = c
			if et.has("mention"):
				ev["mention"] = str(et["mention"])
			if bool(et.get("sobre", false)):   # lot 12 D11 : événement grave à traiter sobrement (aucune bulle de voisin, aucune secousse)
				ev["sobre"] = true
			out.append(ev)
		_vitrines[chapitre] = out
	return base + (_vitrines[chapitre] as Array)


func evenement(id: String) -> Dictionary:
	for ev in evenements():
		if ev["id"] == id:
			return ev
	return {}


## Variation des placements risqués du joueur sur la fenêtre de l'événement (mêmes quantités).
func impact_marche(ev: Dictionary) -> Dictionary:
	var f := int(ev.get("fenetre", 1))
	var m0 := maxi(-1, m - f)
	var v0 := 0.0
	var v1 := 0.0
	for id in joueur.lignes:
		var p0 := cours(id, m0)
		if is_nan(p0):
			p0 = cours(id)
		v0 += joueur.qte(id) * p0
		v1 += joueur.qte(id) * cours(id)
	# Effet sur le patrimoine total : le compte et le Livret A ne bougent pas avec la bourse
	var patr := patrimoine(joueur)
	var patr_avant := patr - (v1 - v0)
	return {"v0": v0, "v1": v1, "diff": v1 - v0, "pct": v1 / v0 - 1.0 if v0 > 0.0 else 0.0,
		"depuis": ab_de(m0), "indice_pct": indice(m) / indice(m0) - 1.0,
		"pct_patrimoine": (v1 - v0) / patr_avant if patr_avant > 0.0 else 0.0}


## Choix proposés (03 §6.1) : [{ id, titre, sous, desactive? }].
func choix_marche(ev: Dictionary) -> Array:
	var detient := valeur_bourse(joueur) > EPS
	if ev["type"] == "-":
		if not detient:
			return [{"id": "ecart", "titre": "Rester à l'écart", "sous": "Garder mon argent"},
				{"id": "soldes", "titre": "Profiter des soldes", "sous": "Acheter pendant la baisse"}]
		return [{"id": "vendre", "titre": "Tout vendre", "sous": "Sauver ce qui reste"},
			{"id": "rien", "titre": "Ne rien faire", "sous": "Attendre l'éclaircie"},
			{"id": "renforcer", "titre": "Renforcer", "sous": "Acheter en solde"}]
	if ev["type"] == "+opportunite":
		return [{"id": "souscrire", "titre": "Souscrire", "sous": "Ouvrir le marché"},
			{"id": "rien", "titre": "Ne rien faire", "sous": "Passer mon tour"}]
	return [{"id": "encaisser", "titre": "Encaisser mes gains", "sous": "Vendre mes placements" if detient else "Rien à encaisser", "desactive": not detient},
		{"id": "rien", "titre": "Ne rien faire", "sous": "Garder le cap"},
		{"id": "suivre", "titre": "Suivre la foule", "sous": "Acheter aussi"}]


func texte_rappel(c: Dictionary) -> String:
	var v := indice(int(c["m"]) + 12) / float(c["indice"]) - 1.0
	var a := ab_courant()
	var actions := {"vendre": "tout vendu", "encaisser": "encaissé vos gains", "rien": "gardé le cap",
		"renforcer": "acheté", "suivre": "suivi la foule", "souscrire": "eu l'occasion d'acheter",
		"soldes": "eu l'occasion d'acheter", "ecart": "choisi de rester à l'écart"}
	var date := Dates.texte(a)
	var t := "%s. Il y a un an, pendant « %s », vous avez %s. Depuis, %s a fait %s." % [
		date.left(1).to_upper() + date.substr(1), c["titre"], actions.get(c["choix"], "choisi"), mk.nom_indice(a, false), Format.pct(v)]
	var vendu: bool = c["choix"] in ["vendre", "encaisser"]
	var achat: bool = c["choix"] in ["renforcer", "suivre", "souscrire", "soldes"]
	if vendu:
		t += " Rester investi aurait payé." if v > 0 else " Cette fois, vendre vous a protégé."
	elif achat:
		t += " Acheter à ce moment-là a payé." if v > 0 else " Acheter si tôt n'a pas encore payé."
	else:
		t += " Garder son calme a payé." if v > 0 else " La patience est parfois longue."
	if c.get("lecon", "") != "":
		t += " " + str(c["lecon"])
	return t


func _noter_vente_panique(brut: float) -> void:
	for w in panique:
		if m >= int(w["m0"]) and m <= int(w["fin"]):
			w["vendu"] += brut
			if not w["panique"] and float(w["v0"]) > 0.0 and float(w["vendu"]) > 0.5 * float(w["v0"]):
				w["panique"] = true
				stats["paniques"].append({"m": m, "id": w["id"]})


# =====================================================================
# Modales
# =====================================================================

## Contenu de la modale ouverte, prêt à afficher : { kind, source, titre, texte, choix, … }.
func contenu_modale() -> Dictionary:
	return rendre(_contenu_modale_brut())


func _contenu_modale_brut() -> Dictionary:
	if modale.is_empty():
		return {}
	var a := ab_courant()
	if modale["kind"] == "banquier":
		return Banquier.contenu(self, str(modale["id"]))
	if modale["kind"] == "carte":
		return Foyer.contenu(self)
	if modale["kind"] == "projet":
		return Projets.contenu(self)
	if modale["kind"] == "gazette":
		return _contenu_gazette()
	if modale["kind"] == "passage":
		return _contenu_passage()
	if modale["kind"] == "marche":
		var ev := evenement(modale["id"])
		var m_avant := maxi(m_depart, m - int(ev.get("fenetre", 1)))
		var c_marche := {"kind": "marche", "source": modale["source"], "date": Dates.texte(a, true), "ab": a,
			"date_journal": ev.get("date_journal", Dates.texte(a)), "produit": ev.get("produit", ""),
			"titre": ev["titre"], "texte": ev["texte"], "gravite": ev.get("gravite", ""), "type": ev["type"],
			"impact": impact_marche(ev), "detient": valeur_bourse(joueur) > EPS, "choix": choix_marche(ev),
			"ecart_livret": ecart_livret(), "ecart_livret_avant": ecart_livret(m_avant), "ab_avant": ab_de(m_avant)}
		if bool(ev.get("sobre", false)):
			c_marche["sobre"] = true
		if ev.has("courbe"):
			c_marche["courbe"] = ev["courbe"]   # vitrine en étapes : courbe [{mois, valeur}] et mention, sans « jours »
			c_marche["mention"] = str(ev.get("mention", ""))
		if rue_active() and _est_krach(ev):
			c_marche["jours"] = Krach.jours()
		return c_marche
	var e: Dictionary = calendrier[int(modale["idx"])]
	var t := _type_vie(e["type"])
	var montant: float = e["montant"]
	if t.get("effet", "") == "naissance":
		return {"kind": "vie", "effet": "naissance", "source": modale["source"], "date": Dates.texte(a, true),
			"titre": titre_vie(e), "texte": texte_vie(e), "montant": 0.0, "cout_mensuel": montant,
			"n": int(e.get("n", 1)), "prenoms": e.get("prenoms", []), "sexes": e.get("sexes", []),
			"depenses_avant": e["depenses_avant"], "depenses_apres": e["depenses_apres"],
			"reste_avant": e["reste_avant"], "reste_apres": e["reste_apres"], "picto": "jumeaux" if int(e.get("n", 1)) >= 2 else t.get("picto", "bebe"),
			"choix": [{"id": "ok", "titre": "Bienvenue !" if int(e.get("n", 1)) == 1 else "Bienvenue à tous les deux !", "sous": ""}]}
	if t.get("effet", "") == "mariage":
		return {"kind": "vie", "effet": "mariage", "source": modale["source"], "date": Dates.texte(a, true), "titre": str(t["titre"]), "texte": texte_vie(e),
			"montant": 0.0, "picto": t.get("picto", "mariage"), "choix": [{"id": "ok", "titre": str(t.get("bouton", "OK")), "sous": ""}]}
	if t["effet"] == "revenu":
		return {"kind": "vie", "effet": "revenu", "source": modale["source"], "date": Dates.texte(a, true), "titre": str(t["titre"]), "texte": texte_vie(e), "montant": 0.0,
			"impact": float(e.get("impact", 0.0)), "picto": t.get("picto", ""), "revenu": {"pct": float(e["pct"]), "jusqua": int(e.get("m_fin_effet", -1)), "indemnite": float(e.get("indemnite", 0.0))},
			"choix": [{"id": "ok", "titre": "OK", "sous": ""}]}
	var ch := []
	if t["effet"] == "gain":
		ch = [{"id": "encaisser", "titre": "Encaisser", "sous": Format.montant(montant, a, false, true)}]
	elif joueur.cc >= montant:
		ch = [{"id": "payer", "titre": "Payer", "sous": Format.montant(-montant, a)}]
	else:
		var a_vendre := joueur.livret > EPS or valeur_risquee(joueur) > EPS
		ch = [{"id": "vendre", "titre": "Vendre un placement", "sous": "Livret A d'abord, puis la SICAV", "desactive": not a_vendre},
			{"id": "decouvert", "titre": "Passer à découvert", "sous": "Agios de %s %% par an" % Format.nombre(Marche.taux_agios(a), 0)}]
	var contenu := {"kind": "vie", "source": modale["source"], "date": Dates.texte(a, true), "titre": t["titre"],
		"texte": texte_vie(e), "montant": montant if t["effet"] == "gain" else -montant, "picto": t.get("picto", ""), "choix": ch}
	if str(e.get("note", "")) != "":
		contenu["note_transmission"] = str(e["note"])   # lot 13 (M-UX) : note du banquier sous le courrier (≤ 60 mots), à afficher par l'interface
	return contenu


## Résout la modale ouverte avec le choix id. Renvoie le résultat utile à l'interface :
## { choix, vente? (récapitulatif de la vente totale), ouvrir_achat?, montant_suggere?, ouvrir? }.
func resoudre_modale(choix_id: String) -> Dictionary:
	if modale.is_empty():
		return {}
	var item := modale
	if item["kind"] == "carte" and not Foyer.choix_valide(self, choix_id):
		return {}   # choix désactivé (non payable) : refusé, la carte reste ouverte
	if item["kind"] == "projet" and not Projets.choix_valide(self, choix_id):
		return {}   # choix absent ou désactivé : la carte du projet reste ouverte
	var vu := contenu_modale()   # tel que le joueur l'a vu, pour l'historique
	var r := {"choix": choix_id, "kind": item["kind"]}
	if item["kind"] == "banquier":
		r = Banquier.resoudre(self, str(item["id"]), choix_id)
	elif item["kind"] == "carte":
		r = Foyer.resoudre(self, choix_id, vu)
	elif item["kind"] == "projet":
		r = Projets.resoudre(self, choix_id, vu)
	elif item["kind"] == "passage":
		r = {"choix": choix_id, "kind": "passage", "notifs": []}
	elif item["kind"] == "gazette":
		quartier["gazette_vue"] = true
		r = {"choix": choix_id, "kind": "gazette", "notifs": []}
	elif item["kind"] == "marche":
		var ev := evenement(item["id"])
		if _est_krach(ev) and not instantane_k.is_empty():
			instantane_k = Krach.completer(instantane_k, choix_id)
		choix.append({"id": ev["id"], "m": item["m"], "choix": choix_id, "indice": indice(int(item["m"])),
			"titre": ev["titre"], "type": ev["type"], "lecon": ev.get("lecon", "")})
		if choix_id in ["vendre", "encaisser"]:
			if ev["type"] == "-":
				for w in panique:
					if w["id"] == ev["id"] and not w["panique"]:
						w["panique"] = true
						stats["paniques"].append({"m": m, "id": ev["id"], "tout_vendu": true})
			r["vente"] = vente_totale(joueur)
		elif choix_id in ["renforcer", "soldes", "suivre", "souscrire"]:
			r["ouvrir_achat"] = ev.get("produit", _fonds_indiciel())
			r["montant_suggere"] = maxf(0.0, float(regles["partSuggeree"]) * joueur.cc)
	else:
		var e: Dictionary = calendrier[int(item["idx"])]
		var t := _type_vie(e["type"])
		var montant: float = e["montant"]
		e["resolu"] = true
		e["choix"] = choix_id
		if t["effet"] == "naissance" or t["effet"] == "mariage" or t["effet"] == "revenu":
			pass   # rien à payer : le coût de la naissance passe dans les dépenses de chaque mois ; le mariage est un état civil
		elif t["effet"] == "gain":
			joueur.cc += montant
		else:
			if choix_id == "vendre":
				_liberer_liquidites(montant - joueur.cc)
			joueur.cc -= montant
		_enregistrer_hist()
	modale = {}
	_historiser_modale(vu, choix_id)
	_historiser_notifs(r.get("notifs", []), m)   # carte : bulle d'humeur éventuelle, après la carte
	Objectifs.apres_resolution(self, str(item["kind"]))   # lot 12 O1 : carte et projet = décisions ; courrier de vie = coup dur encaissé
	return r


## Choix par défaut (tests, mode accéléré) : ne rien faire, payer, encaisser, « pas maintenant ».
func resolution_auto() -> Dictionary:
	var c := contenu_modale()
	if c.is_empty():
		return {}
	if c["kind"] == "banquier":
		return resoudre_modale("compris" if c.get("heritage", false) else "plus_tard")
	if c["kind"] == "marche":
		return resoudre_modale("rien" if c["detient"] else "ecart")
	if c["kind"] == "carte":
		return resoudre_modale(Foyer.choix_auto(self))   # « aucun » si aucun choix n'est payable (D1)
	if c["kind"] == "projet":
		return resoudre_modale(Projets.choix_auto(self))
	if c["kind"] == "gazette":
		return resoudre_modale("ok")
	if c["kind"] == "passage":
		return resoudre_modale("continuer")
	var premier: String = c["choix"][0]["id"]
	return resoudre_modale("decouvert" if premier == "vendre" else premier)


## Retire du Livret A puis vend la SICAV pour obtenir au moins « besoin » sur le compte courant.
func _liberer_liquidites(besoin: float) -> void:
	if besoin <= EPS:
		return
	_silence_objectif += 1   # vente forcée : pas une décision du joueur pour le curseur
	_liberer_liquidites_brut(besoin)
	_silence_objectif -= 1


func _liberer_liquidites_brut(besoin: float) -> void:
	var r := minf(joueur.livret, besoin)
	if r > 0.0:
		retirer_livret(joueur, r)
		besoin -= r
	for id in joueur.lignes.keys():
		if besoin <= EPS:
			break
		var val := valeur_ligne(joueur, id)
		var d := vendre(joueur, id, besoin * 1.25, val <= besoin * 1.25, true)
		if d["ok"]:
			besoin -= float(d["recu"])


# =====================================================================
# Témoins (03 §7.8) : même vie que le joueur, règles fixes, ni agios ni faillite
# =====================================================================

func _fonds_indiciel() -> String:
	for pr in per["produits"]:
		if pr["type"] == "sicav" or pr["type"] == "etf":
			if mk.disponible(pr["id"], ab_courant()):
				return pr["id"]
	return "sicav"


func _allouer_temoins() -> void:
	var plaf := Marche.plafond_livret(ab_courant())
	var l: Portefeuille = temoins["livret"]
	if l.cc < -EPS:
		var r := minf(l.livret, -l.cc)
		l.livret -= r
		l.cc += r
	elif l.cc > EPS:
		var d := minf(l.cc, maxf(0.0, plaf - l.livret))
		l.livret += d
		l.cc -= d
	_allouer_cousin(temoins["indice"])


## Cousin Indice : coussin de 3 mois de dépenses sur le livret, tout le reste dans le fonds indiciel ;
## il ne vend que si son coussin est vide.
func _allouer_cousin(c: Portefeuille) -> void:
	var plaf := Marche.plafond_livret(ab_courant())
	if c.cc < -EPS:
		var r := minf(c.livret, -c.cc)
		c.livret -= r
		c.cc += r
		if c.cc < -EPS:
			for id in c.lignes.keys():
				if c.cc >= -EPS:
					break
				var besoin := -c.cc * 1.05 + 20.0
				vendre(c, id, besoin, valeur_ligne(c, id) <= besoin, true)
		return
	var cible := minf(float(regles["coussinMois"]) * float(depenses()["total"]), plaf)
	var d := minf(c.cc, maxf(0.0, cible - c.livret))
	c.livret += d
	c.cc -= d
	if c.cc > EPS:
		acheter(c, _fonds_indiciel(), c.cc)


# =====================================================================
# Statistiques et historique
# =====================================================================

func _stats_mois() -> void:
	var patr := patrimoine(joueur)
	if patr > EPS:
		stats["somme_part_cc"] += maxf(0.0, joueur.cc) / patr
		stats["somme_part_livret"] += joueur.livret / patr
		stats["nb_mois"] += 1
	Titres.noter_mois(self, patr)


func _enregistrer_hist() -> void:
	if hist.is_empty():
		return
	hist["j"][m] = patrimoine(joueur)
	hist["mis"][m] = epargne_nette
	hist["matelas"][m] = patrimoine(temoins["matelas"])
	hist["livret"][m] = patrimoine(temoins["livret"])
	hist["indice"][m] = patrimoine(temoins["indice"])
	hist["jeanmi"][m] = patrimoine_jeanmi()


func _journaliser(texte: String) -> void:
	journal.append({"m": m, "texte": texte})
	if journal.size() > 50:
		journal.pop_front()


# =====================================================================
# Historique des pop-ups (retour du joueur du 27/10/2026)
# =====================================================================
# Une entrée : { m, source (maison | banque | media), genre (appel | journal | courrier | notif), type,
# titre, resume (une ligne), choix (libellé du choix fait, "" sinon), montant, a_montant, suffixe,
# contenu (de quoi rouvrir la pop-up en lecture seule : contenu de modale ou notification) }.

const GENRES_MODALE := {"banquier": "appel", "marche": "journal", "vie": "courrier", "carte": "carte", "projet": "projet", "gazette": "gazette", "passage": "notif"}
## Genre d'historique des notifications de la rue (lot 05-L, contrat §4.3) ; les autres sont des « notif ».
const GENRES_NOTIF := {"voisin": "voisin", "rang": "voisin", "kiosque": "gazette"}
## Genres et sources possibles d'une entrée (V3, docs/15 §8) : « carte », « projet », « voisin », « gazette » et la
## source « rue » n'ont encore aucune entrée (lots 03 à 05).
const GENRES_HISTORIQUE := ["appel", "journal", "courrier", "notif", "carte", "projet", "voisin", "gazette"]
const SOURCES_HISTORIQUE := ["maison", "banque", "media", "rue"]


## Chaque entrée porte « lu » : faux si elle a été créée pendant un saut (notification franchie sans être vue).
func _ajouter_historique(entree: Dictionary) -> void:
	entree = rendre(entree)
	entree["lu"] = not saut_en_cours
	historique.append(entree)
	while historique.size() > HISTORIQUE_MAX:
		historique.pop_front()


func _historiser_notifs(notifs: Array, mois: int) -> void:
	for n: Dictionary in notifs:
		_ajouter_historique({"m": mois, "source": str(n.get("source", "banque")), "genre": GENRES_NOTIF.get(str(n.get("type", "")), "notif"), "type": str(n.get("type", "")),
			"titre": str(n.get("titre", "")), "resume": resume_texte(str(n.get("texte", ""))), "choix": "",
			"montant": float(n.get("montant", 0.0)), "a_montant": n.has("montant"), "suffixe": "", "contenu": n.duplicate(true)})


## c : contenu de la modale tel qu'affiché (contenu_modale), juste avant sa résolution.
func _historiser_modale(c: Dictionary, choix_id: String) -> void:
	if c.is_empty():
		return
	var kind := str(c.get("kind", ""))
	var e := {"m": m, "source": str(c.get("source", "maison")), "genre": GENRES_MODALE.get(kind, "notif"), "type": kind,
		"titre": str(c.get("titre", "")), "resume": resume_texte(str(c.get("texte", ""))), "choix": libelle_choix(c, choix_id),
		"montant": 0.0, "a_montant": false, "suffixe": "", "contenu": c.duplicate(true)}
	match kind:
		"banquier":
			e["titre"] = Banquier.titre_historique(c)
			e["resume"] = Banquier.resume_historique(c)
			if c.get("heritage", false):
				e["montant"] = float(c.get("montant", 0.0))
				e["a_montant"] = true
		"marche":
			if c.get("detient", false):
				e["montant"] = float(c.get("impact", {}).get("diff", 0.0))
				e["a_montant"] = true
				e["suffixe"] = "en Bourse"
		"carte":
			Foyer.completer_historique(e, c)
		"projet":
			Projets.completer_historique(e, c)
		"vie":
			if c.get("effet", "") == "naissance":
				e["montant"] = -float(c.get("cout_mensuel", 0.0))
				e["a_montant"] = true
				e["suffixe"] = "par mois"
			elif c.get("effet", "") == "revenu":
				e["montant"] = float(c.get("impact", 0.0))
				e["a_montant"] = true
				e["suffixe"] = "par mois"
			else:
				e["montant"] = float(c.get("montant", 0.0))
				e["a_montant"] = true
	e["contenu"]["choix_fait"] = e["choix"]
	_ajouter_historique(e)


## Libellé du choix fait face à une modale (pour l'historique) : le texte du bouton, en minuscules.
static func libelle_choix(c: Dictionary, choix_id: String) -> String:
	match choix_id:
		"plus_tard", "fermer":
			return "Pas maintenant"
		"compris":
			return "Compris"
		"ouvrir":
			return "Ouvrir"
	for ch: Dictionary in c.get("choix", []):
		if str(ch.get("id", "")) == choix_id:
			return str(ch.get("titre", choix_id))
	return choix_id


## Résumé d'une ligne : la première phrase, coupée proprement au-delà de n caractères.
static func resume_texte(t: String, n := 110) -> String:
	t = t.strip_edges().trim_prefix("« ").trim_suffix(" »")
	# Première phrase (la suivante aussi si la première est trop courte, comme « Octobre 1988. »)
	var debut := 0
	while true:
		var fin_phrase := -1
		for sep in [". ", "! ", "? "]:
			var i := t.find(sep, debut)
			if i > 0 and (fin_phrase < 0 or i < fin_phrase):
				fin_phrase = i + 1
		if fin_phrase < 0:
			break
		if fin_phrase >= 30:
			t = t.left(fin_phrase)
			break
		debut = fin_phrase + 1
	if t.length() > n:
		var coupe := t.left(n).rfind(" ")
		t = t.left(coupe if coupe > n / 2 else n).trim_suffix(",").trim_suffix(" :") + "…"
	return t


## Historique du plus récent au plus ancien (antéchronologique), filtré par source ("" = tout).
## Chaque entrée renvoyée porte son indice « i » dans historique (pour la rouvrir).
func historique_recent(source := "") -> Array:
	var out := []
	for i in range(historique.size() - 1, -1, -1):
		var h: Dictionary = historique[i]
		if source == "" or h["source"] == source:
			var copie := h.duplicate()
			copie["i"] = i
			out.append(copie)
	return out


## Nombre d'entrées d'historique créées pendant un saut et pas encore vues (badge du bouton HISTORIQUE),
## filtrées par source ("" = toutes).
func non_lues(source := "") -> int:
	var n := 0
	for h: Dictionary in historique:
		if not bool(h.get("lu", true)) and (source == "" or h.get("source", "") == source):
			n += 1
	return n


## Marque comme vues les entrées non lues de la source ("" = toutes).
func marquer_lues(source := "") -> void:
	for h: Dictionary in historique:
		if source == "" or h.get("source", "") == source:
			h["lu"] = true


# =====================================================================
# Versements automatiques mensuels (11 §8) : réglés depuis la fiche du produit, exécutés au début du mois
# =====================================================================

## Crée ou modifie le plan de pid (PEL : change le versement obligatoire). Effet le mois suivant.
func programmer_versement(pid: String, montant: float) -> Dictionary:
	if ordres_bloques():
		return Foyer.refus_ordre()
	return _decision(Versements.programmer(self, pid, montant))


func arreter_versement(pid: String) -> Dictionary:
	return _decision(Versements.arreter(self, pid))


func reactiver_versement(pid: String) -> Dictionary:
	if ordres_bloques():
		return Foyer.refus_ordre()
	return _decision(Versements.reactiver(self, pid))


## Entrée d'historique sans pop-up (réglage d'un versement automatique, par exemple).
func historiser_evenement(n: Dictionary) -> void:
	_historiser_notifs([n], m)


# =====================================================================
# P2 « Les dilemmes du foyer » : lecture pour l'interface (contrat du lot 03 §5.3 bis ; règles dans Foyer)
# =====================================================================

## Les cartes de dilemme s'ouvrent-elles dans cette partie ? (éteintes par défaut, D11)
func cartes_actives() -> bool:
	return Foyer.actif(self)


## Lot 04 (D1) : vrai tant qu'une carte du foyer ou un projet attend un choix ; les ordres qui baissent le
## disponible du joueur sont alors refusés (Foyer.refus_ordre) ; ventes, retraits, rachats restent permis.
func ordres_bloques() -> bool:
	return str(modale.get("kind", "")) in ["carte", "projet"]


## 0 contente, 1 neutre, 2 fâchée (même codage que ville.regler_humeur_sylvie).
func humeur_visible() -> int:
	return Foyer.humeur_visible(self)


## « Sylvie est contente » | « Sylvie va bien » | « Sylvie fait la tête ».
func humeur_phrase() -> String:
	return str(rendre(Foyer.humeur_phrase(self)))


## Dernière cause d'un changement d'humeur (≤ 10 mots), "" si aucune.
func derniere_cause_humeur() -> String:
	return str(rendre(str(foyer.get("derniere_cause", ""))))   # rendu aussi à la lecture : sauvegardes d'avant le correctif (lot 11, A1 bis)


## [{id, creneau, titre, choix, libelle, montant (signé, euros), humeur_effet, picto, m, ab}], ancien → récent.
func cartes_jouees() -> Array:
	return Foyer.cartes_jouees(self)


# =====================================================================
# P1 « Les projets du foyer » : lecture pour l'interface (contrat du lot 04 §4.2 ; règles dans Projets)
# =====================================================================

func projets_actifs() -> bool:
	return Projets.actif(self)


func projet_en_cours() -> Dictionary:
	return Projets.projet_en_cours(self)


func projets_passes() -> Array:
	return Projets.projets_passes(self)


func ligne_projet_guichet() -> String:
	return Projets.ligne_guichet(self)


func plan_vente_projet() -> Array:
	return Projets.plan_vente_projet(self)


# =====================================================================
# P3 « La rue » (lot 05-L, phase B) : Jean-Mi, classement, notifications des voisins ; krach et « un an après »
# =====================================================================
# Jean-Mi est un 5e portefeuille (« jeanmi ») qui vit la même vie que Tonton Matelas (salaire, dépenses, vie, cartes de
# consommation, projets, héritage : R-MIROIR) ; son plan de bourse à crédit (Quartier.pas_mensuel, en francs) est calculé
# chaque mois dans tous les cas, mais montré seulement si config["rue"] est vrai (D6). Contrat : lot_05.md §4.3.

## La rue est-elle allumée dans cette partie ? (config["rue"], défaut rue.json > actif ; gardé dans la sauvegarde)
func rue_active() -> bool:
	return bool(quartier.get("actif", false)) and banquier_actif()


## Un mois de la vie de Jean-Mi sur le cours du titre de son plan (temoins.json > jeanmi > plan.titre, défaut Peugeot ; lot 12 D1 :
## un chapitre peut suivre BNP ou une série cachée) (montants en francs dans Quartier : conversion ici).
func _pas_jeanmi() -> void:
	var w: Portefeuille = temoins["jeanmi"]
	var titre := Quartier.titre_jeanmi()
	var c := cours(titre)
	var cp := cours(titre, m - 1)
	if is_nan(c) or is_nan(cp):
		return
	var r := Quartier.pas_mensuel(jeanmi, ab_courant(), c, cp, w.cc * Format.TAUX_EURO)
	jeanmi = r["etat"]
	w.cc += float(r["mouvement"]) / Format.TAUX_EURO
	var plan_scpi: Dictionary = Quartier.donnees_jeanmi().get("plan_scpi", {})
	if not plan_scpi.is_empty():   # saison 2 (1989-1993) : tout dans une seule SCPI
		var rs := Quartier.pas_scpi(jeanmi, ab_courant(), w.cc * Format.TAUX_EURO, plan_scpi, Produits.params()["scpi"])
		jeanmi = rs["etat"]
		w.cc += float(rs["mouvement"]) / Format.TAUX_EURO
	if "liquidation" in (r["evenements"] as Array):
		quartier["levier"] = (jeanmi["levier"] as Dictionary).duplicate(true)


## Patrimoine de Jean-Mi (euros internes) : compte courant + apport gardé + équité du compte de bourse + voiture
## − crédit − dette de bourse (lot_05.md D3).
func patrimoine_jeanmi() -> float:
	var w: Portefeuille = temoins["jeanmi"]
	var compte_f := (w.cc + Projets.apport(self, w)) * Format.TAUX_EURO
	return Quartier.patrimoine_jeanmi(jeanmi, compte_f) / Format.TAUX_EURO


## Classement de la rue (lot_05.md §4.3) : [] si éteinte ; sinon 4 lignes, patrimoine en francs, égalité : le joueur devant.
func classement_rue() -> Array:
	if not rue_active():
		return []
	var t := Format.TAUX_EURO
	return Quartier.classement({"vous": (patrimoine(joueur) + vie_en_attente()) * t, "livret": patrimoine(temoins["livret"]) * t,
		"matelas": patrimoine(temoins["matelas"]) * t, "jeanmi": patrimoine_jeanmi() * t})


func rang_rue() -> int:
	return Quartier.rang_de(classement_rue()) if rue_active() else 0


## {} si éteinte ; {etape, patrimoine (F), dette (F), regle} : la règle affichée de Jean-Mi change à l'ouverture de sa position.
func jeanmi_resume() -> Dictionary:
	if not rue_active():
		return {}
	var d := Quartier.donnees_jeanmi()
	var etape := str(jeanmi["etape"])
	return {"etape": etape, "etape_texte": str(Quartier.donnees_rue().get("etapes_jeanmi", {}).get(etape, "")),
		"patrimoine": patrimoine_jeanmi() * Format.TAUX_EURO, "dette": float(jeanmi["dette"]),
		"regle": str(d["regle"] if etape == "attend" else d["regle_apres"])}


## Instantané du krach pris à l'ouverture de sa modale, complété du choix ({} avant, ou rue éteinte).
func instantane_krach() -> Dictionary:
	return instantane_k.duplicate(true) if rue_active() else {}


## Événement du joueur lu par les bulles réactives de la rue (« achat_action », « projet_realise » + id du projet).
func noter_evt_rue(declencheur: String, projet := "") -> void:
	if not quartier.has("evts"):
		quartier["evts"] = []
	(quartier["evts"] as Array).append({"d": declencheur, "projet": projet})


## Le mois ab est-il « sobre » (lot 12 D11) : un événement de vitrine marqué `sobre` a lieu ce mois ou le mois précédent ?
## Aucune bulle de la rue (voisin, rang, kiosque) ces deux mois-là.
## Signes de vie visibles dans la rue au mois ab (-1 : le mois courant) : { deuil, voiture_cabossee, separation } (docs/59 §2.3 ; lot 13).
func signes_rue(ab := -1) -> Dictionary:
	return VieLourde.signes_rue(self, ab_courant() if ab < 0 else ab)


func mois_sobre(ab: int) -> bool:
	if VieLourde.sobre(self, ab):
		return true   # lot 13 : décès d'un parent, ce mois et le suivant
	for ev: Dictionary in evenements():
		if bool(ev.get("sobre", false)):
			var d := Dates.lire(str(ev["d"]))
			if ab == d or ab == d + 1:
				return true
	return false


## Notifications de la rue du mois (voisin, rang, kiosque), à appeler chaque mois (saut compris) : au plus une, aucune un
## mois qui ouvre une interruption avec pause (pause).
func _notifs_rue(notifs: Array, pause: bool) -> void:
	var cl := classement_rue()
	var decl := []
	for x: Dictionary in quartier.get("evts", []):
		decl.append(str(x["d"]))
		if str(x.get("projet", "")) != "":
			quartier["dernier_projet"] = str(x["projet"])
	quartier["evts"] = []
	var phrase := Quartier.phrase_levier(quartier.get("levier", {}))
	var ctx := {"pause": pause, "sobre": mois_sobre(ab_courant()), "declencheurs": decl, "projet_id": str(quartier.get("dernier_projet", "")),
		"relation": Quartier.relation_jeanmi(cl), "rang": Quartier.rang_de(cl), "valeurs": {"levier": phrase}}
	var r := Quartier.notifications_du_mois(ab_courant(), quartier, ctx)
	quartier = r["etat"]
	notifs.append_array(r["notifs"])


# --- Krach (10/1987) et « un an après » (10/1988) ---

func _est_krach(ev: Dictionary) -> bool:
	return str(ev.get("type", "")) == "-" and Krach.donnees().has("mois_krach") and Dates.lire(ev["d"]) == Dates.lire(str(Krach.donnees()["mois_krach"]))


## Mois (index) de l'interruption datée « Le krach, un an après » ; -1 si la rue est éteinte ou déjà vue.
func mois_gazette() -> int:
	if not rue_active() or bool(quartier.get("gazette_vue", false)) or not Krach.donnees().has("mois_un_an_apres"):   # lot 13 (S3) : un chapitre peut n'avoir aucun « un an après » (2004-2008 : le krach de 2008 tombe en fin de plage)
		return -1
	return Dates.lire(str(Krach.donnees()["mois_un_an_apres"])) - mk.ab_debut


## Prend l'instantané à l'ouverture de la modale du krach ; sans action ni SICAV : exemple de 10 000 F de SICAV.
func _instantane_si_krach() -> void:
	if modale.get("kind", "") != "marche":
		return
	var ev := evenement(str(modale["id"]))
	if ev.is_empty() or not _est_krach(ev):
		return
	var inst := Krach.instantane(self)
	if (inst["lignes"] as Array).is_empty() and Krach.donnees().has("un_an_apres"):   # lot 13 : sans « un an après » (2004), pas d'exemple à comparer
		var sicav := _fonds_indiciel()
		inst = Krach.instantane_exemple(sicav, cours(sicav), float(Krach.donnees().get("un_an_apres", {}).get("exemple", {}).get("montant_f", 10000.0)) / Format.TAUX_EURO, ab_courant())
	inst["patrimoine"] = patrimoine(joueur)   # patrimoine du joueur au même moment (part risquée, titres)
	instantane_k = inst


## « Le krach, un an après » : interruption datée mise en file au mois dit.
func _preparer_gazette() -> void:
	var mm := mois_gazette()
	if mm < 0 or m < mm or bool(quartier.get("gazette_ajoutee", false)):
		return
	quartier["gazette_ajoutee"] = true
	file.append({"kind": "gazette", "id": "G1", "m": m, "prio": 1, "source": "media", "historique": true})


func _contenu_gazette() -> Dictionary:
	var inst: Dictionary = instantane_k.duplicate(true)
	if inst.is_empty():
		var sicav := _fonds_indiciel()
		inst = Krach.instantane_exemple(sicav, cours(sicav, mois_krach_index()), float(Krach.donnees().get("un_an_apres", {}).get("exemple", {}).get("montant_f", 10000.0)) / Format.TAUX_EURO,
			Dates.lire(str(Krach.donnees()["mois_krach"])))
	return Krach.contenu_gazette(inst, ctx_gazette(inst), ab_courant())


func mois_krach_index() -> int:
	return Dates.lire(str(Krach.donnees()["mois_krach"])) - mk.ab_debut


## Cours, taux et dividendes de 10/1988 pour les barres (lot_05.md D10) :
##  - cours_fin : cours du mois courant (fin 10/1988) ; dividendes : net par titre versé de 11/1987 à 09/1988 (rendement et impôt
##    du moteur au mois de versement) ; taux_impot, courtage, entrée de la SICAV : ceux de 10/1987 (vente et achat au krach) ;
##  - facteur_livret : capital au Livret A de 10/1987 à 09/1988 (intérêts mensuels dès la fin du mois du krach, crédités en décembre comme le moteur).
func ctx_gazette(inst: Dictionary) -> Dictionary:
	var ab_k := int(inst["ab"])
	var a := ab_courant()
	var fin := {}
	var div := {}
	for l: Dictionary in inst["lignes"]:
		var id := str(l["id"])
		fin[id] = cours(id)
		if str(l["type"]) == "action":
			var s := 0.0
			for mm in range(ab_k + 1, a):
				if Dates.mois(mm) == mois_dividende(id):
					s += cours(id, mm - mk.ab_debut) * taux_dividende(id, Dates.annee(mm)) / 100.0 * (1.0 - float(Marche.impot(mm)["cto"]) / 100.0)
			div[id] = s
	var capital := 1.0
	var acquis := 0.0
	for mm in range(ab_k, a):   # de 10/1987 (le produit de la vente est au Livret A dès la fin du mois du krach) à 09/1988
		acquis += capital * Marche.taux_livret(mm) / 100.0 / 12.0
		if Dates.mois(mm) == 12:
			capital += acquis
			acquis = 0.0
	return {"cours_fin": fin, "dividendes": div, "taux_impot": float(Marche.impot(ab_k)["cto"]) / 100.0,
		"courtage": func(brut: float) -> float: return Marche.frais_courtage(ab_k, brut),
		"entree_sicav": float(regles["sicav"]["entree"]) / 100.0, "facteur_livret": capital + acquis}


# =====================================================================
# Sauvegarde : tout l'état, sans les données (rechargées depuis data/) ni le marché (déterministe)
# =====================================================================

const CHAMPS_ETAT := ["m", "m_depart", "m_fin", "salaire_base", "calendrier", "file", "modale", "choix", "panique",
	"epargne_nette", "bag_mis", "decouvert_mois", "enfants", "fin", "hist", "stats", "journal", "banque", "historique",
	"flux_mois", "foyer", "projets", "jeanmi", "quartier", "instantane_k", "retours", "stats_titre", "chapitres_bilan", "frais_par_canal",
	"objectif_etat"]


func vers_dict() -> Dictionary:
	var d := {"version_etat": VERSION_ETAT, "config": config_depart.duplicate(true), "joueur": joueur.vers_dict(), "temoins": {},
		"version_contenu": int(Donnees.infos_chapitre(chapitre).get("version_contenu", 1))}   # lot 10a (C7)
	for k in temoins:
		d["temoins"][k] = temoins[k].vers_dict()
	for k in CHAMPS_ETAT:
		var v: Variant = get(k)
		d[k] = v.duplicate(true) if (v is Dictionary or v is Array) else v
	return d


## Valeurs par défaut de l'état sauvegardé (migration douce, T14) : TABLE UNIQUE = l'état d'une partie neuve de
## même configuration (premier mois joué). Tout champ absent d'une sauvegarde de format 3 (ou d'un type
## inattendu) prend la valeur d'ici ; un dictionnaire présent mais incomplet est complété clé par clé.
## Un champ ajouté par un lot suivant n'a donc qu'à être déclaré dans CHAMPS_ETAT et initialisé par demarrer().
## Exceptions : aucune modale ni file d'attente par défaut (la présentation du Livret A du premier mois ne doit
## pas resurgir au milieu d'une partie).
static func defauts_etat(config: Dictionary) -> Dictionary:
	var neuf := EtatPartie.new()
	neuf.demarrer(config)
	var d := neuf.vers_dict()
	d["modale"] = {}
	d["file"] = []
	return d


## Dictionnaires d'état complétés clé par clé lors d'une migration (les autres sont pris tels quels).
const CHAMPS_COMPLETES := ["banque", "stats", "hist", "foyer", "quartier", "stats_titre"]


## Recrée une partie à partir d'une sauvegarde. Renvoie null si le contenu est inutilisable (autre version
## de l'état). Champs absents : valeurs par défaut (defauts_etat), puis réparation des références (_reparer).
static func depuis_dict(d: Dictionary) -> EtatPartie:
	if int(d.get("version_etat", VERSION_ETAT)) != VERSION_ETAT:
		return null
	var config: Dictionary = d["config"] if d.get("config", null) is Dictionary else Donnees.config_demo()
	var defaut := defauts_etat(config)
	var e := EtatPartie.new()
	e._configurer(config)
	e.joueur.depuis_dict(defaut["joueur"])
	if d.get("joueur", null) is Dictionary:
		e.joueur.depuis_dict(d["joueur"])
	var tem: Dictionary = d["temoins"] if d.get("temoins", null) is Dictionary else {}
	e.temoins = {}
	for k in ["matelas", "livret", "indice", "jeanmi"]:
		var w := Portefeuille.new()
		w.depuis_dict(defaut["temoins"][k])
		if tem.get(k, null) is Dictionary:
			w.depuis_dict(tem[k])
		elif k == "jeanmi" and e.temoins.has("matelas"):
			w.depuis_dict(e.temoins["matelas"].vers_dict())   # sauvegarde de main : Jean-Mi a le compte de Tonton Matelas
		e.temoins[k] = w
	for k in CHAMPS_ETAT:
		var v: Variant = defaut[k]
		if d.has(k) and typeof(d[k]) == typeof(defaut[k]):
			v = d[k]
			if v is Dictionary and CHAMPS_COMPLETES.has(k):
				var complet: Dictionary = (v as Dictionary).duplicate(true)
				complet.merge(defaut[k], false)
				v = complet
		e.set(k, v.duplicate(true) if (v is Dictionary or v is Array) else v)
	if Objectifs.actif(e) and e.objectif_etat.is_empty():
		e.objectif_etat = Objectifs.etat_initial(e)   # sauvegarde d'avant le lot 12 O1 ou état absent : curseur en mise en route
	if not (d.get("frais_par_canal", null) is Dictionary):
		e.frais_par_canal = {Frais.RESEAU: float(e.stats.get("frais", 0.0)), Frais.EN_LIGNE: 0.0}   # sauvegarde d'avant le lot 11 : tout au réseau
	Foyer.apres_chargement(e, d.get("foyer", null) is Dictionary)
	Projets.apres_chargement(e, d.get("projets", null) is Dictionary)
	if not (d.get("quartier", null) is Dictionary):
		e.quartier["actif"] = false   # sauvegarde de main : rue éteinte (Jean-Mi garde l'état « attend »)
	e._reparer()
	return e


## Le chapitre actif est celui qui contient le mois courant (D2). S'il change : données du nouveau chapitre, puis signal.
## Les modules (Foyer, Projets, Quartier, Banquier, Krach, Titres) ne reprennent pas encore leur état à travers une bascule : lot 10.
func _suivre_chapitre(emettre: bool) -> void:
	var ch := Donnees.chapitre_de(ab_courant())
	if ch == "":
		ch = chapitre
	if ch != chapitre:
		var ancien := chapitre
		if emettre:
			_bilan_de_chapitre(ancien)   # avec les données du chapitre qui se termine (Donnees.chapitre n'a pas encore changé)
		chapitre = ch
		Donnees.regler_chapitre(ch)
		vie = Donnees.vie()
		if emettre:
			chapitre_change.emit(ancien, ch)
			_reinitialiser_pour_chapitre(ancien)
			Foyer.changer_chapitre(self, ch)   # lot 10a bis : créneaux et promotion du nouveau chapitre
			_relire_vie_chapitre()   # lot 10a bis : événements de vie tirés avec evenements_vie.json du nouveau chapitre
			var mm := _tirer_mariage(calendrier, m)   # mariage selon l'âge (docs/47 §4.1), tiré une fois à l'entrée du chapitre
			if mm >= 0:
				calendrier.append({"m": mm, "type": "mariage", "M": 0.0, "force": true})
			_ouvrir_passage(ancien, ch)
	else:
		Donnees.regler_chapitre(chapitre)


## Années de vie commune au mois courant (config proche.annees_ensemble au départ + années écoulées).
func _annees_ensemble() -> int:
	var proche: Dictionary = config_depart.get("proche", sal["profils"].get(profil, {}).get("proche", {}))
	return int(proche.get("annees_ensemble", 0)) + (m - m_depart) / 12


## Foyer pour l'affichage (lot 10a, M6) : joueur {prenom, sexe "h"|"f", age}, proche {prenom, sexe, lien "conjoint"|"ami"} ou {},
## enfants [{prenom, age}], marie. L'âge de départ vient de config « age » ou du profil.
func foyer_visuel() -> Dictionary:
	var ctx := Gabarits.contexte(self)
	var prof: Dictionary = sal["profils"].get(profil, {})
	var age0 := int(config_depart.get("age", prof.get("age", 0)))
	var enfants := []
	for x: Dictionary in config_depart.get("enfants_initiaux", []):
		enfants.append({"prenom": str(x["prenom"]), "age": int(x.get("age", 0)) + (m - m_depart) / 12})
	for ev in calendrier:
		if ev["type"] == "naissance" and ev.get("declenche", false):
			for pr in ev.get("prenoms", []):
				enfants.append({"prenom": str(pr), "age": maxi(0, (m - int(ev["m"])) / 12)})
	var proche: Dictionary = ctx["proche"].duplicate()
	var marie := bool(foyer.get("marie", config_depart.get("marie", false)))
	return {"joueur": {"prenom": str(ctx["joueur"]["prenom"]), "sexe": str(ctx["joueur"]["sexe"]), "age": age0 + (m - m_depart) / 12},
		"proche": proche, "enfants": enfants, "marie": marie}


## Chapitres traversés par la partie, du chapitre de départ au chapitre actif (ids, dans l'ordre de l'index) : ["1984", "1989"].
func chapitres_traverses() -> Array:
	var out := []
	var dedans := false
	for c: Dictionary in Donnees.chapitres(true):
		var id := str(c["id"])
		if id == chapitre_depart:
			dedans = true
		if dedans:
			out.append(id)
		if id == chapitre:
			break
	if out.is_empty():
		out.append(chapitre_depart)
	return out


## Bilan du chapitre qui se termine (appelé juste avant le changement de données) : titre calculé sur les mois du chapitre
## avec ses paramètres, écart face à Tata Livret, rang dans la rue. Les mesures du titre repartent à zéro pour le chapitre suivant.
func _bilan_de_chapitre(id: String) -> void:
	Objectifs.fin_de_chapitre(self, id)   # lot 12 O1 : étape « toit » du chapitre, avant le changement de données
	var g := Titres.grandeurs(self)
	chapitres_bilan[id] = {"titre": Titres.pour_joueur(Titres.evaluer(g), self), "ecart_pct": 100.0 * Titres.ecart_tata(self),
		"rang": Quartier.rang_de(classement_rue()) if rue_active() else 0, "annee_fin": Dates.annee(ab_de(m - 1)),
		"patrimoine": patrimoine(joueur)}
	stats_titre = Titres.stats_initiales()
	stats_titre["m0"] = m
	instantane_k = {}


## Remise à zéro de ce qui est propre à un chapitre (lot 10a) : compteurs de cadence (budgets du chapitre), projets.
func _reinitialiser_pour_chapitre(ancien: String) -> void:
	# Marqueurs par chapitre (lot 10a bis) : « un an après » et héritage du chapitre qui se termine sont rangés sous « <chapitre>:<id> ».
	for cle in ["gazette_vue", "gazette_ajoutee"]:
		if quartier.has(cle):
			quartier[ancien + ":" + cle] = quartier[cle]
			quartier.erase(cle)
	if banquier_actif():
		for cle in ["presentes", "en_file"]:
			if (banque[cle] as Dictionary).has("D08"):
				banque[cle][ancien + ":D08"] = banque[cle]["D08"]
				(banque[cle] as Dictionary).erase("D08")
		banque["compteurs"] = Cadence.compteurs_vides()
		banque["interruptions"] = 0
	Projets.changer_chapitre(self, ancien)
	# Jean-Mi (lot 12) : un nouveau plan (temoins.json > jeanmi > rearmer) rouvre l'étape « attend » si le précédent est terminé et soldé.
	if bool(Quartier.donnees_jeanmi().get("rearmer", false)) and str(jeanmi.get("etape", "")) in ["liquide", "rembourse"] \
			and float(jeanmi.get("dette", 0.0)) <= 0.0 and float(jeanmi.get("credit", 0.0)) <= 0.0:
		var neuf := Quartier.jeanmi_initial()
		for cle: String in neuf:
			jeanmi[cle] = neuf[cle]


## Carte de passage de chapitre (version A, docs/40 §1.2.3) : une pause, résolue par « continuer ». Sans bloc « passage »
## dans le chapitre.json du nouveau chapitre, aucune carte (la bascule reste silencieuse).
func _ouvrir_passage(_ancien: String, nouveau: String) -> void:
	if not (Donnees.infos_chapitre(nouveau).get("passage", null) is Dictionary):
		return
	var it := {"kind": "passage", "id": "passage_" + nouveau, "m": m, "prio": 0, "source": "maison", "historique": true}
	if modale.is_empty():
		modale = it
	else:
		file.push_front(it)


func _contenu_passage() -> Dictionary:
	var a := ab_courant()
	var inf := Donnees.infos_chapitre(chapitre)
	var p: Dictionary = inf.get("passage", {})
	var nom := chapitre
	for c: Dictionary in Donnees.chapitres(true):
		if str(c["id"]) == chapitre:
			nom = str(c.get("nom", chapitre))
	return {"kind": "passage", "source": "maison", "date": Dates.texte(a, true), "annee": Dates.annee(a), "chapitre": chapitre, "nom_chapitre": nom,
		"titre": nom, "texte": Gabarits.rendre(str(p.get("texte_attente", "")), Gabarits.contexte(self)), "texte_attente": Gabarits.rendre(str(p.get("texte_attente", "")), Gabarits.contexte(self)),
		"patrimoine": patrimoine(joueur), "ecart_tata_pct": 100.0 * Titres.ecart_tata(self),
		"rang": Quartier.rang_de(classement_rue()) if rue_active() else 0, "fin_partie": "%d-12" % Donnees.derniere_annee(),
		"objectif_ligne": Objectifs.ligne_passage(self),
		"choix": [{"id": "continuer", "titre": "CONTINUER"}]}


## Après une migration : écarte les références devenues incohérentes (événement de vie absent ou pas encore
## déclenché, présentation « en file » qui n'y est plus), pour que la partie aille jusqu'au bout.
func _reparer() -> void:
	var valide := func(it: Dictionary) -> bool:
		if it.get("kind", "") != "vie":
			return it.has("kind")
		var i := int(it.get("idx", -1))
		return i >= 0 and i < calendrier.size() and calendrier[i].get("declenche", false) and calendrier[i].has("montant")
	if not modale.is_empty() and not valide.call(modale):
		modale = {}
	file = file.filter(func(it: Variant) -> bool: return it is Dictionary and valide.call(it))
	# F1-L : plus de flèche « → » dans les textes ; une sauvegarde plus ancienne en garde dans l'historique.
	for h: Variant in historique:
		if h is Dictionary:
			h["resume"] = Banquier.sans_fleche(str(h.get("resume", "")))
			var tk: Variant = h.get("contenu", {}).get("ticket", null) if h.get("contenu", null) is Dictionary else null
			if tk is Array:
				for i in (tk as Array).size():
					tk[i] = Banquier.sans_fleche(str(tk[i]))
	if banquier_actif():
		var en_file: Dictionary = banque.get("en_file", {})
		for id in en_file.keys():
			var present := str(modale.get("id", "")) == str(id)
			for it: Dictionary in file:
				if str(it.get("id", "")) == str(id):
					present = true
			if not present:
				en_file.erase(id)
	m = clampi(m, m_depart, m_fin)
	_suivre_chapitre(false)   # D7 : le chapitre actif est recalculé depuis la date à la reprise
