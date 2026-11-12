import 'package:dog_ration/common/providers/shared_preferences.dart';
import 'package:dog_ration/features/dogs/application/dogs_controller.dart';
import 'package:dog_ration/features/dogs/data/dog_repository.dart';
import 'package:dog_ration/features/ration/application/daily_ration_provider.dart';
import 'package:dog_ration/features/ration/application/feeding_draft.dart';
import 'package:dog_ration/features/ration/application/feeding_setup_controller.dart';
import 'package:dog_ration/features/ration/application/meals_per_day_provider.dart';
import 'package:dog_ration/features/ration/application/pantry_controller.dart';
import 'package:dog_ration/features/ration/application/ration_settings_controller.dart';
import 'package:dog_ration/features/ration/domain/feeding_setup.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

Future<ProviderContainer> _container() async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await container.read(sharedPreferencesProvider.future);
  return container;
}

final _rex = charly.copyWith(
  name: 'Rex',
  hasVetFollowedCondition: false,
  idealWeightKg: 20,
);

const _rexRation = NewDogRation(
  dailyEnergyTarget: 984,
  mealsPerDay: 2,
  feedingSetup: FeedingSetup(style: FeedingStyle.homemade),
);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(charlyPreferences());
  });

  test('a new dog becomes active with its own target and no recipe', () async {
    final container = await _container();

    final rex = await container
        .read(dogsControllerProvider.notifier)
        .create(_rex, _rexRation);

    expect(rex.id, isNot(charly.id));
    expect(container.read(activeDogProvider)!.name, 'Rex');
    expect(
      container.read(rationSettingsControllerProvider).dailyEnergyTarget,
      984,
    );
    expect(container.read(mealsPerDayProvider), 2);
    expect(container.read(dailyRationProvider), isNull);
    expect(container.read(shoppingListProvider), isNull);
  });

  test("each dog keeps its own settings and pantry", () async {
    final container = await _container();
    final dogs = container.read(dogsControllerProvider.notifier);
    await container.read(pantryControllerProvider.notifier).setFreezerBoxes(6);

    await dogs.create(_rex, _rexRation);
    expect(container.read(pantryControllerProvider).freezerBoxes, 0);

    await dogs.activate(charly.id);
    expect(container.read(pantryControllerProvider).freezerBoxes, 6);
    expect(
      container.read(rationSettingsControllerProvider).dailyEnergyTarget,
      1498,
    );
    expect(container.read(dailyRationProvider), isNotNull);
  });

  test('the dogs and the active one survive a restart', () async {
    final first = await _container();
    await first.read(dogsControllerProvider.notifier).create(_rex, _rexRation);

    final second = await _container();
    expect(second.read(dogsControllerProvider).all.map((dog) => dog.name), [
      'Charly',
      'Rex',
    ]);
    expect(second.read(activeDogProvider)!.name, 'Rex');
  });

  test('updating a profile keeps the dog active', () async {
    final container = await _container();

    await container
        .read(dogsControllerProvider.notifier)
        .update(charly.copyWith(currentWeightKg: 27));

    expect(container.read(activeDogProvider)!.currentWeightKg, 27);
  });

  test('a dog on kibble alone gets its grams from the target', () async {
    final container = await _container();

    await container
        .read(dogsControllerProvider.notifier)
        .create(
          _rex.copyWith(name: 'Pilou'),
          NewDogRation(
            dailyEnergyTarget: 900,
            mealsPerDay: 2,
            feedingSetup: FeedingSetup(
              style: FeedingStyle.kibbleOnly,
              kibble: kibbleFood(name: 'Croquettes adulte', kcalPer100g: 360),
            ),
          ),
        );

    final ration = container.read(kibbleRationProvider)!;
    expect(container.read(dailyRationProvider), isNull);
    expect(ration.kibble.rawGrams, 250);
    expect(ration.gramsPerMeal, 125);
    expect(
      container.read(shoppingListProvider)!.toBuy.single.food.name,
      'Croquettes adulte',
    );
  });

  test(
    'serving the last meal never takes a box from an empty freezer',
    () async {
      final container = await _container();
      final pantry = container.read(pantryControllerProvider.notifier);

      await pantry.eatOneBox();

      expect(container.read(pantryControllerProvider).freezerBoxes, 0);
    },
  );

  test('a dog moves from kibble alone to a mixed ration', () async {
    final container = await _container();
    await container
        .read(dogsControllerProvider.notifier)
        .create(
          _rex.copyWith(name: 'Pilou'),
          NewDogRation(
            dailyEnergyTarget: 900,
            mealsPerDay: 2,
            feedingSetup: FeedingSetup(
              style: FeedingStyle.kibbleOnly,
              kibble: kibbleFood(name: 'Adulte', kcalPer100g: 360),
            ),
          ),
        );

    await container
        .read(feedingSetupControllerProvider.notifier)
        .save(
          const FeedingDraft(
            style: FeedingStyle.homemadeWithKibble,
            kibbleName: 'Adulte',
            kibbleKcalPer100g: 380,
            kibbleGramsPerDay: 100,
          ),
        );

    expect(container.read(kibbleRationProvider), isNull);
    expect(
      container.read(feedingSetupControllerProvider)!.kibble!.rawKcalPer100g,
      380,
    );
    expect(
      container.read(rationSettingsControllerProvider).kibbleGramsPerDay,
      100,
    );
  });

  test("Charly on kibble alone, then back with Hill's bag", () async {
    final container = await _container();
    final feeding = container.read(feedingSetupControllerProvider.notifier);

    await feeding.save(
      const FeedingDraft(
        style: FeedingStyle.kibbleOnly,
        kibbleName: "Croquettes Hill's i/d",
        kibbleKcalPer100g: 360,
      ),
    );
    expect(container.read(dailyRationProvider), isNull);
    expect(container.read(kibbleRationProvider), isNotNull);

    await feeding.save(
      const FeedingDraft(
        style: FeedingStyle.homemadeWithKibble,
        kibbleName: "Croquettes Hill's i/d",
        kibbleKcalPer100g: 360,
        kibbleGramsPerDay: 120,
      ),
    );
    final kibble = container.read(dailyRationProvider)!.kibble!.food;
    expect(kibble.package?.sizeLabel, '12 kg');
  });

  test('deleting the active dog activates another one', () async {
    final container = await _container();
    final dogs = container.read(dogsControllerProvider.notifier);
    final rex = await dogs.create(_rex, _rexRation);

    final hasDogsLeft = await dogs.delete(rex.id);

    expect(hasDogsLeft, isTrue);
    expect(container.read(activeDogProvider)!.name, 'Charly');
    expect(container.read(dogsControllerProvider).all, hasLength(1));
  });

  test(
    'deleting the last dog leaves none active, even after a restart',
    () async {
      final first = await _container();
      await first.read(pantryControllerProvider.notifier).setFreezerBoxes(6);

      final hasDogsLeft = await first
          .read(dogsControllerProvider.notifier)
          .delete(charly.id);

      expect(hasDogsLeft, isFalse);
      final second = await _container();
      expect(second.read(dogsControllerProvider).all, isEmpty);
      expect(second.read(activeDogProvider), isNull);
    },
  );
}
