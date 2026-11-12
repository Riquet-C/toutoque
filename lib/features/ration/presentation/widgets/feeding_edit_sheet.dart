import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dogs/application/dogs_controller.dart';
import '../../application/feeding_draft.dart';
import '../../application/feeding_setup_controller.dart';
import '../../application/ration_settings_controller.dart';
import 'feeding_fields.dart';

/// Changes how the active dog is fed: from kibble to a homemade ration, or
/// another kibble.
class _FeedingEditSheet extends HookConsumerWidget {
  const _FeedingEditSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(rationSettingsControllerProvider);
    final feeding = useState(
      FeedingDraft.fromSetup(
        ref.read(feedingSetupControllerProvider)!,
        kibbleGramsPerDay: settings.kibbleGramsPerDay,
      ),
    );
    final target = settings.dailyEnergyTarget;
    final dogName = ref.watch(activeDogProvider)?.name ?? '';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        kDefaultPadding,
        0,
        kDefaultPadding,
        kDefaultPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Text(
            l10n.dogFeedingTitle(dogName),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          gapH16,
          FeedingFields(
            feeding: feeding.value,
            targetKcal: target,
            onChanged: (changed) => feeding.value = changed,
          ),
          gapH16,
          FilledButton(
            onPressed: feeding.value.isComplete(target)
                ? () async {
                    await ref
                        .read(feedingSetupControllerProvider.notifier)
                        .save(feeding.value);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                : null,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

Future<void> showFeedingEditSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: context.palette.ground,
    builder: (_) => const _FeedingEditSheet(),
  );
}
