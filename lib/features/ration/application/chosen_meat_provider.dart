import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';
import '../data/feeding_repository.dart';
import '../domain/food.dart';

part 'chosen_meat_provider.g.dart';

final _prefsKey = SharedPreferencesKeys.chosenMeat.name;

/// The meat of the batch being eaten: it sets the whole day's ration.
@Riverpod(keepAlive: true)
class ChosenMeat extends _$ChosenMeat {
  @override
  Food build() {
    final meats = ref.watch(feedingRepositoryProvider).meats;
    final storedName = ref
        .watch(sharedPreferencesProvider)
        .value
        ?.getString(_prefsKey);
    return meats.firstWhere(
      (meat) => meat.name == storedName,
      orElse: () => meats.first,
    );
  }

  Future<void> choose(Food meat) async {
    state = meat;
    await ref
        .read(sharedPreferencesProvider)
        .value
        ?.setString(_prefsKey, meat.name);
  }
}
