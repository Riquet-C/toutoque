import 'package:dog_ration/common/providers/shared_preferences.dart';
import 'package:dog_ration/features/ration/application/daily_ration_provider.dart';
import 'package:dog_ration/features/ration/application/ration_settings_controller.dart';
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

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(charlyPreferences());
  });

  test("starts from Charly's settings", () async {
    final container = await _container();
    final settings = container.read(rationSettingsControllerProvider);

    expect(settings.dailyEnergyTarget, 1498);
    expect(settings.kibbleGramsPerDay, 120);
    expect(settings.supplementGrams, 7);
    expect(
      container.read(dailyRationProvider)!.scaleFactor,
      closeTo(0.5846993854, 1e-6),
    );
  });

  test('a new target rescales the ration and survives a restart', () async {
    final first = await _container();
    final controller = first.read(rationSettingsControllerProvider.notifier);
    await controller.save(
      first
          .read(rationSettingsControllerProvider)
          .copyWith(dailyEnergyTarget: 1600),
    );

    expect(first.read(dailyRationProvider)!.totalEnergy, closeTo(1600, 1e-6));

    final second = await _container();
    expect(
      second.read(rationSettingsControllerProvider).dailyEnergyTarget,
      1600,
    );
  });

  test('the supplement setting overrides the prescribed dose', () async {
    final container = await _container();
    final controller = container.read(
      rationSettingsControllerProvider.notifier,
    );
    final scaleFactor = container.read(dailyRationProvider)!.scaleFactor;

    await controller.save(
      container
          .read(rationSettingsControllerProvider)
          .copyWith(supplementGrams: 10),
    );

    expect(
      container.read(dailyRationProvider)!.supplement.rawGrams,
      closeTo(10 * scaleFactor, 1e-9),
    );
  });
}
