import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';
import '../../dogs/data/dog_scoped_store.dart';
import '../domain/pantry.dart';

part 'pantry_repository.g.dart';

/// Keeps each dog's pantry on the phone until the data moves to Firestore.
class PantryRepository {
  const PantryRepository(this._store);

  final DogScopedStore _store;

  Pantry load(String dogId) {
    final stored = _store.read(dogId);
    if (stored == null) return const Pantry();
    return _pantryFromJson(stored as Map<String, dynamic>);
  }

  Future<void> save(String dogId, Pantry pantry) =>
      _store.write(dogId, _pantryToJson(pantry));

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
PantryRepository pantryRepository(Ref ref) => PantryRepository(
  ref.watch(dogScopedStoreProvider(SharedPreferencesKeys.dogPantries)),
);
