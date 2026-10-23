# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Personal project of Camille Riquet (not an OwnWeb client project): skip the OwnWeb workflow (no ClickUp task, no MR, no CodeRabbit, no task ID in branches or commits). Commits keep the gitmoji format without the task ID: `<gitmoji>(<scope>): <description>`.

Mobile app (iOS and Android only) that computes a homemade daily ration for a dog. It started as a port of a personal Excel workbook: a vet prescription (one or more reference recipes) is scaled down to fill the energy left once kibble is counted, keeping the vet's energy split between categories (meat, starch, vegetable) so foods can be swapped within a category. Planned: a mode without prescription whose energy target relies on cited sources (FEDIAF, NRC, WSAVA, AAHA).

Storage target: Firebase (anonymous auth + Firestore with offline cache), not wired yet: the Firebase project must first be created on Camille's personal account, then `flutterfire configure`.

## Build & Run Commands

Worktree : make install:worktree

This project uses **FVM** (Flutter Version Manager) locally: prefix all Flutter/Dart commands with `fvm`.

**CI runs plain `flutter` (no FVM)**: the GitLab CI image already pins the correct Flutter version, so CI jobs call `flutter …` directly. When writing commands intended to run in CI (Makefile CI targets, pipeline scripts), omit the `fvm` prefix.

| Task | Command |
|---|---|
| Install dependencies | `make install` or `fvm dart pub get` |
| Run app | `fvm flutter run` |
| Run code generation (watch) | `make dev` or `fvm flutter pub run build_runner watch --delete-conflicting-outputs` |
| Run all tests | `fvm flutter test` |
| Run a single test | `fvm flutter test test/path/to_test.dart` |
| Run golden tests | `fvm flutter test --tags golden` |
| Update golden files | `fvm flutter test --update-goldens` |
| Analyze | `fvm flutter analyze` |
| Build APK | `make build_apk` |
| Build one APK per ABI (to send around) | `make build_apk_share` |
| Generate app icons | `make build_icon` |
| Generate splash screen | `make build_splash` |

**Scaffolding generators** (via yarn):
- `yarn make:model NomModele` : generate model files
- `yarn make:view NomDeLaVueEnPascalCase` : generate view/screen
- `yarn make:golden-device $ViewName` / `yarn make:golden-grid $WidgetName` : generate golden tests

## Architecture

**Clean Architecture with Riverpod**. See [docs/architecture.md](docs/architecture.md) for the full architecture documentation (layers, responsibilities, flow diagrams, patterns).

Quick reference: each feature in `lib/features/` can have up to four layers (`presentation/`, `application/`, `domain/`, `data/`). UI side effects (toasts, navigation) belong in the screen, not in controllers or services.

**Inverse rule: no business logic in a screen.** Before writing a top-level async function in `presentation/` that orchestrates ≥2 providers or chains ≥2 side effects (nav + toast + refresh), extract it to a controller. Start controller-only (no service yet); extract a service when a second caller appears. See `docs/architecture.md § "Quand créer un controller ?"`.

**State management:** Riverpod + Hooks (`hooks_riverpod`, `riverpod_generator`). Providers use `@riverpod` annotations and are code-generated into `*.g.dart` files. **Prefer `HookWidget` / `HookConsumerWidget` over `StatefulWidget`** : use hooks (`useState`, `useEffect`, etc.) for local state.

**Repository providers convention:** Repository `@Riverpod` providers are colocated with the repository class in `data/`. Do NOT move them to `application/`. `package:flutter/foundation.dart` is tolerated in `data/` (used by fake repos for `ValueNotifier`).

**Clean Architecture compliance check (all three must return empty):**

```bash
grep -rEn "package:flutter/|riverpod" lib/features/*/domain/
grep -rEn "package:flutter/(material|cupertino|widgets|services)\.dart" lib/features/*/data/
grep -rn "features/.*/data/.*_repository" lib/features/*/presentation/
```

**Reuse before creating:** Before creating a new widget, check `lib/common/widgets/` and the theme (`lib/utils/theme.dart`, `lib/constants/`) for existing components that can be reused or extended.

**Widget decomposition:** Never write `build()` methods longer than ~40 lines. Each logical UI block must be its own widget. The main `build()` should read like a table of contents: `_Header()`, `_SearchBar()`, `_StoreList()`, etc. Use private widget classes (`_Header`) for screen-local blocks. Extract to `common/widgets/` if reused across screens. If a screen has more than 5-6 private widgets, split them into a separate file alongside the screen.

**Accessibility: prefer real buttons over `GestureDetector`.** For any interactive element (CTA, tappable card, icon action), use a Flutter button widget (`TextButton`, `ElevatedButton`, `OutlinedButton`, `IconButton`) or `Material` + `InkWell`. They provide focus, semantics, hover/press feedback, and keyboard activation for free. Only fall back to `GestureDetector` for non-button gestures (drags, swipes, multi-touch). See [docs/best-practices.md](docs/best-practices.md) for details.

**Colors: zero tolerance for inline `Color(0x...)`.** A widget takes its colors through two doors only: `context.palette.*` (`AppPalette` in `lib/constants/colors.dart`) for any surface or text, so it follows the light and dark schemes, and `errorRed` / `successGreen` for states that read the same in both. Never read `Theme.of(context).colorScheme.*` in a widget: the theme fills it from the palette for Material internals, and roles it doesn't override (`inverseSurface`, `tertiary`…) come from `ColorScheme.fromSeed`, outside the palette. Never write `Color(0xFF123456)` inline : if a role is missing, add it to `AppPalette` with a semantic name (`onGroundTertiary`, not `grey1`), in both `light` and `dark`, then reference it. Same rule as magic numbers: a color literal buried in a widget is as opaque as `height: 41`.

