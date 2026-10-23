import 'package:dog_ration/features/ration/domain/food.dart';
import 'package:flutter_test/flutter_test.dart';

import 'charly_workbook.dart';

void main() {
  group('cookedKcalPer100g', () {
    test('matches Paramètres!D25:D32', () {
      expect(chicken.cookedKcalPer100g, matchesWorkbook(146.6666667));
      expect(turkey.cookedKcalPer100g, matchesWorkbook(140));
      expect(rice.cookedKcalPer100g, matchesWorkbook(125));
      expect(pasta.cookedKcalPer100g, matchesWorkbook(129.0909091));
      expect(greenBeans.cookedKcalPer100g, matchesWorkbook(25));
      expect(zucchini.cookedKcalPer100g, matchesWorkbook(18));
      expect(salmonOil.cookedKcalPer100g, matchesWorkbook(900));
    });
  });

  group('Portion.energy', () {
    test('reads the density matching the weight basis', () {
      const rawTurkey = Portion(food: turkey, grams: 400);
      const cookedTurkey = Portion(
        food: turkey,
        grams: 400,
        basis: WeightBasis.cooked,
      );

      expect(rawTurkey.energy, matchesWorkbook(420));
      expect(cookedTurkey.energy, matchesWorkbook(560));
    });
  });

  group('roundForWeighing', () {
    test('keeps whole grams for meat, starch, vegetable and kibble', () {
      expect(FoodCategory.meat.roundForWeighing(311.8396722), 312);
      expect(FoodCategory.starch.roundForWeighing(168.2111790), 168);
      expect(FoodCategory.vegetable.roundForWeighing(73.08742318), 73);
      expect(FoodCategory.kibble.roundForWeighing(120), 120);
    });

    test('keeps one decimal for oils and supplement', () {
      expect(FoodCategory.oil.roundForWeighing(11.69398771), 11.7);
      expect(FoodCategory.oil.roundForWeighing(2.923496927), 2.9);
      expect(FoodCategory.supplement.roundForWeighing(4.092895698), 4.1);
    });
  });
}
