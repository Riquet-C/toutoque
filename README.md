# flutter_starter

## Installation 
* Forker ce dépôt dans le nouveau dépôt puis le cloner
* Rechercher et remplacer `fr.ownweb.flutterstarter` par le bundle ID choisi (sans majuscules ni underscores)
* Rechercher et remplacer `flutter_starter` par le nom du projet
* Créer un fichier .env à la racine du projet

Pour la suite du dev, si des modifications intéressantes sont faites, les faire aussi sur le starter pour le garder à jour

## Dev

### FVM

1. Installer [FVM](https://fvm.app/) :
2. Utiliser la version de flutter indiquée dans `environment.flutter`
   de `pubpsec.yaml`  : `fvm use x.x.x`

### Lefthook

Lefthook gère les hooks git pour éviter de push si les tests échouent.

1. Installer lefthook (si pas déjà fait sur le système) :

```
npm install -g @arkweid/lefthook
```

2. Installer les paquets node.js, l'activation de lefthook est automatique :

```
yarn
```

Et voilà, avant de push, les tests seront executés automatiquement ✨

Créer le .env en le complétant à partir du `.env.example`.

### Plugins AndroidStudio conseillés :

* Flutter enhancement suite
* FluterAssetAutoComplete

### Run

Faire tourner le builder

```sh  
fvm flutter pub run build_runner watch --delete-conflicting-outputs
```  

🍎 Côté iOS il n'y a rien à installer : le projet est passé à Swift Package Manager, les
dépendances natives sont résolues par Xcode au premier build.

Builder via `AndroidStudio` ou en cli :

```  
fvm flutter run ios|android  
```  

### Générateur

Un mini générateur comme artisan génère des fichiers :

- Modèle (objet) : `yarn make:model NomModele`
- View : `yarn make:view nom_de_la_vue_en_pascale_case`

### Génération des icones
Voir https://pub.dev/packages/flutter_launcher_icons et https://pub.dev/packages/flutter_native_splash

La config est dans les fichiers `flutter_launcher_icons.yaml` et `flutter_native_splash.yaml` à la racine

Puis
```shell
fvm flutter pub run flutter_launcher_icons:main
fvm flutter pub run flutter_native_splash:create
```


### Tests

Tous les tests doivent être placés dans le dossier `test` et leur nom de fichier se terminer
par `_test.dart` (ex: `auth_test.dart`)

Pour lancer les tests, il suffit d'exécuter :

```
fvm flutter test
```

Il existe 3 types de tests :

1. Tests unitaires
2. Tests fonctionnels
3. Golden tests

#### Tests unitaires

A compléter

#### Tests fonctionnels

A compléter

#### Golden tests

Les goldens tests commencent par `golden_` (ex: `golden_home_test.dart`).

Ils servent à valider que le design n'évolue pas de façon non désirée lors de changements.

Pour lancer les tests golden uniquement :

```
fvm flutter test --tags golden
```

Si les golden tests ne passent plus, on doit d'abord comprendre pourquoi. Pour cela, voir quel test
ne fonctionne plus dans le retour de la commande (ou du hook de pre-push), et aller voir dans le
dossier `test/failures` le problème.

Si le changement est OK (nouveau design, nouvelle fonctionnalité, correction souhaitée), on peut
forcer la mise à jour : `fvm flutter test --update-goldens`

⚠️ Attention à ne pas mettre à jour d'autres goldens que ceux qu'on a validé. Bien le vérifier au
moment du commit !

Pour tester les interfaces, on favorisera l'utilisation d'un `DeviceBuilder()`, tandis que pour
tester un widget avec diverses variantes, on utilisera un `GoldenBuilder.grid()`.

Ces deux types de tests peuvent être prégénérés en
appelant `yarn make:golden-device $NomDeLaVueATester` ou `yarn make:golden-grid $NomDuWidgetATester`

##### Erreurs fréquentes

- **Les polices ne sont pas chargées** : vérifier que le widget est bien pumpé
  avec `wrapper: appWrapper`.

- **Dépendances iOS dans un état bancal** : `make fix_ios` remet les liens et le cache Flutter à
  plat, puis Xcode re-résout les Swift Packages au build suivant.

- ** Error (Xcode): Framework not found xxx** : vérifier s'il n'y a pas des références dans le
  fichier project.pbxproj qui pointent vers ce qui n'existent pas (plus?).



#### Tester les deeplinks sur emulateur

- **
  iOS** : `/usr/bin/xcrun simctl openurl booted "https://www.bivouak.net/topos/sortie-18633-orage_au_margeriaz.html"`
- **Android** :

```adb shell am start -a android.intent.action.VIEW \
    -c android.intent.category.BROWSABLE \
    -d "https://www.bivouak.net/topos/topo-1610-mont_jalla_par_la_bastille-sport-2.html"
```