**Button styles: go through the theme, not inline.** `MyTheme` (`lib/utils/theme.dart`) defines defaults for buttons (min touch target, tap target size, default padding, text style). Don't repeat `TextButton.styleFrom(...)` at each call site, call `TextButton(onPressed: …, child: …)` and let the theme apply. Only add a `style:` override when the design genuinely differs (e.g., a tighter inline padding for an inline link).

**No single-use const aliases for design tokens.** Don't write `const _kFoo = Sizes.pX;` (or `kSpacingY`, etc.) when it's referenced once. Use the token directly. The design-system token is already semantic; an alias adds indirection without intent. The alias is legitimate only when it has 2+ call sites OR carries domain-specific semantics not covered by an existing token.

### UI & Design System

Visual tokens are defined in `lib/constants/app_sizes.dart` (spacing, radii, dimensions) and `lib/utils/theme.dart` (colors, typography, button styles). Colors live in `lib/constants/colors.dart`.

- **Spacing**: 8px rhythm via `Sizes.p4`..`Sizes.p64`. Pre-built gap widgets (`gapW4`..`gapW64`, `gapH4`..`gapH64`). Semantic padding constants: `kDefaultTinyPadding`, `kDefaultSmallPadding`, `kDefaultPadding`, `kDefaultLargePadding`.

**Routing:** GoRouter with enum-based routes (`AppRoute`) in `lib/routing/app_router.dart`. No auth redirection, no deep links.

## Code Generation

Uses `build_runner` with `riverpod_generator`, `freezed`, and `json_serializable`. Generated files:
- `*.g.dart` : Riverpod providers, JSON serialization
- `*.freezed.dart` : immutable data classes

**Generated files are NOT versioned** (`.gitignore` excludes `*.g.dart` and `*.freezed.dart`). This keeps diffs focused and avoids merge conflicts on regenerated output. CI regenerates them before analyze/test runs, and locally `make dev` regenerates on save.

Always run code generation after modifying annotated classes. In the main checkout, the developer keeps `make dev` (or `fvm flutter pub run build_runner watch --delete-conflicting-outputs`) running: do not run it yourself, and if changes don't seem to apply, ask them to run it. In a git worktree, nobody runs the watch: run `fvm dart run build_runner build --delete-conflicting-outputs` and `fvm flutter gen-l10n` yourself, once the worktree is created and again after each change to annotated classes or ARB files (never the watch).

**No `export` for re-exposing types from another file.** A file may `import` a type for its own use, but must not `export` it so call sites can pile through. Each call site imports the type from its canonical source (typically `lib/features/.../domain/`). Re-exporting hides real layer dependencies and inverts the direction of the dependency graph. Same rule applies to generated files and the templates that produce them.

## Environment Configuration

`.env` file at project root (copy `.env.example`) with `SENTRY_DSN` (empty: Sentry disabled).

## Development Principles

- **Clean Code**: favor readable, well-named code with short functions and single responsibility. Avoid duplication and premature abstractions.
- **Happy Path first**: implement the nominal path first. Only handle error cases when truly necessary : don't clutter code with unnecessary defensive logic.
- **Self-documenting code over comments**: use explicit variable and function names instead of comments. Only add comments when the logic is truly non-obvious.
- **Dart conventions**: file naming in snake_case. Import order: dart, package, relative. Always `async/await`, never `.then()`.

## Testing & Quality

Framework: `mocktail` for mocking. Golden tests for visual regression.

Available helpers: `pumpWidget()` and `pumpWithRouter()` in `test/test_helpers.dart`.

**Ration calculations are the core of the app: every formula gets unit tests**, checked against the values of the original Excel workbook.

## Safe-change Rules

Claude must flag and ask for confirmation before modifying these areas:

- **Main routing** (`lib/routing/app_router.dart`)
- **Theme / Design system** (`lib/utils/theme.dart`, `lib/constants/app_sizes.dart`, `lib/constants/colors.dart`)
- **Environment config** (`.env`)
- **CI pipeline** (`.gitlab-ci.yml`)

## Key Conventions

- Locale: French (`fr_FR`), localization via Flutter's built-in l10n (`flutter_localizations` + ARB files in `lib/l10n/`). Generated class: `AppLocalizations`, accessible via `AppLocalizations.of(context)`. **All user-facing strings must go through ARB files** (never hardcode strings in widgets). Add keys to all existing ARB files (`app_fr.arb`, etc.), then run `fvm flutter gen-l10n`.
- **French address form: always tutoiement (`tu` / `ton` / `tes`), never vouvoiement.** Applies to every user-facing string in `app_fr.arb`. If a Figma screen shows `vous` / `votre` / `vos`, convert it to tutoiement : the app is consistent across all screens.
- Linting: `flutter_lints` level 6 (see `analysis_options.yaml`)
- Error tracking: Sentry in release mode
- Pre-commit hook (via lefthook): auto-formats staged `.dart` files with `fvm dart format`
- Pre-push hooks (via lefthook): runs tests, format check, analyze, and gitleaks secret detection
- CI: GitLab CI with parallel jobs for gitleaks, osv-scan (CVE audit of `pubspec.lock`), analyze (+ format check), and test with coverage
