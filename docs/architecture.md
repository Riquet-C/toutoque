# Architecture

## Vue d'ensemble

Ce projet suit une **Clean Architecture** organisée par feature avec **Riverpod** pour le state management et **Freezed** pour les entités manipulées (JSON, copy, égalité).

```text
lib/
  features/
    authentication/
      presentation/    # Screens, widgets, controllers
      application/     # Services, logique métier
      domain/          # Entités, value objects, interfaces
      data/            # Repositories, clients API
  common/              # Widgets, providers, exceptions partagés
  routing/             # GoRouter, deep linking
  constants/           # Couleurs, tailles, clés, environnements
```

Toutes les features n'ont pas besoin des 4 couches :
- **presentation/ seul** : feature purement UI sans appel réseau (écran statique, page "à propos")
- **presentation/ + domain/ + data/** : feature avec des appels réseau mais sans logique métier transversale. Le controller appelle directement le repository.
- **Les 4 couches** : dès qu'il y a de la logique métier partagée entre écrans ou qui dépasse le simple appel repo (ex: login = appeler le repo + sauvegarder le token + configurer Sentry)

## Couches et responsabilités

### Screen (Widget)

Le widget affiche l'UI et capte les inputs utilisateur. C'est **la seule couche qui a accès au `BuildContext`** et qui peut déclencher des side effects visuels.

Responsabilités :
- Rendre l'interface
- Appeler le controller et réagir au résultat (`true`/`false`)
- Afficher les toasts de confirmation (succès) ou d'erreur
- Naviguer vers un autre écran après succès
- Écouter les changements d'état du controller via `ref.listen` pour afficher les erreurs

La screen peut contenir de la **logique de présentation** (réagir au résultat d'un controller pour naviguer, afficher un toast). Ce qu'elle ne doit pas contenir, c'est de la **logique métier** (validation, appels repo, orchestration d'opérations).

#### Quand créer un controller ?

Règle : **pas de logique métier dans un screen**. Signes qu'une fonction top-level dans `presentation/` est un controller déguisé, à extraire :

- elle appelle 2+ providers (repo, env, cache, autre service),
- elle enchaîne plusieurs side effects (nav + toast + refresh),
- elle dépasse ~20 lignes,
- elle a plusieurs branches (try/catch + switch sur résultat).

**Commence par un controller seul.** Tant qu'il n'y a qu'un caller, pas de service : le controller lit directement les providers dont il a besoin. Quand un 2e caller apparaît, extraire la partie partagée en service. YAGNI sur le service, jamais sur le controller.

BON :

```dart
// La screen écoute le controller pour afficher les erreurs
ref.listen<AsyncValue>(
  myControllerProvider,
  (_, state) => state.showAlertDialogOnError(context),
);

final success = await controller.submit(email: email, password: password);
if (success) {
  if (!context.mounted) return;
  ref.read(goRouterProvider).go('/');
  showToast(title: 'Connexion réussie', description: '...');
}
```

MAUVAIS :

```dart
// Screen : appelle le repo directement et gère l'erreur elle-même
try {
  await ref.read(authRepositoryProvider).signIn(email, password);
  showToast(title: 'Connexion réussie', description: '...');
  Navigator.of(context).pop();
} catch (e) {
  showErrorToast(e);
}
```

### Controller

Le controller gère l'état asynchrone d'un écran via `AsyncValue`. Il appelle le service, capture les erreurs avec `AsyncValue.guard`, et retourne un booléen. Les erreurs remontent au widget via `AsyncValue.error` : c'est la screen qui décide comment les afficher (via `ref.listen` + `showAlertDialogOnError`).

Responsabilités :
- Gérer les transitions `loading` / `data` / `error`
- Appeler les services
- Retourner `true`/`false` pour que la screen réagisse

Ne doit **jamais** :
- Afficher des toasts (ni en succès, ni en erreur)
- Naviguer
- Accéder au `BuildContext`

BON :

```dart
@riverpod
class MyController extends _$MyController {
  @override
  FutureOr<void> build() {}

  Future<bool> submit({required String email, required String password}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(authServiceProvider).signIn(email, password),
    );
    return !state.hasError;
  }
}
```

MAUVAIS :

```dart
Future<void> submit({required String email, required String password}) async {
  try {
    await ref.read(authServiceProvider).signIn(email, password);
    showToast(title: 'Connexion réussie', description: '...');
    navigatorKey.currentState!.pop();
  } catch (e) {
    showErrorToast(e);
  }
}
```

#### Forme de retour d'une méthode de controller

Dans un fichier `*_controller.dart` (classe `@riverpod` avec `AsyncValue`), le cas standard (form-submit sans donnée à remonter) retourne `Future<bool>` + `AsyncValue.guard`. Si la méthode du controller doit retourner une **donnée** en plus de signaler les erreurs, `guard` swallow l'exception et rend un `null` de retour ambigu (pas de donnée vs erreur). Dans ce cas, `try/catch + rethrow` dans la méthode du controller :

```dart
// dans lib/features/<feature>/application/<feature>_controller.dart
Future<MyResult?> run(...) async {
  state = const AsyncValue.loading();
  try {
    final data = await ...;
    state = const AsyncData(null);
    return data;
  } catch (e, st) {
    state = AsyncError(e, st);
    rethrow;
  }
}
```

Le `state` reste réactif pour le loading UI, les erreurs remontent au screen qui les catche explicitement.

### Service (Application)

Le service contient la logique métier. Il orchestre les appels au repository et gère la persistence de l'état applicatif (token, user).

Responsabilités :
- Appeler le repository
- Sauvegarder le token et l'utilisateur
- Configurer Sentry avec les infos utilisateur
- Combiner plusieurs opérations métier

Ne doit **jamais** :
- Naviguer
- Afficher des toasts ou dialogues
- Catcher les exceptions pour les afficher (les laisser remonter au controller)

BON :

```dart
class AuthService {
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    final userAndToken = await ref
        .read(authRepositoryProvider)
        .signInWithEmailAndPassword(email, password);
    await _saveTokenAndUser(userAndToken);
  }
}
```

MAUVAIS :

```dart
Future<void> signInWithEmailAndPassword(String email, String password) async {
  try {
    final userAndToken = await ref
        .read(authRepositoryProvider)
        .signInWithEmailAndPassword(email, password);
    await _saveTokenAndUser(userAndToken);
    showToast(title: 'Connexion réussie', description: '...');
    navigatorKey.currentState!.pop();
  } catch (e) {
    showErrorToast(e);
    Sentry.captureException(e);
  }
}
```

### Repository (Data)

Le repository effectue les appels réseau et parse les réponses.

Responsabilités :
- Faire les appels HTTP via Dio
- Parser les réponses JSON
- Transformer les erreurs réseau en exceptions métier

Ne doit **jamais** :
- Naviguer ou afficher des toasts
- Catcher les exceptions pour les avaler (les laisser remonter)
- Contenir de la logique métier (juste de l'accès données)

BON :

```dart
class AuthRepository extends AuthRepositoryBase {
  @override
  Future<UserAndToken> signInWithEmailAndPassword(String email, String password) async {
    final response = await ref.read(apiProvider).guest().post('/login', data: {...});
    return _parseAuthResponse(response.data);
  }
}
```

MAUVAIS :

```dart
Future<bool> signInWithEmailAndPassword(String email, String password) async {
  try {
    await ref.read(apiProvider).guest().post('/login', data: {...});
    return true;
  } catch (e) {
    // Avale l'erreur, le controller ne saura jamais qu'il y a eu un problème
    debugPrint('Erreur: $e');
    return false;
  }
}
```

### Domain

Contient les entités (`User`, `SignupUser`), les value objects, et les interfaces abstraites des repositories (`AuthRepositoryBase`).

Pour les entités manipulées (JSON, `copyWith`, égalité structurelle), on utilise `@freezed`. Freezed génère automatiquement le `fromJson`/`toJson`, l'égalité, le `copyWith`, et le pattern matching.

```dart
@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String name,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
```

Règles :
- Dès qu'une entité doit être sérialisée/désérialisée (JSON API), copiée (`copyWith`), ou comparée par valeur, elle est `@freezed`.
- Pour des objets très simples non manipulés (marqueur de config statique, DTO interne utilisé en lecture seule, paire de valeurs jetable), une classe Dart ordinaire reste acceptable : pas besoin d'aller chercher `@freezed` "par principe". C'est un seuil de valeur, pas un dogme.
- Les enums et value objects qui décrivent un concept métier vont dans `domain/`, **même s'il n'y a qu'un seul consommateur au moment de les créer**. Ne pas les colocaliser avec leur premier consommateur dans `presentation/` ou `application/` : c'est ce qui bloque toute réutilisation inter-couches plus tard.
- Le domain ne dépend ni de Flutter ni de Riverpod : uniquement de `freezed_annotation` et `json_annotation`.
- Les interfaces abstraites des repositories (`AuthRepositoryBase`) définissent le contrat sans aucune implémentation.

## Flux typique d'une action utilisateur

```mermaid
sequenceDiagram
    Screen->>Controller: submit()
    Controller->>Service: AsyncValue.guard then signIn()
    Service->>Repository: signInWithEmailAndPassword()
    Repository-->>Service: UserAndToken
    Service->>Service: saveToken(), saveUser()
    Service-->>Controller: success / error
    Controller-->>Screen: true / false
    Screen->>Screen: showToast(), navigate()
```

## Hooks (état local des widgets)

**On n'utilise pas `StatefulWidget` dans ce projet.** Tout état local est géré via des hooks (`flutter_hooks`). Les widgets héritent de `HookConsumerWidget` (avec Riverpod) ou `HookWidget` (sans Riverpod), jamais de `StatefulWidget`.

Les hooks ne sortent jamais de la couche `presentation/`.

### Hooks vs Controller vs Service

| Besoin | Outil | Exemple |
|---|---|---|
| État local d'un widget (champ texte, toggle, animation) | **Hook** (`useState`, `useTextEditingController`) | Visibilité du mot de passe, état "submitted" d'un formulaire |
| État async d'un écran (loading, error, data) | **Controller** (`@riverpod` + `AsyncValue`) | Soumission d'un formulaire, chargement de données |
| Logique métier partagée entre écrans | **Service** (`@Riverpod(keepAlive: true)`) | Sauvegarder un token après login |

### Hooks courants et leurs cas d'usage

| Hook | Rôle | Exemple concret |
|---|---|---|
| `useState` | Booléen ou valeur locale réactive | `submitted`, `passwordVisible`, `isSearching` |
| `useTextEditingController` | Controller de champ texte (auto-dispose) | Champs email, password, name |
| `useMemoized` | Objet coûteux créé une seule fois | `GlobalKey<FormState>()` |
| `useEffect` | Side effect au mount/dispose ou quand une dépendance change | Écouter un listener, initialiser un service |

### Affichage des erreurs : `ref.listen` + `showAlertDialogOnError`

L'extension `showAlertDialogOnError` (`lib/utils/async_value_ui.dart`) affiche un toast d'erreur quand un `AsyncValue` passe en `AsyncError`. À utiliser depuis la screen via `ref.listen` :

```dart
ref.listen<AsyncValue>(
  myControllerProvider,
  (_, state) => state.showAlertDialogOnError(context),
);
```

### Règle : hooks uniquement dans la couche presentation

Les hooks vivent dans les `HookConsumerWidget` (avec Riverpod) ou `HookWidget` (sans Riverpod). Ils gèrent ce qui est **local à un widget** et ne survit pas à sa destruction.

Si l'état doit survivre à la navigation (ex: données d'un formulaire multi-écrans), utiliser un provider Riverpod (`SignupUserData`), pas un hook.

```dart
// Bon : état local du formulaire via hooks
class EmailPasswordSignInContents extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailController = useTextEditingController();
    final submitted = useState(false);
    // ...
  }
}

// Mauvais : ne pas utiliser useState pour de l'état partagé entre écrans
// Utiliser un provider Riverpod à la place
```

## Riverpod patterns utilisés

- `@riverpod` (auto-dispose) pour les controllers et providers éphémères
- `@Riverpod(keepAlive: true)` pour les singletons applicatifs (`AuthService`, `AuthToken`, `AuthUser`, `Api`)
- `AsyncValue.guard` pour la gestion d'erreur dans les controllers
- `ref.read()` pour les accès ponctuels, `ref.watch()` pour la réactivité

### Persistance hors ligne d'un provider

Le starter fournit `riverpodStorageProvider` (`lib/common/providers/riverpod_storage.dart`). Il ouvre une base SQLite locale, `riverpod_cache.db`, via `JsonSqFliteStorage` du package `riverpod_sqflite`.

Aucun provider du starter ne l'utilise. Il est prêt pour les apps qui doivent garder des données consultables sans réseau, ou éviter un écran vide au démarrage.

Pour persister un provider, annoter sa classe avec `@JsonPersist()` et appeler `persist()` dans `build()`. Le state doit être sérialisable en JSON : types primitifs, `List`, `Map`, ou objets avec `fromJson`/`toJson`.

```dart
import 'package:riverpod_annotation/experimental/json_persist.dart';
import 'package:riverpod_annotation/experimental/persist.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/riverpod_storage.dart';

part 'favorites.g.dart';

@riverpod
@JsonPersist()
class Favorites extends _$Favorites {
  @override
  Future<List<String>> build() async {
    await persist(
      ref.watch(riverpodStorageProvider.future),
      options: const StorageOptions(cacheTime: StorageCacheTime.unsafe_forever),
    ).future;
    return state.value ?? [];
  }
}
```

Après l'ajout, régénérer le code avec `make dev`.

Sans `cacheTime`, les données persistées expirent au bout de 2 jours. `StorageCacheTime.unsafe_forever` les garde sans limite : à réserver aux données qui restent valides.

La persistance est une API expérimentale de Riverpod 3. Elle peut changer à une version mineure de `riverpod` ou de `riverpod_sqflite`.

Une app qui n'en a pas besoin peut supprimer `lib/common/providers/riverpod_storage.dart` et retirer les dépendances `sqflite`, `riverpod_sqflite` et `path` du `pubspec.yaml`.

## Testing

- **Controller tests** (unitaires) : mockent le service, vérifient les transitions d'état `AsyncValue`. Utiliser `ProviderContainer.test()` (dispose automatique) plutôt que `ProviderContainer()` + `tearDown`.
- **Widget tests** : mockent le service + goRouter, wrappent avec `ToastificationWrapper`, vérifient le rendu et les interactions
- **Repository tests** : utilisent `FakeAuthRepository` pour les tests d'intégration
