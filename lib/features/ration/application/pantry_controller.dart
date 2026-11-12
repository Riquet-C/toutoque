import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/clock.dart';
import '../../dogs/application/dogs_controller.dart';
import '../data/pantry_repository.dart';
import '../domain/food.dart';
import '../domain/pantry.dart';
import '../domain/shopping_list.dart';
import 'batch_plan.dart';
import 'daily_ration_provider.dart';
import 'shopping_days_provider.dart';

part 'pantry_controller.g.dart';

@Riverpod(keepAlive: true)
class PantryController extends _$PantryController {
  @override
  Pantry build() {
    final dogId = ref.watch(activeDogIdProvider);
    if (dogId == null) return const Pantry();
    return ref.watch(pantryRepositoryProvider).load(dogId);
  }

  /// What should be left of [food] right now, once the daily need is taken.
  double currentGrams(Food food) => state.gramsOf(
    food.name,
    at: _now(),
    dailyGrams: dailyCupboardGrams(ref.read(activeRationProvider)!, food),
  );

  Future<void> restock(Food food, {required double addedGrams}) =>
      setStock(food, grams: currentGrams(food) + addedGrams);

  Future<void> setStock(Food food, {required double grams}) => _save(
    state.withStock(food.name, StockRecord(grams: grams, countedAt: _now())),
  );

  Future<void> setFreezerBoxes(int boxes) =>
      _save(state.withFreezerBoxes(boxes));

  /// The batch goes into the freezer, its ingredients leave the cupboard.
  Future<void> recordBatchPrepared(BatchPlan plan) {
    var pantry = state.withFreezerBoxes(state.freezerBoxes + plan.days);
    for (final item in plan.toCook) {
      final left = max(0.0, currentGrams(item.food) - item.rawGrams);
      pantry = pantry.withStock(
        item.food.name,
        StockRecord(grams: left, countedAt: _now()),
      );
    }
    return _save(pantry);
  }

  Future<void> eatOneBox() async {
    if (state.freezerBoxes == 0) return;
    await _save(state.withFreezerBoxes(state.freezerBoxes - 1));
  }

  DateTime _now() => ref.read(clockProvider)();

  Future<void> _save(Pantry pantry) async {
    state = pantry;
    await ref
        .read(pantryRepositoryProvider)
        .save(ref.read(activeDogIdProvider)!, pantry);
  }
}

/// Null while the active dog has nothing to eat yet.
@riverpod
ShoppingList? shoppingList(Ref ref) {
  final ration = ref.watch(activeRationProvider);
  if (ration == null) return null;
  return ShoppingList.of(
    ration,
    ref.watch(pantryControllerProvider),
    ShoppingPeriod(
      days: ref.watch(shoppingDaysProvider),
      from: ref.watch(clockProvider)(),
    ),
  );
}
