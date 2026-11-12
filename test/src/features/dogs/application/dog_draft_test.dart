import 'package:dog_ration/features/dogs/application/dog_draft.dart';
import 'package:dog_ration/features/ration/domain/energy_target.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 10, 27);

final _healthyAdult = DogDraft(
  name: 'Rex',
  birthDate: DateTime(2020, 5, 1),
  isSterilised: true,
  currentWeightKg: 20,
  knownIdealWeightKg: 20,
  activityLevel: ActivityLevel.normalThreeHours,
  breedGroup: BreedGroup.other,
  hasVetFollowedCondition: false,
);

void main() {
  test('a blank name does not complete the first step', () {
    expect(
      const DogDraft(name: '  ').isComplete(DogFormStep.name, _today),
      isFalse,
    );
    expect(
      const DogDraft(name: 'Rex').isComplete(DogFormStep.name, _today),
      isTrue,
    );
  });

  test('the ideal weight comes from the body condition score', () {
    final draft = const DogDraft(
      currentWeightKg: 30,
      idealWeightSource: IdealWeightSource.bodyCondition,
      bodyConditionScore: 7,
    );

    expect(draft.idealWeightKg, 25);
    expect(draft.isComplete(DogFormStep.weight, _today), isTrue);
  });

  test('a healthy adult can use every method', () {
    expect(_healthyAdult.availableMethods(_today), EnergyMethod.values);
    expect(_healthyAdult.chosenMethod(_today), isNull);
    expect(_healthyAdult.isComplete(DogFormStep.target, _today), isFalse);
  });

  test('the estimate gives K = 0.8 for a sterilised dog of 20 kg', () {
    final draft = _healthyAdult.copyWith(energyMethod: EnergyMethod.estimate);

    expect(draft.energyTarget(_today)!.dailyKcal, closeTo(984, 1));
    expect(draft.isComplete(DogFormStep.target, _today), isTrue);
  });

  test('the stable intake is the energy eaten each day', () {
    final draft = _healthyAdult.copyWith(
      energyMethod: EnergyMethod.stableIntake,
      stableIntakeGrams: () => 300,
      stableIntakeKcalPer100g: () => 360,
    );

    expect(draft.energyTarget(_today)!.dailyKcal, 1080);
  });

  test('a dog followed for a disease only gets the vet figure', () {
    final draft = _healthyAdult.copyWith(
      hasVetFollowedCondition: true,
      energyMethod: EnergyMethod.estimate,
    );

    expect(draft.availableMethods(_today), [EnergyMethod.vetFigure]);
    expect(draft.chosenMethod(_today), EnergyMethod.vetFigure);
    expect(draft.energyTarget(_today), isNull);
    expect(
      draft.copyWith(vetKcal: () => 1498).energyTarget(_today)!.dailyKcal,
      1498,
    );
  });
}
