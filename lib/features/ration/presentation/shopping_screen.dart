import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../common/providers/clock.dart';
import '../../../common/widgets/count_stepper.dart';
import '../../../constants/app_sizes.dart';
import '../../../constants/colors.dart';
import '../../../l10n/app_localizations.dart';
import '../application/daily_ration_provider.dart';
import '../application/pantry_controller.dart';
import '../application/shopping_days_provider.dart';
import '../domain/shopping_list.dart';
import 'widgets/freezer_sheet.dart';
import 'widgets/no_recipe_yet.dart';
import 'widgets/restock_sheet.dart';
import 'widgets/shopping_row.dart';

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final list = ref.watch(shoppingListProvider);
    if (list == null) return const NoRecipeYet();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: kDefaultPaddingAll,
          children: [
            Text(
              l10n.shoppingTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            gapH16,
            if (ref.watch(activeRationProvider)!.homemadeLines.isNotEmpty) ...[
              const _FreezerCard(),
              gapH24,
            ],
            const _ShoppingDays(),
            gapH24,
            _ShoppingSection(
              title: l10n.shoppingToBuyTitle,
              items: list.toBuy,
              emptyText: l10n.shoppingNothingToBuy,
            ),
            if (list.inStock.isNotEmpty) ...[
              gapH24,
              _ShoppingSection(
                title: l10n.shoppingInStockTitle,
                items: list.inStock,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FreezerCard extends ConsumerWidget {
  const _FreezerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final boxes = ref.watch(pantryControllerProvider).freezerBoxes;
    final lastDay = ref.watch(clockProvider)().add(Duration(days: boxes - 1));
    final coverage = boxes == 0
        ? l10n.freezerEmpty
        : l10n.freezerUntil(DateFormat('EEEE d MMMM', 'fr_FR').format(lastDay));

    return Material(
      color: palette.raised,
      borderRadius: BorderRadius.circular(Sizes.p24),
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.p24),
        onTap: () => showFreezerSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Sizes.p24,
            vertical: Sizes.p20,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.freezerTitle, style: textTheme.titleMedium),
                    Text(
                      coverage,
                      style: textTheme.bodyMedium!.copyWith(
                        color: palette.onGroundSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text('$boxes', style: textTheme.displayMedium),
              Text(
                ' ${l10n.freezerBoxesUnit(boxes)}',
                style: textTheme.labelMedium,
              ),
              gapW8,
              Icon(
                Icons.chevron_right_rounded,
                color: palette.onGroundTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShoppingDays extends ConsumerWidget {
  const _ShoppingDays();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final days = ref.watch(shoppingDaysProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.shoppingDaysTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        gapH8,
        CountStepper(
          count: days,
          min: 1,
          caption: l10n.shoppingDaysUnit(days),
          onChanged: ref.read(shoppingDaysProvider.notifier).set,
        ),
      ],
    );
  }
}

class _ShoppingSection extends StatelessWidget {
  const _ShoppingSection({
    required this.title,
    required this.items,
    this.emptyText,
  });

  final String title;
  final List<ShoppingItem> items;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final emptyText = this.emptyText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: textTheme.headlineSmall),
        if (items.isEmpty && emptyText != null)
          Padding(
            padding: const EdgeInsets.only(top: Sizes.p8),
            child: Text(emptyText, style: textTheme.bodyMedium),
          ),
        for (final (index, item) in items.indexed) ...[
          if (index > 0)
            Divider(height: Sizes.p1, color: context.palette.hairline),
          ShoppingRow(item: item, onTap: () => showRestockSheet(context, item)),
        ],
      ],
    );
  }
}
