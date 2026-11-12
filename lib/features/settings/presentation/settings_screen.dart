import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/app_sizes.dart';
import '../../../l10n/app_localizations.dart';
import '../../config/presentation/version.dart';
import '../../dogs/presentation/widgets/dog_section.dart';
import '../../ration/application/daily_ration_provider.dart';
import '../../ration/application/feeding_setup_controller.dart';
import '../../ration/presentation/widgets/ration_settings_section.dart';
import '../../ration/presentation/widgets/simple_ration_settings_section.dart';
import 'widgets/appearance_section.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ration = ref.watch(dailyRationProvider);
    final recipe = ref.watch(activeVetRecipeProvider);
    final feedingSetup = ref.watch(feedingSetupControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: kDefaultPaddingAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppLocalizations.of(context)!.settingsTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              gapH16,
              const DogSection(),
              if (ration != null && recipe != null) ...[
                gapH36,
                RationSettingsSection(ration: ration, recipe: recipe),
              ] else if (feedingSetup != null) ...[
                gapH36,
                SimpleRationSettingsSection(feedingSetup: feedingSetup),
              ],
              gapH36,
              const AppearanceSection(),
              gapH20,
              const VersionWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
