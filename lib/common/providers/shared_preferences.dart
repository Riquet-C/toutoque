import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart' as s;

part 'shared_preferences.g.dart';

enum SharedPreferencesKeys {
  /// the app environment
  appEnv,

  /// the app environment url
  appCustomEnvUrl,

  /// the app settings
  settings,

  /// the user authenticated
  user,

  /// list of the actions to send because of previous connection default
  userActionsToSend,
  notificationPushStatus,
  notificationToken,
  themeMode,
  shoppingDays,

  /// Stored before the app knew several dogs, read once to migrate Charly.
  mealsPerDay,
  chosenMeat,
  pantry,
  rationSettings,

  dogs,
  activeDogId,

  /// Each one holds a JSON map from a dog id to that dog's value.
  dogMealsPerDay,
  dogChosenMeat,
  dogPantries,
  dogRationSettings,
  dogFeedingSetups,
}

final allowList = SharedPreferencesKeys.values.map((e) => e.name).toSet();

@Riverpod(keepAlive: true)
class SharedPreferences extends _$SharedPreferences {
  final _readyCompleter = Completer<bool>();
  Future<bool> get ready => _readyCompleter.future;

  @override
  Future<s.SharedPreferencesWithCache> build() async {
    final sharedPrefs = await s.SharedPreferencesWithCache.create(
      cacheOptions: s.SharedPreferencesWithCacheOptions(
        // When an allowlist is included, any keys that aren't included cannot be used.
        allowList: allowList,
      ),
    );

    _readyCompleter.complete(true);

    return sharedPrefs;
  }

  Future clear() async {
    final sharedPrefsToKeep = [
      SharedPreferencesKeys.appEnv.name,
      SharedPreferencesKeys.appCustomEnvUrl.name,
    ];

    final valuesToKeep = sharedPrefsToKeep
        .map((e) => state.value!.getString(e))
        .toList();

    await state.value!.clear();
    restoreValues(sharedPrefsToKeep, valuesToKeep);
    await state.value!.reloadCache();
  }

  void restoreValues(List<String> sharedPrefsToKeep, List<String?> values) {
    for (var i = 0; i < sharedPrefsToKeep.length; i++) {
      final value = values[i];
      if (value == null) continue;
      state.value!.setString(sharedPrefsToKeep[i], value);
    }
  }
}

class FakeSharedPreferencesNotifier
    extends AsyncNotifier<s.SharedPreferencesWithCache> {
  FakeSharedPreferencesNotifier(this.fakeInstance);
  final s.SharedPreferencesWithCache fakeInstance;

  @override
  Future<s.SharedPreferencesWithCache> build() async {
    return fakeInstance;
  }
}
