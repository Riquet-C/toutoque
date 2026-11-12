import 'package:intl/intl.dart';

/// French grouping uses a narrow no-break space that the app fonts lack: a
/// plain no-break space keeps the figure in the same font.
const _narrowNoBreakSpace = ' ';
const _noBreakSpace = ' ';

/// Formats a weight in grams the French way, without its unit:
/// 3742 -> "3 742", 3.9 with one decimal -> "3,9".
String formatGrams(double grams, {int decimals = 0}) {
  final format = NumberFormat.decimalPatternDigits(
    locale: 'fr_FR',
    decimalDigits: decimals,
  );
  return format.format(grams).replaceAll(_narrowNoBreakSpace, _noBreakSpace);
}

/// A body weight in kilograms, with its decimal only when it has one:
/// 28.2 -> "28,2", 25 -> "25".
String formatKilograms(double kilograms) =>
    formatGrams(kilograms, decimals: kilograms % 1 == 0 ? 0 : 1);
