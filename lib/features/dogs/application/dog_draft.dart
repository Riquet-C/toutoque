import '../../ration/domain/energy_target.dart';
import '../../ration/domain/energy_target.dart' as energy_target;
import '../../ration/application/feeding_draft.dart';
import '../domain/dog.dart';

enum IdealWeightSource { known, bodyCondition }

enum EnergyMethod { estimate, stableIntake, vetFigure }

enum DogFormStep { name, birth, weight, lifestyle, target, feeding }

const _defaultMealsPerDay = 2;
const _idForANewDog = '';

/// What the creation steps have gathered so far. Every answer stays optional
/// until its step asks for it.
class DogDraft {
  const DogDraft({
    this.name = '',
    this.birthDate,
    this.isSterilised,
    this.currentWeightKg,
    this.idealWeightSource = IdealWeightSource.known,
    this.knownIdealWeightKg,
    this.bodyConditionScore,
    this.activityLevel,
    this.breedGroup,
    this.hasVetFollowedCondition,
    this.energyMethod,
    this.vetKcal,
    this.stableIntakeGrams,
    this.stableIntakeKcalPer100g,
    this.feeding = const FeedingDraft(),
    this.mealsPerDay = _defaultMealsPerDay,
  });

  DogDraft.fromDog(Dog dog)
    : this(
        name: dog.name,
        birthDate: dog.birthDate,
        isSterilised: dog.isSterilised,
        currentWeightKg: dog.currentWeightKg,
        knownIdealWeightKg: dog.idealWeightKg,
        activityLevel: dog.activityLevel,
        breedGroup: dog.breedGroup,
        hasVetFollowedCondition: dog.hasVetFollowedCondition,
      );

  final String name;
  final DateTime? birthDate;
  final bool? isSterilised;
  final double? currentWeightKg;
  final IdealWeightSource idealWeightSource;
  final double? knownIdealWeightKg;
  final int? bodyConditionScore;
  final ActivityLevel? activityLevel;
  final BreedGroup? breedGroup;
  final bool? hasVetFollowedCondition;
  final EnergyMethod? energyMethod;
  final double? vetKcal;
  final double? stableIntakeGrams;
  final double? stableIntakeKcalPer100g;
  final FeedingDraft feeding;
  final int mealsPerDay;

  double? get idealWeightKg {
    final currentWeightKg = this.currentWeightKg;
    final bodyConditionScore = this.bodyConditionScore;
    return switch (idealWeightSource) {
      IdealWeightSource.known => knownIdealWeightKg,
      IdealWeightSource.bodyCondition =>
        currentWeightKg == null || bodyConditionScore == null
            ? null
            : energy_target.idealWeightKg(
                currentWeightKg: currentWeightKg,
                bodyConditionScore: bodyConditionScore,
              ),
    };
  }

  /// Every field the profile needs, once the steps up to the lifestyle one
  /// are complete.
  Dog get profile => Dog(
    id: _idForANewDog,
    name: name.trim(),
    birthDate: birthDate!,
    currentWeightKg: currentWeightKg!,
    idealWeightKg: idealWeightKg!,
    isSterilised: isSterilised!,
    activityLevel: activityLevel!,
    breedGroup: breedGroup!,
    hasVetFollowedCondition: hasVetFollowedCondition!,
  );

  /// A sick dog or a puppy only gets its vet's figure.
  List<EnergyMethod> availableMethods(DateTime today) =>
      profile.canEstimateEnergy(today)
      ? EnergyMethod.values
      : const [EnergyMethod.vetFigure];

  /// The only method left needs no choosing.
  EnergyMethod? chosenMethod(DateTime today) {
    final methods = availableMethods(today);
    if (methods.length == 1) return methods.single;
    return methods.contains(energyMethod) ? energyMethod : null;
  }

  EnergyTarget? energyTarget(DateTime today) {
    final method = chosenMethod(today);
    if (method == null) return null;
    final vetKcal = this.vetKcal;
    final stableIntakeGrams = this.stableIntakeGrams;
    final stableIntakeKcalPer100g = this.stableIntakeKcalPer100g;
    return switch (method) {
      EnergyMethod.estimate => profile.energyEstimate(today),
      EnergyMethod.vetFigure =>
        vetKcal == null ? null : VetPrescribedEnergy(vetKcal),
      EnergyMethod.stableIntake =>
        stableIntakeGrams == null || stableIntakeKcalPer100g == null
            ? null
            : StableWeightIntake(
                dailyGrams: stableIntakeGrams,
                kcalPer100g: stableIntakeKcalPer100g,
              ),
    };
  }

  bool isComplete(DogFormStep step, DateTime today) => switch (step) {
    DogFormStep.name => name.trim().isNotEmpty,
    DogFormStep.birth => birthDate != null && isSterilised != null,
    DogFormStep.weight =>
      _isPositive(currentWeightKg) && _isPositive(idealWeightKg),
    DogFormStep.lifestyle =>
      activityLevel != null &&
          breedGroup != null &&
          hasVetFollowedCondition != null,
    DogFormStep.target => _isPositive(energyTarget(today)?.dailyKcal),
    DogFormStep.feeding => feeding.isComplete(energyTarget(today)?.dailyKcal),
  };

  static bool _isPositive(double? value) => value != null && value > 0;

  DogDraft copyWith({
    String? name,
    DateTime? birthDate,
    bool? isSterilised,
    double? Function()? currentWeightKg,
    IdealWeightSource? idealWeightSource,
    double? Function()? knownIdealWeightKg,
    int? bodyConditionScore,
    ActivityLevel? activityLevel,
    BreedGroup? breedGroup,
    bool? hasVetFollowedCondition,
    EnergyMethod? energyMethod,
    double? Function()? vetKcal,
    double? Function()? stableIntakeGrams,
    double? Function()? stableIntakeKcalPer100g,
    FeedingDraft? feeding,
    int? mealsPerDay,
  }) => DogDraft(
    name: name ?? this.name,
    birthDate: birthDate ?? this.birthDate,
    isSterilised: isSterilised ?? this.isSterilised,
    currentWeightKg: currentWeightKg == null
        ? this.currentWeightKg
        : currentWeightKg(),
    idealWeightSource: idealWeightSource ?? this.idealWeightSource,
    knownIdealWeightKg: knownIdealWeightKg == null
        ? this.knownIdealWeightKg
        : knownIdealWeightKg(),
    bodyConditionScore: bodyConditionScore ?? this.bodyConditionScore,
    activityLevel: activityLevel ?? this.activityLevel,
    breedGroup: breedGroup ?? this.breedGroup,
    hasVetFollowedCondition:
        hasVetFollowedCondition ?? this.hasVetFollowedCondition,
    energyMethod: energyMethod ?? this.energyMethod,
    vetKcal: vetKcal == null ? this.vetKcal : vetKcal(),
    stableIntakeGrams: stableIntakeGrams == null
        ? this.stableIntakeGrams
        : stableIntakeGrams(),
    stableIntakeKcalPer100g: stableIntakeKcalPer100g == null
        ? this.stableIntakeKcalPer100g
        : stableIntakeKcalPer100g(),
    feeding: feeding ?? this.feeding,
    mealsPerDay: mealsPerDay ?? this.mealsPerDay,
  );
}
