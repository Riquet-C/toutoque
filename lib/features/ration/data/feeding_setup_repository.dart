import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';
import '../../dogs/data/dog_scoped_store.dart';
import '../domain/feeding_setup.dart';

part 'feeding_setup_repository.g.dart';

/// Keeps how each dog is fed on the phone until the data moves to Firestore.
class FeedingSetupRepository {
  const FeedingSetupRepository(this._store);

  final DogScopedStore _store;

  FeedingSetup? load(String dogId) {
    final stored = _store.read(dogId);
    if (stored == null) return null;

    final json = stored as Map<String, dynamic>;
    final kibble = json['kibble'] as Map<String, dynamic>?;
    return FeedingSetup(
      style: FeedingStyle.values.byName(json['style'] as String),
      kibble: kibble == null
          ? null
          : kibbleFood(
              name: kibble['name'] as String,
              kcalPer100g: (kibble['kcalPer100g'] as num).toDouble(),
            ),
    );
  }

  Future<void> save(String dogId, FeedingSetup setup) {
    final kibble = setup.kibble;
    return _store.write(dogId, {
      'style': setup.style.name,
      if (kibble != null)
        'kibble': {'name': kibble.name, 'kcalPer100g': kibble.rawKcalPer100g},
    });
  }
}

@riverpod
FeedingSetupRepository feedingSetupRepository(Ref ref) =>
    FeedingSetupRepository(
      ref.watch(dogScopedStoreProvider(SharedPreferencesKeys.dogFeedingSetups)),
    );
