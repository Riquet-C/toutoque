import '../../ration/domain/energy_target.dart';

const _monthsPerYear = 12;

class Dog {
  const Dog({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.currentWeightKg,
    required this.idealWeightKg,
    required this.isSterilised,
    required this.activityLevel,
    required this.breedGroup,
    required this.hasVetFollowedCondition,
  });

  final String id;
  final String name;
  final DateTime birthDate;
  final double currentWeightKg;
  final double idealWeightKg;
  final bool isSterilised;
  final ActivityLevel activityLevel;
  final BreedGroup breedGroup;

  /// A dog under veterinary care follows its vet's figure, never an estimate
  /// (Lefebvre leaves disease, k4, to the vet).
  final bool hasVetFollowedCondition;

  int ageInYears(DateTime today) {
    final months =
        (today.year - birthDate.year) * _monthsPerYear +
        today.month -
        birthDate.month -
        (today.day < birthDate.day ? 1 : 0);
    return months ~/ _monthsPerYear;
  }

  /// FEDIAF adult values start at 1 year: a puppy's energy is left to the vet.
  bool isPuppy(DateTime today) => ageInYears(today) < 1;

  /// Only a healthy adult can rely on a formula or on its stable intake.
  bool canEstimateEnergy(DateTime today) =>
      !hasVetFollowedCondition && !isPuppy(today);

  /// The app reads "senior" as the FEDIAF senior age class.
  bool isSenior(DateTime today) =>
      FediafAgeClass.fromAgeInYears(ageInYears(today)) == FediafAgeClass.senior;

  CoefficientEstimate energyEstimate(DateTime today) => CoefficientEstimate(
    idealWeightKg: idealWeightKg,
    breedGroup: breedGroup,
    activityLevel: activityLevel,
    isSterilisedOrSenior: isSterilised || isSenior(today),
  );

  FediafRange fediafRange(DateTime today) =>
      FediafRange(bodyWeightKg: idealWeightKg, ageInYears: ageInYears(today));

  Dog copyWith({
    String? id,
    String? name,
    DateTime? birthDate,
    double? currentWeightKg,
    double? idealWeightKg,
    bool? isSterilised,
    ActivityLevel? activityLevel,
    BreedGroup? breedGroup,
    bool? hasVetFollowedCondition,
  }) => Dog(
    id: id ?? this.id,
    name: name ?? this.name,
    birthDate: birthDate ?? this.birthDate,
    currentWeightKg: currentWeightKg ?? this.currentWeightKg,
    idealWeightKg: idealWeightKg ?? this.idealWeightKg,
    isSterilised: isSterilised ?? this.isSterilised,
    activityLevel: activityLevel ?? this.activityLevel,
    breedGroup: breedGroup ?? this.breedGroup,
    hasVetFollowedCondition:
        hasVetFollowedCondition ?? this.hasVetFollowedCondition,
  );
}
