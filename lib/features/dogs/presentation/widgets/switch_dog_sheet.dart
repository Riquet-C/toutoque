import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/widgets/choice_list.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/dogs_controller.dart';

class _SwitchDogSheet extends ConsumerWidget {
  const _SwitchDogSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dogs = ref.watch(dogsControllerProvider);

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
            AppLocalizations.of(context)!.switchDogTitle,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          gapH16,
          ChoiceList<String>(
            choices: [
              for (final dog in dogs.all)
                Choice(value: dog.id, label: dog.name),
            ],
            selected: dogs.activeId,
            onSelected: (dogId) async {
              await ref.read(dogsControllerProvider.notifier).activate(dogId);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

Future<void> showSwitchDogSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: context.palette.ground,
    builder: (_) => const _SwitchDogSheet(),
  );
}
