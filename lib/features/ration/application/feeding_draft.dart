import '../domain/feeding_setup.dart';

const _gramsReference = 100;

/// How a dog is fed, while it is being chosen or changed.
class FeedingDraft {
  const FeedingDraft({
    this.style,
    this.kibbleName = '',
    this.kibbleKcalPer100g,
    this.kibbleGramsPerDay,
  });

  FeedingDraft.fromSetup(
    FeedingSetup setup, {
    required double kibbleGramsPerDay,
  }) : this(
         style: setup.style,
         kibbleName: setup.kibble?.name ?? '',
         kibbleKcalPer100g: setup.kibble?.rawKcalPer100g,
         kibbleGramsPerDay: kibbleGramsPerDay == 0 ? null : kibbleGramsPerDay,
       );

  final FeedingStyle? style;
  final String kibbleName;
  final double? kibbleKcalPer100g;

  /// Only asked when kibble shares the bowl with a homemade ration.
  final double? kibbleGramsPerDay;

  bool get isMixed => style == FeedingStyle.homemadeWithKibble;

  /// Only once [isComplete].
  FeedingSetup get setup {
    final style = this.style!;
    return FeedingSetup(
      style: style,
      kibble: style.usesKibble
          ? kibbleFood(name: kibbleName.trim(), kcalPer100g: kibbleKcalPer100g!)
          : null,
    );
  }

  /// Kibble alone gets its grams from the target, a homemade ration none.
  double get mixedKibbleGramsPerDay => isMixed ? kibbleGramsPerDay! : 0;

  /// The kibble given next to a homemade ration must leave it some energy.
  bool leavesRoomForHomemade(double? targetKcal) {
    final grams = kibbleGramsPerDay;
    final kcalPer100g = kibbleKcalPer100g;
    if (!isMixed ||
        grams == null ||
        kcalPer100g == null ||
        targetKcal == null) {
      return true;
    }
    return grams * kcalPer100g / _gramsReference < targetKcal;
  }

  bool isComplete(double? targetKcal) {
    final style = this.style;
    if (style == null) return false;
    if (!style.usesKibble) return true;
    final kibbleIsKnown =
        kibbleName.trim().isNotEmpty && _isPositive(kibbleKcalPer100g);
    if (!isMixed) return kibbleIsKnown;
    return kibbleIsKnown &&
        _isPositive(kibbleGramsPerDay) &&
        leavesRoomForHomemade(targetKcal);
  }

  static bool _isPositive(double? value) => value != null && value > 0;

  FeedingDraft copyWith({
    FeedingStyle? style,
    String? kibbleName,
    double? Function()? kibbleKcalPer100g,
    double? Function()? kibbleGramsPerDay,
  }) => FeedingDraft(
    style: style ?? this.style,
    kibbleName: kibbleName ?? this.kibbleName,
    kibbleKcalPer100g: kibbleKcalPer100g == null
        ? this.kibbleKcalPer100g
        : kibbleKcalPer100g(),
    kibbleGramsPerDay: kibbleGramsPerDay == null
        ? this.kibbleGramsPerDay
        : kibbleGramsPerDay(),
  );
}
