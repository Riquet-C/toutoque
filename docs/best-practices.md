# Best practices

Convention de code et choix d'API récurrents dans ce projet. Ces règles complètent `CLAUDE.md` et `docs/architecture.md`.

## Accessibilité : `TextButton` / `InkWell` plutôt que `GestureDetector`

Chaque fois qu'un élément est "bouton" (CTA, tile cliquable, icône qui déclenche une action, ligne de liste qui navigue), utiliser un widget bouton Flutter ou `Material` + `InkWell` au lieu de `GestureDetector`.

### Pourquoi

Les widgets boutons de Flutter gèrent gratuitement :

- la **sémantique** (lecteurs d'écran annoncent "bouton", `onTap` est exposé comme action accessible),
- le **focus clavier** et l'activation par espace/entrée,
- les **effets visuels** d'interaction (ripple, hover, highlight, disabled),
- la **minimum tap size** (matérialisée par le thème, pertinente mobile).

`GestureDetector` est un détecteur de gestes bas niveau. Il ne porte aucune de ces propriétés. Un `GestureDetector` autour d'un `Container` produit un élément muet pour les technologies d'assistance, sans feedback visuel, et sans bénéficier du thème.

### Quoi utiliser

| Besoin                                    | Widget                                                       |
|-------------------------------------------|--------------------------------------------------------------|
| Action principale avec fond               | `ElevatedButton` / `FilledButton`                            |
| Action secondaire texte seul              | `TextButton`                                                 |
| Bouton bordure                            | `OutlinedButton`                                             |
| Icône cliquable                           | `IconButton`                                                 |
| Tile / carte cliquable avec décor custom  | `Material` + `InkWell` (ou `Ink` pour préserver un gradient) |
| Geste non bouton (drag, swipe, pinch)     | `GestureDetector` (légitime)                                 |

### Exemple : Container gradient avec effet tactile

`Ink` applique une `BoxDecoration` compatible avec le ripple d'`InkWell`, ce qui permet de conserver un gradient tout en ayant un feedback Material propre.

```dart
// Mauvais : GestureDetector + Container : pas de ripple, pas de focus, pas de sémantique
GestureDetector(
  onTap: onTap,
  child: Container(
    decoration: BoxDecoration(gradient: brandGradient, borderRadius: r),
    child: Text(label),
  ),
);

// Bon : Material + Ink + InkWell : ripple + focus + sémantique + gradient conservé
Material(
  color: Colors.transparent,
  borderRadius: r,
  child: Ink(
    decoration: BoxDecoration(gradient: brandGradient, borderRadius: r),
    child: InkWell(
      onTap: onTap,
      borderRadius: r,
      child: Padding(padding: p, child: Text(label)),
    ),
  ),
);
```

### Exception

Les gestes qui ne représentent pas un bouton restent légitimement dans `GestureDetector` : `onHorizontalDrag*`, `onPanUpdate`, `onLongPressMoveUpdate`, zoom pinch, etc. Il n'y a pas d'équivalent Material pour ces interactions. La dismission clavier via `FocusScope.of(context).unfocus()` (pattern `onTap` sur un `GestureDetector` englobant un formulaire) est aussi légitime : ce n'est pas un bouton, c'est un tap passif pour fermer le keyboard.

## Valeurs dynamiques et ARB

Les **valeurs dynamiques** (montants, dates, emails, noms d'utilisateur) ne doivent pas être dupliquées dans les fichiers ARB. Ce qui va dans l'ARB, c'est le **texte autour** (libellés, gabarits avec placeholders).

```dart
// Mauvais : tout hardcodé, y compris le label
Text('Obtenu : 18/03/2026');

// Mauvais : toute la chaîne dans l'ARB, value incluse → impossible à localiser correctement
"orderObtainedDateOn18Mars2026": "Obtenu : 18/03/2026"

// Bon : label en ARB avec placeholder
final l10n = AppLocalizations.of(context)!;
Text(l10n.orderObtainedDate('18/03/2026'));
// "orderObtainedDate": "Obtenu : {date}"
```

## Boutons à effet tactile sur des surfaces custom

Si tu dois peindre un fond gradient, un border radius custom, un shadow particulier, utilise `Material` + `Ink` + `InkWell` (voir l'exemple ci-dessus). N'enveloppe jamais un `Container` décoré dans un `GestureDetector` pour rendre la carte cliquable : le ripple disparaît, l'accessibilité disparaît, et le thème ne s'applique plus.
