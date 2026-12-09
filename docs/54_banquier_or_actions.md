# 54 : L'or pour un particulier français (1950-2026) et textes des actions individuelles et de l'or

> Auteur : banquier. Date : 2026-12-09. Demande du joueur (docs/10, entrée du 09/12) ; cadre : `docs/lots/lot_12.md` §0.3 et §0.4.
> Certitude : **A** vérifié (texte officiel ou plusieurs sources concordantes), **B** probable (une source fiable, ±1 an), **C** reconstitué (ordre de grandeur).
> Pédagogique et historique : aucun conseil d'investissement. Les documents de `docs/sources/` priment sur ce fichier (aucun n'a été fourni sur l'or).
> Sources web consultées : Bercy (page « vente d'objets précieux »), BOFiP (BOI-RPPM-PVBMC-20), Veracash et achat-or-et-argent.fr (pour la chronologie des taux), Revue d'histoire bancaire et financière (annales.org, 2018), Banque de France (Éco Bref « Or », 2024-2025), Sénat (rapports 1973-1974 et 1987-1988). Plusieurs PDF (questions de l'Assemblée) étaient illisibles : voir §9.

---

## 1. Résumé pour le développeur (à lire en premier)

| Question | Réponse | Cert. |
|---|---|---|
| Faut-il garder `entree` 5 % et aucun écart à la vente ? | **Oui**, acceptable pour 1994-2003 (prime d'achat 2 à 5 % + commission du guichet 1 à 3 %, écart de revente absorbé dans les 5 %). Plage défendable : 3 à 8 %. | C |
| Taxe de `regles.json > metaux` : 7 % jusqu'en 1995 puis 7,5 % dès 1996 ? | **Confirmé** (7 % de base ; la CRDS de 0,5 % s'ajoute en 02/1996). Table complète au §4. | B (1986-1995), A (2014+) |
| L'option « plus-values » doit-elle être modélisée ? | **Non** (justificatifs d'achat exigés, pas utile avant 12 ans de détention) ; la signaler en bulle (§5). | A (règle), C (utilité en jeu) |
| Anonymat ? | **Ne pas modéliser** (§6). | A / C |
| Leçon à faire passer | La taxe forfaitaire porte sur le **prix de vente**, même en cas de **moins-value** ; l'or ne rapporte ni intérêt ni dividende. | A |
| Pinay / Giscard | Hors périmètre vague 1 ; fiche « pour plus tard » au §7. | B / C |

---

## 2. Les formes de l'or pour un particulier français

| Forme | Description | Cert. |
|---|---|---|
| **Napoléon (20 francs or)** | Pièce de 21 mm, 6,45 g, titre 900 ‰, soit **≈ 5,81 g d'or fin** ; frappée de 1803 (an XI) à 1914 sous plusieurs effigies (Napoléon Ier, Napoléon III, Coq, Génie, Union latine). Le mot sert couramment pour toute pièce de 20 F or. | A (poids), A (période) |
| Pièces « de bourse » voisines | 10 F, 20 F suisse (Vreneli), souverain britannique, 50 pesos, Krugerrand (1967), Maple Leaf (1979) : cotées, reconnues par les négociants. | B |
| **Lingot** | Barre de 1 kg (titre 995 ‰ ou 999,9 ‰), lingotins de 500 g à 1 g ; poinçon d'un fondeur agréé ; cote officielle par titre. | A (titre minimal 995 ‰ aujourd'hui) |
| Or « papier » | ETC / ETF adossés à de l'or (Paris : années 2000-2010), certificats : **sans objet pour le jeu** (hors PEA). | B |
| Pièces antérieures à 1800 et pièces rares | Objets de collection (numismatique), régime d'objets d'art : **à exclure**. | A |

**Prime et cotation.** La *prime* est l'écart entre le prix de la pièce et la valeur de l'or qu'elle contient. Pour le napoléon, elle a varié de ≈ 0 % à plus de 50 % dans les années 1970 (fièvre de l'or, B, docs/01), puis s'est calmée : **2 à 6 % à l'achat** aux époques calmes. Le lingot de 1 kg se négocie avec une prime plus faible (≈ 1 à 3 %). Écart achat/vente d'un négociant : napoléon ≈ 3 à 7 % tout compris, lingot ≈ 1,5 à 3 % (C, ordres de grandeur ; un vendeur cite 5,18 % de prime en 11/2012, B). Pour le jeu : **5 % d'entrée** résume prime et commission.

