import 'package:dog_ration/features/ration/domain/daily_ration.dart';
import 'package:dog_ration/features/ration/domain/pantry.dart';
import 'package:dog_ration/features/ration/domain/shopping_list.dart';
import 'package:flutter_test/flutter_test.dart';

import 'charly_workbook.dart';

final _now = DateTime(2026, 10, 23, 18);

void main() {
  final ration = DailyRation.compute(charlyPlan, charlyChoice);

  group('StockRecord', () {
    const dailyGrams = 120.0;
    final counted = StockRecord(grams: 1200, countedAt: _now);

    test('goes down by the daily need', () {
      final threeDaysLater = _now.add(const Duration(days: 3));

      expect(counted.gramsAt(threeDaysLater, dailyGrams: dailyGrams), 840);
    });

    test('never goes below zero', () {
      final monthLater = _now.add(const Duration(days: 30));

      expect(counted.gramsAt(monthLater, dailyGrams: dailyGrams), 0);
    });
  });

  group('ShoppingList for 14 days with an empty pantry', () {
    final list = ShoppingList.of(
      ration,
      const Pantry(),
      ShoppingPeriod(days: 14, from: _now),
    );

    test('puts every food to buy', () {
      expect(list.toBuy, hasLength(ration.lines.length));
      expect(list.inStock, isEmpty);
    });

    test('asks for 14 days of each food, raw', () {
      final meat = list.toBuy.firstWhere((item) => item.food == turkey);

      expect(meat.missingGrams, matchesWorkbook(4365.755411));
      expect(meat.daysLeft, 0);
    });
  });

  test('freezer boxes cover meat, starch and vegetable only', () {
    final list = ShoppingList.of(
      ration,
      const Pantry(freezerBoxes: 9),
      ShoppingPeriod(days: 14, from: _now),
    );
    final meat = list.toBuy.firstWhere((item) => item.food == turkey);
    final kibble = list.toBuy.firstWhere((item) => item.food == hillsKibble);

    expect(meat.daysLeft, 9);
    expect(meat.missingGrams, matchesWorkbook(5 * 311.8396722));
    expect(kibble.daysLeft, 0);
  });

  test('a cupboard that lasts the period is still in stock', () {
    final pantry = const Pantry().withStock(
      hillsKibble.name,
      StockRecord(grams: 12000, countedAt: _now),
    );
    final list = ShoppingList.of(
      ration,
      pantry,
      ShoppingPeriod(days: 14, from: _now.add(const Duration(days: 10))),
    );
    final kibble = list.inStock.single;

    expect(kibble.food, hillsKibble);
    expect(kibble.daysLeft, 90);
  });

  test('raw homemade stock does not go down day by day', () {
    final pantry = const Pantry().withStock(
      rice.name,
      StockRecord(grams: 1000, countedAt: _now),
    );
    final list = ShoppingList.of(
      ration,
      pantry,
      ShoppingPeriod(days: 14, from: _now.add(const Duration(days: 30))),
    );
    final riceItem = list.toBuy.firstWhere((item) => item.food == rice);

    expect(riceItem.daysLeft, matchesWorkbook(1000 / 168.2111790));
  });
}
