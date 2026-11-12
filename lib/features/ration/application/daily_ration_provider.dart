import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dogs/application/dogs_controller.dart';
import '../data/feeding_repository.dart';
import '../domain/daily_ration.dart';
import '../domain/feeding_setup.dart';
import '../domain/kibble_ration.dart';
import '../domain/vet_recipe.dart';
import 'chosen_meat_provider.dart';
import 'feeding_setup_controller.dart';
import 'meals_per_day_provider.dart';
import 'ration_settings_controller.dart';

part 'daily_ration_provider.g.dart';

/// The homemade ration, null while the active dog has no recipe or eats
/// kibble alone.
@riverpod
DailyRation? dailyRation(Ref ref) {
  final dogId = ref.watch(activeDogIdProvider);
  final setup = ref.watch(feedingSetupControllerProvider);
  if (dogId == null || setup == null) return null;
  if (setup.style == FeedingStyle.kibbleOnly) return null;

  final repository = ref.watch(feedingRepositoryProvider);
  final plan = repository.planFor(
    dogId,
    ref.watch(rationSettingsControllerProvider),
    mealsPerDay: ref.watch(mealsPerDayProvider),
    kibble: setup.kibble,
  );
  if (plan == null) return null;

  return DailyRation.compute(
    plan,
    repository.foodChoiceWith(meat: ref.watch(chosenMeatProvider)),
  );
}

/// The active dog's prescription as the vet wrote it.
@riverpod
VetRecipe? activeVetRecipe(Ref ref) {
  final dogId = ref.watch(activeDogIdProvider);
  if (dogId == null) return null;
  return ref.watch(feedingRepositoryProvider).recipeFor(dogId);
}

/// Null unless the active dog eats kibble alone.
@riverpod
KibbleRation? kibbleRation(Ref ref) {
  final setup = ref.watch(feedingSetupControllerProvider);
  if (setup == null || setup.style != FeedingStyle.kibbleOnly) return null;
  return KibbleRation(
    kibble: setup.kibble!,
    dailyEnergyTarget: ref
        .watch(rationSettingsControllerProvider)
        .dailyEnergyTarget,
    mealsPerDay: ref.watch(mealsPerDayProvider),
  );
}

/// What the active dog eats, homemade or kibble alone.
@riverpod
Ration? activeRation(Ref ref) =>
    ref.watch(dailyRationProvider) ?? ref.watch(kibbleRationProvider);
