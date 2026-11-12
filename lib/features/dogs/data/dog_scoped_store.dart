import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../common/providers/shared_preferences.dart'
    hide SharedPreferences;

part 'dog_scoped_store.g.dart';

/// One preference holding a JSON map from a dog id to that dog's value: the
/// preference cache only accepts keys it knows in advance, so there cannot be
/// one key per dog.
class DogScopedStore {
  const DogScopedStore(this._prefs, this._key);

  final SharedPreferencesWithCache? _prefs;
  final SharedPreferencesKeys _key;

  Object? read(String dogId) => _all()[dogId];

  Future<void> write(String dogId, Object? value) async {
    await _prefs?.setString(_key.name, jsonEncode({..._all(), dogId: value}));
  }

  Future<void> remove(String dogId) async {
    await _prefs?.setString(_key.name, jsonEncode({..._all()}..remove(dogId)));
  }

  Map<String, dynamic> _all() {
    final stored = _prefs?.getString(_key.name);
    if (stored == null) return {};
    return jsonDecode(stored) as Map<String, dynamic>;
  }
}

/// Everything kept per dog, all erased with it.
const dogScopedKeys = [
  SharedPreferencesKeys.dogMealsPerDay,
  SharedPreferencesKeys.dogChosenMeat,
  SharedPreferencesKeys.dogPantries,
  SharedPreferencesKeys.dogRationSettings,
  SharedPreferencesKeys.dogFeedingSetups,
];

@riverpod
DogScopedStore dogScopedStore(Ref ref, SharedPreferencesKeys key) =>
    DogScopedStore(ref.watch(sharedPreferencesProvider).value, key);
