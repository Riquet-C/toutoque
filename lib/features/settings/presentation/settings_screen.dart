import 'package:flutter/material.dart';

import '../../../constants/app_sizes.dart';
import '../../../l10n/app_localizations.dart';
import '../../config/presentation/version.dart';
import '../../ration/presentation/widgets/ration_settings_section.dart';
import 'widgets/appearance_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              const RationSettingsSection(),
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
