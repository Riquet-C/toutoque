import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/widgets/number_edit_sheet.dart';
import '../../../../common/widgets/segmented_pills.dart';
import '../../../../common/widgets/settings_card.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';
import '../../application/meals_per_day_provider.dart';
import '../../application/ration_settings_controller.dart';
import '../../domain/feeding_setup.dart';
import '../../domain/food.dart';
import '../purchase_labels.dart';
import 'feeding_row.dart';

/// The ration settings of a dog without a vet recipe in the app: its target,
/// the kibble next to a homemade ration, and the number of meals.
class SimpleRationSettingsSection extends ConsumerWidget {
  const SimpleRationSettingsSection({super.key, required this.feedingSetup});

  final FeedingSetup feedingSetup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final settings = ref.watch(rationSettingsControllerProvider);
    final kibble = feedingSetup.kibble;
    final isMixed = feedingSetup.style == FeedingStyle.homemadeWithKibble;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.settingsRationTitle, style: textTheme.headlineSmall),
        gapH8,
        SettingsCard(
          children: [
            const FeedingRow(),
            SettingRow(
              label: l10n.settingsTarget,
              value: l10n.kcalWithUnit(formatGrams(settings.dailyEnergyTarget)),
              onTap: () => _editTarget(context, ref, isMixed ? kibble : null),
            ),
            if (isMixed && kibble != null)
              SettingRow(
                label: l10n.settingsKibble,
                hint: kibble.name,
                value: weightLabel(l10n, settings.kibbleGramsPerDay),
                onTap: () => _editKibble(context, ref, kibble),
              ),
          ],
        ),
        gapH24,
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
      ],
    );
  }

  /// With kibble next to a homemade ration, the target must stay above it.
  void _editTarget(BuildContext context, WidgetRef ref, Food? mixedKibble) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(rationSettingsControllerProvider);
    final kibbleEnergy =
        mixedKibble?.energyOf(settings.kibbleGramsPerDay, WeightBasis.raw) ?? 0;

    showNumberEditSheet(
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
      (target) => ref
          .read(rationSettingsControllerProvider.notifier)
          .save(settings.copyWith(dailyEnergyTarget: target)),
    );
  }

  void _editKibble(BuildContext context, WidgetRef ref, Food kibble) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(rationSettingsControllerProvider);
    final maxKibbleGrams = kibble.rawGramsFor(settings.dailyEnergyTarget);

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
