extends SceneTree
## Lot 13 vie (lot_13_fin.md V9) : taux de faillite d'un joueur P-REF (StrategieTest.profil_reference) sur 200 graines, départs 1977 et 1984,
## parties menées jusqu'au bout (2003 : chapitres 1994 et 1999 ouverts ; 1977 ouvert pour le test). Point d'arrêt du chef de projet si > 1 %.
## Imprime « MESURE faillite » avec les graines en faillite, le mois et la cause (compte courant, liquidités, dernier événement de vie).

var _ok := 0
var _ko := 0
const F := 6.55957


func _initialize() -> void:
	Donnees.ouvrir_pour_test(["1977"])
	for depart in ["1977", "1984"]:
		_mesure(depart)
	Donnees.fermer_pour_test()
	print("")
	print("=== test_faillite_mesure : %d OK, %d KO ===" % [_ok, _ko])
	quit(1 if _ko > 0 else 0)


func _mesure(depart: String) -> void:
	var nb := 200
	var faillites: Array = []
	var finis := 0
	for g in range(1, nb + 1):
		var c := Donnees.config_chapitre(depart, g)
		c["banquier"] = true
		c["cartes"] = true
		c["projets"] = true
		c["rue"] = true
		var e := EtatPartie.new()
		e.demarrer(c)
		var p := StrategieTest.profil_reference(g)
		var garde := 0
		var dernier := ""
		while e.fin == "" and garde < 400:
			garde += 1
			StrategieTest.jouer_mois_profil(e, p)
			var cc_avant := e.joueur.cc
			e.avancer()
			if e.fin == "faillite":
				dernier = "cc avant %.0f F, après %.0f F, livret %.0f F" % [cc_avant * F, e.joueur.cc * F, e.joueur.livret * F]
		if e.fin == "faillite":
			faillites.append("g%d (mois %d de partie, %s ; chapitre %s)" % [g, garde, dernier, e.chapitre])
		elif e.fin == "fin":
			finis += 1
	print("    MESURE faillite départ %s : %d faillites sur %d parties P-REF (%d menées à la fin) : %s" % [depart, faillites.size(), nb, finis, " ; ".join(PackedStringArray(faillites))])
	verifier("Départ %s : faillites du joueur P-REF au plus 1 %% (%d / %d)" % [depart, faillites.size(), nb], faillites.size() * 100 <= nb, str(faillites))
	verifier("Départ %s : toutes les parties finissent (fin normale ou faillite)" % depart, finis + faillites.size() == nb)


func verifier(nom: String, cond: bool, detail := "") -> void:
	if cond:
		_ok += 1
		print("OK  %s" % nom)
	else:
		_ko += 1
		print("KO  %s %s" % [nom, detail])
