import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';
import '../../../dogs/application/dogs_controller.dart';
import '../../application/daily_ration_provider.dart';
import '../../application/ration_settings_controller.dart';
import '../../data/feeding_repository.dart';
import '../../domain/daily_ration.dart';
import '../../domain/food.dart';
import '../../domain/vet_recipe.dart';
import 'weight_row.dart';

const _sheetHeightFactor = 0.9;
const _percent = 100;

Future<void> showRecipeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: context.palette.ground,
    builder: (_) => const FractionallySizedBox(
      heightFactor: _sheetHeightFactor,
      child: RecipeSheet(),
    ),
  );
}

/// The vet's prescription as written, and what the app does with it.
class RecipeSheet extends ConsumerWidget {
  const RecipeSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final recipe = ref.watch(activeVetRecipeProvider)!;
    final ration = ref.watch(dailyRationProvider)!;
    final instructions = ref
        .watch(feedingRepositoryProvider)
        .instructionsFor(ref.watch(activeDogIdProvider)!);
    final supplementGrams = ref
        .watch(rationSettingsControllerProvider)
        .supplementGrams;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        kDefaultPadding,
        0,
        kDefaultPadding,
        kDefaultPadding,
      ),
      children: [
        Text(l10n.recipeTitle, style: textTheme.headlineLarge),
        Text(
          l10n.recipeSubtitle(recipe.name),
          style: textTheme.bodyMedium!.copyWith(
            color: context.palette.onGroundSecondary,
          ),
        ),
        gapH24,
        _PrescribedList(recipe: recipe, supplementGrams: supplementGrams),
        gapH24,
        _DailySupplementList(ration: ration),
        gapH24,
        _Section(
          title: l10n.recipeInstructionsTitle,
          children: [
            for (final instruction in instructions)
              Text(instruction, style: textTheme.bodyMedium),
          ],
        ),
        gapH24,
        _AppExplanation(recipe: recipe, ration: ration),
      ],
    );
  }
}

class _PrescribedList extends StatelessWidget {
  const _PrescribedList({required this.recipe, required this.supplementGrams});

  final VetRecipe recipe;
  final double supplementGrams;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final supplement = recipe.supplement;

    String weightBasis(Portion portion) => switch (portion.basis) {
      WeightBasis.cooked => l10n.recipeCookedWeight,
      WeightBasis.raw => l10n.recipeRawWeight,
    };

    return _Section(
      title: l10n.recipePrescribedTitle,
      children: [
        for (final portion in [recipe.meat, recipe.starch, recipe.vegetable])
          WeightRow(
            name: portion.food.name,
            hint: weightBasis(portion),
            grams: portion.grams,
          ),
        for (final oil in recipe.oils)
          WeightRow(name: oil.food.name, grams: oil.grams),
        WeightRow(
          name: supplement.food.name,
          hint: supplementGrams == supplement.grams
              ? null
              : l10n.recipeYourDose(
                  l10n.gramsWithUnit(formatGrams(supplementGrams, decimals: 1)),
                ),
          grams: supplement.grams,
        ),
      ],
    );
  }
}

class _DailySupplementList extends StatelessWidget {
  const _DailySupplementList({required this.ration});

  final DailyRation ration;

  @override
  Widget build(BuildContext context) {
    if (ration.fixedDoseSupplements.isEmpty) return const SizedBox.shrink();

    return _Section(
      title: AppLocalizations.of(context)!.recipeDailyTitle,
      children: [
        for (final line in ration.fixedDoseSupplements)
          WeightRow(
            name: line.food.name,
            grams: line.rawGrams,
            decimals: line.rawGrams % 1 == 0
                ? 0
                : line.food.category.weighingDecimals,
          ),
      ],
    );
  }
}

class _AppExplanation extends StatelessWidget {
  const _AppExplanation({required this.recipe, required this.ration});

  final VetRecipe recipe;
  final DailyRation ration;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    String kcal(double energy) => l10n.kcalWithUnit(formatGrams(energy));
    int percentOf(double share) => (share * _percent).round();
    final kibbleEnergy = ration.kibble?.energy ?? 0;
    final target = ration.totalEnergy;

    return _Section(
      title: l10n.recipeAppTitle,
      children: [
        Text(
          l10n.recipeAppEnergy(
            kcal(recipe.totalEnergy),
            kcal(recipe.foodsEnergy),
            kcal(recipe.oilsEnergy),
          ),
          style: textTheme.bodyMedium,
        ),
        Text(
          l10n.recipeAppScaling(
            kcal(target),
            kcal(kibbleEnergy),
            kcal(target - kibbleEnergy),
            percentOf(ration.scaleFactor),
          ),
          style: textTheme.bodyMedium,
        ),
        Text(
          l10n.recipeAppShares(
            percentOf(recipe.energyShareOf(recipe.meat)),
            percentOf(recipe.energyShareOf(recipe.starch)),
            percentOf(recipe.energyShareOf(recipe.vegetable)),
          ),
          style: textTheme.bodyMedium,
        ),
        Text(l10n.recipeAppSupplements, style: textTheme.bodyMedium),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Sizes.p8,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ...children,
      ],
    );
  }
}
