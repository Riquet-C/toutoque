import 'food.dart';

enum FeedingStyle {
  kibbleOnly,
  homemade,
  homemadeWithKibble;

  bool get usesKibble => this != homemade;
}

/// How a dog is fed, chosen when it is created.
class FeedingSetup {
  const FeedingSetup({required this.style, this.kibble});

  final FeedingStyle style;

  /// Present whenever the style uses kibble.
  final Food? kibble;
}

/// A kibble known only by what its bag prints.
Food kibbleFood({required String name, required double kcalPer100g}) => Food(
  name: name,
  category: FoodCategory.kibble,
  rawKcalPer100g: kcalPer100g,
);
