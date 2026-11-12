import 'package:dog_ration/common/providers/clock.dart';
import 'package:dog_ration/common/providers/shared_preferences.dart';
import 'package:dog_ration/features/ration/application/batch_plan.dart';
import 'package:dog_ration/features/ration/application/daily_ration_provider.dart';
import 'package:dog_ration/features/ration/application/pantry_controller.dart';
import 'package:dog_ration/features/ration/application/served_meals_provider.dart';
import 'package:dog_ration/features/ration/data/feeding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../../test_helpers.dart';

final _start = DateTime(2026, 10, 23, 8);

Future<ProviderContainer> _container(DateTime Function() now) async {
  final container = ProviderContainer(
    overrides: [clockProvider.overrideWithValue(now)],
  );
  addTearDown(container.dispose);
  await container.read(sharedPreferencesProvider.future);
  return container;
}

void main() {
  late DateTime now;
  const repository = FeedingRepository();
  final turkey = repository.meats.first;

  setUp(() {
    now = _start;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(charlyPreferences());
  });

  test('restocking adds to what is left', () async {
    final container = await _container(() => now);
    final pantry = container.read(pantryControllerProvider.notifier);
    final rice = container.read(dailyRationProvider)!.starch.food;

    await pantry.restock(rice, addedGrams: 2000);
    await pantry.restock(rice, addedGrams: 1000);

    expect(pantry.currentGrams(rice), 3000);
  });

  test('kibble goes down by the daily need', () async {
    final container = await _container(() => now);
    final pantry = container.read(pantryControllerProvider.notifier);
    final kibble = container.read(dailyRationProvider)!.kibble!.food;

    await pantry.setStock(kibble, grams: 1200);
    now = _start.add(const Duration(days: 3));

    expect(pantry.currentGrams(kibble), closeTo(840, 1e-9));
  });

  test('a prepared batch fills the freezer and empties the cupboard', () async {
    final container = await _container(() => now);
    final pantry = container.read(pantryControllerProvider.notifier);
    final plan = BatchPlan.of(
      container.read(dailyRationProvider)!,
      rawMeatGrams: 4000,
    );

    await pantry.setStock(turkey, grams: 4000);
    await pantry.recordBatchPrepared(plan);

    expect(container.read(pantryControllerProvider).freezerBoxes, 12);
    expect(pantry.currentGrams(turkey), 258);
  });

  test('serving the last meal of the day eats one box', () async {
    final container = await _container(() => now);
    await container.read(pantryControllerProvider.notifier).setFreezerBoxes(9);
    final served = container.read(servedMealsProvider.notifier);

    await served.serve(0);
    await served.serve(1);
    expect(container.read(pantryControllerProvider).freezerBoxes, 9);

    await served.serve(2);
    expect(container.read(pantryControllerProvider).freezerBoxes, 8);
  });

  test('the pantry survives an app restart', () async {
    final first = await _container(() => now);
    await first.read(pantryControllerProvider.notifier).setFreezerBoxes(5);
    await first
        .read(pantryControllerProvider.notifier)
        .setStock(turkey, grams: 1500);

    final second = await _container(() => now);

    expect(second.read(pantryControllerProvider).freezerBoxes, 5);
    expect(
      second.read(pantryControllerProvider.notifier).currentGrams(turkey),
      1500,
    );
  });
}
