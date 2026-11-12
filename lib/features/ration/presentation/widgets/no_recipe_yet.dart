import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';
import '../../../dogs/application/dogs_controller.dart';
import '../../application/feeding_setup_controller.dart';
import '../../application/ration_settings_controller.dart';
import '../purchase_labels.dart';

/// Stands in for a ration tab while the active dog has no recipe.
class NoRecipeYet extends ConsumerWidget {
  const NoRecipeYet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final dog = ref.watch(activeDogProvider);
    final settings = ref.watch(rationSettingsControllerProvider);
    final kibble = ref.watch(feedingSetupControllerProvider)?.kibble;
    if (dog == null) return const SizedBox.shrink();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: kDefaultPaddingAll,
          children: [
            Text(l10n.noRecipeTitle(dog.name), style: textTheme.headlineLarge),
            gapH16,
            Text(
              l10n.noRecipeTarget(
                l10n.kcalWithUnit(formatGrams(settings.dailyEnergyTarget)),
              ),
              style: textTheme.bodyLarge,
            ),
            if (kibble != null)
              Text(
                l10n.noRecipeKibble(
                  '${kibble.name}, ${weightLabel(l10n, settings.kibbleGramsPerDay)}',
                ),
                style: textTheme.bodyLarge,
              ),
            gapH8,
            Text(
              l10n.noRecipeExplanation,
              style: textTheme.bodyMedium!.copyWith(
                color: context.palette.onGroundSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
