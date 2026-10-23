import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/application/theme_mode_provider.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Lets the user pick the colour scheme.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final selected = ref.watch(appThemeModeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Sizes.p8,
      children: [
        Text(
          l10n.settingsAppearanceSectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.settingsThemeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.settingsThemeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(l10n.settingsThemeDark),
              ),
            ],
            selected: {selected},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => ref
                .read(appThemeModeProvider.notifier)
                .setMode(selection.first),
          ),
        ),
        Text(
          l10n.settingsThemeHint,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: context.palette.onGroundTertiary,
          ),
        ),
      ],
    );
  }
}
