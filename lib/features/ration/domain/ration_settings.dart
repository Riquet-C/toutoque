/// What the owner can tune on top of the vet's prescription.
class RationSettings {
  const RationSettings({
    required this.dailyEnergyTarget,
    required this.kibbleGramsPerDay,
    required this.supplementGrams,
  });

  /// Kibble included, in kcal.
  final double dailyEnergyTarget;
  final double kibbleGramsPerDay;

  /// The supplement dose put in the recipe, which the prescription may set
  /// higher than the brand's.
  final double supplementGrams;

  RationSettings copyWith({
    double? dailyEnergyTarget,
    double? kibbleGramsPerDay,
    double? supplementGrams,
  }) => RationSettings(
    dailyEnergyTarget: dailyEnergyTarget ?? this.dailyEnergyTarget,
    kibbleGramsPerDay: kibbleGramsPerDay ?? this.kibbleGramsPerDay,
    supplementGrams: supplementGrams ?? this.supplementGrams,
  );
}
