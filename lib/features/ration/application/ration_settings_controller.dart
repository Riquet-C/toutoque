import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../common/providers/shared_preferences.dart';
import '../data/feeding_repository.dart';
import '../domain/ration_settings.dart';

part 'ration_settings_controller.g.dart';

final _prefsKey = SharedPreferencesKeys.rationSettings.name;

@Riverpod(keepAlive: true)
class RationSettingsController extends _$RationSettingsController {
  @override
  RationSettings build() {
    final defaults = ref.watch(feedingRepositoryProvider).defaultSettings;
    final stored = ref
        .watch(sharedPreferencesProvider)
        .value
        ?.getString(_prefsKey);
    if (stored == null) return defaults;

    final json = jsonDecode(stored) as Map<String, dynamic>;
    return RationSettings(
      dailyEnergyTarget: (json['dailyEnergyTarget'] as num).toDouble(),
      kibbleGramsPerDay: (json['kibbleGramsPerDay'] as num).toDouble(),
      supplementGrams: (json['supplementGrams'] as num).toDouble(),
    );
  }

  Future<void> save(RationSettings settings) async {
    state = settings;
    await ref
        .read(sharedPreferencesProvider)
        .value
        ?.setString(
          _prefsKey,
          jsonEncode({
            'dailyEnergyTarget': settings.dailyEnergyTarget,
            'kibbleGramsPerDay': settings.kibbleGramsPerDay,
            'supplementGrams': settings.supplementGrams,
          }),
        );
  }
}
