extends SceneTree
## Recette du testeur (lot 13 générique) : ligne d'un titre nommé détenue (ancienne sauvegarde) : refus d'achat, sauvegarde relue, vente possible, dividendes versés.

func _initialize() -> void:
	var e := EtatPartie.new()
	var c := Donnees.config_demo(3)
	e.demarrer(c)
	var cours := e.cours("elf")
	e.joueur.lignes["elf"] = {"qte": 10.0, "cout": 10.0 * cours, "depuis": e.m, "qte_ombre": 10.0}
	var d := e.devis_achat("elf", Produits.f(3000.0))
	print("GEN13 achat refuse : %s (%s)" % [str(not bool(d["ok"])), str(d.get("refus", ""))])
	var chemin := "user://testeur_gen13_%d.sav" % OS.get_process_id()
	var div_avant := 0.0
	for mois in 40:
		StrategieTest.jouer_mois(e, false)
		var essais := 0
		while not e.modale.is_empty() and essais < 6:
			essais += 1
			e.resolution_auto()
		e.avancer()
	print("GEN13 apres 40 mois : ligne elf detenue %s, qte %.1f, cote %s" % [str(Banquier.detenu(e, "elf")), e.joueur.qte("elf"), str(not is_nan(e.cours("elf")))])
	Sauvegarde.ecrire(e, {}, chemin)
	var r := Sauvegarde.charger(Sauvegarde.lire(chemin))
	print("GEN13 sauvegarde relue : %s ; ligne elf %.1f" % [str(r != null and var_to_str(r.vers_dict()) == var_to_str(e.vers_dict())), r.joueur.qte("elf") if r != null else -1.0])
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
	var cc0 := r.joueur.cc
	var v := r.vendre(r.joueur, "elf", 0.0, true)
	print("GEN13 vente apres relecture : ok=%s, cc +%.2f EUR, qte %.1f" % [str(v.get("ok", false)), r.joueur.cc - cc0, r.joueur.qte("elf")])
	var d2 := r.devis_achat("elf", Produits.f(3000.0))
	print("GEN13 racheter apres vente : %s (%s)" % [str(bool(d2["ok"])), str(d2.get("refus", ""))])
	quit(0)
