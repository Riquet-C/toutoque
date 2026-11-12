import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/providers/clock.dart';
import '../../../../common/widgets/alert_dialogs.dart';
import '../../../../common/widgets/settings_card.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/app_router.dart';
import '../../../../utils/grams.dart';
import '../../application/dogs_controller.dart';
import '../../domain/dog.dart';
import 'switch_dog_sheet.dart';

/// The active dog's profile, and the way to another dog.
class DogSection extends ConsumerWidget {
  const DogSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dogs = ref.watch(dogsControllerProvider);
    final dog = dogs.active;
    if (dog == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.settingsDogTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        gapH8,
        SettingsCard(
          children: [
            SettingRow(
              label: dog.name,
              hint: _summary(l10n, dog, ref.watch(clockProvider)()),
              onTap: () => context.pushNamed(AppRoute.dogEdit.name),
            ),
            if (dogs.all.length > 1)
              SettingRow(
                label: l10n.settingsSwitchDog,
                onTap: () => showSwitchDogSheet(context),
              ),
            SettingRow(
              label: l10n.settingsAddDog,
              onTap: () => context.pushNamed(AppRoute.dogCreation.name),
            ),
          ],
        ),
        _DeleteDogButton(dog: dog),
      ],
    );
  }

  String _summary(AppLocalizations l10n, Dog dog, DateTime today) =>
      l10n.settingsDogSummary(
        l10n.dogAge(dog.ageInYears(today)),
        l10n.kgWithUnit(formatKilograms(dog.currentWeightKg)),
        l10n.kgWithUnit(formatKilograms(dog.idealWeightKg)),
      );
}

class _DeleteDogButton extends ConsumerWidget {
  const _DeleteDogButton({required this.dog});

  final Dog dog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        style: TextButton.styleFrom(foregroundColor: errorRed),
        onPressed: () => _confirmAndDelete(context, ref),
        child: Text(l10n.settingsDeleteDog(dog.name)),
      ),
    );
  }

  /// Without any dog left, the app starts over with the creation steps.
  Future<void> _confirmAndDelete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAlertDialog(
      context: context,
      title: l10n.deleteDogTitle(dog.name),
      content: l10n.deleteDogContent,
      cancelActionText: l10n.cancel,
      defaultActionText: l10n.deleteDogConfirm,
    );
    if (confirmed != true || !context.mounted) return;

    // This button disappears with the last dog: keep the router beforehand.
    final router = GoRouter.of(context);
    final hasDogsLeft = await ref
        .read(dogsControllerProvider.notifier)
        .delete(dog.id);
    if (!hasDogsLeft) router.goNamed(AppRoute.dogCreation.name);
  }
}