**Distribution par époque** (B/C, aucune source primaire retrouvée) :

| Période | Où un particulier achetait-il de l'or ? |
|---|---|
| 1950-1960s | Marché libre parisien (négociants, banquiers, agents), guichets de banque ; la France est alors la référence mondiale de l'or physique d'investissement (Annales 2018, B). Le napoléon est « le » placement refuge des familles. |
| 1970s-1980s | Banques (Crédit Lyonnais, BNP, Société Générale…), changeurs, bureaux d'or ; marché en volume décroissant après les années 1970 (A pour la tendance, Annales). |
| 1990s-2000s | Banques, négociants spécialisés, début de la vente en ligne et par correspondance (fin des années 1990-2000s, C). |
| Depuis 2010 | Négociants en ligne, banques résiduelles ; identification obligatoire des transactions (§6). |

---

## 3. Montant des frais pour le jeu (1994-2003 d'abord)

| Poste | Valeur | Cert. | Remarque |
|---|---|---|---|
| Entrée (prime + commission) | 5 % (3 à 8 %) | C | OK avec `entree` 5 |
| Écart de revente | intégré à l'entrée | C | simplification ; ne pas ajouter de seconde marge |
| TVA | **aucune** sur l'or d'investissement (lingots, pièces) | A | rien à modéliser |
| Droits de garde | aucun en V1 ; coffre ou assurance d'environ 0,3 à 1 %/an dans la réalité | C | à ne pas modéliser |
| Revenu | **zéro** (ni intérêt ni dividende) | A | |
| Éligibilité PEA / assurance-vie | non / non | A | |
| Disponibilité | revente possible tout de suite chez un négociant, à son prix | B | |

---

## 4. Taxe forfaitaire sur les métaux précieux (TFMP, ex-« taxe forfaitaire sur les objets précieux », TFOP), table datée

