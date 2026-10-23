import 'package:flutter/material.dart';

import '../../../../constants/app_sizes.dart';
import '../../../../constants/colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/meal_bowl.dart';
import 'gram_figure.dart';

/// Thick like the dark rim of an enamel bowl: the one bold mark of the app,
/// kept for the meal being served.
const _bowlRimWidth = 3.0;

class MealBowlCard extends StatelessWidget {
  const MealBowlCard({super.key, required this.bowl});

  final MealBowl bowl;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context)!;
    final kibble = bowl.kibble;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        Sizes.p24,
        Sizes.p24,
        Sizes.p24,
        Sizes.p16,
      ),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(Sizes.p32),
        border: Border.all(color: palette.bowlRim, width: _bowlRimWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BowlTotal(grams: bowl.totalGrams),
          _BowlRow(
            name: l10n.bowlHomemade,
            hint: _foodList(bowl),
            grams: bowl.homemadeGrams,
          ),
          if (kibble != null) _BowlItemRow(item: kibble),
          _AfterCookingNote(text: l10n.bowlAfterCooking),
          for (final item in bowl.addedAfterCooking) _BowlItemRow(item: item),
        ],
      ),
    );
  }

  /// "Dinde, riz, haricots verts": a list read as a sentence.
  static String _foodList(MealBowl bowl) {
    final names = bowl.homemadeFoods.map((food) => food.name).toList();
    return [
      names.first,
      for (final name in names.skip(1)) name.toLowerCase(),
    ].join(', ');
  }
}

class _BowlTotal extends StatelessWidget {
  const _BowlTotal({required this.grams});

  final double grams;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.only(bottom: Sizes.p12),
      margin: const EdgeInsets.only(bottom: Sizes.p4),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.hairline, width: Sizes.p1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.bowlTitle,
              style: textTheme.bodyMedium!.copyWith(
                color: palette.onGroundSecondary,
              ),
            ),
          ),
          GramFigure(grams: grams, style: textTheme.displayMedium),
        ],
      ),
    );
  }
}

class _BowlItemRow extends StatelessWidget {
  const _BowlItemRow({required this.item});

  final BowlItem item;

  @override
  Widget build(BuildContext context) {
    return _BowlRow(
      name: item.food.name,
      grams: item.grams,
      decimals: item.food.category.weighingDecimals,
    );
  }
}

class _BowlRow extends StatelessWidget {
  const _BowlRow({
    required this.name,
    required this.grams,
    this.hint,
    this.decimals = 0,
  });

  final String name;
  final String? hint;
  final double grams;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hint = this.hint;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sizes.p4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: textTheme.bodyLarge),
                if (hint != null) Text(hint, style: textTheme.bodySmall),
              ],
            ),
          ),
          GramFigure(
            grams: grams,
            decimals: decimals,
            style: textTheme.displaySmall,
          ),
        ],
      ),
    );
  }
}

class _AfterCookingNote extends StatelessWidget {
  const _AfterCookingNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      margin: const EdgeInsets.only(top: Sizes.p4),
      padding: const EdgeInsets.only(top: Sizes.p12, bottom: Sizes.p4),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: palette.hairline, width: Sizes.p1),
        ),
      ),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
