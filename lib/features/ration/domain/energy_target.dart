import 'dart:math';

/// Maintenance energy requirement = 130 × ideal weight^0.75 (Lefebvre,
/// "Nutrition vétérinaire du chien et du chat", eq. 1.3, from NRC 2006).
/// See docs/sources-nutrition.md.
const _maintenanceKcalPerMetabolicKg = 130.0;
const _metabolicWeightExponent = 0.75;

/// Lefebvre, p. 21: a first estimate should not go below three coefficients
/// at 0.8. Weight follow-up has no such floor.
const _firstEstimateMinimumCoefficient = 0.5;

const _idealBodyConditionScore = 5;
const _bodyWeightPercentPerConditionPoint = 10;
const _percent = 100;

const _densityReferenceGrams = 100;

const _youngAdultMaxAgeInYears = 2;
const _adultMaxAgeInYears = 7;

double metabolicBodyWeight(double bodyWeightKg) =>
    pow(bodyWeightKg, _metabolicWeightExponent).toDouble();

double maintenanceEnergyRequirement(double idealWeightKg) =>
    _maintenanceKcalPerMetabolicKg * metabolicBodyWeight(idealWeightKg);

/// Lefebvre, eq. 1.1, with the body condition score out of 9.
double idealWeightKg({
  required double currentWeightKg,
  required int bodyConditionScore,
}) =>
    currentWeightKg *
    _percent /
    (_percent +
        (bodyConditionScore - _idealBodyConditionScore) *
            _bodyWeightPercentPerConditionPoint);

/// The three ways of setting the daily energy target. Each one boils down to
/// a coefficient K applied to the maintenance requirement, which weight
/// follow-up then corrects.
sealed class EnergyTarget {
  const EnergyTarget();

  /// Kibble included, in kcal.
  double get dailyKcal;

  double coefficientFor(double idealWeightKg) =>
      dailyKcal / maintenanceEnergyRequirement(idealWeightKg);
}

/// The intake that kept the dog's weight stable: a direct measure of its
/// real need ("K observé"), valid only for a healthy adult at its ideal body
/// condition (Lefebvre, p. 21). A sick or underweight dog follows the vet.
class StableWeightIntake extends EnergyTarget {
  const StableWeightIntake({
    required this.dailyGrams,
    required this.kcalPer100g,
  });

  final double dailyGrams;
  final double kcalPer100g;

  @override
  double get dailyKcal => dailyGrams * kcalPer100g / _densityReferenceGrams;
}

class VetPrescribedEnergy extends EnergyTarget {
  const VetPrescribedEnergy(this.dailyKcal);

  @override
  final double dailyKcal;
}

/// Lefebvre, Tables 1.2 to 1.4. Ranges keep their lower bound: start low and
/// let the weight curve raise it.
enum BreedGroup {
  nordicRetrieverOrNewfoundland(0.8),
  beagleOrCocker(0.9),
  sighthoundOrDogoArgentino(1.1),
  other(1);

  const BreedGroup(this.coefficient);

  final double coefficient;
}

enum ActivityLevel {
  lethargic(0.7),
  sedentaryUnderOneHour(0.8),
  calmOneToTwoHours(0.9),
  normalThreeHours(1),
  activeOverThreeHours(1.1);

  const ActivityLevel(this.coefficient);

  final double coefficient;
}

const _sterilisedOrSeniorCoefficient = 0.8;
const _intactAdultCoefficient = 1.0;

class CoefficientEstimate extends EnergyTarget {
  const CoefficientEstimate({
    required this.idealWeightKg,
    required this.breedGroup,
    required this.activityLevel,
    required this.isSterilisedOrSenior,
  });

  final double idealWeightKg;
  final BreedGroup breedGroup;
  final ActivityLevel activityLevel;
  final bool isSterilisedOrSenior;

  double get coefficient {
    final physiologicalCoefficient = isSterilisedOrSenior
        ? _sterilisedOrSeniorCoefficient
        : _intactAdultCoefficient;
    final product =
        breedGroup.coefficient *
        activityLevel.coefficient *
        physiologicalCoefficient;
    return max(product, _firstEstimateMinimumCoefficient);
  }

  @override
  double get dailyKcal =>
      coefficient * maintenanceEnergyRequirement(idealWeightKg);
}

/// FEDIAF 2024, Table VII-6, in kcal per kg^0.75: shown next to the target
/// as a cross-check, not used to set it.
enum FediafAgeClass {
  youngAdult(low: 125, high: 140),
  adult(low: 95, high: 130),
  senior(low: 80, high: 120);

  const FediafAgeClass({required this.low, required this.high});

  final double low;
  final double high;

  /// Puppies are left to the vet: the FEDIAF adult table starts at 1 year.
  static FediafAgeClass fromAgeInYears(int ageInYears) {
    if (ageInYears < 1) {
      throw ArgumentError.value(
        ageInYears,
        'ageInYears',
        'FEDIAF adult values start at 1 year, puppies are left to the vet',
      );
    }
    if (ageInYears <= _youngAdultMaxAgeInYears) return youngAdult;
    if (ageInYears <= _adultMaxAgeInYears) return adult;
    return senior;
  }
}

class FediafRange {
  FediafRange({required this.bodyWeightKg, required int ageInYears})
    : ageClass = FediafAgeClass.fromAgeInYears(ageInYears);

  final double bodyWeightKg;
  final FediafAgeClass ageClass;

  double get lowKcal => ageClass.low * metabolicBodyWeight(bodyWeightKg);

  double get highKcal => ageClass.high * metabolicBodyWeight(bodyWeightKg);

  bool contains(double dailyKcal) =>
      dailyKcal >= lowKcal && dailyKcal <= highKcal;
}
