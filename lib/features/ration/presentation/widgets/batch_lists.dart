import 'package:flutter/material.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../utils/grams.dart';
import '../../application/batch_plan.dart';
import 'gram_figure.dart';
import 'weight_row.dart';

class BatchToCookList extends StatelessWidget {
  const BatchToCookList({super.key, required this.plan});

  final BatchPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.batchToCookTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        gapH8,
        for (final item in plan.toCook)
          WeightRow(
            name: item.food.name,
            hint: item.changesWeightWhenCooked
                ? l10n.batchCookedHint(formatGrams(item.cookedGrams))
                : null,
            grams: item.rawGrams,
          ),
      ],
    );
  }
}

class BatchPerBoxList extends StatelessWidget {
  const BatchPerBoxList({super.key, required this.plan});

  final BatchPlan plan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BoxTotal(boxCount: plan.days, grams: plan.boxGrams),
        gapH16,
        Text(
          AppLocalizations.of(context)!.batchPerBoxCookedLabel,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        for (final item in plan.perBox)
          WeightRow(name: item.food.name, grams: item.cookedGrams),
        gapH12,
        Text(
          AppLocalizations.of(context)!.batchPerBoxNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _BoxTotal extends StatelessWidget {
  const _BoxTotal({required this.boxCount, required this.grams});

  final int boxCount;
  final double grams;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sizes.p24,
        vertical: Sizes.p20,
      ),
      decoration: BoxDecoration(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(Sizes.p24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.batchBoxTotal(boxCount),
              style: textTheme.bodyMedium!.copyWith(
                color: context.palette.onGroundSecondary,
              ),
            ),
          ),
          GramFigure(grams: grams, style: textTheme.displayMedium),
        ],
      ),
    );
  }
}
