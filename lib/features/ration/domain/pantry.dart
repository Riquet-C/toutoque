import 'dart:math';

const _minutesPerDay = Duration.minutesPerDay;

/// A quantity counted at a given time.
class StockRecord {
  const StockRecord({required this.grams, required this.countedAt});

  final double grams;
  final DateTime countedAt;

  /// What should be left now if [dailyGrams] went every day since the count.
  double gramsAt(DateTime now, {required double dailyGrams}) {
    final elapsedDays = now.difference(countedAt).inMinutes / _minutesPerDay;
    return max(0, grams - dailyGrams * elapsedDays);
  }
}

/// What is at home: food in the cupboard, keyed by food name, and daily
/// boxes in the freezer.
class Pantry {
  const Pantry({this.stock = const {}, this.freezerBoxes = 0});

  final Map<String, StockRecord> stock;
  final int freezerBoxes;

  double gramsOf(
    String foodName, {
    required DateTime at,
    required double dailyGrams,
  }) => stock[foodName]?.gramsAt(at, dailyGrams: dailyGrams) ?? 0;

  Pantry withStock(String foodName, StockRecord record) =>
      Pantry(stock: {...stock, foodName: record}, freezerBoxes: freezerBoxes);

  Pantry withFreezerBoxes(int boxes) =>
      Pantry(stock: stock, freezerBoxes: max(0, boxes));
}
