import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/widgets/number_edit_sheet.dart';
import '../../../../common/widgets/segmented_pills.dart';
import '../../../../common/widgets/settings_card.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';
import '../../application/meal_bowl.dart';
import '../../application/meals_per_day_provider.dart';
import '../../application/ration_settings_controller.dart';
import '../../domain/daily_ration.dart';
import '../../domain/food.dart';
import '../../domain/vet_recipe.dart';
import '../purchase_labels.dart';
import 'feeding_row.dart';
import 'recipe_sheet.dart';

/// The settings that change the daily ration.
class RationSettingsSection extends ConsumerWidget {
  const RationSettingsSection({
    super.key,
    required this.ration,
    required this.recipe,
  });

  final DailyRation ration;
  final VetRecipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(rationSettingsControllerProvider);
    final controller = ref.read(rationSettingsControllerProvider.notifier);
    final kibble = ration.kibble;
    final kibbleEnergy = kibble?.energy ?? 0;
    final supplement = recipe.supplement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.settingsRationTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        gapH8,
        SettingsCard(
          children: [
            const FeedingRow(),
            SettingRow(
              label: l10n.settingsTarget,
              value: l10n.kcalWithUnit(formatGrams(settings.dailyEnergyTarget)),
              onTap: () => showNumberEditSheet(
                context,
                NumberSetting(
                  label: l10n.settingsTarget,
                  unit: l10n.kcalUnit,
                  initialValue: settings.dailyEnergyTarget,
                  validate: (target) => target > kibbleEnergy
                      ? null
                      : l10n.settingsTargetTooLow(
                          l10n.kcalWithUnit(formatGrams(kibbleEnergy)),
                        ),
                ),
                (target) => controller.save(
                  settings.copyWith(dailyEnergyTarget: target),
                ),
              ),
            ),
            if (kibble != null)
              SettingRow(
                label: l10n.settingsKibble,
                value: weightLabel(l10n, settings.kibbleGramsPerDay),
                onTap: () => _editKibble(context, ref, kibble.food),
              ),
            SettingRow(
              label: l10n.settingsSupplement(supplement.food.name),
              hint: l10n.settingsSupplementHint(
                weightLabel(l10n, supplement.grams),
              ),
              value: l10n.gramsWithUnit(
                formatGrams(settings.supplementGrams, decimals: 1),
              ),
              onTap: () => showNumberEditSheet(
                context,
                NumberSetting(
                  label: l10n.settingsSupplement(supplement.food.name),
                  unit: l10n.gramsUnit,
                  initialValue: settings.supplementGrams,
                ),
                (grams) =>
                    controller.save(settings.copyWith(supplementGrams: grams)),
              ),
            ),
          ],
        ),
        gapH24,
        _MealsPerDay(bowl: MealBowl.of(ration)),
        gapH24,
        SettingsCard(
          children: [
            SettingRow(
              label: l10n.settingsSeeRecipe,
              hint: l10n.settingsSeeRecipeHint,
              onTap: () => showRecipeSheet(context),
            ),
          ],
        ),
      ],
    );
  }

  void _editKibble(BuildContext context, WidgetRef ref, Food kibbleFood) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(rationSettingsControllerProvider);
    final maxKibbleGrams = kibbleFood.rawGramsFor(settings.dailyEnergyTarget);

    showNumberEditSheet(
      context,
      NumberSetting(
        label: l10n.settingsKibble,
        unit: l10n.gramsUnit,
        initialValue: settings.kibbleGramsPerDay,
        validate: (grams) => grams < maxKibbleGrams
            ? null
            : l10n.settingsKibbleTooHigh(
                weightLabel(l10n, maxKibbleGrams.floorToDouble()),
              ),
      ),
      (grams) => ref
          .read(rationSettingsControllerProvider.notifier)
          .save(settings.copyWith(kibbleGramsPerDay: grams)),
    );
  }
}

class _MealsPerDay extends ConsumerWidget {
  const _MealsPerDay({required this.bowl});

  final MealBowl bowl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.settingsMealsPerDay, style: textTheme.headlineSmall),
        gapH8,
        SegmentedPills<int>(
          segments: [
            for (final count in mealsPerDayChoices)
              PillSegment(value: count, label: '$count'),
          ],
          selected: ref.watch(mealsPerDayProvider),
          onSelected: ref.read(mealsPerDayProvider.notifier).set,
        ),
        gapH8,
        Text(
          l10n.settingsMealsPerDayHint(weightLabel(l10n, bowl.totalGrams)),
          style: textTheme.bodySmall,
        ),
      ],
    );
  }
}
