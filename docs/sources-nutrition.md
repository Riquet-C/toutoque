# Sources nutritionnelles du mode sans prescription

L'application est un outil de calcul, pas un avis vétérinaire. Elle calcule une ration maison à partir de formules publiées. Elle ne pose aucun diagnostic et ne remplace pas la consultation d'un vétérinaire.

Cette page est la référence unique pour le calcul du besoin énergétique du mode sans prescription. Elle sépare trois groupes :

1. Les formules sûres à implémenter (consensus).
2. Les sources qui se contredisent (divergences).
3. Ce qui reste au vétérinaire.

Source principale : FEDIAF Nutritional Guidelines 2024 (pied de page « Publication July 2024 », mise en ligne annoncée le 11/09/2024) : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

Une édition 2025 existe. Selon une source secondaire, seule la notation de certains tableaux change (https://thelittlecarnivore.com/en/blog/fediaf-2025-is-there-anything-new). Cette affirmation n'a pas été vérifiée sur le PDF 2025.

## Abréviations

| Abréviation | Sens dans cette page |
|---|---|
| PV | Poids vif du chien, en kg |
| EM | Énergie métabolisable, en kcal |
| RER | Besoin énergétique de repos |
| MER | Besoin énergétique d'entretien, en kcal EM par kg^0,75 (colonnes « MER 95 » et « MER 110 » des tables FEDIAF) |
| MS | Matière sèche |
| ENA | Extractif non azoté (terme de la formule d'énergie des ingrédients) |
| BCS | Note d'état corporel, de 1 à 9 |
| CMV | Complément minéral et vitaminé |
| UI | Unité internationale |

Exemple : un chien de 20 kg a un PV de 20 et un PV^0,75 de 9,457 (valeurs fictives, réutilisées dans toute la page).

## Consensus implémentable

### Besoin énergétique de repos

RER = 70 × PV^0,75. Source : AAHA 2021, Box 1 : https://www.aaha.org/wp-content/uploads/globalassets/02-guidelines/2021-nutrition-and-weight-management/resourcepdfs/nutritiongl_box1.pdf

La formule linéaire 30 × PV + 70 n'est valable que de 2 à 45 kg (source secondaire : https://www.dvm360.com/view/calculate-perfect-portions-pets). La FEDIAF ne l'utilise pas : implémentez uniquement la puissance.

Exemple : pour 20 kg, 70 × 9,457 = 662 kcal par jour. La formule linéaire donne 670 kcal (30 × 20 + 70).

### Besoin d'entretien de l'adulte

Source : FEDIAF 2024, Table VII-7 (p. 55) : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

Valeurs en kcal EM par kg^0,75 :

| Profil | Valeur |
|---|---|
| Activité faible (moins de 1 h par jour) | 95 |
| Activité modérée, 1 à 3 h, faible impact | 110 |
| Activité modérée, 1 à 3 h, fort impact | 125 |
| Activité élevée, 3 à 6 h (travail) | 150 à 175 |
| Adulte à tendance à l'obésité | 90 au plus |
| Dogue allemand | 200 (200 à 250) |
| Terre-neuve | 105 (80 à 132) |

Exemple : un chien de 20 kg à activité modérée de faible impact (110) a besoin de 110 × 9,457 = 1 040 kcal EM par jour. À 95, il faut 898 kcal. À 125, il faut 1 182 kcal.

### Besoin par âge

Source : FEDIAF 2024, Table VII-6 (p. 54) : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

| Âge | Valeur (kcal EM par kg^0,75) |
|---|---|
| 1 à 2 ans | 130 (125 à 140) |
| 3 à 7 ans | 110 (95 à 130) |
| Plus de 7 ans | 95 (80 à 120) |

Exemple : un chien de 20 kg de 8 ans a un besoin de départ de 95 × 9,457 = 898 kcal EM par jour. La méta-analyse de Bermingham 2014 ne trouve aucun effet de l'âge (voir Divergences).

### Règles d'utilisation des valeurs FEDIAF

Source : FEDIAF 2024, p. 52 à 54 : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

- Les valeurs sont des valeurs de départ : partez bas.
- Ajustez ensuite selon l'évolution du poids.
- Visez un BCS de 4 à 5 sur 9.

Exemple : un chien de 20 kg à 110 démarre à 1 040 kcal EM par jour. S'il maigrit et passe sous un BCS de 4, vous relevez la valeur de départ.

### Note d'état corporel

Échelle WSAVA de 1 à 9, idéal de 4 à 5 : https://wsava.org/wp-content/uploads/2025/06/WSAVA_BCSCat_BCSDog_Nutrition_250612.pdf

L'échelle est sous copyright WSAVA. Demandez l'autorisation avant de reproduire ses schémas dans l'application.

Exemple : un chien noté 7 sur 9 est au-dessus de l'idéal (4 à 5).

### Énergie des ingrédients

Source : FEDIAF 2024, §7.2.2.2 b (p. 51) : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

Pour la viande, les abats et les féculents cuits : EM = 4 × protéines + 9 × lipides + 4 × ENA, en kcal pour 100 g.

Exemple : un aliment fictif à 20 g de protéines, 5 g de lipides et 10 g d'ENA pour 100 g donne 4 × 20 + 9 × 5 + 4 × 10 = 165 kcal EM pour 100 g.

### Minimums nutritionnels de l'adulte

Source : FEDIAF 2024, Tables III-3a et III-3b (p. 15 et 16) : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

Colonnes MER 95 / MER 110. Utilisez les valeurs par 1 000 kcal EM : la valeur par 100 g de MS suppose 4 kcal par gramme (p. 13). Ce sont des minimums pour des aliments industriels, dérivés du NRC 2006 pour un chien de 15 kg (p. 14).

| Nutriment | Par 1 000 kcal EM (MER 95 / MER 110) | Par 100 g de MS (MER 95 / MER 110) |
|---|---|---|
| Protéines | 52,1 g / 45,0 g | 21,0 g / 18,0 g |
| Lipides | 13,75 g | 5,5 g |
| Acide linoléique | 3,82 g / 3,27 g | 1,53 g / 1,32 g |
| Calcium | 1,45 g / 1,25 g (max N 6,25 g) | 0,58 g / 0,50 g (max 2,5 g) |
| Phosphore | 1,16 g / 1,00 g (max N 4,00 g) | 0,46 g / 0,40 g (max 1,6 g) |
| Rapport Ca:P | min 1:1, max 2:1 | Non relevé |
| Zinc | 20,8 mg / 18,0 mg | Non relevé |
| Cuivre | 2,08 mg / 1,80 mg | Non relevé |
| Iode | 0,30 mg / 0,26 mg | Non relevé |
| Vitamine D | 159 UI / 138 UI (max N 800 UI) | Non relevé |
| Vitamine E | 10,4 UI / 9,0 UI | Non relevé |
| Choline | 474 mg / 409 mg | Non relevé |

Exemple : un chien de 20 kg à 1 040 kcal EM par jour (colonne MER 110) doit recevoir au moins 45,0 × 1,040 = 46,8 g de protéines, 1,30 g de calcium et 1,04 g de phosphore. Le rapport Ca:P est alors de 1,25 pour 1, dans l'intervalle de 1:1 à 2:1.

### Risques des rations maison

Quatre études mesurent les déficits des recettes publiées.

- Stockman et al. 2013, JAVMA 242(11):1500-5, doi:10.2460/javma.242.11.1500. Sur 200 recettes, 95 % ont au moins un déficit et 83,5 % en ont plusieurs. Seules 5 recettes sont conformes au NRC, toutes écrites par des vétérinaires. Ces chiffres viennent de sources secondaires, l'abstract n'a pas été consulté : https://skeptvet.com/2013/05/evidence-update-homemade-diet-recipes-for-your-pet-are-unreliable/
- Pedrinelli 2017, J Nutr Sci 6:e33. 100 % des recettes ont au moins un déficit par rapport à la FEDIAF. Chez le chien : cuivre et choline 85 %, vitamine E 83 %, zinc 76 %, calcium 73 %, fer 68 %. 54 % des recettes n'ont pas de CMV : https://pmc.ncbi.nlm.nih.gov/articles/PMC5672303/
- Pedrinelli 2021, BMC Vet Res 17:358. Sans supplément, le calcium est à 0,31 g pour 1 000 kcal contre 1,77 g avec supplément, et le rapport Ca:P à 0,26 contre 1,78. Le zinc reste bas même avec supplément. Les auteurs écrivent : « the presence of supplement did not ensure a balanced diet » : https://pmc.ncbi.nlm.nih.gov/articles/PMC8605502/

Conclusion : un CMV est nécessaire mais ne suffit pas. Il doit être dosé selon les apports réels de la ration, surtout pour le calcium.

Exemple : une recette sans supplément à 0,31 g de calcium pour 1 000 kcal apporte 0,32 g par jour pour un chien de 20 kg à 1 040 kcal. Le minimum FEDIAF est de 1,30 g.

## Données de composition

Ces tables donnent la composition des aliments (calcium, phosphore, etc.) à combiner avec les minimums ci-dessus.

Ciqual (ANSES)
- Licence : « Licence Ouverte / Open Licence » (Etalab) sur data.gouv : https://www.data.gouv.fr/datasets/table-de-composition-nutritionnelle-des-aliments-ciqual/
- Miroir Zenodo en CC BY 4.0 : https://zenodo.org/records/4770600
- Le fichier 2020 a été vérifié. Il contient : Ca, P, Zn, Cu, I, Fe, Se, vitamine D, vitamine E, rétinol, B1, B12, EPA et DHA. Il ne contient pas la choline.
- Il compte 637 aliments « cru » et 481 aliments « cuit ».
- Un « - » signifie « inconnu » : ne le traitez jamais comme zéro.
- La version 2025 (19/11/2025, 3 484 aliments, 74 constituants) existe : https://www.anses.fr/fr/content/table-ciqual-une-nouvelle-version-enrichie-et-plus-representative. Sa licence n'a pas été vérifiée (la page doi:10.57745/RDMHWY est protégée).

USDA FoodData Central
- Domaine public, CC0 1.0, citation demandée : https://fdc.nal.usda.gov/
- SR Legacy contient des aliments cuits avec Ca et P (vérifié par l'API).

| Aliment | Source | Calcium | Phosphore |
|---|---|---|---|
| Poulet, filet cru | Ciqual 2020 | 3,3 mg | 240 mg |
| Riz blanc cuit | Ciqual 2020 | 14 mg | 35 mg |
| Blanc de poulet rôti (fdcId 171477) | USDA SR Legacy | 15 mg | 228 mg |

Exemple : le filet de poulet cru seul a un rapport Ca:P de 3,3 / 240, soit 0,014 pour 1, très en dessous du minimum de 1:1. Un champ Ciqual affiché « - » doit rester « inconnu » à l'écran.

## Divergences

### Besoin d'entretien de l'adulte

| Source | Valeur (kcal EM par kg^0,75) |
|---|---|
| FEDIAF 2024 | 110 |
| NRC 2006 via WSAVA, chien actif | 130 |
| NRC 2006 via WSAVA, chien inactif | 95 |
| AAHA, chien stérilisé (1,4 à 1,6 × RER) | 98 à 112 |
| AAHA, chien entier (1,6 à 1,8 × RER) | 112 à 126 |
| AAHA, chien inactif (1,0 à 1,2 × RER) | 70 à 84 |
| Bermingham 2014, chiens de compagnie (moyenne) | 124 ± 38 |

- WSAVA : https://wsava.org/wp-content/uploads/2020/07/Calorie-Needs-for-Healthy-Adult-Dogs-updated-July-2020.pdf
- AAHA : [URL À FOURNIR : lignes directrices AAHA 2021 donnant les facteurs de 1,0 à 1,8 × RER]
- Bermingham 2014, PLoS One 9:e109681 : https://pmc.ncbi.nlm.nih.gov/articles/PMC4196927/

Le facteur AAHA du chien inactif (70 à 84) est plus bas que le « 90 au plus » de la FEDIAF pour les adultes à tendance à l'obésité.

Exemple : pour un chien de 20 kg, 95 donne 898 kcal EM par jour, 110 donne 1 040 kcal et 130 donne 1 229 kcal. Soit 331 kcal d'écart entre 95 et 130.

Décision à prendre : [EXEMPLE À FOURNIR : valeur par défaut retenue pour le mode sans prescription, avec le chien et le résultat chiffré].

### Effet de l'âge

La Table VII-6 de la FEDIAF distingue trois classes d'âge. Bermingham 2014 ne trouve aucun effet de l'âge. Exemple : à 8 ans, la FEDIAF retient 95 et Bermingham ne retient aucune baisse liée à l'âge.

### Valeur NRC

Bermingham 2014 cite le NRC à 95 et 105 pour les chiens de compagnie. Cela contredit le 130 relayé par la WSAVA. Le texte NRC d'origine n'a pas été vérifié.

Exemple : un chien de 20 kg à 105 reçoit 105 × 9,457 = 993 kcal EM par jour, contre 1 229 kcal à 130.

### Stérilisation

L'AAHA applique un facteur dédié au chien stérilisé. La FEDIAF n'en a aucun pour le chien. Bermingham 2014 trouve les chiens stérilisés plus bas que les chiens entiers.

Exemple : pour un chien de 20 kg (RER 662 kcal), l'AAHA donne 1,4 à 1,6 × 662 = 927 à 1 059 kcal s'il est stérilisé, et 1,6 à 1,8 × 662 = 1 059 à 1 192 kcal s'il est entier. La FEDIAF donne la même valeur dans les deux cas.

### Chiots

- FEDIAF, Table VII-8b (p. 56), de 8 semaines à 1 an : (254,1 - 135,0 × PV / PV adulte attendu) × PV^0,75, en kcal EM par jour.
- AAHA : 3,0 × RER avant 4 mois, 2,0 × RER ensuite. [URL À FOURNIR : lignes directrices AAHA 2021]
- À vérifier avant d'implémenter : les courbes de la Table VII-8a ont été mal extraites. Contrôlez visuellement dans le PDF l'attribution des coefficients par classe de poids.

Exemple : un chiot fictif de 5 kg, de PV adulte attendu 20 kg. Le rapport est 0,25 et le coefficient vaut 254,1 - 135,0 × 0,25 = 220,35. Avec 5^0,75 = 3,344, la FEDIAF donne 737 kcal EM par jour. L'AAHA donne 3,0 × (70 × 3,344) = 702 kcal avant 4 mois.

### Répartition protéines, lipides et glucides

Aucune source faisant autorité ne la fixe. Les minimums FEDIAF représentent environ 18 % de l'EM en protéines et 12 % en lipides (calcul dérivé, non publié par la FEDIAF). Le modèle UC Davis laisse ces champs vides : https://www.vetmed.ucdavis.edu/sites/g/files/dgvnsk491/files/inline-files/what-will-my-recipe-look-like_0.pdf

Exemple : à MER 110, 45,0 g de protéines pour 1 000 kcal font 45,0 × 4 = 180 kcal, soit 18 %. 13,75 g de lipides font 13,75 × 9 = 124 kcal, soit 12 %.

## À laisser au vétérinaire

L'application ne calcule pas ces cas. Elle renvoie vers le vétérinaire.

| Cas | Raison | Source |
|---|---|---|
| Gestation | 132 × PV^0,75, plus 26 × PV sur les 5 dernières semaines. Le profil nutritionnel est différent et l'alimentation à volonté est possible. | FEDIAF 2024 |
| Lactation | 145 × PV^0,75 plus un terme par chiot. Même remarque que pour la gestation. | FEDIAF 2024 |
| Chiots de grande race | Risque squelettique en cas de suralimentation, maximums de calcium plus stricts. | FEDIAF 2024, p. 55 |
| Perte de poids | L'AAHA calcule sur le poids idéal (1,0 × RER ; 63 ± 10,2 kcal/kg^0,75 observés). | AAHA : [URL À FOURNIR] |
| Maladie | Insuffisance rénale chronique, calculs urinaires, etc. | Aucune |
| Dosage d'un CMV de marque | Le dosage précis dépend de la ration réelle. | Aucune |

- FEDIAF 2024 : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf
- La page AAHA sur la perte de poids n'a été lue qu'en extrait (erreur 403).
- La règle « +10 % de poids par unité de BCS » n'a pas de source primaire vérifiée : ne l'implémentez pas.

Exemple : [EXEMPLE À FOURNIR : message affiché par l'application quand le chien relève d'un de ces cas].

### Références françaises

Aucune méthode publique n'a été trouvée à l'ENVA, à VetAgro Sup ou à Oniris. La structure « protéine + féculent + légumes + huile + CMV » ne vient que de sites grand public. Vit'i5 (Laboratoire A.N.E., Ca/P = 3, dosé au poids de viande) n'est documenté que par des fiches de revendeurs.

Ne citez aucune de ces sources comme référence.

Exemple : une page de l'application qui justifierait un dosage de CMV par « selon Vit'i5 » citerait une source non vérifiable. Citez la FEDIAF (voir les minimums ci-dessus).
