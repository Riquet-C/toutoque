import 'package:dog_ration/features/dogs/data/dog_repository.dart';
import 'package:dog_ration/features/ration/domain/energy_target.dart';
import 'package:flutter_test/flutter_test.dart';

/// 28.2^0.75, Charly's ideal weight raised to the metabolic exponent.
const _charlyMetabolicWeight = 12.2373;

void main() {
  final dayBeforeSecondBirthday = DateTime(2026, 10, 23);
  final secondBirthday = DateTime(2026, 10, 24);

  test('turns a year older on the birthday, not before', () {
    expect(charly.ageInYears(dayBeforeSecondBirthday), 1);
    expect(charly.ageInYears(secondBirthday), 2);
  });

  test('a dog under one year is a puppy and cannot be estimated', () {
    final puppy = charly.copyWith(
      birthDate: DateTime(2026, 3, 1),
      hasVetFollowedCondition: false,
    );

    expect(puppy.isPuppy(secondBirthday), isTrue);
    expect(puppy.canEstimateEnergy(secondBirthday), isFalse);
  });

  test('a dog followed for a disease cannot be estimated', () {
    expect(charly.canEstimateEnergy(secondBirthday), isFalse);
  });

  test("Charly's estimate: K of 0.8 at 28.2 kg ideal weight", () {
    final estimate = charly.energyEstimate(secondBirthday);

    expect(estimate.coefficient, 0.8);
    expect(
      estimate.dailyKcal,
      closeTo(0.8 * 130 * _charlyMetabolicWeight, 0.1),
    );
  });

  test('a senior counts as sterilised, without stacking both', () {
    final seniorIntact = charly.copyWith(
      birthDate: DateTime(2016, 1, 1),
      isSterilised: false,
    );

    expect(seniorIntact.isSenior(secondBirthday), isTrue);
    expect(seniorIntact.energyEstimate(secondBirthday).coefficient, 0.8);
  });

  test('the FEDIAF range follows the age class at the ideal weight', () {
    final range = charly.fediafRange(secondBirthday);

    expect(range.ageClass, FediafAgeClass.youngAdult);
    expect(range.lowKcal, closeTo(125 * _charlyMetabolicWeight, 0.1));
    expect(range.highKcal, closeTo(140 * _charlyMetabolicWeight, 0.1));
  });
}
