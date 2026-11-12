import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';
import '../../dogs/data/dog_scoped_store.dart';
import '../domain/ration_settings.dart';

part 'ration_settings_repository.g.dart';

/// Keeps each dog's ration settings on the phone until the data moves to
/// Firestore.
class RationSettingsRepository {
  const RationSettingsRepository(this._store);

  final DogScopedStore _store;

  RationSettings? load(String dogId) {
    final stored = _store.read(dogId);
    if (stored == null) return null;

    final json = stored as Map<String, dynamic>;
    return RationSettings(
      dailyEnergyTarget: (json['dailyEnergyTarget'] as num).toDouble(),
      kibbleGramsPerDay: (json['kibbleGramsPerDay'] as num).toDouble(),
      supplementGrams: (json['supplementGrams'] as num).toDouble(),
    );
  }

  Future<void> save(String dogId, RationSettings settings) =>
      _store.write(dogId, {
        'dailyEnergyTarget': settings.dailyEnergyTarget,
        'kibbleGramsPerDay': settings.kibbleGramsPerDay,
        'supplementGrams': settings.supplementGrams,
      });
}

@riverpod
RationSettingsRepository rationSettingsRepository(Ref ref) =>
    RationSettingsRepository(
      ref.watch(
        dogScopedStoreProvider(SharedPreferencesKeys.dogRationSettings),
      ),
    );
