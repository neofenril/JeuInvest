extends SceneTree
## Recette du testeur (lot 13 socle) : empreinte md5 indépendante des cours de marché, utilisable sur main comme sur la branche.
## Pour chaque période (P1 ; P0 si elle existe) et pour chaque série : md5 des cases de 01/1978 à 12/2003.
## Variable d'environnement TESTEUR_OUVRIR=1 : ouvre 1977 et 2004 (branche seulement).

func _initialize() -> void:
	if OS.get_environment("TESTEUR_OUVRIR") == "1":
		var d: GDScript = load("res://scripts/logique/donnees.gd")
		d.call("ouvrir_pour_test", ["1977", "2004"])
	Marche.vider_cache()
	var pers: Array = ["P1"] if OS.get_environment("TESTEUR_P1SEUL") == "1" else ["P1", "P0"]
	for per: String in pers:
		var mk := Marche.pour_periode(per)
		var k0 := Dates.ab(int(OS.get_environment("TESTEUR_DEBUT")) if OS.get_environment("TESTEUR_DEBUT") != "" else 1978, 1) - mk.ab0
		var k1 := Dates.ab(2003, 12) - mk.ab0
		var ids: Array = ["indice"] + mk.prix.keys()
		ids.sort()
		var tout := PackedByteArray()
		for id: String in ids:
			var t: PackedFloat64Array = mk.indice if id == "indice" else mk.prix[id]
			var b := t.slice(k0, k1 + 1).to_byte_array()
			tout.append_array(b)
			print("EMP %s %s %s" % [per, id, b.hex_encode().md5_text()])
		print("EMPTOTAL %s n=%d cases=%d md5=%s" % [per, ids.size(), k1 - k0 + 1, tout.hex_encode().md5_text()])
	quit(0)
