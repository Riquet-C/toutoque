import 'package:dog_ration/utils/currency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatCents', () {
    expect(formatCents(1500), '15 €');
    expect(formatCents(1550), '15,50 €');
    expect(formatCents(5), '0,05 €');
    expect(formatCents(-1), '-0,01 €');
    expect(formatCents(-101), '-1,01 €');
    expect(formatCents(1550, wholeOnly: true), '15 €');
    expect(formatCents(1550, withEuroSuffix: false), '15,50');
  });
}
