import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../common/widgets/count_stepper.dart';
import '../../../../common/widgets/number_field.dart';
import '../../../../common/widgets/segmented_pills.dart';
import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/pantry_controller.dart';
import '../../domain/shopping_list.dart';
import '../purchase_labels.dart';

enum _RestockMode { bought, correct }

Future<void> showRestockSheet(BuildContext context, ShoppingItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.palette.ground,
    builder: (_) => RestockSheet(item: item),
  );
}

/// Records a purchase of one food, or corrects what is left of it.
class RestockSheet extends HookConsumerWidget {
  const RestockSheet({super.key, required this.item});

  final ShoppingItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final food = item.food;
    final pantry = ref.read(pantryControllerProvider.notifier);
    final currentGrams = pantry.currentGrams(food);
    final mode = useState(_RestockMode.bought);

    Future<void> saveAndClose(Future<void> Function() save) async {
      await save();
      if (context.mounted) Navigator.of(context).pop();
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        kDefaultPadding,
        0,
        kDefaultPadding,
        kDefaultPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(food.name, style: textTheme.headlineLarge),
          Text(
            l10n.restockLeft(weightLabel(l10n, currentGrams)),
            style: textTheme.bodyMedium!.copyWith(
              color: context.palette.onGroundSecondary,
            ),
          ),
          gapH16,
          SegmentedPills<_RestockMode>(
            segments: [
              PillSegment(
                value: _RestockMode.bought,
                label: l10n.restockBoughtTab,
              ),
              PillSegment(
                value: _RestockMode.correct,
                label: l10n.restockCorrectTab,
              ),
            ],
            selected: mode.value,
            onSelected: (selected) => mode.value = selected,
          ),
          gapH16,
          switch (mode.value) {
            _RestockMode.bought => _BoughtForm(
              item: item,
              onAdd: (grams) =>
                  saveAndClose(() => pantry.restock(food, addedGrams: grams)),
            ),
            _RestockMode.correct => _CorrectForm(
              currentGrams: currentGrams,
              onSave: (grams) =>
                  saveAndClose(() => pantry.setStock(food, grams: grams)),
            ),
          },
        ],
      ),
    );
  }
}

class _BoughtForm extends HookWidget {
  const _BoughtForm({required this.item, required this.onAdd});

  final ShoppingItem item;
  final ValueChanged<double> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final package = item.food.package;
    final byWeight = useState(package == null);
    final packages = useState(max(1, item.packagesToBuy ?? 1));
    final grams = useState<double?>(null);
    final addedGrams = byWeight.value || package == null
        ? grams.value
        : packages.value * package.grams;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (byWeight.value || package == null)
          NumberField(
            label: l10n.restockWeightLabel,
            unit: l10n.gramsUnit,
            onChanged: (value) => grams.value = value,
          )
        else
          CountStepper(
            count: packages.value,
            min: 1,
            caption: packageUnitLabel(l10n, package, packages.value),
            onChanged: (count) => packages.value = count,
          ),
        if (package != null)
          TextButton(
            onPressed: () => byWeight.value = !byWeight.value,
            child: Text(
              byWeight.value ? l10n.restockByPackages : l10n.restockByWeight,
            ),
          ),
        gapH8,
        FilledButton(
          onPressed: addedGrams == null || addedGrams <= 0
              ? null
              : () => onAdd(addedGrams),
          child: Text(l10n.restockAdd),
        ),
      ],
    );
  }
}

class _CorrectForm extends HookWidget {
  const _CorrectForm({required this.currentGrams, required this.onSave});

  final double currentGrams;
  final ValueChanged<double> onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grams = useState<double?>(currentGrams.roundToDouble());
    final value = grams.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumberField(
          label: l10n.restockCorrectLabel,
          unit: l10n.gramsUnit,
          initialValue: currentGrams,
          onChanged: (typed) => grams.value = typed,
        ),
        gapH16,
        FilledButton(
          onPressed: value == null ? null : () => onSave(value),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
