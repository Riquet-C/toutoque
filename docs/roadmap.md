# Feuille de route

Ce qui reste à faire sur l'application après la première version utilisable (23 octobre 2026).

## Déjà fait

Le moteur de calcul est vérifié contre le classeur Excel d'origine. La cible énergétique suit la méthode de Lefebvre, avec la fourchette de contrôle FEDIAF (voir [sources-nutrition.md](sources-nutrition.md)). Le thème abricot et prune est appliqué. Quatre onglets existent :

- Aujourd'hui.
- Lot (dinde ou poulet).
- Courses (stock à la maison, boîtes au congélateur, achat pour X jours).
- Réglages (cible modifiable, croquettes, dose de Vit'i5, nombre de repas par jour, bouton « Voir ma recette »).

## À confirmer avec la vétérinaire

Ces deux écarts entre l'ordonnance et l'application n'ont pas de réponse tant qu'elle n'a pas été consultée.

- Dose de Vit'i5. L'ordonnance indique 24 g dans la recette 2, au-dessus de la dose de la marque (4 g pour 100 à 150 g de viande crue). Camille en donne 7 g, parce que les croquettes apportent déjà des minéraux. Après mise à l'échelle, Charly reçoit environ 4,1 g par jour. La dose de la marque pour les 312 g de viande crue qu'il mange serait de 8,3 à 12,5 g.
- Besoin d'énergie. La vétérinaire a pris K = 1 au poids idéal de 28,2 kg, soit environ 1 591 kcal, et environ 1 816 kcal avec les huiles qu'elle a demandé d'ajouter. Ce choix vise probablement la reprise de poids : Charly a un mégaœsophage et pesait 25 kg à ce moment-là. L'application utilise 1 498 kcal, l'apport que Charly tolère sans régurgiter. Question à poser : la cible doit-elle changer quand il atteindra son poids idéal ?

## Produit, prochaines étapes

### Écrans

- Soigner la barre d'onglets, qui vient encore du projet de départ.
- Montrer que la carte du congélateur se touche pour modifier le nombre de boîtes (par exemple : passer de 6 à 8 boîtes).
- Empêcher d'enregistrer deux fois le même lot avec « J'ai préparé ce lot ».
- Garder dans l'onglet Lot le poids de viande déjà saisi.

### Recette

- Compter la taurine et la L-carnitine en gélules (2 et 5 gélules) plutôt qu'en grammes.
- Laisser choisir aussi le féculent et le légume : pâtes, ou petits pois et carottes que la vétérinaire autorise gramme pour gramme.
- Proposer la recette 1 (poulet, riz, courgette).
- Modifier la recette entière et le tableau des aliments (densités, rapport cuit sur cru, tailles de paquet).

### Courses et alertes

- Afficher les coûts : le moteur calcule déjà les prix au kilo et le coût sur une période, mais aucun écran ne les montre.
- Avertir quand le volume dépasse un maximum par repas, parce que le volume est la vraie limite de Charly.

## Plus tard

### Stockage

- Firebase : authentification anonyme et Firestore avec cache hors ligne. Cela remplace les données écrites en dur (Charly est dans `lib/features/ration/data/feeding_repository.dart`) et le stock gardé dans les préférences partagées. Le projet Firebase doit d'abord être créé sur le compte personnel de Camille, puis `flutterfire configure`.

### Mode sans prescription

- Onboarding : profil du chien et trois façons de fixer la cible énergétique, avec la question « Ton chien a-t-il une maladie suivie par un vétérinaire ? » (un chien malade suit alors uniquement le chiffre de son vétérinaire).
- Message affiché quand la cible sort de la fourchette FEDIAF. Le texte est encore à fournir : un emplacement l'attend dans [sources-nutrition.md](sources-nutrition.md).

### Suivi

- Suivi du poids, avec le poids idéal comme objectif. Quand il est atteint, l'application propose de revoir la cible avec le vétérinaire (par exemple : Charly passe de 25 kg à 28,2 kg).
- Mascotte animée en Rive : le fichier reste à trouver ou à commander. Une icône de patte tient sa place.

### Documentation

- Choisir un seul terme entre NEC et BCS dans [sources-nutrition.md](sources-nutrition.md). Les deux désignent aujourd'hui la même note d'état corporel de 1 à 9.

## Notes techniques

- Les styles des champs de saisie sont écrits dans les écrans. Ils doivent passer dans le thème (`lib/utils/theme.dart`, fichier protégé : demander avant de le modifier). Le SegmentedButton de Material dans les réglages d'apparence, dont les couleurs sortent de la palette, doit suivre le même chemin.
- Les polices n'ont pas l'espace fine insécable (U+202F) que `intl` utilise pour les milliers en français. `formatGrams` la remplace par une espace insécable ordinaire (par exemple : « 1 250 g » s'affiche sans carré vide).
- Le build iOS modifie deux fichiers `Package.resolved`. Ils sont restés hors des commits jusqu'ici.
- L'application Simulator de macOS est introuvable sur la machine de développement : l'ouvrir depuis Xcode (Open Developer Tool, puis Simulator).
