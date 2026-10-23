import 'package:dog_ration/features/ration/domain/energy_target.dart';
import 'package:flutter_test/flutter_test.dart';

import 'charly_workbook.dart';

const _kcalPrecision = 0.5;

void main() {
  test('maintenanceEnergyRequirement is 130 × ideal weight^0.75', () {
    expect(
      maintenanceEnergyRequirement(charlyIdealWeightKg),
      closeTo(1590.85, _kcalPrecision),
    );
  });

  test('idealWeightKg removes 10 % of body weight per condition point', () {
    expect(idealWeightKg(currentWeightKg: 30, bodyConditionScore: 7), 25);
    expect(idealWeightKg(currentWeightKg: 28.2, bodyConditionScore: 5), 28.2);
    expect(idealWeightKg(currentWeightKg: 18, bodyConditionScore: 3), 22.5);
  });

  group('StableWeightIntake', () {
    const history = StableWeightIntake(dailyGrams: 380, kcalPer100g: 360);

    test('matches Paramètres!B16', () {
      expect(history.dailyKcal, matchesWorkbook(1368));
    });

    test('gives the observed coefficient', () {
      expect(history.coefficientFor(charlyIdealWeightKg), closeTo(0.86, 0.01));
    });
  });

  test('VetPrescribedEnergy gives the coefficient the vet used', () {
    const vetNutriFigure = VetPrescribedEnergy(1588.2);

    expect(
      vetNutriFigure.coefficientFor(charlyIdealWeightKg),
      closeTo(1, 0.01),
    );
  });

  group('CoefficientEstimate', () {
    test('multiplies breed, activity and physiological coefficients', () {
      const sterilisedStandardDog = CoefficientEstimate(
        idealWeightKg: charlyIdealWeightKg,
        breedGroup: BreedGroup.other,
        activityLevel: ActivityLevel.normalThreeHours,
        isSterilisedOrSenior: true,
      );

      expect(sterilisedStandardDog.coefficient, 0.8);
      expect(sterilisedStandardDog.dailyKcal, closeTo(1272.68, _kcalPrecision));
    });

    test('matches the 20 kg example of docs/sources-nutrition.md', () {
      const estimate = CoefficientEstimate(
        idealWeightKg: 20,
        breedGroup: BreedGroup.other,
        activityLevel: ActivityLevel.normalThreeHours,
        isSterilisedOrSenior: true,
      );

      expect(estimate.dailyKcal, closeTo(984, _kcalPrecision));
    });

    test('never starts below K = 0.5', () {
      const estimate = CoefficientEstimate(
        idealWeightKg: 20,
        breedGroup: BreedGroup.nordicRetrieverOrNewfoundland,
        activityLevel: ActivityLevel.lethargic,
        isSterilisedOrSenior: true,
      );

      expect(estimate.coefficient, 0.5);
      expect(estimate.dailyKcal, closeTo(615, _kcalPrecision));
    });
  });

  group('FediafRange', () {
    test('matches the 20 kg examples of docs/sources-nutrition.md', () {
      final range = FediafRange(bodyWeightKg: 20, ageInYears: 5);

      expect(range.ageClass, FediafAgeClass.adult);
      expect(range.lowKcal, closeTo(898, _kcalPrecision));
      expect(range.highKcal, closeTo(1229, _kcalPrecision));
      expect(range.contains(984), isTrue);
      expect(range.contains(1300), isFalse);
    });

    test('picks the age class of Table VII-6', () {
      expect(FediafAgeClass.fromAgeInYears(1), FediafAgeClass.youngAdult);
      expect(FediafAgeClass.fromAgeInYears(2), FediafAgeClass.youngAdult);
      expect(FediafAgeClass.fromAgeInYears(3), FediafAgeClass.adult);
      expect(FediafAgeClass.fromAgeInYears(7), FediafAgeClass.adult);
      expect(FediafAgeClass.fromAgeInYears(8), FediafAgeClass.senior);
    });

    test('leaves puppies to the vet', () {
      expect(() => FediafAgeClass.fromAgeInYears(0), throwsArgumentError);
    });
  });
}
