import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/widgets/number_edit_sheet.dart';
import '../../../../common/widgets/segmented_pills.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';
import '../../application/daily_ration_provider.dart';
import '../../application/meal_bowl.dart';
import '../../application/meals_per_day_provider.dart';
import '../../application/ration_settings_controller.dart';
import '../../data/feeding_repository.dart';
import '../../domain/food.dart';
import '../purchase_labels.dart';
import 'recipe_sheet.dart';

/// The settings that change the daily ration.
class RationSettingsSection extends ConsumerWidget {
  const RationSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(rationSettingsControllerProvider);
    final controller = ref.read(rationSettingsControllerProvider.notifier);
    final ration = ref.watch(dailyRationProvider);
    final kibble = ration.kibble!;
    final recipe = ref.watch(feedingRepositoryProvider).vetRecipe;
    final supplement = recipe.supplement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.settingsRationTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        gapH8,
        _SettingsCard(
          children: [
            _SettingRow(
              label: l10n.settingsTarget,
              value: l10n.kcalWithUnit(formatGrams(settings.dailyEnergyTarget)),
              onTap: () => showNumberEditSheet(
                context,
                NumberSetting(
                  label: l10n.settingsTarget,
                  unit: l10n.kcalUnit,
                  initialValue: settings.dailyEnergyTarget,
                  validate: (target) => target > kibble.energy
                      ? null
                      : l10n.settingsTargetTooLow(
                          l10n.kcalWithUnit(formatGrams(kibble.energy)),
                        ),
                ),
                (target) => controller.save(
                  settings.copyWith(dailyEnergyTarget: target),
                ),
              ),
            ),
            _SettingRow(
              label: l10n.settingsKibble,
              value: weightLabel(l10n, settings.kibbleGramsPerDay),
              onTap: () => _editKibble(context, ref, kibble.food),
            ),
            _SettingRow(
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
        const _MealsPerDay(),
        gapH24,
        _SettingsCard(
          children: [
            _SettingRow(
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
  const _MealsPerDay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final bowl = MealBowl.of(ref.watch(dailyRationProvider));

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

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: palette.raised,
      borderRadius: BorderRadius.circular(Sizes.p24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Divider(
                height: Sizes.p1,
                indent: Sizes.p20,
                endIndent: Sizes.p20,
                color: palette.hairline,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.onTap,
    this.value,
    this.hint,
  });

  final String label;
  final String? value;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final value = this.value;
    final hint = this.hint;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Sizes.p20,
          vertical: Sizes.p16,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: textTheme.bodyLarge),
                  if (hint != null) Text(hint, style: textTheme.bodySmall),
                ],
              ),
            ),
            if (value != null) ...[
              gapW12,
              Text(value, style: textTheme.titleMedium),
            ],
            gapW8,
            Icon(
              Icons.chevron_right_rounded,
              color: context.palette.onGroundTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
