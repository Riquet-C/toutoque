import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';

part 'meals_per_day_provider.g.dart';

final _prefsKey = SharedPreferencesKeys.mealsPerDay.name;

const _defaultMealsPerDay = 3;
const mealsPerDayChoices = [1, 2, 3];

@Riverpod(keepAlive: true)
class MealsPerDay extends _$MealsPerDay {
  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider).value;
    return prefs?.getInt(_prefsKey) ?? _defaultMealsPerDay;
  }

  Future<void> set(int mealsPerDay) async {
    state = mealsPerDay;
    await ref
        .read(sharedPreferencesProvider)
        .value
        ?.setInt(_prefsKey, mealsPerDay);
  }
}
