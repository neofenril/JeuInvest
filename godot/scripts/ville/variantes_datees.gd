extends RefCounted
## Variantes datées du décor (lot 10b-ville, V2 ; docs/40 §1.3) : fonction pure. Les dates vivent dans les données
## du thème (data/themes/<id>.json > variantes_datees : [{"debut": "AAAA-MM", "fin": "AAAA-MM" ou "" (sans fin), "effet": …}]),
## jamais dans le code. Aucune variante entre 01/1984 et 12/1988 dans le thème « 1980 » : la rue de 1984-1988 reste identique (lot 13 : variantes de 1977 à 1983 seulement).
## Rien n'annonce un événement de marché (A5) : des détails de la vie de la rue seulement.

const EFFETS := ["bonne_annee", "bicentenaire", "citadine_1990", "panneaux_vote", "citadine_1993",
	# Lot 12 (thème « 1990 », docs/52 §6.3)
	"pub_3615", "pub_portable", "pub_point_com", "pub_euro", "pub_internet", "coupe_du_monde", "smart", "double_affichage", "cybercafe",
	"telephonie", "euro_arrivee", "file_distributeur", "ligne_3615", "ligne_fr", "parabole", "monospace", "compacte_1996",
	# Lot 13 (décor 1977-1983 et thème « 2000 », docs/59 §2)
	"avant_205", "panneaux_election", "pub_fraiche", "pub_ecran_plat", "pub_tnt", "pub_mp3", "pub_gps", "pub_tactile", "citadine_2000", "ludospace",
	"crossover", "immobilier", "chevalet", "potelets"]


## Jetons des variantes actives le mois ab (Dates) : « bonne_annee:1990 » porte l'année affichée.
static func actives(liste: Array, ab: int) -> PackedStringArray:
	var r := PackedStringArray()
	for v in liste:
		if typeof(v) != TYPE_DICTIONARY:
			continue
		var effet := str(v.get("effet", ""))
		if not effet in EFFETS:
			continue
		var debut := str(v.get("debut", ""))
		if debut == "" or ab < Dates.lire(debut):
			continue
		var fin := str(v.get("fin", ""))
		if fin != "" and ab > Dates.lire(fin):
			continue
		var jeton := "%s:%d" % [effet, Dates.annee(ab)] if effet == "bonne_annee" else effet
		if not jeton in r:
			r.append(jeton)
	return r
