import 'package:dog_ration/features/ration/application/meal_bowl.dart';
import 'package:dog_ration/features/ration/data/feeding_repository.dart';
import 'package:dog_ration/features/ration/domain/daily_ration.dart';
import 'package:flutter_test/flutter_test.dart';

DailyRation _charlyRation({required int mealsPerDay}) {
  const repository = FeedingRepository();
  return DailyRation.compute(
    repository.planFor(
      charlyDogId,
      repository.defaultSettings,
      mealsPerDay: mealsPerDay,
      kibble: repository.defaultFeedingSetupFor(charlyDogId).kibble,
    )!,
    repository.foodChoiceWith(meat: repository.meats.first),
  );
}

void main() {
  group('MealBowl with 3 meals', () {
    final bowl = MealBowl.of(_charlyRation(mealsPerDay: 3));

    test('splits the daily box and kibble in three', () {
      expect(bowl.homemadeGrams, 259);
      expect(bowl.homemadeFoods.map((food) => food.name), [
        'Dinde',
        'Riz',
        'Haricots verts',
      ]);
      expect(bowl.kibble!.grams, 40);
    });

    test('rounds oils and supplement to one decimal', () {
      expect(bowl.addedAfterCooking.map((item) => item.food.name), [
        'Huile de colza',
        'Huile de saumon',
        "Vit'i5",
      ]);
      expect(bowl.addedAfterCooking.map((item) => item.grams), [3.9, 1.0, 1.4]);
    });

    test('adds up the rounded figures', () {
      expect(bowl.totalGrams, closeTo(259 + 40 + 3.9 + 1.0 + 1.4, 1e-9));
    });
  });

  test('MealBowl with 2 meals fills a bigger bowl', () {
    final bowl = MealBowl.of(_charlyRation(mealsPerDay: 2));

    expect(bowl.homemadeGrams, 389);
    expect(bowl.kibble!.grams, 60);
    expect(bowl.addedAfterCooking.map((item) => item.grams), [5.8, 1.5, 2.0]);
  });

  test('dailySupplementsOf keeps the full daily dose', () {
    final supplements = dailySupplementsOf(_charlyRation(mealsPerDay: 3));

    expect(supplements.map((item) => (item.food.name, item.grams)), [
      ('Taurine', 1.0),
      ('L-carnitine', 2.5),
    ]);
  });
}
