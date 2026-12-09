class_name Frais
extends RefCounted
## Canaux de frais de courtage (lot 11 J3, docs/49 §2) : « reseau » (agence, barème de regles.json > frais) et « en_ligne »
## (regles.json > frais_en_ligne, ouvert après la présentation du produit « courtage_en_ligne »). Statique, aucun nœud.

const RESEAU := "reseau"
const EN_LIGNE := "en_ligne"
const PRODUIT_EN_LIGNE := "courtage_en_ligne"


## Barème en vigueur à la date a pour le canal : { taux (%), min (euros) }. Un canal inconnu ou un barème en ligne pas encore
## en vigueur retombe sur le réseau (avant le premier barème en ligne, le premier s'applique : le canal n'est de toute façon pas ouvert).
static func bareme(a: int, canal: String) -> Dictionary:
	if canal == EN_LIGNE:
		var liste: Variant = Donnees.regles().get("frais_en_ligne", null)
		if liste is Array and not (liste as Array).is_empty():
			return Donnees.regle_datee(liste as Array, a)
	return Marche.frais(a)


## Courtage d'un ordre d'actions (ou de fonds négociés en bourse) : max(minimum, taux × montant brut).
static func courtage(a: int, brut: float, canal: String) -> float:
	if brut <= 0.0:
		return 0.0
	if canal != EN_LIGNE:
		return Marche.frais_courtage(a, brut)
	var b := bareme(a, canal)
	return maxf(float(b["min"]), float(b["taux"]) / 100.0 * brut)