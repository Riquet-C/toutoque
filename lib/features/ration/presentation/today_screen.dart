import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../constants/app_sizes.dart';
import '../../../constants/colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/grams.dart';
import '../../dogs/application/dogs_controller.dart';
import '../application/daily_ration_provider.dart';
import '../application/meal_bowl.dart';
import '../application/served_meals_provider.dart';
import 'meal_slot.dart';
import 'widgets/meal_bowl_card.dart';
import 'widgets/meal_selector.dart';
import 'widgets/no_recipe_yet.dart';

const _mascotSize = Sizes.p64;

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ration = ref.watch(dailyRationProvider);
    final kibbleRation = ref.watch(kibbleRationProvider);
    final dog = ref.watch(activeDogProvider);
    if (dog == null) return const SizedBox.shrink();

    if (ration != null) {
      return _TodayRation(
        dogName: dog.name,
        mealsPerDay: ration.mealsPerDay,
        bowl: MealBowl.of(ration),
        dailySupplements: dailySupplementsOf(ration),
      );
    }
    if (kibbleRation != null) {
      return _TodayRation(
        dogName: dog.name,
        mealsPerDay: kibbleRation.mealsPerDay,
        bowl: MealBowl.ofKibble(kibbleRation),
        dailySupplements: const [],
      );
    }
    return const NoRecipeYet();
  }
}

class _TodayRation extends HookConsumerWidget {
  const _TodayRation({
    required this.dogName,
    required this.mealsPerDay,
    required this.bowl,
    required this.dailySupplements,
  });

  final String dogName;
  final int mealsPerDay;
  final MealBowl bowl;
  final List<BowlItem> dailySupplements;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servedIndexes = ref.watch(servedMealsProvider);
    final slots = MealSlot.forMealsPerDay(mealsPerDay);
    final pickedIndex = useState(_firstUnserved(slots, servedIndexes));
    final selectedIndex = min(pickedIndex.value, slots.length - 1);
    final allServed = servedIndexes.length >= slots.length;

    void serveSelectedMeal() {
      ref.read(servedMealsProvider.notifier).serve(selectedIndex);
      pickedIndex.value = _firstUnserved(slots, {
        ...servedIndexes,
        selectedIndex,
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: kDefaultPaddingAll,
                children: [
                  _Greeting(
                    title: slots[selectedIndex].title(
                      AppLocalizations.of(context)!,
                      dogName,
                    ),
                    mealNumber: selectedIndex + 1,
                    mealCount: slots.length,
                  ),
                  gapH16,
                  if (slots.length > 1) ...[
                    MealSelector(
                      slots: slots,
                      selectedIndex: selectedIndex,
                      servedIndexes: servedIndexes,
                      onSelected: (index) => pickedIndex.value = index,
                    ),
                    gapH16,
                  ],
                  MealBowlCard(bowl: bowl),
                  gapH16,
                  _DailySupplements(items: dailySupplements),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                kDefaultPadding,
                Sizes.p8,
                kDefaultPadding,
                Sizes.p8,
              ),
              child: _ServeButton(
                isDone: allServed || servedIndexes.contains(selectedIndex),
                allServed: allServed,
                onServe: serveSelectedMeal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static int _firstUnserved(List<MealSlot> slots, Set<int> servedIndexes) {
    for (var index = 0; index < slots.length; index++) {
      if (!servedIndexes.contains(index)) return index;
    }
    return slots.length - 1;
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.title,
    required this.mealNumber,
    required this.mealCount,
  });

  final String title;
  final int mealNumber;
  final int mealCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final date = DateFormat('EEEE d MMMM', 'fr_FR').format(DateTime.now());

    return Row(
      children: [
        const _MascotPlaceholder(),
        gapW16,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.headlineLarge),
              Text(
                l10n.todaySubtitle(mealNumber, mealCount, date),
                style: textTheme.bodyMedium!.copyWith(
                  color: context.palette.onGroundSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Holds the place of the animated Rive dog until its file is found.
class _MascotPlaceholder extends StatelessWidget {
  const _MascotPlaceholder();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ExcludeSemantics(
      child: Container(
        width: _mascotSize,
        height: _mascotSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.raised,
          border: Border.all(color: palette.hairline, width: Sizes.p1),
        ),
        child: Icon(Icons.pets_rounded, color: palette.onGroundTertiary),
      ),
    );
  }
}

class _DailySupplements extends StatelessWidget {
  const _DailySupplements({required this.items});

  final List<BowlItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sizes.p24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.dailySupplementsLabel, style: textTheme.bodySmall),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(top: Sizes.p4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(item.food.name, style: textTheme.bodyLarge),
                  ),
                  Text(
                    l10n.gramsWithUnit(
                      formatGrams(
                        item.grams,
                        decimals: item.grams % 1 == 0
                            ? 0
                            : item.food.category.weighingDecimals,
                      ),
                    ),
                    style: textTheme.titleMedium,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ServeButton extends StatelessWidget {
  const _ServeButton({
    required this.isDone,
    required this.allServed,
    required this.onServe,
  });

  final bool isDone;
  final bool allServed;
  final VoidCallback onServe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FilledButton(
      onPressed: isDone ? null : onServe,
      child: Text(allServed ? l10n.allMealsServed : l10n.serveMeal),
    );
  }
}
