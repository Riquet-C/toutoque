import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dogs/application/dogs_controller.dart';
import '../data/feeding_repository.dart';
import '../data/ration_settings_repository.dart';
import '../domain/ration_settings.dart';

part 'ration_settings_controller.g.dart';

/// The active dog's settings.
@Riverpod(keepAlive: true)
class RationSettingsController extends _$RationSettingsController {
  @override
  RationSettings build() {
    final dogId = ref.watch(activeDogIdProvider);
    final stored = dogId == null
        ? null
        : ref.watch(rationSettingsRepositoryProvider).load(dogId);
    return stored ?? ref.watch(feedingRepositoryProvider).defaultSettings;
  }

  Future<void> save(RationSettings settings) async {
    state = settings;
    await ref
        .read(rationSettingsRepositoryProvider)
        .save(ref.read(activeDogIdProvider)!, settings);
  }
}
