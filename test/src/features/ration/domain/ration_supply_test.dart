import 'package:dog_ration/features/ration/domain/daily_ration.dart';
import 'package:dog_ration/features/ration/domain/ration_supply.dart';
import 'package:flutter_test/flutter_test.dart';

import 'charly_workbook.dart';

void main() {
  final ration = DailyRation.compute(charlyPlan, charlyChoice);

  group('MeatStock matches Préparation!B5:B10', () {
    final stock = MeatStock(dailyRation: ration, rawGrams: 4000);

    test('counts the full days the meat covers', () {
      expect(stock.exactDays, matchesWorkbook(12.8271043));
      expect(stock.fullDays, 12);
      expect(stock.batch.meat.rawGrams, matchesWorkbook(3742.076067));
      expect(stock.leftoverRawGrams, matchesWorkbook(257.9239332));
    });

    test('batch lines match Préparation!B18:C24', () {
      final [kibble, meat, starch, vegetable, rapeseed, salmon, supplement] =
          stock.batch.lines;

      expect(meat.rawGrams, matchesWorkbook(3742.076067));
      expect(meat.servedGrams, matchesWorkbook(2806.55705));
      expect(starch.rawGrams, matchesWorkbook(2018.534148));
      expect(starch.servedGrams, matchesWorkbook(5651.895616));
      expect(vegetable.servedGrams, matchesWorkbook(877.0490781));
      expect(rapeseed.rawGrams, matchesWorkbook(140.3278525));
      expect(salmon.rawGrams, matchesWorkbook(35.08196313));
      expect(supplement.rawGrams, matchesWorkbook(49.11474838));
      expect(kibble.rawGrams, matchesWorkbook(1440));
    });

    test('homemadeLines keep only what is cooked together', () {
      final [meat, starch, vegetable] = stock.batch.homemadeLines;

      expect(meat.food, turkey);
      expect(starch.servedGrams, matchesWorkbook(5651.895616));
      expect(vegetable.servedGrams, matchesWorkbook(877.0490781));
    });

    test('a batch day serves the dose of the ration, not the dose range', () {
      expect(
        stock.batch.lines.last.rawGrams / stock.fullDays,
        matchesWorkbook(4.092895698),
      );
    });
  });

  test('meat to buy for 7 days matches Préparation!B14', () {
    final week = RationSupply(dailyRation: ration, days: 7);

    expect(week.meat.rawGrams, matchesWorkbook(2182.877706));
  });

  group('shopping matches Courses!B7:G14', () {
    test('raw quantities for the usual periods', () {
      for (final (days, expectedMeat, expectedStarch) in [
        (7, 2182.877706, 1177.478253),
        (14, 4365.755411, 2354.956507),
        (30, 9355.190167, 5046.335371),
        (20, 6236.793445, 3364.223581),
      ]) {
        final supply = RationSupply(dailyRation: ration, days: days);
        final [_, meat, starch, ...] = supply.lines;

        expect(meat.rawGrams, matchesWorkbook(expectedMeat));
        expect(starch.rawGrams, matchesWorkbook(expectedStarch));
      }
    });

    test('costs for 30 days, rounded to the cent per line', () {
      final month = RationSupply(dailyRation: ration, days: 30);

      expect(month.lines.map((line) => line.rawCostCents), [
        2405,
        9327,
        777,
        548,
        105,
        167,
        672,
      ]);
      expect(month.rawCostCents, 14001);
    });

    test('foods without a price stay out of the total', () {
      final pastaRation = DailyRation.compute(
        charlyPlan,
        const FoodChoice(meat: turkey, starch: pasta, vegetable: greenBeans),
      );
      final month = RationSupply(dailyRation: pastaRation, days: 30);

      expect(month.lines[2].rawCostCents, isNull);
      expect(month.rawCostCents, 14001 - 777);
    });
  });

  group('daysCoveredBy (Courses!B16:B17)', () {
    test("a 600 g jar of Vit'i5 lasts at the served dose", () {
      expect(
        ration.supplement.daysCoveredBy(600),
        matchesWorkbook(600 / 4.092895698),
      );
    });

    test('500 g of salmon oil', () {
      expect(ration.oils.last.daysCoveredBy(500), matchesWorkbook(171.0280573));
    });
  });
}
