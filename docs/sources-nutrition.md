# Sources nutritionnelles du mode sans prescription

L'application est un outil de calcul, pas un avis vétérinaire. Elle calcule une ration maison à partir de formules publiées. Elle ne pose aucun diagnostic et ne remplace pas la consultation d'un vétérinaire.

Cette page est la référence unique pour le calcul du besoin énergétique du mode sans prescription. Elle sépare quatre groupes :

1. Les formules sûres à implémenter (consensus).
2. La méthode retenue pour la cible énergétique (Lefebvre).
3. Les sources qui se contredisent (divergences).
4. Ce qui reste au vétérinaire.

Source de la cible énergétique : Sébastien Lefebvre, « Nutrition Vétérinaire du Chien et du Chat », 2e édition, VetAgro Sup, 2020 (voir Méthode retenue pour la cible énergétique) : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

Source des minimums nutritionnels et de la fourchette de contrôle : FEDIAF Nutritional Guidelines 2024 (pied de page « Publication July 2024 », mise en ligne annoncée le 11/09/2024) : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

Une édition 2025 existe. Selon une source secondaire, seule la notation de certains tableaux change (https://thelittlecarnivore.com/en/blog/fediaf-2025-is-there-anything-new). Cette affirmation n'a pas été vérifiée sur le PDF 2025.

## Abréviations

| Abréviation | Sens dans cette page |
|---|---|
| PV | Poids vif du chien, en kg |
| EM | Énergie métabolisable, en kcal |
| RER | Besoin énergétique de repos |
| MER | Besoin énergétique d'entretien, en kcal EM par kg^0,75 (colonnes « MER 95 » et « MER 110 » des tables FEDIAF) |
| BEE | Besoin énergétique d'entretien du chien standard selon Lefebvre, en kcal par jour (130 × poids idéal^0,75). Différent du MER, qui est une valeur par kg^0,75 |
| BE | Besoin énergétique du chien selon Lefebvre, en kcal par jour (K × BEE) |
| K | Coefficient qui corrige le BEE (produit de k1 à k5) |
| K observé | K déduit de l'apport actuel d'un chien adulte à poids stable |
| MS | Matière sèche |
| ENA | Extractif non azoté (terme de la formule d'énergie des ingrédients) |
| BCS | Note d'état corporel, de 1 à 9 (même échelle que la NEC) |
| NEC | Note d'état corporel, de 1 à 9 (même échelle que le BCS, abréviation utilisée par Lefebvre) |
| CMV | Complément minéral et vitaminé |
| UI | Unité internationale |

Exemple : un chien de 20 kg a un PV de 20 et un PV^0,75 de 9,457 (valeurs fictives, réutilisées dans toute la page). À poids idéal de 20 kg, son BEE est de 1 229 kcal par jour.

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

## Méthode retenue pour la cible énergétique

Le propriétaire du projet a retenu la méthode de Sébastien Lefebvre pour la cible énergétique du mode sans prescription. C'est celle de VetNutri, le logiciel qu'utilise le vétérinaire du chien. La FEDIAF reste une fourchette de contrôle affichée à côté du résultat.

Source : Sébastien Lefebvre, « Nutrition Vétérinaire du Chien et du Chat », 2e édition, VetAgro Sup, 2020, licence Creative Commons Attribution 3.0 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf (les numéros de page sont ceux du livre imprimé).

Exemple : un chien de 20 kg (poids idéal, stérilisé, activité normale, autre race) a un BE de 984 kcal par jour. Les sections suivantes détaillent le calcul.

### Poids idéal

Source : Lefebvre 2020, p. 17, éq. 1.1 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

Poids idéal (kg) = Poids actuel × 100 / (100 + (NEC - 5) × 10), avec une NEC sur 9.

Exemple : un chien de 30 kg à une NEC de 7 sur 9 a un poids idéal de 30 × 100 / (100 + 2 × 10) = 3 000 / 120 = 25 kg. Un chien de 20 kg à une NEC de 5 a un poids idéal de 20 kg : c'est le cas du chien fictif de cette page.

### Besoin énergétique d'entretien du chien standard

Source : Lefebvre 2020, p. 19, éq. 1.3 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

BEE (kcal par jour) = 130 × poids idéal^0,75. Lefebvre reprend cette valeur du NRC 2006. Le chien standard n'a pas de race particulière, est entier, vit dans un environnement tempéré, est en bonne santé et a environ 3 h d'activité par jour. Le poids utilisé est le poids idéal.

Exemple : pour un poids idéal de 20 kg, 20^0,75 = 9,457 et le BEE vaut 130 × 9,457 = 1 229 kcal par jour.

### Coefficient K

Source : Lefebvre 2020, p. 19, éq. 1.4 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

BE = k1 × k2 × k3 × k4 × k5 × BEE = K × BEE, avec :

- k1 : la race.
- k2 : le comportement et l'activité.
- k3 : le statut physiologique.
- k4 : la maladie. L'application ne la gère pas (voir « À laisser au vétérinaire »).
- k5 : la température de l'environnement. Elle se règle par le suivi du poids.

Exemple : un chien de 20 kg d'une autre race (k1 = 1), d'activité normale (k2 = 1) et stérilisé (k3 = 0,8) a un K de 1 × 1 × 0,8 = 0,8. Son BE vaut 0,8 × 1 229 = 984 kcal par jour.

### Coefficient k1 : race

Source : Lefebvre 2020, Table 1.2 (p. 20) : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

| Race | k1 du livre | k1 de l'application |
|---|---|---|
| Races nordiques, retriever, terre-neuve | 0,8 | 0,8 |
| Beagle, cocker | 0,9 | 0,9 |
| Lévrier, dogo argentino | 1,1 à 1,2 | 1,1 |
| Autres races | 1 | 1 |

Quand le livre donne une fourchette, l'application prend la borne basse. Cela suit la consigne FEDIAF « partez bas » et la correction par le suivi du poids de Lefebvre.

Exemple : un lévrier de 20 kg a un k1 de 1,1, un chien de 20 kg d'une autre race a un k1 de 1.

### Coefficient k2 : activité

Source : Lefebvre 2020, Table 1.3 (p. 20) : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

| Niveau d'activité | k2 | Proposé en v1 |
|---|---|---|
| Léthargie | 0,7 | Oui |
| Sédentaire (moins de 1 h par jour) | 0,8 | Oui |
| Calme (1 à 2 h par jour) | 0,9 | Oui |
| Normal (3 h par jour) | 1 | Oui |
| Actif (plus de 3 h par jour) | 1,1 | Oui |
| Agility | 1,1 à 1,25 | Non |
| Field trial | 1,2 à 1,5 | Non |
| Troupeau | 1,5 à 2 | Non |
| Chasse | 1,5 à 3 | Non |

Les niveaux de sport et de travail (agility, field trial, troupeau, chasse) ne sont pas proposés en v1.

Exemple : un chien de 20 kg qui sort 1 à 2 h par jour est « calme » et a un k2 de 0,9. À 3 h par jour, son k2 est de 1.

### Coefficient k3 : statut physiologique

Source : Lefebvre 2020, Table 1.4 (p. 21) : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

| Statut | k3 du livre | k3 de l'application |
|---|---|---|
| Normal | 1 | 1 |
| Stérilisé | 0,8 | 0,8 |
| Senior | 0,8 à 0,9 | 0,8 |

L'application ne cumule pas les statuts stérilisé et senior : k3 vaut 0,8 si le chien est l'un ou l'autre.

Exemple : un chien de 20 kg stérilisé a un k3 de 0,8. S'il est aussi senior, son k3 reste à 0,8 (et non 0,8 × 0,8 = 0,64).

### Plancher de K

Source : Lefebvre 2020, p. 21 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

À la première consultation, Lefebvre déconseille un K inférieur à 0,5 (ce qui correspond à trois coefficients à 0,8). Il ne fixe aucune limite pendant le suivi. Seul le suivi du poids corrige K.

L'application applique un plancher de 0,5 à l'estimation initiale.

Exemple : un chien de 20 kg de race nordique (0,8), léthargique (0,7) et stérilisé (0,8) a un K calculé de 0,8 × 0,7 × 0,8 = 0,448. Le plancher le ramène à 0,5 et le BE vaut 0,5 × 1 229 = 615 kcal par jour, au lieu de 551 kcal sans plancher.

### Trois façons de fixer la cible

Source : Lefebvre 2020, p. 21 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

Pour un chien adulte en bonne santé, sur une ration stable et avec une note d'état corporel idéale, le besoin énergétique est l'apport actuel : K est remplacé par le K observé.

Les trois façons de fixer la cible de l'application se ramènent chacune à un K :

1. Apport à poids stable : l'application calcule le K observé (apport actuel / BEE).
2. Chiffre prescrit par le vétérinaire : l'application en déduit un K (chiffre / BEE).
3. Estimation : l'application calcule K à partir de k1, k2 et k3, avec le plancher de 0,5.

Exemple (valeurs fictives, chien de 20 kg, BEE de 1 229 kcal) :

- Apport de 1 100 kcal par jour à poids stable : K observé de 1 100 / 1 229 = 0,89.
- Chiffre prescrit de 950 kcal par jour : K de 950 / 1 229 = 0,77.
- Estimation (autre race, activité normale, stérilisé) : K de 0,8, soit 984 kcal par jour.

### Fourchette de contrôle FEDIAF

Source : FEDIAF 2024, Table VII-6 (p. 54), déjà citée dans « Besoin par âge » : https://europeanpetfood.org/wp-content/uploads/2024/09/FEDIAF-Nutritional-Guidelines_2024.pdf

L'application affiche la fourchette de la classe d'âge du chien à côté du BE.

Exemple : pour un chien de 20 kg de 3 à 7 ans, la fourchette FEDIAF est de 95 à 130 kcal EM par kg^0,75, soit 898 à 1 229 kcal par jour. Le BE de 984 kcal est dans la fourchette.

[EXEMPLE À FOURNIR : message affiché quand le BE sort de la fourchette FEDIAF].

### Licence et accès

Source : Lefebvre 2020, p. 3 et licence Creative Commons Attribution 3.0 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

- Le livre peut être réutilisé à condition d'en citer l'auteur.
- VetNutri est gratuit mais réservé aux vétérinaires. Il n'a pas d'API publique : l'application reprend les équations du livre.

Exemple : à l'écran, le résultat du chien de 20 kg (984 kcal par jour) porte la mention « Sébastien Lefebvre, Nutrition Vétérinaire du Chien et du Chat, 2e édition, VetAgro Sup, 2020, CC BY 3.0 ».

## Divergences

### Besoin d'entretien de l'adulte

| Source | Valeur (kcal EM par kg^0,75) |
|---|---|
| FEDIAF 2024 | 110 |
| NRC 2006 via WSAVA, chien actif | 130 |
| NRC 2006 via WSAVA, chien inactif | 95 |
| Lefebvre 2020, BEE du chien standard | 130 |
| AAHA, chien stérilisé (1,4 à 1,6 × RER) | 98 à 112 |
| AAHA, chien entier (1,6 à 1,8 × RER) | 112 à 126 |
| AAHA, chien inactif (1,0 à 1,2 × RER) | 70 à 84 |
| Bermingham 2014, chiens de compagnie (moyenne) | 124 ± 38 |

- WSAVA : https://wsava.org/wp-content/uploads/2020/07/Calorie-Needs-for-Healthy-Adult-Dogs-updated-July-2020.pdf
- AAHA : [URL À FOURNIR : lignes directrices AAHA 2021 donnant les facteurs de 1,0 à 1,8 × RER]
- Bermingham 2014, PLoS One 9:e109681 : https://pmc.ncbi.nlm.nih.gov/articles/PMC4196927/
- Lefebvre 2020, p. 19 : https://www.vetosapiens.net/wp-content/uploads/2020/12/2ed-Nutrition_veterinaire_S-Lefebvre-couleur.pdf

Le facteur AAHA du chien inactif (70 à 84) est plus bas que le « 90 au plus » de la FEDIAF pour les adultes à tendance à l'obésité.

Exemple : pour un chien de 20 kg, 95 donne 898 kcal EM par jour, 110 donne 1 040 kcal et 130 donne 1 229 kcal. Soit 331 kcal d'écart entre 95 et 130.

Décision : la cible énergétique du mode sans prescription suit la méthode de Lefebvre (BE = K × BEE, voir « Méthode retenue pour la cible énergétique »). La FEDIAF reste une fourchette de contrôle affichée à côté du résultat.

Exemple : un chien de 20 kg (poids idéal), stérilisé, d'activité normale et d'une autre race a un BEE de 1 229 kcal et un K de 0,8. Soit un BE de 984 kcal par jour. La fourchette FEDIAF de 3 à 7 ans va de 898 à 1 229 kcal : 984 kcal est dedans.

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

VetAgro Sup publie une méthode : le livre de Lefebvre, retenu pour la cible énergétique (voir « Méthode retenue pour la cible énergétique »). Aucune méthode publique n'a été trouvée à l'ENVA ni à Oniris.

La structure « protéine + féculent + légumes + huile + CMV » ne vient que de sites grand public (le livre de Lefebvre n'a été consulté que pour le besoin énergétique). Vit'i5 (Laboratoire A.N.E., Ca/P = 3, dosé au poids de viande) n'est documenté que par des fiches de revendeurs.

Ne citez ni ces sites grand public ni Vit'i5 comme référence.

Exemple : une page de l'application qui justifierait un dosage de CMV par « selon Vit'i5 » citerait une source non vérifiable. Citez la FEDIAF (voir les minimums ci-dessus). Pour la cible énergétique d'un chien de 20 kg (984 kcal par jour), citez Lefebvre.
