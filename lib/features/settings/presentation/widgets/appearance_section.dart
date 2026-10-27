import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/application/theme_mode_provider.dart';
import '../../../../common/widgets/segmented_pills.dart';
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
        SegmentedPills<ThemeMode>(
          segments: [
            PillSegment(
              value: ThemeMode.system,
              label: l10n.settingsThemeSystem,
            ),
            PillSegment(value: ThemeMode.light, label: l10n.settingsThemeLight),
            PillSegment(value: ThemeMode.dark, label: l10n.settingsThemeDark),
          ],
          selected: selected,
          onSelected: ref.read(appThemeModeProvider.notifier).setMode,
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
