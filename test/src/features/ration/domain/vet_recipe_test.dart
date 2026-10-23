import 'package:dog_ration/features/ration/domain/food.dart';
import 'package:dog_ration/features/ration/domain/vet_recipe.dart';
import 'package:flutter_test/flutter_test.dart';

import 'charly_workbook.dart';

const _announcedKcal = 1590.0;

void main() {
  group('energy (Recettes véto!B19:C24)', () {
    test('recipe 1, raw chicken', () {
      expect(recipe1.meat.energy, matchesWorkbook(357.5));
      expect(recipe1.starch.energy, matchesWorkbook(1187.5));
      expect(recipe1.vegetable.energy, matchesWorkbook(45));
      expect(recipe1.foodsEnergy, matchesWorkbook(1590));
      expect(recipe1.oilsEnergy, matchesWorkbook(225));
      expect(recipe1.totalEnergy, matchesWorkbook(1815));
    });

    test('recipe 2, cooked turkey', () {
      expect(recipe2.meat.energy, matchesWorkbook(560));
      expect(recipe2.starch.energy, matchesWorkbook(1006.909091));
      expect(recipe2.vegetable.energy, matchesWorkbook(31.25));
      expect(recipe2.foodsEnergy, matchesWorkbook(1598.159091));
      expect(recipe2.oilsEnergy, matchesWorkbook(225));
      expect(recipe2.totalEnergy, matchesWorkbook(1823.159091));
    });
  });

  test('energyShareOf matches Recettes véto!C29:C31', () {
    expect(recipe2.energyShareOf(recipe2.meat), matchesWorkbook(0.3504031627));
    expect(
      recipe2.energyShareOf(recipe2.starch),
      matchesWorkbook(0.6300430893),
    );
    expect(
      recipe2.energyShareOf(recipe2.vegetable),
      matchesWorkbook(0.01955374792),
    );
  });

  test('withSupplementGrams only changes the supplement dose', () {
    final lowered = recipe2.withSupplementGrams(7);

    expect(lowered.supplement.grams, 7);
    expect(lowered.supplement.food, recipe2.supplement.food);
    expect(lowered.totalEnergy, matchesWorkbook(recipe2.totalEnergy));
  });

  test('meatShareOfMeatAndStarch matches Ration!B15', () {
    expect(recipe2.meatShareOfMeatAndStarch, matchesWorkbook(0.3573915061));
  });

  group(
    'calibration against the 1590 kcal announced (Recettes véto!B26:C27)',
    () {
      test('computes the gap of the foods alone', () {
        expect(recipe1.calibrationGap(_announcedKcal), matchesWorkbook(0));
        expect(
          recipe2.calibrationGap(_announcedKcal),
          matchesWorkbook(0.005131503716),
        );
      });

      test('accepts a gap up to 5 %', () {
        expect(recipe1.isCalibratedWith(_announcedKcal), isTrue);
        expect(recipe2.isCalibratedWith(_announcedKcal), isTrue);
      });

      test('rejects raw chicken misread as cooked', () {
        const misreadRecipe = VetRecipe(
          name: 'Ration 1',
          meat: Portion(food: chicken, grams: 325, basis: WeightBasis.cooked),
          starch: Portion(food: rice, grams: 950, basis: WeightBasis.cooked),
          vegetable: Portion(
            food: zucchini,
            grams: 250,
            basis: WeightBasis.cooked,
          ),
          oils: [],
          supplement: Portion(food: vitI5, grams: 24),
        );

        expect(misreadRecipe.isCalibratedWith(_announcedKcal), isFalse);
      });
    },
  );
}
