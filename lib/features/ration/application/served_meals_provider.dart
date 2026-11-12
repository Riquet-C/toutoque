import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dogs/application/dogs_controller.dart';
import 'meals_per_day_provider.dart';
import 'pantry_controller.dart';

part 'served_meals_provider.g.dart';

/// Indexes of the active dog's meals already served today. Kept in memory
/// only: it starts over when the app restarts or another dog is picked.
@Riverpod(keepAlive: true)
class ServedMeals extends _$ServedMeals {
  @override
  Set<int> build() {
    ref.watch(activeDogIdProvider);
    return const {};
  }

  /// Serving the last meal of the day empties one freezer box.
  Future<void> serve(int mealIndex) async {
    state = {...state, mealIndex};
    if (state.length == ref.read(mealsPerDayProvider)) {
      await ref.read(pantryControllerProvider.notifier).eatOneBox();
    }
  }
}
