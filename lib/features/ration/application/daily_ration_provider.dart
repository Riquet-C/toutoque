import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/feeding_repository.dart';
import '../domain/daily_ration.dart';
import 'chosen_meat_provider.dart';
import 'meals_per_day_provider.dart';

part 'daily_ration_provider.g.dart';

@riverpod
DailyRation dailyRation(Ref ref) {
  final repository = ref.watch(feedingRepositoryProvider);
  final mealsPerDay = ref.watch(mealsPerDayProvider);
  final meat = ref.watch(chosenMeatProvider);
  return DailyRation.compute(
    repository.planFor(mealsPerDay: mealsPerDay),
    repository.foodChoiceWith(meat: meat),
  );
}
