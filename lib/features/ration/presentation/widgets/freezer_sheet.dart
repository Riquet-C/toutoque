import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/widgets/count_stepper.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/pantry_controller.dart';

/// Sets how many daily boxes are in the freezer.
class FreezerSheet extends HookConsumerWidget {
  const FreezerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final boxes = useState(ref.read(pantryControllerProvider).freezerBoxes);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kDefaultPadding,
        0,
        kDefaultPadding,
        kDefaultPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.freezerSheetTitle,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          gapH16,
          CountStepper(
            count: boxes.value,
            caption: l10n.freezerBoxesUnit(boxes.value),
            onChanged: (count) => boxes.value = count,
          ),
          gapH16,
          FilledButton(
            onPressed: () async {
              await ref
                  .read(pantryControllerProvider.notifier)
                  .setFreezerBoxes(boxes.value);
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(l10n.restockSave),
          ),
        ],
      ),
    );
  }
}

Future<void> showFreezerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: context.palette.ground,
    builder: (_) => const FreezerSheet(),
  );
}
