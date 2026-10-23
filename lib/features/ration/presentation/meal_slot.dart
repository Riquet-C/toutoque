import '../../../l10n/app_localizations.dart';

enum MealSlot {
  single,
  morning,
  noon,
  evening;

  static List<MealSlot> forMealsPerDay(int mealsPerDay) =>
      switch (mealsPerDay) {
        1 => const [single],
        2 => const [morning, evening],
        _ => const [morning, noon, evening],
      };

  String label(AppLocalizations l10n) => switch (this) {
    single => l10n.mealSingle,
    morning => l10n.mealMorning,
    noon => l10n.mealNoon,
    evening => l10n.mealEvening,
  };

  String title(AppLocalizations l10n, String dogName) => switch (this) {
    single => l10n.todayTitleSingle(dogName),
    morning => l10n.todayTitleMorning(dogName),
    noon => l10n.todayTitleNoon(dogName),
    evening => l10n.todayTitleEvening(dogName),
  };
}
