import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/clock.dart';
import '../../../common/providers/shared_preferences.dart';
import '../../ration/data/feeding_setup_repository.dart';
import '../../ration/data/ration_settings_repository.dart';
import '../../ration/domain/feeding_setup.dart';
import '../../ration/domain/ration_settings.dart';
import '../data/dog_repository.dart';
import '../data/dog_scoped_store.dart';
import '../domain/dog.dart';
import 'dog_draft.dart';

part 'dogs_controller.g.dart';

class Dogs {
  const Dogs({required this.all, required this.activeId});

  final List<Dog> all;
  final String? activeId;

  Dog? get active => all.firstWhereOrNull((dog) => dog.id == activeId);
}

/// What the creation steps gather besides the profile.
class NewDogRation {
  const NewDogRation({
    required this.dailyEnergyTarget,
    required this.mealsPerDay,
    required this.feedingSetup,
    this.kibbleGramsPerDay = 0,
  });

  final double dailyEnergyTarget;
  final int mealsPerDay;
  final FeedingSetup feedingSetup;

  /// Set when kibble shares the bowl with a homemade ration.
  final double kibbleGramsPerDay;
}

@Riverpod(keepAlive: true)
class DogsController extends _$DogsController {
  @override
  Dogs build() {
    final repository = ref.watch(dogRepositoryProvider)..migrateLegacyData();
    return Dogs(
      all: repository.loadDogs(),
      activeId: repository.loadActiveDogId(),
    );
  }

  /// The new dog gets its own id and its ration settings are stored before it
  /// becomes the active one, so everything stored per dog reloads with them.
  /// No supplement until a recipe exists.
  Future<Dog> create(Dog profile, NewDogRation ration) async {
    final dog = profile.copyWith(
      id: ref.read(clockProvider)().microsecondsSinceEpoch.toString(),
    );
    await ref
        .read(rationSettingsRepositoryProvider)
        .save(
          dog.id,
          RationSettings(
            dailyEnergyTarget: ration.dailyEnergyTarget,
            kibbleGramsPerDay: ration.kibbleGramsPerDay,
            supplementGrams: 0,
          ),
        );
    await ref
        .read(feedingSetupRepositoryProvider)
        .save(dog.id, ration.feedingSetup);
    await ref
        .read(dogScopedStoreProvider(SharedPreferencesKeys.dogMealsPerDay))
        .write(dog.id, ration.mealsPerDay);
    await _save(Dogs(all: [...state.all, dog], activeId: dog.id));
    return dog;
  }

  /// Creates a dog from finished creation steps, or saves the edited one.
  Future<void> saveDraft(
    DogDraft draft, {
    required DateTime today,
    String? editedDogId,
  }) async {
    if (editedDogId != null) {
      await update(draft.profile.copyWith(id: editedDogId));
      return;
    }
    await create(
      draft.profile,
      NewDogRation(
        dailyEnergyTarget: draft.energyTarget(today)!.dailyKcal,
        mealsPerDay: draft.mealsPerDay,
        feedingSetup: draft.feeding.setup,
        kibbleGramsPerDay: draft.feeding.mixedKibbleGramsPerDay,
      ),
    );
  }

  Future<void> update(Dog dog) => _save(
    Dogs(
      all: [
        for (final existing in state.all)
          existing.id == dog.id ? dog : existing,
      ],
      activeId: state.activeId,
    ),
  );

  /// Erases the dog and what was stored for it. Another dog, if any, becomes
  /// the active one. Tells whether any dog is left.
  Future<bool> delete(String dogId) async {
    final remaining = [
      for (final dog in state.all)
        if (dog.id != dogId) dog,
    ];
    final activeId = state.activeId == dogId
        ? remaining.firstOrNull?.id
        : state.activeId;
    await _save(Dogs(all: remaining, activeId: activeId));
    for (final key in dogScopedKeys) {
      await ref.read(dogScopedStoreProvider(key)).remove(dogId);
    }
    return remaining.isNotEmpty;
  }

  Future<void> activate(String dogId) =>
      _save(Dogs(all: state.all, activeId: dogId));

  Future<void> _save(Dogs dogs) async {
    state = dogs;
    final repository = ref.read(dogRepositoryProvider);
    await repository.saveDogs(dogs.all);
    await repository.saveActiveDogId(dogs.activeId);
  }
}

@riverpod
Dog? activeDog(Ref ref) => ref.watch(dogsControllerProvider).active;

/// Watched by whatever is stored per dog, so it reloads on a switch and only
/// then.
@riverpod
String? activeDogId(Ref ref) => ref.watch(dogsControllerProvider).activeId;
