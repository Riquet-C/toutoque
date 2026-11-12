import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';
import '../../dogs/application/dogs_controller.dart';
import '../../dogs/data/dog_scoped_store.dart';
import '../data/feeding_repository.dart';
import '../domain/food.dart';

part 'chosen_meat_provider.g.dart';

/// The meat of the batch being eaten: it sets the whole day's ration.
@Riverpod(keepAlive: true)
class ChosenMeat extends _$ChosenMeat {
  @override
  Food build() {
    final meats = ref.watch(feedingRepositoryProvider).meats;
    final dogId = ref.watch(activeDogIdProvider);
    final storedName = dogId == null
        ? null
        : ref
              .watch(
                dogScopedStoreProvider(SharedPreferencesKeys.dogChosenMeat),
              )
              .read(dogId);
    return meats.firstWhere(
      (meat) => meat.name == storedName,
      orElse: () => meats.first,
    );
  }

  DogScopedStore get _store =>
      ref.read(dogScopedStoreProvider(SharedPreferencesKeys.dogChosenMeat));

  Future<void> choose(Food meat) async {
    state = meat;
    await _store.write(ref.read(activeDogIdProvider)!, meat.name);
  }
}
