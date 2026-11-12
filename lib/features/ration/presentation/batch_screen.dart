import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../common/utils/keyboard.dart';
import '../../../common/widgets/segmented_pills.dart';
import '../../../common/widgets/toast.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/grams.dart';
import '../../dogs/application/dogs_controller.dart';
import '../application/batch_plan.dart';
import '../application/chosen_meat_provider.dart';
import '../application/daily_ration_provider.dart';
import '../application/pantry_controller.dart';
import '../data/feeding_repository.dart';
import '../domain/daily_ration.dart';
import '../domain/food.dart';
import 'widgets/batch_lists.dart';
import 'widgets/no_recipe_yet.dart';

/// Fits five digits of the large figure style.
const _figureFieldWidth = 150.0;

enum _BatchView { toCook, perBox }

class BatchScreen extends ConsumerWidget {
  const BatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ration = ref.watch(dailyRationProvider);
    if (ration != null) return _BatchForRation(ration: ration);
    if (ref.watch(kibbleRationProvider) != null) return const _NothingToCook();
    return const NoRecipeYet();
  }
}

class _NothingToCook extends ConsumerWidget {
  const _NothingToCook();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dogName = ref.watch(activeDogProvider)?.name ?? '';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: kDefaultPaddingAll,
          children: [
            Text(
              l10n.batchTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            gapH16,
            Text(
              l10n.batchNothingToCook(dogName),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _BatchForRation extends HookWidget {
  const _BatchForRation({required this.ration});

  final DailyRation ration;

  @override
  Widget build(BuildContext context) {
    final rawMeatGrams = useState<double?>(null);
    final view = useState(_BatchView.toCook);
    final meatGrams = rawMeatGrams.value;
    final plan = meatGrams == null
        ? null
        : BatchPlan.of(ration, rawMeatGrams: meatGrams);
    final meatName = ration.meat.food.name.toLowerCase();
    final batchKey = (ration.meat.food.name, meatGrams);
    final recordedBatchKey = useState<(String, double?)?>(null);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: kDefaultPaddingAll,
          children: [
            Text(
              AppLocalizations.of(context)!.batchTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            gapH16,
            const _MeatPicker(),
            gapH12,
            _MeatField(onChanged: (grams) => rawMeatGrams.value = grams),
            gapH24,
            if (plan == null)
              const _EmptyHint()
            else if (!plan.coversOneDay)
              _NotEnoughMeat(plan: plan, meatName: meatName)
            else ...[
              _DaysSummary(plan: plan, meatName: meatName),
              gapH20,
              _BatchViewPicker(
                selected: view.value,
                onSelected: (selected) => view.value = selected,
              ),
              gapH20,
              switch (view.value) {
                _BatchView.toCook => BatchToCookList(plan: plan),
                _BatchView.perBox => BatchPerBoxList(plan: plan),
              },
              gapH24,
              _BatchPreparedButton(
                plan: plan,
                isRecorded: recordedBatchKey.value == batchKey,
                onRecording: () => recordedBatchKey.value = batchKey,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Styled like the daily box total: a card with a large figure on the right,
/// here the one the user types.
class _MeatField extends HookWidget {
  const _MeatField({required this.onChanged});

  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;
    final focusNode = useFocusNode();
    final hasFocus = useListenableSelector(focusNode, () => focusNode.hasFocus);
    final figureStyle = textTheme.displayMedium!;
    final fieldBorder = hasFocus
        ? theme.inputDecorationTheme.focusedBorder!
        : theme.inputDecorationTheme.enabledBorder!;

    return Material(
      color: palette.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.p24),
        side: fieldBorder.borderSide,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.p24),
        onTap: focusNode.requestFocus,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sizes.p24,
            vertical: Sizes.p20,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.batchMeatLabel,
                  style: textTheme.bodyMedium!.copyWith(
                    color: palette.onGroundSecondary,
                  ),
                ),
              ),
              gapW12,
              SizedBox(
                width: _figureFieldWidth,
                child: TextField(
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  onTapOutside: dismissKeyboard,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.end,
                  style: figureStyle,
                  decoration: InputDecoration.collapsed(
                    hintText: l10n.batchMeatHint,
                    hintStyle: figureStyle.copyWith(
                      color: palette.onGroundTertiary,
                    ),
                  ),
                  onChanged: (text) {
                    final grams = double.tryParse(text);
                    onChanged(grams == null || grams == 0 ? null : grams);
                  },
                ),
              ),
              Text('\u00A0${l10n.gramsUnit}', style: textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

/// The meat found at the shop sets the batch, then every day's ration.
class _MeatPicker extends ConsumerWidget {
  const _MeatPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meats = ref.watch(feedingRepositoryProvider).meats;

    return SegmentedPills<Food>(
      segments: [
        for (final meat in meats) PillSegment(value: meat, label: meat.name),
      ],
      selected: ref.watch(chosenMeatProvider),
      onSelected: ref.read(chosenMeatProvider.notifier).choose,
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(context)!.batchEmpty,
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: context.palette.onGroundSecondary,
      ),
    );
  }
}

class _NotEnoughMeat extends StatelessWidget {
  const _NotEnoughMeat({required this.plan, required this.meatName});

  final BatchPlan plan;
  final String meatName;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(
        context,
      )!.batchNotEnough(formatGrams(plan.dailyRawMeatGrams), meatName),
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}

class _DaysSummary extends StatelessWidget {
  const _DaysSummary({required this.plan, required this.meatName});

  final BatchPlan plan;
  final String meatName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('${plan.days}', style: textTheme.displayLarge),
        gapW12,
        Expanded(
          child: Text(
            [
              l10n.batchDaysLabel(plan.days),
              if (plan.leftoverRawMeatGrams > 0)
                l10n.batchLeftover(
                  formatGrams(plan.leftoverRawMeatGrams),
                  meatName,
                ),
            ].join('\n'),
            style: textTheme.bodyLarge!.copyWith(
              color: context.palette.onGroundSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Once tapped, stays off for this meat and weight, so the same batch cannot
/// fill the freezer twice.
class _BatchPreparedButton extends ConsumerWidget {
  const _BatchPreparedButton({
    required this.plan,
    required this.isRecorded,
    required this.onRecording,
  });

  final BatchPlan plan;
  final bool isRecorded;
  final VoidCallback onRecording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isRecorded)
          FilledButton.icon(
            onPressed: null,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.batchRecorded),
          )
        else
          FilledButton(
            onPressed: () async {
              onRecording();
              await ref
                  .read(pantryControllerProvider.notifier)
                  .recordBatchPrepared(plan);
              if (context.mounted) {
                showToast(context, title: l10n.batchPreparedToast(plan.days));
              }
            },
            child: Text(l10n.batchPrepared),
          ),
        gapH8,
        Text(
          isRecorded ? l10n.batchRecordedHint : l10n.batchPreparedHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _BatchViewPicker extends StatelessWidget {
  const _BatchViewPicker({required this.selected, required this.onSelected});

  final _BatchView selected;
  final ValueChanged<_BatchView> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SegmentedPills<_BatchView>(
      segments: [
        PillSegment(value: _BatchView.toCook, label: l10n.batchToCookTab),
        PillSegment(value: _BatchView.perBox, label: l10n.batchPerBoxTab),
      ],
      selected: selected,
      onSelected: onSelected,
    );
  }
}
