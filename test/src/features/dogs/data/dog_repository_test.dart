import 'dart:convert';

import 'package:dog_ration/common/providers/shared_preferences.dart';
import 'package:dog_ration/features/dogs/application/dogs_controller.dart';
import 'package:dog_ration/features/ration/application/meals_per_day_provider.dart';
import 'package:dog_ration/features/ration/application/pantry_controller.dart';
import 'package:dog_ration/features/ration/application/ration_settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Future<ProviderContainer> _container(Map<String, Object> stored) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(stored);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await container.read(sharedPreferencesProvider.future);
  return container;
}

void main() {
  test('a fresh install has no dog', () async {
    final container = await _container({});

    expect(container.read(dogsControllerProvider).all, isEmpty);
    expect(container.read(activeDogProvider), isNull);
  });

  test("data stored before several dogs becomes Charly's", () async {
    final container = await _container({
      SharedPreferencesKeys.rationSettings.name: jsonEncode({
        'dailyEnergyTarget': 1550,
        'kibbleGramsPerDay': 100,
        'supplementGrams': 7,
      }),
      SharedPreferencesKeys.mealsPerDay.name: 2,
      SharedPreferencesKeys.pantry.name: jsonEncode({
        'freezerBoxes': 6,
        'stock': <String, Object>{},
      }),
    });

    expect(container.read(activeDogProvider)!.name, 'Charly');
    expect(
      container.read(rationSettingsControllerProvider).dailyEnergyTarget,
      1550,
    );
    expect(container.read(mealsPerDayProvider), 2);
    expect(container.read(pantryControllerProvider).freezerBoxes, 6);
  });

  test('a used app without stored settings still migrates Charly', () async {
    final container = await _container({
      SharedPreferencesKeys.themeMode.name: 'dark',
    });

    expect(container.read(activeDogProvider)!.name, 'Charly');
    expect(
      container.read(rationSettingsControllerProvider).dailyEnergyTarget,
      1498,
    );
  });
}
