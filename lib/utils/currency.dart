const _centsPerEuro = 100;
const _centDecimalDigits = 2;

/// Formats an amount in cents as a euro string.
///
/// Omits decimals when the amount is a whole euro (e.g. 1500 -> "15 €"),
/// otherwise shows two decimals (e.g. 1550 -> "15,50 €").
String formatCents(
  int cents, {
  bool withEuroSuffix = true,
  bool wholeOnly = false,
}) {
  final sign = cents < 0 ? '-' : '';
  final wholeEuros = cents.abs() ~/ _centsPerEuro;
  final centRemainder = cents.abs() % _centsPerEuro;

  final formatted = (wholeOnly || centRemainder == 0)
      ? '$sign$wholeEuros'
      : '$sign$wholeEuros,${centRemainder.toString().padLeft(_centDecimalDigits, '0')}';

  return withEuroSuffix ? '$formatted €' : formatted;
}
