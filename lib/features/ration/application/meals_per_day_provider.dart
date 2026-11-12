import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';
import '../../dogs/application/dogs_controller.dart';
import '../../dogs/data/dog_scoped_store.dart';

part 'meals_per_day_provider.g.dart';

const _defaultMealsPerDay = 3;
const mealsPerDayChoices = [1, 2, 3];

/// The active dog's number of meals.
@Riverpod(keepAlive: true)
class MealsPerDay extends _$MealsPerDay {
  @override
  int build() {
    final dogId = ref.watch(activeDogIdProvider);
    final stored = dogId == null
        ? null
        : ref
              .watch(
                dogScopedStoreProvider(SharedPreferencesKeys.dogMealsPerDay),
              )
              .read(dogId);
    return stored as int? ?? _defaultMealsPerDay;
  }

  DogScopedStore get _store =>
      ref.read(dogScopedStoreProvider(SharedPreferencesKeys.dogMealsPerDay));

  Future<void> set(int mealsPerDay) async {
    state = mealsPerDay;
    await _store.write(ref.read(activeDogIdProvider)!, mealsPerDay);
  }
}
