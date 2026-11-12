import 'dart:async';
import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../common/providers/shared_preferences.dart'
    hide SharedPreferences;
import '../../ration/data/feeding_repository.dart';
import '../../ration/domain/energy_target.dart';
import '../domain/dog.dart';

part 'dog_repository.g.dart';

final _dogsKey = SharedPreferencesKeys.dogs.name;
final _activeDogIdKey = SharedPreferencesKeys.activeDogId.name;

/// Charly as Camille described him on 27 October 2026, weighed at his last
/// vet visit. A crossbreed of unknown origin counts as "other breeds".
final charly = Dog(
  id: charlyDogId,
  name: 'Charly',
  birthDate: DateTime(2024, 10, 24),
  currentWeightKg: 26.6,
  idealWeightKg: 28.2,
  isSterilised: true,
  activityLevel: ActivityLevel.normalThreeHours,
  breedGroup: BreedGroup.other,
  hasVetFollowedCondition: true,
);

/// Keeps the dogs on the phone until the data moves to Firestore.
class DogRepository {
  const DogRepository(this._prefs);

  final SharedPreferencesWithCache? _prefs;

  List<Dog> loadDogs() {
    final stored = _prefs?.getString(_dogsKey);
    if (stored == null) return const [];
    return [
      for (final json in jsonDecode(stored) as List<dynamic>)
        dogFromJson(json as Map<String, dynamic>),
    ];
  }

  String? loadActiveDogId() => _prefs?.getString(_activeDogIdKey);

  Future<void> saveDogs(List<Dog> dogs) async {
    await _prefs?.setString(
      _dogsKey,
      jsonEncode([for (final dog in dogs) dogToJson(dog)]),
    );
  }

  /// Without an id, no dog is active: the last one was deleted.
  Future<void> saveActiveDogId(String? dogId) async {
    if (dogId == null) {
      await _prefs?.remove(_activeDogIdKey);
      return;
    }
    await _prefs?.setString(_activeDogIdKey, dogId);
  }

  /// Before the app knew several dogs, everything it stored was Charly's. If
  /// such data exists and no dog list does, Charly becomes the first dog and
  /// his data moves under his id.
  ///
  /// The preference cache updates synchronously, so the dog list can be read
  /// right after this returns.
  void migrateLegacyData() {
    final prefs = _prefs;
    if (prefs == null || prefs.containsKey(_dogsKey)) return;
    if (!_legacyKeys.any((key) => prefs.containsKey(key.name))) return;

    unawaited(saveDogs([charly]));
    unawaited(saveActiveDogId(charly.id));
    _moveToCharly(
      SharedPreferencesKeys.rationSettings,
      SharedPreferencesKeys.dogRationSettings,
      _decodedString,
    );
    _moveToCharly(
      SharedPreferencesKeys.pantry,
      SharedPreferencesKeys.dogPantries,
      _decodedString,
    );
    _moveToCharly(
      SharedPreferencesKeys.chosenMeat,
      SharedPreferencesKeys.dogChosenMeat,
      (prefs, key) => prefs.getString(key),
    );
    _moveToCharly(
      SharedPreferencesKeys.mealsPerDay,
      SharedPreferencesKeys.dogMealsPerDay,
      (prefs, key) => prefs.getInt(key),
    );
  }

  /// The theme and the shopping duration stay shared, but they also show that
  /// the app was used before.
  static const _legacyKeys = [
    SharedPreferencesKeys.rationSettings,
    SharedPreferencesKeys.pantry,
    SharedPreferencesKeys.chosenMeat,
    SharedPreferencesKeys.mealsPerDay,
    SharedPreferencesKeys.shoppingDays,
    SharedPreferencesKeys.themeMode,
  ];

  static Object? _decodedString(SharedPreferencesWithCache prefs, String key) {
    final stored = prefs.getString(key);
    return stored == null ? null : jsonDecode(stored);
  }

  void _moveToCharly(
    SharedPreferencesKeys legacyKey,
    SharedPreferencesKeys dogScopedKey,
    Object? Function(SharedPreferencesWithCache prefs, String key) readLegacy,
  ) {
    final prefs = _prefs!;
    final value = readLegacy(prefs, legacyKey.name);
    if (value == null) return;
    unawaited(
      prefs.setString(dogScopedKey.name, jsonEncode({charly.id: value})),
    );
    unawaited(prefs.remove(legacyKey.name));
  }

  static Map<String, dynamic> dogToJson(Dog dog) => {
    'id': dog.id,
    'name': dog.name,
    'birthDate': dog.birthDate.toIso8601String(),
    'currentWeightKg': dog.currentWeightKg,
    'idealWeightKg': dog.idealWeightKg,
    'isSterilised': dog.isSterilised,
    'activityLevel': dog.activityLevel.name,
    'breedGroup': dog.breedGroup.name,
    'hasVetFollowedCondition': dog.hasVetFollowedCondition,
  };

  static Dog dogFromJson(Map<String, dynamic> json) => Dog(
    id: json['id'] as String,
    name: json['name'] as String,
    birthDate: DateTime.parse(json['birthDate'] as String),
    currentWeightKg: (json['currentWeightKg'] as num).toDouble(),
    idealWeightKg: (json['idealWeightKg'] as num).toDouble(),
    isSterilised: json['isSterilised'] as bool,
    activityLevel: ActivityLevel.values.byName(json['activityLevel'] as String),
    breedGroup: BreedGroup.values.byName(json['breedGroup'] as String),
    hasVetFollowedCondition: json['hasVetFollowedCondition'] as bool,
  );
}

@Riverpod(keepAlive: true)
DogRepository dogRepository(Ref ref) =>
    DogRepository(ref.watch(sharedPreferencesProvider).value);
