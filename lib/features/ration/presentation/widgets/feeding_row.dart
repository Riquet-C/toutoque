import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/widgets/settings_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/feeding_setup_controller.dart';
import 'feeding_edit_sheet.dart';
import 'feeding_fields.dart';

/// The kind of ration and its kibble, opening their editor.
class FeedingRow extends ConsumerWidget {
  const FeedingRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final setup = ref.watch(feedingSetupControllerProvider);
    if (setup == null) return const SizedBox.shrink();

    return SettingRow(
      label: l10n.settingsFeeding,
      hint: [setup.style.label(l10n), ?setup.kibble?.name].join(' · '),
      onTap: () => showFeedingEditSheet(context),
    );
  }
}