Règle (A) : due à la **vente** (ou à l'exportation), **assise sur le prix de vente brut**, **sans tenir compte du prix d'achat** ; payée dans le mois de la cession ; **due même si la vente se fait à perte**. Créée par la loi du **16/07/1976** (B ; la date est donnée par un site de négoce, la loi de finances rectificative de l'été 1976 est à confirmer).

| Début | Taux de base | CRDS | Total à la vente | Cert. |
|---|---|---|---|---|
| avant 07/1976 | pas de taxe de ce type ; plus-values de cession non imposées | — | 0 % | B |
| 16/07/1976 | 4 % | — | 4 % | B (site de négoce, Annales) |
| 01/1981 | 6 % | — | 6 % | B (Annales ; mois exact C) |
| 1985 | 6,5 % | — | 6,5 % | B (Annales ; mois C) |
| 1986 | 7 % | — | 7 % | B (Annales ; mois C) |
| 02/1996 | 7 % | 0,5 % (CRDS créée en 02/1996) | **7,5 %** | A (7,5 % jusqu'en 2013 avec CRDS), B (début) |
| 01/01/2014 | 10 % (loi de finances 2013-1278, art. 19) | 0,5 % | **10,5 %** | A |
| 01/01/2018 | 11 % (loi de finances 2017-1837, art. 30) | 0,5 % | **11,5 %** | A |

Remarques de certitude :
- Une source place une hausse « en 1992 à 7,5 % » ; elle contredit le calendrier ci-dessus (7 % en 1986, 7,5 % avec CRDS en 1996). **Je retiens 7 % jusqu'en 01/1996 puis 7,5 %** (conforme à lot_12 §0.4.3). Écart possible de quelques mois (C).
- Les mois de 1981 et de 1985-1986 sont à fiabiliser dans le CGI (art. 150 V bis, version historique) ; **non utilisés en 1994-2003**, utiles seulement en cas de re-gel vers 1984.
- Pour les **bijoux**, objets d'art et de collection : régime différent (6 % puis 6,5 % avec CRDS, exonération sous 5 000 € par objet) : **hors sujet** pour le napoléon et le lingot (« métaux précieux » : pas de seuil, la taxe s'applique dès le 1er euro).

**Paramètres suggérés pour `regles.json > metaux`** (taux en fraction du prix de vente) :

| depuis (mois) | 1976-07 | 1981-01 | 1985-01 | 1986-01 | 1996-02 | 2014-01 | 2018-01 |
|---|---|---|---|---|---|---|---|
| taux | 0,04 | 0,06 | 0,065 | 0,07 | 0,075 | 0,105 | 0,115 |

Seules les lignes **1996-02 et antérieure** servent aux chapitres 1994-2003 : 7 % pour 1994-01 → 1996-01, 7,5 % ensuite.

---

## 5. Option pour le régime des plus-values (plus-values sur biens meubles)

Le vendeur peut **renoncer à la taxe forfaitaire** et être imposé sur la **plus-value réelle** (prix de vente − prix d'achat) ; il doit **justifier la date et le prix d'acquisition** (facture, bordereau). Sans justificatif, la taxe forfaitaire s'impose (A).

| Période | Impôt sur la plus-value | Abattement pour durée de détention | Exonération | Cert. |
|---|---|---|---|---|
| 1976 → 2010 | taux des plus-values mobilières (16 % avant 1998, plus prélèvements sociaux croissants) ; détail C | **10 % par an** au-delà de la 2e année (régime des plus-values sur biens meubles) | après **12 ans** | B (avec C pour les taux anciens) |
| 2011 → 2013 | 19 % + prélèvements sociaux | 10 % par an | 12 ans | B |
| 2014 → 2017 | 19 % + PS (15,5 %) = 34,5 % | **5 % par an** à partir de la 3e année | **22 ans** | A (abattement, délai) ; A (taux) |
| 2018 → 2025 | 19 % + PS 17,2 % = **36,2 %** | 5 % par an dès la 3e année | 22 ans | A (Bercy) |
| 2026 | page de Bercy : 36,2 % ; les prélèvements sociaux sur le patrimoine passent à 18,6 % en 2026 pour d'autres revenus (§2.5 de ma base) : à recouper | idem | idem | B (écart de PS non tranché) |

À retenir : l'option n'est **utile qu'après une longue détention** (sous 12 ans avant 2014, 22 ans depuis) ou si l'or a été vendu à perte (la taxe forfaitaire reste due, la plus-value est nulle). **Ne pas la modéliser** ; une bulle peut dire : « Simplifié : ici, une taxe forfaitaire sur le prix de vente, comme pour la plupart des ventes d'or de l'époque. » (certitude C sur « la plupart »).

---

## 6. Anonymat, identification, contrôle

| Fait | Valeur | Cert. |
|---|---|---|
| Avant 1981 | achat et vente d'or **anonymes** (usage répandu pour le napoléon) | B |
| 1981 | suppression de l'anonymat des transactions (Annales 2018) | B |
| 1986 | rétablissement partiel de l'anonymat ; restreint en pratique dès 1993 (Annales) | C (une seule source ; une recherche dédiée n'a pas confirmé 1986) |
| Depuis 2011 | **toutes les transactions sur l'or sont identifiées** (Banque de France) ; seuils d'identification et de paiement (paiement en espèces plafonné, déclaration) évoluant ; seuil de 15 000 € cité par une réponse parlementaire | B (principe), C (seuils) |

**Pour le jeu : ne pas modéliser l'anonymat.** C'est un levier de fraude et de dissimulation fiscale, hors pédagogie utile à un joueur ordinaire ; lui consacrer une mécanique pourrait aussi suggérer qu'on cherche à contourner l'impôt. Une simple ligne d'histoire en mode « Le saviez-vous ? » suffit.

---

## 7. Emprunts indexés sur l'or : à signaler pour plus tard (hors vague 1)

| Emprunt | Détail | Cert. |
|---|---|---|
| Rente Pinay 3,5 % 1952 | Emprunt du gouvernement Pinay, 1952 (souscription de mai-juin 1952, ≈ 428 Md AF selon docs/01) ; remboursement garanti par référence au prix de l'or ; **exonération d'impôt sur le revenu et de droits de succession** (jusqu'en 1973 selon une source) ; le Sénat décrit un « 3,50 % 1952-1958 » issu de deux émissions (1952 et 1958). | B |
| Emprunt 3,5 % 1958 | **Indexé sur le napoléon**, exonéré d'impôt, émis dès le **11/06/1958** (Pinay-Rueff) ; cette indexation-ci est mieux documentée que celle de 1952. | B |
| Emprunt Giscard 7 % 1973 | Levée de 6,5 Md F en 01/1973, **indexé sur le cours du lingot d'or** ; capital remboursé le **16/01/1988** (27,9 Md F) ; un document du Sénat chiffre des valeurs de remboursement de 609 F (1981), 539 F (1986), 552 F (1987) pour 1 000 F de nominal (lecture à confirmer). | A (dates, indexation), C (valeurs) |
| « Conversion de 1973 en emprunt 4,5 % » (docs/01 §3) | **Contradictoire** avec l'emprunt 7 % de 1973 : à vérifier avant tout usage. | C |

**Recommandation** : produit narratif pour les chapitres 1950-1960s (Pinay) et 1973-1988 (Giscard : « l'emprunt qui a mal tourné quand l'or a baissé en 1980-1986 »), à traiter seulement après la décision sur ces époques. L'indexation sur l'or est une bonne leçon : garantie contre l'inflation, mais **pas contre la baisse du cours de l'or**.

---

## 8. Ce qu'il ne faut PAS modéliser (ou seulement en texte)

| Élément | Raison | Traitement |
|---|---|---|
| Anonymat des transactions | voir §6 | texte « Le saviez-vous ? » au plus |
| Option plus-values (150 UA) | justificatifs, durée de 12 à 22 ans, complexité | bulle |
| Prime aléatoire du napoléon (0 à 50 % dans les années 1970) | casse la lisibilité ; non utile 1994-2003 | prime fixe de 5 % ; pour 1976-1982, prime plus forte à envisager en V3+ (C) |
| Différence napoléon / lingot | deux produits, deux primes | un seul produit « L'or (pièces et lingots) » |
| Droits de garde, coffre, assurance, vol | hors règle V1 | aucun |
| Or « papier », ETF or, mines | autre classe (actions des mines : risque spécifique) | aucun |
| Pièces de collection | numismatique | aucun |
| Contrôle des changes (or et devises, avant 1990) | complexité | aucun |
| Hausse du cours « refuge » en crise | c'est le rôle de la série de cours du boursier (docs/53), pas de règles propres | aucun mécanisme spécial |

Cohérence avec le moteur : `suit: "or"`, `entree` 5, `gestion` 0, aucun dividende, hors PEA et assurance-vie : **conforme à la réalité**. Une vente à perte paie quand même la taxe : le moteur de lot_12 §0.4.3 (« taxe sur le **prix de vente** ») est le bon modèle.

---

## 9. Points incertains et à fiabiliser

| Sujet | État | Source à consulter |
|---|---|---|
| Création de la taxe : 16/07/1976, 4 % | B (site de négoce, Annales) | loi de finances rectificative de l'été 1976 (numéro à retrouver), CGI art. 150 V bis |
| Mois exacts de 1981, 1985, 1986 | C | CGI historique, JO |
| Hausse « 1992 à 7,5 % » (une source) vs 7 % jusqu'en 1996 | contradiction | CGI art. 150 V bis, version 1992-1996 |
| Date exacte de la CRDS sur l'or (02/1996, ordonnance du 24/01/1996) | B | texte de la CRDS |
| Taxe 2026 de l'option (36,2 % ou plus) | B | BOFiP, LFSS 2026 |
| Prime et écart achat-vente du napoléon par époque | C | cotations de la Bourse de Paris (cote officielle de l'or), négociants historiques |
| Anonymat 1981 / 1986 / 1993 | C | Annales, Légifrance |
| Indexation de l'emprunt Pinay 1952 (napoléon ou autre) | C | Sénat, IGPDE |
| PDF des questions parlementaires (QE 71280, 71822, 77947) illisibles en ligne via l'outil | non lus | à relire à la main si besoin |

---

## 10. Textes pour le jeu (neutres en genre, sans prénom, sans conseil)

### 10.1 Famille « actions individuelles » (présentation, ≤ 60 mots ; **52 mots**)

> Acheter directement des actions, c'est devenir copropriétaire d'une entreprise cotée : Peugeot, L'Oréal, BNP, Saint-Gobain… Son cours monte et descend avec ses résultats et l'humeur de la Bourse ; un dividende peut être versé. Une seule entreprise concentre le risque : elle peut perdre beaucoup. Chaque achat et chaque vente supportent des frais de courtage.

Variante `exemples` (sous-texte de la tuile, ≤ 12 mots) : « Par exemple Peugeot, L'Oréal, BNP ou Saint-Gobain. »

### 10.2 Présentation de l'or (≤ 60 mots ; **54 mots**)

> L'or ne verse ni intérêt ni dividende : il vaut ce qu'un acheteur en offre. Pièces (le napoléon) et lingots s'achètent avec une prime au-dessus du cours du métal et se revendent un peu en dessous ; la revente supporte une taxe forfaitaire sur le prix. Souvent gardé en temps d'incertitude, son cours peut stagner longtemps.

### 10.3 Fiche de l'or (≤ 30 mots ; **22 mots**)

> Pièces et lingots. Aucun revenu : seul le cours joue. Prime à l'achat, taxe forfaitaire sur le prix de vente, même sans gain.

### 10.4 Textes complémentaires facultatifs

| Usage | Texte | Mots |
|---|---|---|
| Bulle de revente (taxe, rappel) | « Taxe forfaitaire : elle porte sur le prix de vente, pas sur le gain. » | 14 |
| Bulle d'histoire (« Le saviez-vous ? ») | « Pendant des décennies, le napoléon a été le placement refuge de bien des familles françaises. » | 15 |
| Message de vente à perte | « L'or a baissé, mais la taxe forfaitaire reste due sur le prix de vente. » | 15 |

Les textes ne donnent aucun taux chiffré en dur (la taxe varie selon la date, 7 % puis 7,5 % pendant 1994-2003) : le jeu affiche le taux dans le relevé, lu dans `regles.json > metaux`.

### 10.5 Contrôle

- Tous les mots comptés à la main (10.1 : 52 ; 10.2 : 54 ; 10.3 : 22). Aucun prénom, aucun « vous devriez », aucun accord de genre (« copropriétaire », « un acheteur » au sens générique : acceptable ; si l'interface veut éviter le masculin générique, remplacer « un acheteur » par « quelqu'un »).
- Anachronismes : « Bourse » (non datée) ; BNP existe dès 1993 pour un achat (BNP privatisée 10/1993) ; L'Oréal, Peugeot, Saint-Gobain cotés ; aucun mot postérieur à 1994.
- « Souvent gardé en temps d'incertitude » = constat historique, pas une prévision ni une recommandation.

---

## 11. Réponses aux demandes du lot 12 (§0.3-0.4)

| Point du lot | Avis |
|---|---|
| §0.3.1, famille unique à partir de 1994, `exemples` | **Valide** (texte 10.1). |
| §0.4.2, `entree` 5 %, `gestion` 0, pas de PEA | **Valide** (§3). |
| §0.4.3, taxe 7 % → 7,5 % en 1996 | **Valide** (§4). Prévoir la table complète pour un éventuel chapitre ≥ 2014 (10,5 % puis 11,5 %). |
| §0.4.5, taux attendu de l'or = INF + 0 − entrée étalée | **Réaliste** sur le très long terme (or ≈ inflation en réel), **faux sur 1980-2001** (baisse réelle de près de 80 % de 1980 à 1999, B, à confirmer par docs/53) : l'objectif reste une hypothèse ; garder la formule et ne pas la présenter comme une promesse. |
| Où l'or était vendu | banques, négociants, bourses de l'or : pas de choix de canal en jeu (cohérent). |
