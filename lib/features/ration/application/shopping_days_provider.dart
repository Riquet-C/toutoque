import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';

part 'shopping_days_provider.g.dart';

final _prefsKey = SharedPreferencesKeys.shoppingDays.name;

const _defaultShoppingDays = 14;
const _minShoppingDays = 1;

/// How many days of ration a shopping trip should cover.
@Riverpod(keepAlive: true)
class ShoppingDays extends _$ShoppingDays {
  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider).value;
    return prefs?.getInt(_prefsKey) ?? _defaultShoppingDays;
  }

  Future<void> set(int days) async {
    if (days < _minShoppingDays) return;
    state = days;
    await ref.read(sharedPreferencesProvider).value?.setInt(_prefsKey, days);
  }
}
