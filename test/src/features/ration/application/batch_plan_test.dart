import 'package:dog_ration/features/ration/application/batch_plan.dart';
import 'package:dog_ration/features/ration/domain/daily_ration.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/charly_workbook.dart';

void main() {
  final ration = DailyRation.compute(charlyPlan, charlyChoice);

  group('BatchPlan for 4 kg of turkey (Préparation!B5:C20)', () {
    final plan = BatchPlan.of(ration, rawMeatGrams: 4000);

    test('counts full days and what is left', () {
      expect(plan.days, 12);
      expect(plan.coversOneDay, isTrue);
      expect(plan.leftoverRawMeatGrams, 258);
      expect(plan.meat, turkey);
    });

    test('lists what to cook, raw and cooked', () {
      expect(plan.toCook.map((item) => (item.rawGrams, item.cookedGrams)), [
        (3742, 2807),
        (2019, 5652),
        (877, 877),
      ]);
      expect(plan.toCook.last.changesWeightWhenCooked, isFalse);
    });

    test('lists what goes in each daily box, cooked', () {
      expect(plan.perBox.map((item) => item.cookedGrams), [234, 471, 73]);
      expect(plan.boxGrams, 778);
    });
  });

  test('BatchPlan says when the meat does not cover one day', () {
    final plan = BatchPlan.of(ration, rawMeatGrams: 200);

    expect(plan.days, 0);
    expect(plan.coversOneDay, isFalse);
    expect(plan.dailyRawMeatGrams, 312);
  });
}
