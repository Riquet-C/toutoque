import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../common/providers/shared_preferences.dart'
    hide SharedPreferences;
import '../domain/pantry.dart';

part 'pantry_repository.g.dart';

final _prefsKey = SharedPreferencesKeys.pantry.name;

/// Keeps the pantry on the phone until the data moves to Firestore.
class PantryRepository {
  const PantryRepository(this._prefs);

  final SharedPreferencesWithCache? _prefs;

  Pantry load() {
    final stored = _prefs?.getString(_prefsKey);
    if (stored == null) return const Pantry();
    return _pantryFromJson(jsonDecode(stored) as Map<String, dynamic>);
  }

  Future<void> save(Pantry pantry) async {
    await _prefs?.setString(_prefsKey, jsonEncode(_pantryToJson(pantry)));
  }

  static Map<String, dynamic> _pantryToJson(Pantry pantry) => {
    'freezerBoxes': pantry.freezerBoxes,
    'stock': {
      for (final MapEntry(key: foodName, value: record) in pantry.stock.entries)
        foodName: {
          'grams': record.grams,
          'countedAt': record.countedAt.toIso8601String(),
        },
    },
  };

  static Pantry _pantryFromJson(Map<String, dynamic> json) => Pantry(
    freezerBoxes: json['freezerBoxes'] as int,
    stock: {
      for (final MapEntry(key: foodName, value: record)
          in (json['stock'] as Map<String, dynamic>).entries)
        foodName: StockRecord(
          grams: (record['grams'] as num).toDouble(),
          countedAt: DateTime.parse(record['countedAt'] as String),
        ),
    },
  );
}

@Riverpod(keepAlive: true)
PantryRepository pantryRepository(Ref ref) =>
    PantryRepository(ref.watch(sharedPreferencesProvider).value);
