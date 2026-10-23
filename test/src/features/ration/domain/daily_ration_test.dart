import 'package:dog_ration/features/ration/domain/daily_ration.dart';
import 'package:dog_ration/features/ration/domain/food.dart';
import 'package:flutter_test/flutter_test.dart';

import 'charly_workbook.dart';

void main() {
  final ration = DailyRation.compute(charlyPlan, charlyChoice);

  test('scaleFactor matches Ration!B14', () {
    expect(ration.scaleFactor, matchesWorkbook(0.5846993854));
  });

  group('lines match Ration!B26:D32', () {
    test('kibble', () {
      expect(ration.kibble!.rawGrams, matchesWorkbook(120));
      expect(ration.kibble!.servedGrams, matchesWorkbook(120));
      expect(ration.kibble!.energy, matchesWorkbook(432));
    });

    test('meat, picked turkey', () {
      expect(ration.meat.rawGrams, matchesWorkbook(311.8396722));
      expect(ration.meat.servedGrams, matchesWorkbook(233.8797542));
      expect(ration.meat.energy, matchesWorkbook(327.4316558));
    });

    test('starch, rice in place of the recipe pasta', () {
      expect(ration.starch.rawGrams, matchesWorkbook(168.2111790));
      expect(ration.starch.servedGrams, matchesWorkbook(470.9913013));
      expect(ration.starch.energy, matchesWorkbook(588.7391266));
    });

    test('vegetable', () {
      expect(ration.vegetable.rawGrams, matchesWorkbook(73.08742318));
      expect(ration.vegetable.servedGrams, matchesWorkbook(73.08742318));
      expect(ration.vegetable.energy, matchesWorkbook(18.27185579));
    });

    test('oils', () {
      final [rapeseed, salmon] = ration.oils;

      expect(rapeseed.rawGrams, matchesWorkbook(11.69398771));
      expect(rapeseed.energy, matchesWorkbook(105.2458894));
      expect(salmon.rawGrams, matchesWorkbook(2.923496927));
      expect(salmon.energy, matchesWorkbook(26.31147234));
    });

    test('supplement', () {
      expect(ration.supplement.rawGrams, matchesWorkbook(4.092895698));
      expect(ration.supplement.energy, 0);
    });
  });

  test('totals match Ration!B33:E33 and hit the target', () {
    final lines = ration.lines;

    expect(
      lines.fold<double>(0, (sum, line) => sum + line.rawGrams),
      matchesWorkbook(691.8486548),
    );
    expect(
      lines.fold<double>(0, (sum, line) => sum + line.servedGrams),
      matchesWorkbook(916.668859),
    );
    expect(ration.totalEnergy, matchesWorkbook(charlyPlan.dailyEnergyTarget));
  });

  test('servedGramsPerMeal matches Ration!E26:E33', () {
    expect(ration.servedGramsPerMeal(ration.kibble!), matchesWorkbook(40));
    expect(
      ration.servedGramsPerMeal(ration.meat),
      matchesWorkbook(77.95991806),
    );
    expect(
      ration.servedGramsPerMeal(ration.starch),
      matchesWorkbook(156.9971004),
    );
    expect(
      ration.servedGramsPerMeal(ration.supplement),
      matchesWorkbook(1.364298566),
    );
  });

  test('homemadeServedGrams adds up what goes in the daily box', () {
    expect(ration.homemadeLines, [
      ration.meat,
      ration.starch,
      ration.vegetable,
    ]);
    expect(
      ration.homemadeServedGrams,
      matchesWorkbook(233.8797542 + 470.9913013 + 73.08742318),
    );
  });

  test('rawMeatGramsPerKgBodyWeight matches Ration!B41', () {
    expect(
      ration.rawMeatGramsPerKgBodyWeight(charlyBodyWeightKg),
      matchesWorkbook(11.13713115),
    );
  });

  test('supplementManufacturerDoseRange is 4 g per 100 to 150 g of meat', () {
    final range = ration.supplementManufacturerDoseRange;

    expect(range.min, matchesWorkbook(311.8396722 * 4 / 150));
    expect(range.max, matchesWorkbook(311.8396722 * 4 / 100));
    expect(ration.supplement.rawGrams, lessThan(range.min));
  });

  group('forcedVegetableServedGrams', () {
    const forcedGrams = 100.0;
    final forcedRation = DailyRation.compute(
      charlyPlan,
      const FoodChoice(
        meat: turkey,
        starch: rice,
        vegetable: greenBeans,
        forcedVegetableServedGrams: forcedGrams,
      ),
    );

    test('serves the forced grams', () {
      expect(forcedRation.vegetable.servedGrams, forcedGrams);
      expect(forcedRation.vegetable.energy, matchesWorkbook(25));
    });

    test('meat and starch fill the rest, keeping their ratio', () {
      const meatAndStarchEnergy = 1066 - 131.5573617 - 25;

      expect(
        forcedRation.meat.energy + forcedRation.starch.energy,
        closeTo(meatAndStarchEnergy, 1e-6),
      );
      expect(
        forcedRation.meat.energy /
            (forcedRation.meat.energy + forcedRation.starch.energy),
        matchesWorkbook(0.3573915061),
      );
      expect(
        forcedRation.totalEnergy,
        matchesWorkbook(charlyPlan.dailyEnergyTarget),
      );
    });
  });

  test('without kibble, the recipe covers the whole target', () {
    final homemadeOnly = DailyRation.compute(
      FeedingPlan(
        dailyEnergyTarget: recipe2.totalEnergy,
        recipe: recipe2,
        mealsPerDay: 2,
      ),
      const FoodChoice(meat: turkey, starch: pasta, vegetable: greenBeans),
    );

    expect(homemadeOnly.kibble, isNull);
    expect(homemadeOnly.scaleFactor, matchesWorkbook(1));
    expect(homemadeOnly.meat.servedGrams, matchesWorkbook(400));
    expect(homemadeOnly.starch.servedGrams, matchesWorkbook(780));
    expect(homemadeOnly.vegetable.servedGrams, matchesWorkbook(125));
    expect(homemadeOnly.supplement.rawGrams, matchesWorkbook(7));
  });

  group('fixedDoseSupplements', () {
    const taurineGrams = 1.0;
    const lCarnitineGrams = 2.5;
    final withCapsules = DailyRation.compute(
      const FeedingPlan(
        dailyEnergyTarget: 1498,
        recipe: recipe2,
        mealsPerDay: 3,
        kibble: Portion(food: hillsKibble, grams: 120),
        fixedDoseSupplements: [
          Portion(food: taurine, grams: taurineGrams),
          Portion(food: lCarnitine, grams: lCarnitineGrams),
        ],
      ),
      charlyChoice,
    );

    test('keeps the full dose whatever the scale factor', () {
      final [taurineLine, lCarnitineLine] = withCapsules.fixedDoseSupplements;

      expect(taurineLine.rawGrams, taurineGrams);
      expect(lCarnitineLine.rawGrams, lCarnitineGrams);
      expect(withCapsules.lines.sublist(withCapsules.lines.length - 2), [
        taurineLine,
        lCarnitineLine,
      ]);
    });

    test('leaves the scaled recipe unchanged', () {
      expect(withCapsules.scaleFactor, matchesWorkbook(0.5846993854));
      expect(withCapsules.meat.rawGrams, matchesWorkbook(311.8396722));
      expect(
        withCapsules.totalEnergy,
        matchesWorkbook(charlyPlan.dailyEnergyTarget),
      );
    });
  });
}
