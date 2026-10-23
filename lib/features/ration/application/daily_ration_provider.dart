import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/feeding_repository.dart';
import '../domain/daily_ration.dart';
import 'chosen_meat_provider.dart';
import 'meals_per_day_provider.dart';
import 'ration_settings_controller.dart';

part 'daily_ration_provider.g.dart';

@riverpod
DailyRation dailyRation(Ref ref) {
  final repository = ref.watch(feedingRepositoryProvider);
  final mealsPerDay = ref.watch(mealsPerDayProvider);
  final meat = ref.watch(chosenMeatProvider);
  final settings = ref.watch(rationSettingsControllerProvider);
  return DailyRation.compute(
    repository.planFor(settings, mealsPerDay: mealsPerDay),
    repository.foodChoiceWith(meat: meat),
  );
}
